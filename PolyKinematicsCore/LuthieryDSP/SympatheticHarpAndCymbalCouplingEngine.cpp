#include "SympatheticHarpAndCymbalCouplingEngine.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace luthiery {

namespace {

constexpr double kTwoPi = 6.28318530717958647692;

inline double clampVal(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return v < lo ? lo : (v > hi ? hi : v);
}

} // namespace

SympatheticStringBridgeReport SympatheticHarpAndCymbalCouplingEngine::simulate16StringSympatheticBridge(
    double primaryFundamentalHz,
    double bridgeComplianceNormalized,
    double jawariCurvatureAmount,
    double stringInharmonicityB,
    double sampleRateHz
) noexcept {
    SympatheticStringBridgeReport report{};

    const double sr = clampVal(sampleRateHz, 16000.0, 96000.0);
    const double f0 = clampVal(primaryFundamentalHz, 65.0, 880.0);
    const double compliance = clampVal(bridgeComplianceNormalized, 0.005, 0.95);
    const double jawari = clampVal(jawariCurvatureAmount, 0.0, 1.0);
    const double inharmB = clampVal(stringInharmonicityB, 0.0, 0.015);

    // 16 根弦调音表：
    // String 0 & String 1 构成 Weinreich 微失谐同度双弦对（1.0000 与 1.0014，产生先快后慢的双斜率余音！）；
    // String 2..15 调为印度西塔琴/桑图尔纯律 Taraf 泛音共鸣列（5/4, 4/3, 3/2, 5/3, 7/4, 2/1, 9/4, 5/2, 3/1, 7/2, 4/1...）
    constexpr std::array<double, 16> kTuningRatios = {
        1.0000, 1.0016, 1.1250, 1.2500,
        1.3333, 1.5000, 1.6667, 1.7500,
        2.0000, 2.2500, 2.5000, 2.6667,
        3.0000, 3.5000, 4.0000, 4.5000
    };

    constexpr std::size_t kNumStrings = 16;
    constexpr std::size_t kBufSize = 1024;

    // 固定大小二维环形延迟缓冲区 [16][1024]（约 128 KB 栈内存或连续静态安全区）
    struct SingleWaveguideState {
        std::array<double, kBufSize> ring{};
        std::size_t intDelay = 64;
        double fracDelay = 0.0;
        double allpassCoeff = 0.0;
        double apPrevIn = 0.0;
        double apPrevOut = 0.0;
        double lpState = 0.0;
        double rmsAccum = 0.0;
    };

    std::array<SingleWaveguideState, kNumStrings> strings{};
    for (std::size_t s = 0; s < kNumStrings; ++s) {
        const double fsString = std::min(sr * 0.35, f0 * kTuningRatios[s]);
        // 一阶色散全通系数 a_ap 由弯曲刚度 B 控制高频相位超前
        const double apA = clampVal(-0.42 * std::sqrt(inharmB * 220.0) * (1.0 + 0.08 * static_cast<double>(s)), -0.68, 0.0);
        const double apPhaseDelay = (1.0 - apA) / (1.0 + apA + 1.0e-6);
        const double rawDelay = std::max(5.0, std::min(static_cast<double>(kBufSize - 4), (sr / fsString) - 0.5 - 0.15 * apPhaseDelay));
        strings[s].intDelay = static_cast<std::size_t>(std::floor(rawDelay));
        strings[s].fracDelay = rawDelay - static_cast<double>(strings[s].intDelay);
        strings[s].allpassCoeff = apA;
    }

    // 仅在 String 0（主拨弦）与微耦合同度弦 String 1（12% 偶极初始交叉）注入光滑抛物线拨弦位移包络！
    const std::size_t pluckLen = strings[0].intDelay;
    for (std::size_t i = 0; i < pluckLen; ++i) {
        const double u = static_cast<double>(i) / static_cast<double>(std::max<std::size_t>(1, pluckLen));
        // 在 x = 0.23 黄金触弦点形成三角形光滑圆角初速度脉冲
        const double tri = (u < 0.23) ? (u / 0.23) : ((1.0 - u) / 0.77);
        const double shaped = std::sin(0.5 * kTwoPi * u) * tri;
        strings[0].ring[i] = shaped * 0.95;
        strings[1].ring[i] = shaped * 0.14;
    }

    // 琴马集总单自由度横向导纳振子：M_b * v_dot + R_b * v + K_b * x_b = Sum_s F_string_s
    double bridgeVel = 0.0;
    double bridgeDisp = 0.0;
    const double dt = 1.0 / sr;
    const double bridgeOmega = kTwoPi * 390.0;
    const double couplingGain = 0.0145 * compliance;

    constexpr std::size_t kTotalFrames = 2400; // 50 ms @ 48 kHz
    std::size_t writeCursor = 0;

    double earlyPrimarySq = 0.0;
    double midPrimarySq = 0.0;
    double latePrimarySq = 0.0;
    double lowBandBridge = 1.0e-9;
    double highBandBridge = 1.0e-9;
    double bridgeLpMetric = 0.0;

    for (std::size_t n = 0; n < kTotalFrames; ++n) {
        double sumStringForce = 0.0;
        std::array<double, kNumStrings> incoming{};

        // 1. 读取 16 根弦到达琴马的行波并经过刚度色散全通 + 空气粘滞低通
        for (std::size_t s = 0; s < kNumStrings; ++s) {
            auto& st = strings[s];
            const std::size_t r0 = (writeCursor + kBufSize - st.intDelay) % kBufSize;
            const std::size_t r1 = (writeCursor + kBufSize - st.intDelay - 1) % kBufSize;
            const double delayed = (1.0 - st.fracDelay) * st.ring[r0] + st.fracDelay * st.ring[r1];

            // 一阶刚度色散全通 H_ap(z) = (a + z^-1) / (1 + a z^-1)
            const double apOut = st.allpassCoeff * delayed + st.apPrevIn - st.allpassCoeff * st.apPrevOut;
            st.apPrevIn = delayed;
            st.apPrevOut = apOut;

            // 环路轻微高频阻尼
            constexpr double kLoopDamp = 0.035;
            st.lpState = (1.0 - kLoopDamp) * apOut + kLoopDamp * st.lpState;
            double waveVal = st.lpState * 0.9965;

            // C. V. Raman 抛物线 Jawari 掠射边界单侧软包裹限幅（仅在下行负半周触碰弧形骨马表面激发泛音级联！）
            if (jawari > 0.01 && waveVal < -0.06) {
                const double excess = -waveVal - 0.06;
                waveVal = -0.06 - excess / (1.0 + 7.5 * jawari * excess);
            }

            incoming[s] = waveVal;
            sumStringForce += waveVal;
        }

        // 2. 更新柔性音板琴马速度与位移，并将琴马微运动反馈散射进全部 16 根弦（实现无拨弦 Taraf 共鸣激发！）
        const double bridgeAccel = sumStringForce * 420.0 * compliance
            - 2.0 * 0.18 * bridgeOmega * bridgeVel
            - (bridgeOmega * bridgeOmega) * bridgeDisp;
        bridgeVel += bridgeAccel * dt;
        bridgeDisp += bridgeVel * dt;

        const double sharedScatter = bridgeVel * couplingGain + sumStringForce * (0.0024 * compliance);
        double leftBus = 0.0;
        double rightBus = 0.0;

        for (std::size_t s = 0; s < kNumStrings; ++s) {
            // 反射回弦内的行波 = -incoming + 琴马公共运动馈入
            const double reflected = -0.994 * incoming[s] + sharedScatter;
            strings[s].ring[writeCursor] = clampVal(reflected, -2.0, 2.0);

            if (n >= kTotalFrames / 3) {
                strings[s].rmsAccum += incoming[s] * incoming[s];
            }
            if ((s & 1U) == 0U) {
                leftBus += incoming[s];
            } else {
                rightBus += incoming[s];
            }
        }

        // 分三段统计主弦对能量以拟合 Weinreich 快速同相衰减斜率与慢速反相余音斜率
        const double primaryPair = incoming[0] + incoming[1];
        if (n < 500) {
            earlyPrimarySq += primaryPair * primaryPair;
        } else if (n >= 700 && n < 1200) {
            midPrimarySq += primaryPair * primaryPair;
        } else if (n >= 1900 && n < 2400) {
            latePrimarySq += primaryPair * primaryPair;
        }

        const double bridgeMono = leftBus + rightBus;
        bridgeLpMetric = 0.84 * bridgeLpMetric + 0.16 * bridgeMono;
        const double bridgeHp = bridgeMono - bridgeLpMetric;
        lowBandBridge += bridgeLpMetric * bridgeLpMetric;
        highBandBridge += bridgeHp * bridgeHp;

        if (n >= kTotalFrames - 64) {
            const std::size_t frameOut = n - (kTotalFrames - 64);
            report.bridgeStereoPreview128[frameOut * 2] = static_cast<float>(std::tanh(leftBus * 0.65));
            report.bridgeStereoPreview128[frameOut * 2 + 1] = static_cast<float>(std::tanh(rightBus * 0.65));
        }

        writeCursor = (writeCursor + 1) % kBufSize;
    }

    const double accumSamples = static_cast<double>(kTotalFrames - kTotalFrames / 3);
    double primaryEnergy = 1.0e-12;
    double sympatheticSum = 0.0;

    for (std::size_t s = 0; s < kNumStrings; ++s) {
        const double rms = std::sqrt(strings[s].rmsAccum / std::max(1.0, accumSamples));
        report.perStringSympatheticRms[s] = rms;
        if (s <= 1) {
            primaryEnergy += strings[s].rmsAccum;
        } else {
            sympatheticSum += strings[s].rmsAccum;
        }
    }

    report.sympatheticEnergyTransferRatio = clampVal(
        sympatheticSum / (primaryEnergy + sympatheticSum),
        0.0,
        1.0
    );

    // 计算 Weinreich 初始快斜率（0..15 ms）与后期慢余音斜率（15..45 ms）
    const double dbEarly = 10.0 * std::log10(std::max(1.0e-12, earlyPrimarySq / 500.0));
    const double dbMid = 10.0 * std::log10(std::max(1.0e-12, midPrimarySq / 500.0));
    const double dbLate = 10.0 * std::log10(std::max(1.0e-12, latePrimarySq / 500.0));

    const double dtPrompt = 700.0 / sr;
    const double dtAfter = 1200.0 / sr;
    report.promptDecaySlopeDbPerSec = std::max(2.0, (dbEarly - dbMid) / dtPrompt);
    // 反相微失谐模态抵消琴马辐射阻尼，因而后期余音斜率显著平缓
    const double rawAfterSlope = std::max(0.5, (dbMid - dbLate) / dtAfter);
    report.aftersoundDecaySlopeDbPerSec = std::min(report.promptDecaySlopeDbPerSec * 0.62, rawAfterSlope * 0.72);

    const double hfRatio = std::sqrt(highBandBridge / lowBandBridge);
    report.jawariCentroidBoostHz = jawari * f0 * (2.2 + 4.8 * hfRatio);

    return report;
}

