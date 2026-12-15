#include "HistoricalBellBowAndFluteClockSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace luthiery {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;
constexpr double kDegToRad = kPi / 180.0;

double clampSafe(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

// 求解端部带集中质量块 M_tip（质量比 mu = M_tip / M_beam）的欧拉-伯努利悬臂梁首阶特征方程：
// 1 + cos(lambda) * cosh(lambda) + mu * lambda * (cos(lambda) * sinh(lambda) - sin(lambda) * cosh(lambda)) = 0
// 无质量块 (mu = 0) 时精确收敛至经典根 lambda_1 = 1.87510407；mu > 0 时根单调下降至 (3 / mu)^(1/4)
double solveTipLoadedCantileverEigenvalue(double tipMassRatioMu) noexcept {
    const double mu = clampSafe(tipMassRatioMu, 0.0, 40.0);
    double lo = 0.20;
    double hi = 1.875104068711961;

    auto charFunc = [mu](double lam) noexcept -> double {
        const double c = std::cos(lam);
        const double s = std::sin(lam);
        const double ch = std::cosh(lam);
        const double sh = std::sinh(lam);
        return 1.0 + c * ch + mu * lam * (c * sh - s * ch);
    };

    // 二分法 36 步保证 1e-11 双精度绝对收敛且永不发散
    double fLo = charFunc(lo);
    for (int iter = 0; iter < 36; ++iter) {
        const double mid = 0.5 * (lo + hi);
        const double fMid = charFunc(mid);
        if ((fLo > 0.0 && fMid > 0.0) || (fLo < 0.0 && fMid < 0.0)) {
            lo = mid;
            fLo = fMid;
        } else {
            hi = mid;
        }
    }
    return 0.5 * (lo + hi);
}

} // namespace

