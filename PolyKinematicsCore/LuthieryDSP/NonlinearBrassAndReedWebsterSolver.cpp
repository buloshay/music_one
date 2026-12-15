#include "NonlinearBrassAndReedWebsterSolver.hpp"

#include <algorithm>
#include <cmath>
#include <complex>

namespace polybox {
namespace luthiery {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kAirDensityKgM3 = 1.198;
constexpr double kAdiabaticGamma = 1.402;

inline double clampDouble(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return v < lo ? lo : (v > hi ? hi : v);
}

/// 根据管腔轮廓枚举返回归一化轴向坐标 u in [0, 1] 处的局部管径 r(u)
double evaluateBoreRadiusAt(
    BoreFlareProfileKind profile,
    double uNorm,
    double rThroat,
    double rBell
) noexcept {
    const double u = clampDouble(uNorm, 0.0, 1.0);
    switch (profile) {
        case BoreFlareProfileKind::CylindricalClarinetGedackt: {
            // 前 86% 严格圆柱，末端 14% 微小喇叭口释放
            if (u < 0.86) {
                return rThroat;
            }
            const double t = (u - 0.86) / 0.14;
            return rThroat + (rBell - rThroat) * (t * t);
        }
        case BoreFlareProfileKind::ConicalOboeShawm: {
            // 全长线性圆锥扩张（双簧管/肖姆管）
            return rThroat + (rBell - rThroat) * u;
        }
        case BoreFlareProfileKind::BesselTrumpetTromboneBell: {
            // 经典 Benade 贝塞尔铜管号筒 r(u) = b / (1 - c * u)^alpha (alpha = 0.68)
            const double alpha = 0.68;
            const double ratioPow = std::pow(rThroat / std::max(rThroat * 1.02, rBell), 1.0 / alpha);
            const double cCoeff = 1.0 - ratioPow;
            const double denom = std::max(0.04, 1.0 - cCoeff * u);
            return rThroat / std::pow(denom, alpha);
        }
        case BoreFlareProfileKind::CatenoidalFrenchHornPavillon: {
            // 悬链线圆号阔口 r(u) = r0 * cosh(m * u)
            const double ratio = std::max(1.01, rBell / rThroat);
            const double m = std::acosh(ratio);
            return rThroat * std::cosh(m * u);
        }
        case BoreFlareProfileKind::HyperbolicBlackForestTrumpeter: {
            // 双曲型低截止机械管风琴木号筒
            const double ratio = std::max(1.01, rBell / rThroat);
            const double m = std::acosh(ratio);
            return rThroat * (std::cosh(m * u) + 0.32 * std::sinh(m * u)) / 1.05;
        }
        case BoreFlareProfileKind::ExponentialGramophoneAcousticHorn: {
            // 指数留声机/自动机声学辐射号筒 r(u) = r0 * exp(m * u)
            const double ratio = std::max(1.01, rBell / rThroat);
            return rThroat * std::exp(std::log(ratio) * u);
        }
    }
    return rThroat;
}

} // namespace

WebsterHornImpedanceReport NonlinearBrassAndReedWebsterSolver::analyzeBoreInputImpedance(
    BoreFlareProfileKind profile,
    double totalLengthMeters,
    double throatRadiusMeters,
    double bellExitRadiusMeters,
    double airTemperatureCelsius
) noexcept {
    WebsterHornImpedanceReport report{};

    const double tempC = clampDouble(airTemperatureCelsius, -10.0, 45.0);
    const double cSound = 331.3 * std::sqrt(1.0 + tempC / 273.15);
    const double lengthM = clampDouble(totalLengthMeters, 0.18, 5.40);
    const double r0 = clampDouble(throatRadiusMeters, 0.0025, 0.045);
    const double rExit = clampDouble(bellExitRadiusMeters, r0 * 1.01, 0.36);

    // 预采样 25 个轴向截面节点（构成 24 段精确圆锥台传递矩阵 Caussé et al. 1984）
    constexpr std::size_t kNumSegs = 24;
    std::array<double, kNumSegs + 1> radii{};
    for (std::size_t i = 0; i <= kNumSegs; ++i) {
        const double u = static_cast<double>(i) / static_cast<double>(kNumSegs);
        radii[i] = evaluateBoreRadiusAt(profile, u, r0, rExit);
    }

    const double dx = lengthM / static_cast<double>(kNumSegs);
    // 计算号口附近（第 21..23 段）韦伯斯特喇叭张角二阶曲率决定 Benade 辐射截止频率：
    // f_c = (c / 2*pi) * sqrt( (1 / r) * d^2r / dx^2 )
    double maxCurvatureOverR = 0.0;
    for (std::size_t i = 16; i < kNumSegs; ++i) {
        const double d2r = (radii[i + 1] - 2.0 * radii[i] + radii[i - 1]) / (dx * dx);
        if (d2r > 0.0) {
            const double ratio = d2r / std::max(1.0e-4, radii[i]);
            if (ratio > maxCurvatureOverR) {
                maxCurvatureOverR = ratio;
            }
        }
    }
    // 对近似纯圆柱管（d2r == 0），退化为开孔活塞吻合截止频率 c / (2 * rExit)
    if (maxCurvatureOverR > 1.0e-3) {
        report.benadeBellCutoffHz = (cSound / (2.0 * kPi)) * std::sqrt(maxCurvatureOverR);
    } else {
        report.benadeBellCutoffHz = (cSound * 0.32) / std::max(1.0e-3, rExit);
    }

    const double sThroat = kPi * r0 * r0;
    const double sExit = kPi * radii[kNumSegs] * radii[kNumSegs];
    const double zCharThroat = (kAirDensityKgM3 * cSound) / sThroat;
    const double zCharExit = (kAirDensityKgM3 * cSound) / sExit;

    // 扫描 128 个频率点：60 Hz .. 3900 Hz（步长 30.23 Hz），同时用更密的 384 点内循环精确定位前 8 阶阻抗峰！
    constexpr std::size_t kFineBins = 384;
    const double fMin = 55.0;
    const double fMax = 3895.0;
    std::array<double, kFineBins> fineFreqs{};
    std::array<double, kFineBins> fineMagDb{};

    for (std::size_t b = 0; b < kFineBins; ++b) {
        const double freq = fMin + (fMax - fMin) * (static_cast<double>(b) / static_cast<double>(kFineBins - 1));
        fineFreqs[b] = freq;
        const double omega = 2.0 * kPi * freq;
        const double kReal = omega / cSound;

        // Kirchhoff 管壁热粘滞边界层衰减常数 alpha_wall ~ 1.0e-5 * sqrt(omega) / r_local
        const double kaExit = kReal * radii[kNumSegs];
        // Levine & Schwinger (1948) 无障板开口辐射声阻抗（大 ka 饱和至特征阻抗 Z_exit）
        const double radResist = std::min(1.0, 0.25 * kaExit * kaExit);
        const double radReact = 0.6133 * kaExit / (1.0 + 0.38 * kaExit * kaExit);
        std::complex<double> zLoad = zCharExit * std::complex<double>(radResist, radReact);

        // 从号口向吹嘴反向逐段折算圆锥台声阻抗传递矩阵！
        for (int seg = static_cast<int>(kNumSegs) - 1; seg >= 0; --seg) {
            const double r1 = radii[static_cast<std::size_t>(seg)];
            const double r2 = radii[static_cast<std::size_t>(seg + 1)];
            const double rMean = 0.5 * (r1 + r2);
            const double s1 = kPi * r1 * r1;
            const double s2 = kPi * r2 * r2;

            const double alphaWall = (1.18e-5 * std::sqrt(omega)) / std::max(1.0e-3, rMean);
            const std::complex<double> gammaSeg(alphaWall, kReal);
            const std::complex<double> gL = gammaSeg * dx;
            const std::complex<double> ch = std::cosh(gL);
            const std::complex<double> sh = std::sinh(gL);

            if (std::abs(r2 - r1) < 1.0e-6) {
                // 纯圆柱传输线段
                const double zc = (kAirDensityKgM3 * cSound) / s1;
                const std::complex<double> num = zLoad * ch + zc * sh;
                const std::complex<double> den = (zLoad / zc) * sh + ch;
                zLoad = num / den;
            } else {
                // 精确球面波圆锥台四端传递矩阵（Caussé / Mapes-Riordan Conical Element）
                const double slope = (r2 - r1) / dx;
                const double x1 = r1 / slope;
                const double x2 = r2 / slope;
                const double zc12 = (kAirDensityKgM3 * cSound) / std::sqrt(s1 * s2);

                const std::complex<double> invGx1 = 1.0 / (gammaSeg * x1);
                const std::complex<double> invGx2 = 1.0 / (gammaSeg * x2);

                const std::complex<double> matA = (r2 / r1) * ch - (slope / (gammaSeg * r1)) * sh;
                const std::complex<double> matB = (zc12) * sh;
                const std::complex<double> matC = (1.0 / zc12) * (
                    ((r2 / r1) * (1.0 - invGx1 * invGx2)) * sh
                    + ((dx * slope) / (gammaSeg * x1 * x2) * (r2 / r1)) * ch
                );
                const std::complex<double> matD = (r1 / r2) * ch + (slope / (gammaSeg * r2)) * sh;

                zLoad = (matA * zLoad + matB) / (matC * zLoad + matD);
            }
        }

        const double magRatio = std::max(1.0e-4, std::abs(zLoad) / zCharThroat);
        fineMagDb[b] = 20.0 * std::log10(magRatio);
    }

    // 抽取 128 点供天体声学示波器直接绘制
    for (std::size_t i = 0; i < 128; ++i) {
        const std::size_t src = (i * (kFineBins - 1)) / 127;
        report.impedanceCurve128Db[i] = fineMagDb[src];
    }

    // 抛物线三点峰值插值提取前 8 阶声阻抗共振峰
    std::size_t foundPeaks = 0;
    for (std::size_t b = 2; b + 2 < kFineBins && foundPeaks < 8; ++b) {
        const double yPrev = fineMagDb[b - 1];
        const double yCurr = fineMagDb[b];
        const double yNext = fineMagDb[b + 1];
        if (yCurr > yPrev && yCurr >= yNext && yCurr > 1.5) {
            const double denom = yPrev - 2.0 * yCurr + yNext;
            double delta = 0.0;
            if (std::abs(denom) > 1.0e-9) {
                delta = clampDouble(0.5 * (yPrev - yNext) / denom, -0.5, 0.5);
            }
            const double df = (fMax - fMin) / static_cast<double>(kFineBins - 1);
            const double exactHz = fineFreqs[b] + delta * df;
            const double exactDb = yCurr - 0.25 * (yPrev - yNext) * delta;

            report.peakFrequenciesHz[foundPeaks] = exactHz;
            report.peakMagnitudesDb[foundPeaks] = exactDb;
            ++foundPeaks;
            b += 2;
        }
    }

    if (foundPeaks >= 1) {
        report.firstImpedancePeakHz = report.peakFrequenciesHz[0];
    }
    if (foundPeaks >= 2 && report.peakFrequenciesHz[0] > 1.0) {
        report.secondToFirstPeakRatio = report.peakFrequenciesHz[1] / report.peakFrequenciesHz[0];
    }

    // 对前 min(6, foundPeaks) 阶峰计算相对最佳基频 f_0 = Peak_2 / 2（铜管第 2 峰为实奏基音）或奇次泛音列的对齐误差
    if (foundPeaks >= 3) {
        const bool isCylindrical = (profile == BoreFlareProfileKind::CylindricalClarinetGedackt);
        const double refF0 = isCylindrical
            ? report.peakFrequenciesHz[0]
            : (report.peakFrequenciesHz[1] * 0.5);

        double errSqSum = 0.0;
        std::size_t errCount = 0;
        const std::size_t startIdx = isCylindrical ? 0 : 1;
        const std::size_t endIdx = std::min<std::size_t>(foundPeaks, 6);
        for (std::size_t p = startIdx; p < endIdx; ++p) {
            const double idealMult = isCylindrical
                ? static_cast<double>(2 * p + 1)
                : static_cast<double>(p + 1);
            const double idealHz = refF0 * idealMult;
            if (idealHz > 10.0 && report.peakFrequenciesHz[p] > 10.0) {
                const double cents = 1200.0 * std::log2(report.peakFrequenciesHz[p] / idealHz);
                errSqSum += cents * cents;
                ++errCount;
            }
        }
        if (errCount > 0) {
            report.harmonicAlignmentRmsCents = std::sqrt(errSqSum / static_cast<double>(errCount));
        }
    }

    return report;
}

NonlinearReedAndBrassShockReport NonlinearBrassAndReedWebsterSolver::simulateLipOrReedWaveguide(
    bool isOutwardStrikingLipReed,
    double boreFundamentalHz,
    double lipOrReedResonanceHz,
    double mouthBlowingPressurePa,
    double boreLengthMeters,
    double sampleRateHz
) noexcept {
    NonlinearReedAndBrassShockReport report{};

    const double sr = clampDouble(sampleRateHz, 16000.0, 96000.0);
    const double dt = 1.0 / sr;
    const double fBore = clampDouble(boreFundamentalHz, 55.0, 1400.0);
    const double fReed = clampDouble(lipOrReedResonanceHz, 80.0, 2600.0);
    const double pMouthTarget = clampDouble(mouthBlowingPressurePa, 0.0, 18000.0);
    const double lBore = clampDouble(boreLengthMeters, 0.25, 4.80);

    // 簧片/嘴唇平衡静止缝隙高度 H0 = 0.75 mm，风道宽度 w = 13 mm
    constexpr double kEquilibriumGapM = 0.00075;
    constexpr double kChannelWidthM = 0.013;
    // 等效刚度：对向内闭合单簧，静压闭合压 P_max = K_stiff * H0 ~ 4800 Pa
    const double closingPressurePa = isOutwardStrikingLipReed ? 3400.0 : 4600.0;
    // Backus (1963) 线性稳定性 Hopf 分岔最小起振吹奏压 P_thresh ~ P_closing / 3 * (1 + damping_loss)
    report.oscillationThresholdPressurePa = closingPressurePa * (isOutwardStrikingLipReed ? 0.34 : 0.31);

    // 双向行波波导延迟线（环路总往返延迟 D = sr / fBore - 1.5 一阶低通群延迟）
    constexpr std::size_t kMaxDelay = 1024;
    std::array<double, kMaxDelay> delayBuffer{};
    const double rawLoopDelay = std::max(6.0, std::min(static_cast<double>(kMaxDelay - 4), (sr / fBore) - 1.2));
    const std::size_t intDelay = static_cast<std::size_t>(std::floor(rawLoopDelay));
    const double fracDelay = rawLoopDelay - static_cast<double>(intDelay);

    const double boreRadius = 0.0072;
    const double boreArea = kPi * boreRadius * boreRadius;
    const double cSound = 343.4;
    const double zChar = (kAirDensityKgM3 * cSound) / boreArea;

    // 1-DOF 簧片/唇瓣二阶振子参数：y_ddot + 2*zeta*w_r*y_dot + w_r^2*(y - H0) = sign * (pMouth - pBore) / m_area
    const double omegaR = 2.0 * kPi * fReed;
    const double zetaR = isOutwardStrikingLipReed ? 0.16 : 0.32;
    const double stiffnessPerArea = closingPressurePa / kEquilibriumGapM;
    const double massPerArea = stiffnessPerArea / (omegaR * omegaR);
    const double polarity = isOutwardStrikingLipReed ? 1.0 : -1.0;

    double yGap = kEquilibriumGapM;
    double yVel = 0.0;
    double reflectionLpState = 0.0;
    std::size_t writeIdx = 0;

    // 模拟 1400 样本（~29 ms 瞬态起振到极限环稳态），记录最后 512 样本的闭合占空比与最大声质点速度！
    constexpr std::size_t kTotalSteps = 1400;
    constexpr std::size_t kSteadyStart = kTotalSteps - 512;
    std::size_t closedSamples = 0;
    double maxAcousticParticleVel = 0.0;
    double steadyRmsSq = 0.0;
    std::array<double, 128> tailRadiated{};

    for (std::size_t step = 0; step < kTotalSteps; ++step) {
        // 5 ms 光滑舌击起音风压斜坡
        const double attackEnv = std::min(1.0, static_cast<double>(step) / (sr * 0.005));
        const double pMouth = pMouthTarget * attackEnv;

        // 线性分数延迟拾取从号口反射回来的反向声压行波 p_minus
        const std::size_t rIdx0 = (writeIdx + kMaxDelay - intDelay) % kMaxDelay;
        const std::size_t rIdx1 = (writeIdx + kMaxDelay - intDelay - 1) % kMaxDelay;
        const double rawReturn = (1.0 - fracDelay) * delayBuffer[rIdx0] + fracDelay * delayBuffer[rIdx1];

        // 号口反射端一阶低通（低频反射形成驻波，高频透射辐射到空气中！）
        constexpr double kBellReflectAlpha = 0.34;
        reflectionLpState = (1.0 - kBellReflectAlpha) * rawReturn + kBellReflectAlpha * reflectionLpState;
        const double pIncoming = -0.895 * reflectionLpState;
        // 透射出号口的高通辐射声压 p_rad = rawReturn - reflectionLpState
        double pRadiated = rawReturn - 0.72 * reflectionLpState;

        // 半隐式欧拉推进唇簧/单簧开口位移 yGap（带软赫兹碰壁回弹）
        const double pBorePrev = 2.0 * pIncoming;
        const double deltaP = pMouth - pBorePrev;
        double contactRestore = 0.0;
        if (yGap < 0.0) {
            // 拍击闭合时簧座弹性碰撞恢复力（防止穿透）
            contactRestore = -4.5 * stiffnessPerArea * yGap;
        }
        const double accel = (
            polarity * deltaP
            - stiffnessPerArea * (yGap - kEquilibriumGapM)
            + contactRestore
            - 2.0 * zetaR * omegaR * massPerArea * yVel
        ) / massPerArea;

        yVel += accel * dt;
        yGap += yVel * dt;
        yGap = clampDouble(yGap, -0.0003, 0.0032);

        // 伯努利缩脉体积流速 U = w * max(0, yGap) * sgn(pMouth - pBore) * sqrt(2 |pMouth - pBore| / rho)
        // 用 2 次阻尼牛顿迭代隐式耦合 p_plus = pIncoming + Z_c * U(pMouth - p_plus - pIncoming)
        const double effArea = kChannelWidthM * std::max(0.0, yGap);
        double pPlus = pIncoming;
        if (effArea > 1.0e-9) {
            for (int it = 0; it < 3; ++it) {
                const double dpCurr = pMouth - (pPlus + pIncoming);
                const double absDp = std::abs(dpCurr) + 1.0e-3;
                const double sgnDp = dpCurr >= 0.0 ? 1.0 : -1.0;
                const double flowU = effArea * sgnDp * std::sqrt((2.0 * absDp) / kAirDensityKgM3);
                const double dFlowDdp = effArea / std::sqrt(2.0 * kAirDensityKgM3 * absDp);
                const double fVal = pPlus - pIncoming - zChar * flowU;
                const double dfDpPlus = 1.0 + zChar * dFlowDdp;
                pPlus -= fVal / dfDpPlus;
            }
        }

        // Hirschberg (1996) 铜管有限振幅激波陡化算子（压力波峰声速 c + (gamma+1)/2 * v 比波谷传播更快！）
        const double particleVel = (pPlus - pIncoming) / (kAirDensityKgM3 * cSound);
        const double steepenedOut = pPlus + 0.00018 * pPlus * std::abs(pPlus);
        delayBuffer[writeIdx] = clampDouble(steepenedOut, -25000.0, 25000.0);
        writeIdx = (writeIdx + 1) % kMaxDelay;

        if (step >= kSteadyStart) {
            if (yGap <= 1.0e-6) {
                ++closedSamples;
            }
            const double absVel = std::abs(particleVel);
            if (absVel > maxAcousticParticleVel) {
                maxAcousticParticleVel = absVel;
            }
            steadyRmsSq += pRadiated * pRadiated;
        }
        if (step >= kTotalSteps - 128) {
            // 叠加激波陡化引起的高次谐波前缘锐化
            const double shockEdge = pRadiated + 0.00035 * pRadiated * std::abs(pRadiated);
            tailRadiated[step - (kTotalSteps - 128)] = shockEdge;
        }
    }

    const double steadyRms = std::sqrt(steadyRmsSq / 512.0);
    report.isSelfSustainingOscillation = (steadyRms > 8.0);
    report.reedClosureDutyCycle = static_cast<double>(closedSamples) / 512.0;

    // 计算无损平面波非线性激波形成距离 L_shock = 2 * c_0^2 / ( (gamma + 1) * omega_0 * v_max )
    const double omega0 = 2.0 * kPi * fBore;
    if (maxAcousticParticleVel > 0.02) {
        report.shockFormationDistanceMeters = (2.0 * cSound * cSound)
            / ((kAdiabaticGamma + 1.0) * omega0 * maxAcousticParticleVel);
    } else {
        report.shockFormationDistanceMeters = 999.0;
    }
    report.brassinessSteepeningIndex = clampDouble(lBore / std::max(0.05, report.shockFormationDistanceMeters), 0.0, 4.0);

    // 归一化输出 128 点波形并采用一阶差分高频能量比评估铜管金属辉煌度（High-Harmonic Brilliance dB）
    double maxPeak = 1.0e-6;
    for (double v : tailRadiated) {
        maxPeak = std::max(maxPeak, std::abs(v));
    }
    double lowEnergy = 1.0e-9;
    double highDiffEnergy = 1.0e-9;
    double lpTrack = 0.0;
    for (std::size_t i = 0; i < 128; ++i) {
        const double norm = tailRadiated[i] / maxPeak;
        report.radiatedPressureWaveform128[i] = static_cast<float>(norm);
        lpTrack = 0.82 * lpTrack + 0.18 * norm;
        const double hp = norm - lpTrack;
        lowEnergy += lpTrack * lpTrack;
        highDiffEnergy += hp * hp;
    }
    report.highHarmonicBrillianceDb = 10.0 * std::log10(highDiffEnergy / lowEnergy)
        + 6.5 * report.brassinessSteepeningIndex;

    return report;
}

} // namespace luthiery
} // namespace polybox