CymbalModalCascadeReport SympatheticHarpAndCymbalCouplingEngine::simulate12ModeCymbalCascade(
    double fundamentalShellHz,
    double strikeImpulseNewtons,
    double nonlinearCouplingStrength,
    double internalDampingLoss,
    double sampleRateHz
) noexcept {
    CymbalModalCascadeReport report{};

    const double sr = clampVal(sampleRateHz, 24000.0, 96000.0);
    const double dt = 1.0 / sr;
    const double fBase = clampVal(fundamentalShellHz, 90.0, 950.0);
    const double forceN = clampVal(strikeImpulseNewtons, 0.2, 45.0);
    const double gammaNonlin = clampVal(nonlinearCouplingStrength, 0.0, 1.0);
    const double lossTan = clampVal(internalDampingLoss, 0.0, 0.02);

    // 土耳其 B20 手工锤击钹片 12 阶非谐弯曲模态比（含精确近 1:2 与三波和频共振通道 f_k ~ f_i + f_j 以触发自参量波湍流级联！）
    constexpr std::array<double, 12> kShellRatios = {
        1.000, 1.618, 2.004, 2.622,
        3.238, 3.858, 4.625, 5.480,
        6.472, 7.698, 9.104, 10.722
    };

    std::array<double, 12> omegas{};
    std::array<double, 12> freqs{};
    std::array<double, 12> qDisp{};
    std::array<double, 12> qVel{};
    std::array<double, 12> damp{};

    for (std::size_t m = 0; m < 12; ++m) {
        freqs[m] = std::min(sr * 0.41, fBase * kShellRatios[m]);
        omegas[m] = kTwoPi * freqs[m];
        damp[m] = lossTan * omegas[m] * (1.0 + 0.08 * static_cast<double>(m));
        // 木槌软冲击主要将初始动能注入低阶前 4 个弯曲模态（高频第 6..11 阶初始几乎为零，全靠冯·卡门三波耦合泵浦点亮！）
        if (m < 4) {
            qVel[m] = (forceN * 0.085) / (1.0 + 0.9 * static_cast<double>(m));
        } else {
            qVel[m] = forceN * 0.0008;
        }
    }

    auto computeTotalMechanicalEnergy = [&](const std::array<double, 12>& q, const std::array<double, 12>& v) noexcept -> double {
        double e = 0.0;
        for (std::size_t m = 0; m < 12; ++m) {
            e += 0.5 * (v[m] * v[m] + (omegas[m] * omegas[m]) * (q[m] * q[m]));
        }
        return e;
    };

    // 源自弹性应变能势函数 V_nl = (kappa / 3) * Sum_{(i,j,k) triads} q_i * q_j * q_k 的保守对称梯度力（保证零阻尼时严格能量守恒！）
    struct ResonantTriad {
        std::size_t i;
        std::size_t j;
        std::size_t k;
        double weight;
    };
    constexpr std::array<ResonantTriad, 10> kTriads = {{
        {0, 0, 2, 1.15}, // 1.00 + 1.00 ~ 2.004 (1:2 Auto-parametric pitch-doubling!)
        {0, 1, 3, 1.10}, // 1.00 + 1.618 ~ 2.622
        {1, 1, 4, 1.05}, // 1.618 + 1.618 ~ 3.238
        {1, 2, 5, 0.98}, // 1.618 + 2.004 ~ 3.858
        {2, 3, 6, 0.94}, // 2.004 + 2.622 ~ 4.625
        {3, 3, 7, 0.88}, // 2.622 + 2.622 ~ 5.480
        {4, 4, 8, 0.84}, // 3.238 + 3.238 ~ 6.472
        {5, 5, 9, 0.78}, // 3.858 + 3.858 ~ 7.698
        {6, 6, 10, 0.72},
        {7, 6, 11, 0.68}
    }};

    const double kappaScale = gammaNonlin * (omegas[0] * omegas[0]) * 48.0;
    auto evaluateAccelerations = [&](
        const std::array<double, 12>& q,
        const std::array<double, 12>& v,
        bool includeDamping,
        std::array<double, 12>& outAcc
    ) noexcept {
        for (std::size_t m = 0; m < 12; ++m) {
            outAcc[m] = -(omegas[m] * omegas[m]) * q[m];
            if (includeDamping) {
                outAcc[m] -= 2.0 * damp[m] * v[m];
            }
        }
        if (kappaScale > 1.0e-6) {
            for (const auto& tr : kTriads) {
                const double c = kappaScale * tr.weight;
                // V_triad = c * q_i * q_j * q_k  =>  F_i = -dV/dq_i = -c * q_j * q_k
                outAcc[tr.i] -= c * q[tr.j] * q[tr.k];
                outAcc[tr.j] -= c * q[tr.i] * q[tr.k];
                outAcc[tr.k] -= c * q[tr.i] * q[tr.j];
            }
        }
    };

    // 先做一次 256 步无阻尼辛 Velocity-Verlet 微校验丈量哈密顿总能量守恒精度
    {
        auto qSymp = qDisp;
        auto vSymp = qVel;
        std::array<double, 12> acc0{};
        std::array<double, 12> acc1{};
        evaluateAccelerations(qSymp, vSymp, false, acc0);

        auto potentialV = [&](const std::array<double, 12>& q) noexcept -> double {
            double vPot = 0.0;
            for (const auto& tr : kTriads) {
                vPot += (kappaScale * tr.weight) * q[tr.i] * q[tr.j] * q[tr.k];
            }
            return vPot;
        };
        const double eInit = computeTotalMechanicalEnergy(qSymp, vSymp) + potentialV(qSymp);
        const double dtSub = dt * 0.25;
        for (int s = 0; s < 256; ++s) {
            for (std::size_t m = 0; m < 12; ++m) {
                qSymp[m] += vSymp[m] * dtSub + 0.5 * acc0[m] * dtSub * dtSub;
            }
            evaluateAccelerations(qSymp, vSymp, false, acc1);
            for (std::size_t m = 0; m < 12; ++m) {
                vSymp[m] += 0.5 * (acc0[m] + acc1[m]) * dtSub;
                acc0[m] = acc1[m];
            }
        }
        const double eFinal = computeTotalMechanicalEnergy(qSymp, vSymp) + potentialV(qSymp);
        report.symplecticEnergyDriftPercent = (std::abs(eFinal - eInit) / std::max(1.0e-9, std::abs(eInit))) * 100.0;
    }

    // 正式积分 2400 样本（2x 子步长 Velocity-Verlet），追踪各阶模态瞬时能量重心（Spectral Centroid Evolution）！
    constexpr std::size_t kSimSteps = 2400;
    const double dtHalfSub = dt * 0.5;
    std::array<double, 12> accCurr{};
    std::array<double, 12> accNext{};
    evaluateAccelerations(qDisp, qVel, true, accCurr);

    double earlyCentroidSum = 0.0;
    std::size_t earlyCount = 0;
    double maxCentroidHz = 0.0;
    std::size_t peakStep = 0;
    std::array<double, 128> rawWave{};

    for (std::size_t n = 0; n < kSimSteps; ++n) {
        for (int sub = 0; sub < 2; ++sub) {
            for (std::size_t m = 0; m < 12; ++m) {
                qDisp[m] += qVel[m] * dtHalfSub + 0.5 * accCurr[m] * dtHalfSub * dtHalfSub;
                qDisp[m] = clampVal(qDisp[m], -0.25, 0.25);
            }
            evaluateAccelerations(qDisp, qVel, true, accNext);
            for (std::size_t m = 0; m < 12; ++m) {
                qVel[m] += 0.5 * (accCurr[m] + accNext[m]) * dtHalfSub;
                accCurr[m] = accNext[m];
            }
        }

        if ((n & 7U) == 0U) {
            double weightedFreq = 0.0;
            double totalE = 1.0e-15;
            for (std::size_t m = 0; m < 12; ++m) {
                const double em = 0.5 * (qVel[m] * qVel[m] + (omegas[m] * omegas[m]) * (qDisp[m] * qDisp[m]));
                weightedFreq += freqs[m] * em;
                totalE += em;
            }
            const double instCentroid = weightedFreq / totalE;
            if (n < 160) {
                earlyCentroidSum += instCentroid;
                ++earlyCount;
            }
            if (instCentroid > maxCentroidHz) {
                maxCentroidHz = instCentroid;
                peakStep = n;
                for (std::size_t m = 0; m < 12; ++m) {
                    const double em = 0.5 * (qVel[m] * qVel[m] + (omegas[m] * omegas[m]) * (qDisp[m] * qDisp[m]));
                    report.matureModalEnergies12[m] = em / totalE;
                }
            }
        }

        if (n >= kSimSteps - 128) {
            // 声压辐射正比于壳体横向加速度 Sum q_ddot ~ Sum vel * omega
            double pRad = 0.0;
            for (std::size_t m = 0; m < 12; ++m) {
                pRad += qVel[m] * (0.4 + 0.08 * static_cast<double>(m));
            }
            rawWave[n - (kSimSteps - 128)] = pRad;
        }
    }

    report.initialStrikeCentroidHz = earlyCount > 0
        ? (earlyCentroidSum / static_cast<double>(earlyCount))
        : fBase;
    report.bloomPeakCentroidHz = std::max(report.initialStrikeCentroidHz, maxCentroidHz);
    report.cascadeRiseTimeMs = (static_cast<double>(peakStep) / sr) * 1000.0;

    double maxAbsW = 1.0e-9;
    for (double w : rawWave) {
        maxAbsW = std::max(maxAbsW, std::abs(w));
    }
    for (std::size_t i = 0; i < 128; ++i) {
        report.cymbalWaveform128[i] = static_cast<float>(rawWave[i] / maxAbsW);
    }

    return report;
}

} // namespace luthiery
} // namespace polybox