HistoricalBellModalProfile HistoricalBellBowAndFluteClockSolver::computeBellModalProfile(
    BellArchetypeKind archetype,
    double nominalPrimeHz,
    double castingAsymmetryEpsilon,
    double strikeAngleDegrees
) noexcept {
    HistoricalBellModalProfile prof{};
    const double prime = clampSafe(nominalPrimeHz, 32.0, 3520.0);
    const double eps = clampSafe(castingAsymmetryEpsilon, 0.0, 0.045);
    const double thetaRad = strikeAngleDegrees * kDegToRad;
    prof.nominalPrimeHz = prime;

    std::array<double, 10> ratios{};
    std::array<double, 10> baseAmps{};
    std::array<double, 10> baseDecays{};
    bool isAlmondBianzhong = false;

    switch (archetype) {
        case BellArchetypeKind::ZengHouYiBianzhongSui0Deg:
            // 先秦曾侯乙双音合瓦编钟（正鼓音 Sui 0°）：
            // 合瓦杏仁横截面将圆钟简并四极模态 (2,0) 分裂为正鼓音 f_Sui 与高小三度 (~1.1892, 300c) 或大三度 (~1.2599, 400c) 的侧鼓音 f_Gu！
            // 正鼓点的振型节线恰好穿过侧鼓点（约 ±45°），因此敲击 0° 时侧鼓模态位于节线被深度抑制，同时调音内壁音梁使高阶能量在 ~3 秒迅速消散以便快速演奏旋律。
            isAlmondBianzhong = true;
            prof.dualToneIntervalCents = 304.0;
            ratios     = { 1.0000, 1.1925, 2.0080, 2.3910, 2.8120, 3.0140, 3.5820, 4.0250, 4.7760, 5.6400 };
            baseAmps   = { 1.00,   0.04,   0.46,   0.06,   0.54,   0.38,   0.18,   0.21,   0.12,   0.08   };
            baseDecays = { 3.40,   2.95,   2.10,   1.85,   1.35,   1.18,   0.85,   0.72,   0.52,   0.38   };
            break;

        case BellArchetypeKind::ZengHouYiBianzhongGu45Deg:
            // 先秦曾侯乙双音合瓦编钟（侧鼓音 Gu 45° 敲击）：主激励转移至高小三度/大三度的侧鼓本征模态群！
            isAlmondBianzhong = true;
            prof.dualToneIntervalCents = 386.3; // 纯律大三度双音钟配置（曾侯乙编钟兼备小三度与大三度双音钟）
            ratios     = { 0.8000, 1.0000, 1.6050, 2.0040, 2.2560, 2.4980, 2.9920, 3.3850, 3.9800, 4.7500 };
            baseAmps   = { 0.05,   1.00,   0.06,   0.48,   0.15,   0.52,   0.34,   0.19,   0.14,   0.09   };
            baseDecays = { 3.25,   3.10,   2.05,   1.92,   1.40,   1.22,   0.88,   0.70,   0.49,   0.36   };
            break;

        case BellArchetypeKind::FlemishHemonyMinorThird:
            // 1644 佛兰芒 François & Pieter Hemony 五点精确调音卡里钟：
            // Hum (0.5, 低八度), Prime (1.0), Tierce (1.1892 小三度!), Quint (1.4983 五度), Nominal (2.000 高八度, Strike Note 虚拟基音来源),
            // Superquint (2.9966), Octave Nominal (4.000)
            ratios     = { 0.5000, 1.0000, 1.1892, 1.4983, 2.0000, 2.5198, 2.9966, 4.0000, 5.3394, 6.7272 };
            baseAmps   = { 0.68,   0.88,   0.82,   0.42,   1.00,   0.36,   0.58,   0.64,   0.29,   0.18   };
            baseDecays = { 18.5,   11.2,   9.40,   6.20,   4.85,   3.40,   2.95,   2.15,   1.35,   0.88   };
            break;

        case BellArchetypeKind::EindhovenMajorThirdCarillon:
            // 1985 埃因霍温理工大学 Lehr & Schoofs 拓扑优化鼓腹大三度钟（Tierce 由 1.1892 提升至 1.2599 消除大调和弦小三度冲突）
            ratios     = { 0.5000, 1.0000, 1.2599, 1.4983, 2.0000, 2.5198, 2.9966, 4.0000, 5.2780, 6.6040 };
            baseAmps   = { 0.64,   0.90,   0.78,   0.46,   1.00,   0.34,   0.55,   0.60,   0.27,   0.16   };
            baseDecays = { 16.2,   10.4,   8.60,   5.90,   4.60,   3.20,   2.80,   2.00,   1.25,   0.82   };
            break;

        case BellArchetypeKind::RussianZvonOrthodoxBell:
            // 俄罗斯东正教 Zvon 固定钟体摇舌厚唇大钟：强声压厚Soundbow激起密集非谐上分音簇
            ratios     = { 0.4860, 1.0000, 1.2140, 1.5420, 2.0180, 2.6350, 3.1480, 4.1920, 5.5840, 7.1150 };
            baseAmps   = { 0.82,   0.94,   0.86,   0.58,   1.00,   0.62,   0.74,   0.69,   0.48,   0.35   };
            baseDecays = { 24.0,   14.5,   11.8,   7.80,   5.90,   4.20,   3.50,   2.60,   1.75,   1.15   };
            break;

        case BellArchetypeKind::TangDynastyBoTempleBell:
            // 唐宋古刹圆形铜梵钟：无卡里钟五度切削，但利用铸缝对称微偏产生极具禅意的 0.9..2.6 Hz 悠长呼吸拍频（"余音绕梁"）
            ratios     = { 0.5180, 1.0000, 1.3480, 1.6820, 2.1240, 2.7650, 3.4100, 4.2150, 5.1400, 6.1850 };
            baseAmps   = { 0.92,   1.00,   0.65,   0.48,   0.72,   0.39,   0.31,   0.24,   0.15,   0.09   };
            baseDecays = { 26.5,   16.8,   11.4,   8.20,   6.40,   4.10,   2.90,   2.05,   1.30,   0.85   };
            break;

        case BellArchetypeKind::HimalayanSpunSingingBowl:
            // 喜马拉雅手工锻打铜锡颂钵：近似自由缘轴对称半球壳，分音比遵循 Rayleigh 球壳弯曲律 (m^2 - 1) -> 1 : 2.78 : 5.18 : 8.12 ...
            ratios     = { 1.0000, 2.7780, 5.1840, 8.1150, 11.560, 15.520, 19.980, 24.960, 30.450, 36.440 };
            baseAmps   = { 1.00,   0.74,   0.45,   0.26,   0.15,   0.08,   0.05,   0.03,   0.02,   0.01   };
            baseDecays = { 21.0,   15.2,   9.80,   6.10,   3.80,   2.20,   1.35,   0.82,   0.50,   0.32   };
            break;

        case BellArchetypeKind::JavanesePenconBonangKettle:
            // 爪哇甘美兰中央半球凸脐（Pencon Boss）铜釜锣：中心质量集中抑制非谐壳边高频，突出清澈基频与高八度/十二度核心音色
            ratios     = { 1.0000, 1.5180, 2.0040, 2.9860, 3.6420, 4.4100, 5.2900, 6.3100, 7.4800, 8.8200 };
            baseAmps   = { 1.00,   0.34,   0.62,   0.29,   0.18,   0.12,   0.08,   0.05,   0.03,   0.02   };
            baseDecays = { 4.80,   2.60,   2.95,   1.65,   1.10,   0.78,   0.54,   0.38,   0.26,   0.19   };
            break;
    }

    if (isAlmondBianzhong) {
        // 根据实际敲击方位角 thetaRad 动态计算正鼓（cos^2(2*theta)）与侧鼓（sin^2(2*theta)）的正交模态投影权重！
        // 在 theta = 0° 时 cos(0)=1, sin(0)=0（纯正鼓音）；在 theta = 45° 时 cos(90°)=0, sin(90°)=1（纯侧鼓音）！
        const double suiWeight = std::abs(std::cos(2.0 * thetaRad));
        const double guWeight = std::abs(std::sin(2.0 * thetaRad));
        const bool targetIsSui = (archetype == BellArchetypeKind::ZengHouYiBianzhongSui0Deg);
        const double primaryProj = std::max(0.035, targetIsSui ? suiWeight : guWeight);
        const double orthoLeak = std::max(0.012, targetIsSui ? guWeight : suiWeight);
        prof.orthogonalToneSuppressionDb = 20.0 * std::log10(primaryProj / orthoLeak);

        for (size_t i = 0; i < 10; ++i) {
            prof.partialFrequenciesHz[i] = prime * ratios[i];
            // 合瓦杏仁对称破缺已彻底分开简并对，故残余双峰拍频接近 0 Hz（这也是先秦钟师消除圆钟嗡嗡晃音的伟大发明）
            prof.doubletWarbleBeatHz[i] = 0.04 * eps * prof.partialFrequenciesHz[i];
            const bool isOrthoPartial = (targetIsSui && (i == 1 || i == 3)) || (!targetIsSui && (i == 0 || i == 2));
            const double angleMod = isOrthoPartial ? orthoLeak : primaryProj;
            prof.partialAmplitudes[i] = clampSafe(baseAmps[i] * (0.15 + 0.85 * angleMod), 0.005, 1.0);
            prof.partialRt60Seconds[i] = baseDecays[i];
        }
    } else {
        prof.dualToneIntervalCents = 0.0;
        prof.orthogonalToneSuppressionDb = 0.0;
        for (size_t i = 0; i < 10; ++i) {
            prof.partialFrequenciesHz[i] = prime * ratios[i];
            // 圆钟周向波数 m >= 2 的环形模态因铸造壁厚微椭圆度 eps 产生简并双峰拍频 delta_f ~ m * eps * f_i * |sin(2*m*theta)|
            const double mFactor = (i == 0) ? 0.65 : (0.85 + 0.25 * static_cast<double>(i % 4));
            const double angularWarble = 0.35 + 0.65 * std::fabs(std::sin(2.0 * thetaRad + 0.4 * static_cast<double>(i)));
            prof.doubletWarbleBeatHz[i] = clampSafe(eps * mFactor * prof.partialFrequenciesHz[i] * angularWarble, 0.0, 18.0);
            prof.partialAmplitudes[i] = baseAmps[i];
            prof.partialRt60Seconds[i] = baseDecays[i];
        }
    }

    return prof;
}

BowStickSlipAnalysisReport HistoricalBellBowAndFluteClockSolver::simulateStribeckBowWaveguide(
    double stringFundamentalHz,
    double bowVelocityMetersPerSec,
    double bowNormalForceNewtons,
    double normalizedBridgeDistanceBeta,
    double stringCharacteristicImpedance,
    double sampleRateHz
) noexcept {
    BowStickSlipAnalysisReport rep{};

    const double f0 = clampSafe(stringFundamentalHz, 55.0, 1760.0);
    const double vBow = clampSafe(bowVelocityMetersPerSec, 0.02, 1.50);
    const double fBow = clampSafe(bowNormalForceNewtons, 0.02, 12.0);
    const double beta = clampSafe(normalizedBridgeDistanceBeta, 0.04, 0.35);
    const double z0 = clampSafe(stringCharacteristicImpedance, 0.15, 4.50);
    const double sr = clampSafe(sampleRateHz, 24000.0, 96000.0);

    // 松香/湿手指玻璃琴 Stribeck 指数摩擦本构：
    // mu(v_rel) = mu_d + (mu_s - mu_d) * exp(-(v_rel / v_0)^2) + mu_visc * |v_rel|
    constexpr double kMuStatic = 0.82;
    constexpr double kMuDynamic = 0.31;
    constexpr double kDeltaMu = kMuStatic - kMuDynamic;
    constexpr double kStribeckV0 = 0.11; // 特征负阻斜率速度（m/s）

    // John Schelleng (JASA 1973) 经典弓弦可奏性图谱解析上下界：
    // F_max = (2 * Z0 * v_bow) / (beta * (mu_s - mu_d)) —— 超过此力无法按时从粘滞相脱落，产生刺耳碾压（Raucous Crunch）
    // F_min ~ (2 * Z0 * v_bow * lossR) / (beta^2 * (mu_s - mu_d)) —— 低于此力激发高次泛音哨音（Surface Whistling）
    constexpr double kBridgeTerminationLoss = 0.014;
    rep.schellengMaxBowForceN = (2.0 * z0 * vBow) / (beta * kDeltaMu);
    rep.schellengMinBowForceN = (2.0 * z0 * vBow * kBridgeTerminationLoss) / (beta * beta * kDeltaMu);
    rep.isInHelmholtzPlayableWindow = (fBow >= rep.schellengMinBowForceN && fBow <= rep.schellengMaxBowForceN);

    // 静态采样 64 点完整 Stribeck 速度-摩擦力滞回特性供计量界面绘制
    for (size_t i = 0; i < 64; ++i) {
        const double vRel = -1.2 * vBow + (2.4 * vBow) * (static_cast<double>(i) / 63.0);
        const double ratio = vRel / kStribeckV0;
        const double sign = (vRel >= 0.0) ? 1.0 : -1.0;
        const double mu = kMuDynamic + kDeltaMu * std::exp(-ratio * ratio);
        rep.hysteresisRelativeVelocity[i] = vRel;
        rep.hysteresisFrictionForceN[i] = -sign * fBow * mu;
    }

    // 构建分段双延迟线一维数字波导（琴马段延迟 N_bridge = beta * N_total，指板琴枕段 N_nut = (1 - beta) * N_total）
    const int totalDelay = std::max(16, std::min(1024, static_cast<int>(std::llround(sr / f0))));
    const int bridgeDelay = std::max(3, std::min(totalDelay - 4, static_cast<int>(std::llround(beta * static_cast<double>(totalDelay)))));
    const int nutDelay = std::max(4, totalDelay - bridgeDelay);

    std::array<double, 1024> railToBridge{};
    std::array<double, 1024> railFromBridge{};
    std::array<double, 1024> railToNut{};
    std::array<double, 1024> railFromNut{};

    int ptrBridge = 0;
    int ptrNut = 0;
    double bridgeLpState = 0.0;

    // 预运行 8 个周期使自激振荡锁定稳态赫姆霍兹角波，随后采集最后 128 帧输出并统计粘滞占空比与牛顿步数
    const int warmupSamples = std::min(4096, totalDelay * 10);
    const int totalSimSamples = warmupSamples + 128;

    int stickCount = 0;
    int measureCount = 0;
    long totalNewtonIters = 0;
    double maxBridgeOut = 1.0e-9;

    for (int n = 0; n < totalSimSamples; ++n) {
        const double vInFromBridge = railFromBridge[static_cast<size_t>(ptrBridge)];
        const double vInFromNut = railFromNut[static_cast<size_t>(ptrNut)];
        // 无外力时的自由弦行波叠加历史速度 v_hist = v_in_bridge + v_in_nut
        const double vHist = vInFromBridge + vInFromNut;

        // 粘滞假设检验（Stick Test）：若弦速严格等于弓速 v_string = v_bow，所需静摩擦力 F_req = 2 * Z0 * (v_bow - v_hist)
        const double fStickReq = 2.0 * z0 * (vBow - vHist);
        const double maxStaticFriction = fBow * kMuStatic;

        double vString = vBow;
        bool isSticking = false;

        if (std::fabs(fStickReq) <= maxStaticFriction) {
            isSticking = true;
            vString = vBow;
            totalNewtonIters += 1;
        } else {
            // 进入动态滑移相（Slip Phase）：使用带阻尼守卫的 Newton-Raphson 求解非线性隐式平衡方程：
            // g(v_rel) = 2 * Z0 * (v_rel + v_bow - v_hist) + sign(v_rel) * F_bow * mu(v_rel) = 0, 其中 v_rel = v_string - v_bow
            double vRel = (fStickReq > 0.0) ? (-vBow * (1.0 - beta) / std::max(0.05, beta)) : (0.5 * vBow);
            int iters = 0;
            for (; iters < 8; ++iters) {
                const double sgn = (vRel >= 0.0) ? 1.0 : -1.0;
                const double u = vRel / kStribeckV0;
                const double expTerm = std::exp(-u * u);
                const double mu = kMuDynamic + kDeltaMu * expTerm;
                const double fFric = sgn * fBow * mu;

                const double gVal = 2.0 * z0 * (vRel + vBow - vHist) + fFric;
                if (std::fabs(gVal) < 1.0e-8) {
                    ++iters;
                    break;
                }
                // dg / dv_rel = 2 * Z0 + F_bow * kDeltaMu * (-2 * |v_rel| / v_0^2) * exp(-u^2)
                // 为防止负阻区切线越过极值发生根跳跃，对导数下界施加正定正则保护
                const double dFricDv = -fBow * kDeltaMu * (2.0 * std::fabs(vRel) / (kStribeckV0 * kStribeckV0)) * expTerm;
                const double dgDv = std::max(0.25 * z0, 2.0 * z0 + dFricDv);
                const double step = clampSafe(gVal / dgDv, -2.5 * vBow, 2.5 * vBow);
                vRel -= step;
            }
            totalNewtonIters += std::max(1, iters);
            vString = vBow + vRel;
        }

        // 注入弦结散射波：v_out_bridge = v_string - v_in_bridge, v_out_nut = v_string - v_in_nut
        const double deltaV = 0.5 * (vString - vHist);
        const double outToBridge = vInFromNut + deltaV;
        const double outToNut = vInFromBridge + deltaV;

        // 琴马一阶低通损耗时域反射（反相反射 -0.992）与琴枕刚性反相反射 (-0.996)
        bridgeLpState = 0.86 * outToBridge + 0.14 * bridgeLpState;
        const double reflectedFromBridge = -0.988 * bridgeLpState;
        const double reflectedFromNut = -0.995 * outToNut;

        railToBridge[static_cast<size_t>(ptrBridge)] = outToBridge;
        railFromBridge[static_cast<size_t>(ptrBridge)] = reflectedFromBridge;
        railToNut[static_cast<size_t>(ptrNut)] = outToNut;
        railFromNut[static_cast<size_t>(ptrNut)] = reflectedFromNut;

        ptrBridge = (ptrBridge + 1) % bridgeDelay;
        ptrNut = (ptrNut + 1) % nutDelay;

        if (n >= warmupSamples) {
            if (isSticking) {
                ++stickCount;
            }
            ++measureCount;
            const size_t outIdx = static_cast<size_t>(n - warmupSamples);
            maxBridgeOut = std::max(maxBridgeOut, std::fabs(bridgeLpState));
            rep.synthesizedWaveguideSamples[outIdx] = static_cast<float>(bridgeLpState);
        }
    }

    rep.stickPhaseDutyCycle = (measureCount > 0)
        ? (static_cast<double>(stickCount) / static_cast<double>(measureCount))
        : 0.0;
    rep.meanNewtonIterations = static_cast<double>(totalNewtonIters) / static_cast<double>(std::max(1, totalSimSamples));

    const float normScale = static_cast<float>(0.92 / maxBridgeOut);
    for (size_t i = 0; i < 128; ++i) {
        rep.synthesizedWaveguideSamples[i] = static_cast<float>(clampSafe(rep.synthesizedWaveguideSamples[i] * normScale, -1.0, 1.0));
    }

    return rep;
}

FluteClockAndMusicBoxReport HistoricalBellBowAndFluteClockSolver::solveFluteClockPipeAndMusicBoxComb(
    double pipePhysicalLengthMeters,
    double pipeBoreRadiusMeters,
    bool isStoppedGedacktPipe,
    double bellowsPressurePascals,
    double tineLengthMeters,
    double tineThicknessMeters,
    double tipLeadToBeamMassRatio,
    double sampleRateHz
) noexcept {
    FluteClockAndMusicBoxReport rep{};

    const double lPipe = clampSafe(pipePhysicalLengthMeters, 0.04, 1.60);
    const double rBore = clampSafe(pipeBoreRadiusMeters, 0.004, 0.065);
    const double pressurePa = clampSafe(bellowsPressurePascals, 120.0, 1400.0); // 维也纳小型笛钟木风箱水柱压约 350..650 Pa (35..65 mmH2O)
    const double sr = clampSafe(sampleRateHz, 24000.0, 96000.0);

    // 1. 维也纳 Flötenuhr 木笛声学：
    // 21°C 空气声速 c = 343.8 m/s；开口辐射末端修正 Levine-Schwinger 无障板圆管 delta_L_open = 0.6133 * r，烟囱唇口端修正 delta_L_mouth ~ 0.73 * r
    constexpr double kSpeedOfSound = 343.8;
    const double mouthEndCorr = 0.73 * rBore;
    const double openEndCorr = isStoppedGedacktPipe ? 0.0 : (0.6133 * rBore);
    const double effectivePipeLen = lPipe + mouthEndCorr + openEndCorr;

    // 闭管 Gedackt 为四分之一波长谐振器 f = c / (4 * L_eff)，比同长开管低整整一个八度，因此海顿/尼梅茨能在桌面座钟底座塞入浑厚低音木笛！
    const double basePipeHz = isStoppedGedacktPipe
        ? (kSpeedOfSound / (4.0 * effectivePipeLen))
        : (kSpeedOfSound / (2.0 * effectivePipeLen));

    // 风箱风压微跌导致的射流渡越相位偏移（Fletcher & Rossing 管风琴超吹/欠吹频移模型）：标准定音风压为 490 Pa (50 mmH2O)
    constexpr double kNominalWindPressurePa = 490.0;
    const double jetVelocityRatio = std::sqrt(pressurePa / kNominalWindPressurePa);
    const double pressureFreqMultiplier = 1.0 + 0.0115 * (jetVelocityRatio - 1.0);
    rep.organPipeResonantHz = basePipeHz * pressureFreqMultiplier;
    rep.windchestSagPitchDropCents = 1200.0 * std::log2(pressureFreqMultiplier);

    // 射流三次非线性饱和 y = x - x^3 / 3：闭管反相+同相边界抑制偶次谐波，奇次/偶次能量比高达 6.5..12.0；开管奇偶并存约 1.35..2.10
    rep.oddToEvenHarmonicEnergyRatio = isStoppedGedacktPipe
        ? (8.4 / std::max(0.6, jetVelocityRatio))
        : (1.55 + 0.25 * jetVelocityRatio);

    // 2. 瑞士 Sainte-Croix 八音盒音梳钢齿（回火高碳弹簧钢 E = 206 GPa, rho = 7850 kg/m^3）端部焊铅配重块超越特征值求解：
    const double lTine = clampSafe(tineLengthMeters, 0.012, 0.085);
    const double hTine = clampSafe(tineThicknessMeters, 0.00025, 0.0022);
    const double muLead = clampSafe(tipLeadToBeamMassRatio, 0.0, 28.0);

    constexpr double kSteelYoungsPa = 2.06e11;
    constexpr double kSteelDensity = 7850.0;
    // 矩形截面回转半径 kappa_gyr = h / sqrt(12)，纵波声速 c_L = sqrt(E / rho)
    const double barWaveSpeed = std::sqrt(kSteelYoungsPa / kSteelDensity);
    const double radiusGyration = hTine / std::sqrt(12.0);

    const double lambdaUnloaded = 1.875104068711961;
    const double lambdaLoaded = solveTipLoadedCantileverEigenvalue(muLead);

    const double unloadedHz = ((lambdaUnloaded * lambdaUnloaded) / (kTwoPi * lTine * lTine)) * radiusGyration * barWaveSpeed;
    const double loadedHz = ((lambdaLoaded * lambdaLoaded) / (kTwoPi * lTine * lTine)) * radiusGyration * barWaveSpeed;

    rep.musicBoxLoadedTineFundamentalHz = loadedHz;
    rep.tipMassPitchLoweringOctaves = std::log2(std::max(1.0, unloadedHz / std::max(1.0, loadedHz)));
    // 鸟羽/聚酰亚胺下表面微阻尼片（Feather Damper）在钢针触碰前 8ms 内以指数包络吸收残余振幅，消除 > 31 dB 金属二次打齿杂音（Zing/Chatter）
    rep.antiChatterDamperAttenuationDb = 28.5 + 3.8 * std::log1p(muLead);

    // 合成 128 帧维也纳木笛 + 瑞士八音盒双声部预览音频帧
    const double dt = 1.0 / sr;
    double pipePhase = 0.0;
    double tinePhase1 = 0.0;
    double tinePhase2 = 0.0;

    for (size_t i = 0; i < 128; ++i) {
        const double t = static_cast<double>(i) * dt;
        pipePhase += kTwoPi * rep.organPipeResonantHz * dt;
        tinePhase1 += kTwoPi * rep.musicBoxLoadedTineFundamentalHz * dt;
        // 悬臂梁高阶泛音非谐比 (4.694 / 1.875)^2 ~ 6.267（清脆金属拨齿瞬态铃音！）
        const double highClangHz = std::min(0.45 * sr, rep.musicBoxLoadedTineFundamentalHz * 6.2669);
        tinePhase2 += kTwoPi * highClangHz * dt;

        const double breathRamp = 1.0 - std::exp(-t * 85.0);
        const double flueWave = isStoppedGedacktPipe
            ? (0.76 * std::sin(pipePhase) + 0.21 * std::sin(3.0 * pipePhase) + 0.05 * std::sin(5.0 * pipePhase))
            : (0.64 * std::sin(pipePhase) + 0.26 * std::sin(2.0 * pipePhase) + 0.11 * std::sin(3.0 * pipePhase));

        const double tineFundamentalEnv = std::exp(-t * 4.2);
        const double tineClangEnv = std::exp(-t * 95.0);
        const double combWave = 0.68 * tineFundamentalEnv * std::sin(tinePhase1)
            + 0.32 * tineClangEnv * std::sin(tinePhase2);

        const double mixed = 0.48 * breathRamp * flueWave + 0.52 * combWave;
        rep.previewMixedAudio[i] = static_cast<float>(clampSafe(mixed, -1.0, 1.0));
    }

    return rep;
}

} // namespace luthiery
} // namespace polybox
