#include "SternBrocotGearTrainAndChaosSolver.hpp"

#include <algorithm>
#include <cmath>
#include <limits>

namespace polybox {
namespace kinematics {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;
constexpr double kDegToRad = kPi / 180.0;
constexpr double kStandardGravity = 9.80665;
// 地球恒星日自转角速度 Omega_E = 2*pi / 86164.0905 s = 7.2921159e-5 rad/s
constexpr double kEarthSiderealOmega = 7.2921159e-5;

int64_t greatestCommonDivisor(int64_t a, int64_t b) noexcept {
    a = (a < 0) ? -a : a;
    b = (b < 0) ? -b : b;
    while (b != 0) {
        const int64_t t = a % b;
        a = b;
        b = t;
    }
    return (a == 0) ? 1 : a;
}

double clampFinite(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

struct PendulumState {
    double th1;
    double th2;
    double om1;
    double om2;
};

PendulumState evaluateLagrangeRhs(
    const PendulumState& s,
    double m1,
    double m2,
    double l1,
    double l2
) noexcept {
    const double delta = s.th1 - s.th2;
    const double sinD = std::sin(delta);
    const double cosD = std::cos(delta);
    const double totalM = m1 + m2;

    const double denomBase = 2.0 * m1 + m2 - m2 * std::cos(2.0 * delta);
    const double safeDenom = std::max(1.0e-7, denomBase);

    const double num1 = -kStandardGravity * (2.0 * m1 + m2) * std::sin(s.th1)
        - m2 * kStandardGravity * std::sin(s.th1 - 2.0 * s.th2)
        - 2.0 * sinD * m2 * (s.om2 * s.om2 * l2 + s.om1 * s.om1 * l1 * cosD);
    const double alpha1 = num1 / (l1 * safeDenom);

    const double num2 = 2.0 * sinD * (
        s.om1 * s.om1 * l1 * totalM
        + kStandardGravity * totalM * std::cos(s.th1)
        + s.om2 * s.om2 * l2 * m2 * cosD
    );
    const double alpha2 = num2 / (l2 * safeDenom);

    return { s.om1, s.om2, alpha1, alpha2 };
}

PendulumState rk4StepPendulum(
    const PendulumState& s,
    double dt,
    double m1,
    double m2,
    double l1,
    double l2
) noexcept {
    const PendulumState k1 = evaluateLagrangeRhs(s, m1, m2, l1, l2);
    const PendulumState s2{
        s.th1 + 0.5 * dt * k1.th1,
        s.th2 + 0.5 * dt * k1.th2,
        s.om1 + 0.5 * dt * k1.om1,
        s.om2 + 0.5 * dt * k1.om2
    };
    const PendulumState k2 = evaluateLagrangeRhs(s2, m1, m2, l1, l2);
    const PendulumState s3{
        s.th1 + 0.5 * dt * k2.th1,
        s.th2 + 0.5 * dt * k2.th2,
        s.om1 + 0.5 * dt * k2.om1,
        s.om2 + 0.5 * dt * k2.om2
    };
    const PendulumState k3 = evaluateLagrangeRhs(s3, m1, m2, l1, l2);
    const PendulumState s4{
        s.th1 + dt * k3.th1,
        s.th2 + dt * k3.th2,
        s.om1 + dt * k3.om1,
        s.om2 + dt * k3.om2
    };
    const PendulumState k4 = evaluateLagrangeRhs(s4, m1, m2, l1, l2);

    return {
        s.th1 + (dt / 6.0) * (k1.th1 + 2.0 * k2.th1 + 2.0 * k3.th1 + k4.th1),
        s.th2 + (dt / 6.0) * (k1.th2 + 2.0 * k2.th2 + 2.0 * k3.th2 + k4.th2),
        s.om1 + (dt / 6.0) * (k1.om1 + 2.0 * k2.om1 + 2.0 * k3.om1 + k4.om1),
        s.om2 + (dt / 6.0) * (k1.om2 + 2.0 * k2.om2 + 2.0 * k3.om2 + k4.om2)
    };
}

double computePendulumHamiltonian(
    const PendulumState& s,
    double m1,
    double m2,
    double l1,
    double l2
) noexcept {
    // T = 0.5 * (m1 + m2) * l1^2 * om1^2 + 0.5 * m2 * l2^2 * om2^2 + m2 * l1 * l2 * om1 * om2 * cos(th1 - th2)
    // V = (m1 + m2) * g * l1 * (1 - cos(th1)) + m2 * g * l2 * (1 - cos(th2)) （以最低平衡点为零势能面，恒非负）
    const double kinetic = 0.5 * (m1 + m2) * l1 * l1 * s.om1 * s.om1
        + 0.5 * m2 * l2 * l2 * s.om2 * s.om2
        + m2 * l1 * l2 * s.om1 * s.om2 * std::cos(s.th1 - s.th2);
    const double potential = (m1 + m2) * kStandardGravity * l1 * (1.0 - std::cos(s.th1))
        + m2 * kStandardGravity * l2 * (1.0 - std::cos(s.th2));
    return kinetic + potential;
}

} // namespace

CompoundGearTrainBlueprint SternBrocotGearTrainAndChaosSolver::synthesizeCompoundGearTrain(
    double targetRatio,
    int minPinionLeaves,
    int maxWheelTeeth
) noexcept {
    CompoundGearTrainBlueprint bp{};
    const double ratio = clampFinite(targetRatio, 0.02, 50.0);
    const int minTeeth = std::max(6, std::min(minPinionLeaves, 30));
    const int maxTeeth = std::max(minTeeth + 12, std::min(maxWheelTeeth, 240));
    bp.targetRatio = ratio;

    // 第一阶段：连分数渐进分数展开（记录 Stern-Brocot 理论基准有理数 P/Q，最大分母 <= maxTeeth^2）
    const int64_t maxDenomSq = static_cast<int64_t>(maxTeeth) * static_cast<int64_t>(maxTeeth);
    double rem = ratio;
    int64_t pPrev2 = 0, pPrev1 = 1;
    int64_t qPrev2 = 1, qPrev1 = 0;
    int depth = 0;

    for (int step = 0; step < 18; ++step) {
        const int64_t a = static_cast<int64_t>(std::floor(rem));
        const int64_t pNext = a * pPrev1 + pPrev2;
        const int64_t qNext = a * qPrev1 + qPrev2;
        if (qNext > maxDenomSq || pNext > maxDenomSq || qNext <= 0) {
            break;
        }
        pPrev2 = pPrev1;
        qPrev2 = qPrev1;
        pPrev1 = pNext;
        qPrev1 = qNext;
        ++depth;

        const double frac = rem - static_cast<double>(a);
        if (frac < 1.0e-11) {
            break;
        }
        rem = 1.0 / frac;
    }

    bp.rationalNumeratorP = std::max<int64_t>(1, pPrev1);
    bp.rationalDenominatorQ = std::max<int64_t>(1, qPrev1);
    bp.continuedFractionDepth = depth;

    // 第二阶段：Christiaan Huygens / Brocot 双级可车削齿轮对最优搜索
    // 搜索 (Z1 / z1) * (Z2 / z2) ~ ratio，其中 Z1, Z2, z1, z2 均属于 [minTeeth, maxTeeth]
    double bestError = std::numeric_limits<double>::max();
    int bestW1 = minTeeth, bestP1 = minTeeth, bestW2 = minTeeth, bestP2 = minTeeth;

    // 先检查单级齿轮是否已经极度精确
    for (int p1 = minTeeth; p1 <= maxTeeth; ++p1) {
        const int w1 = static_cast<int>(std::llround(ratio * static_cast<double>(p1)));
        if (w1 >= minTeeth && w1 <= maxTeeth) {
            const double cand = static_cast<double>(w1) / static_cast<double>(p1);
            const double err = std::fabs(cand - ratio);
            if (err < bestError) {
                bestError = err;
                bestW1 = w1;
                bestP1 = p1;
                bestW2 = minTeeth;
                bestP2 = minTeeth;
            }
        }
    }

    // 双级复合轮系精确折半搜索：固定第一级比 r1 = Z1/z1 在 sqrt(ratio) 邻域，再用整数舍入求解第二级 Z2 = round(ratio * z1 * z2 / Z1)
    const double sqrtRatio = std::sqrt(ratio);
    for (int p1 = minTeeth; p1 <= std::min(maxTeeth, 72); ++p1) {
        const int centerW1 = static_cast<int>(std::llround(sqrtRatio * static_cast<double>(p1)));
        const int loW1 = std::max(minTeeth, centerW1 - 14);
        const int hiW1 = std::min(maxTeeth, centerW1 + 14);

        for (int w1 = loW1; w1 <= hiW1; ++w1) {
            const double neededStage2 = (ratio * static_cast<double>(p1)) / static_cast<double>(w1);
            for (int p2 = minTeeth; p2 <= maxTeeth; ++p2) {
                const int w2 = static_cast<int>(std::llround(neededStage2 * static_cast<double>(p2)));
                if (w2 < minTeeth || w2 > maxTeeth) {
                    continue;
                }
                const double cand = (static_cast<double>(w1) * static_cast<double>(w2))
                    / (static_cast<double>(p1) * static_cast<double>(p2));
                const double err = std::fabs(cand - ratio);
                if (err + 1.0e-15 < bestError) {
                    bestError = err;
                    bestW1 = w1;
                    bestP1 = p1;
                    bestW2 = w2;
                    bestP2 = p2;
                    if (err < 1.0e-12) {
                        break;
                    }
                }
            }
        }
    }

    bp.stage1WheelTeeth = bestW1;
    bp.stage1PinionLeaves = bestP1;
    bp.stage2WheelTeeth = bestW2;
    bp.stage2PinionLeaves = bestP2;

    const int64_t numProd = static_cast<int64_t>(bestW1) * static_cast<int64_t>(bestW2);
    const int64_t denProd = static_cast<int64_t>(bestP1) * static_cast<int64_t>(bestP2);
    const int64_t g = greatestCommonDivisor(numProd, denProd);
    bp.rationalNumeratorP = numProd / g;
    bp.rationalDenominatorQ = denProd / g;

    bp.realizedRatio = static_cast<double>(numProd) / static_cast<double>(denProd);
    bp.relativeErrorPpm = (std::fabs(bp.realizedRatio - ratio) / ratio) * 1.0e6;
    return bp;
}

EpicyclicAndAntikytheraSnapshot SternBrocotGearTrainAndChaosSolver::solveWillisAndAntikytheraMechanism(
    int sunTeeth,
    int ringInternalTeeth,
    double sunOmegaRadPerSec,
    double ringOmegaRadPerSec,
    double pinSlotEccentricityRatio
) noexcept {
    EpicyclicAndAntikytheraSnapshot snap{};
    const int zSun = std::max(8, std::min(sunTeeth, 180));
    // 周转行星轮系几何相容条件：Z_ring > Z_sun + 12，且 Z_planet = (Z_ring - Z_sun)/2
    const int zRing = std::max(zSun + 12, std::min(ringInternalTeeth, 360));
    const double zPlanet = 0.5 * static_cast<double>(zRing - zSun);

    snap.sunOmegaRadPerSec = clampFinite(sunOmegaRadPerSec, -200.0, 200.0);
    snap.ringOmegaRadPerSec = clampFinite(ringOmegaRadPerSec, -200.0, 200.0);

    // Willis 周转轮系基本方程：
    // (omega_ring - omega_carrier) / (omega_sun - omega_carrier) = - Z_sun / Z_ring
    // => omega_carrier = (Z_sun * omega_sun + Z_ring * omega_ring) / (Z_sun + Z_ring)
    const double sumTeeth = static_cast<double>(zSun + zRing);
    snap.carrierOmegaRadPerSec = (
        static_cast<double>(zSun) * snap.sunOmegaRadPerSec +
        static_cast<double>(zRing) * snap.ringOmegaRadPerSec
    ) / sumTeeth;

    // 行星轮相对行星架自转角速度：omega_p_rel = - (Z_sun / Z_planet) * (omega_sun - omega_carrier)
    snap.planetLocalOmegaRadPerSec = -(static_cast<double>(zSun) / std::max(4.0, zPlanet))
        * (snap.sunOmegaRadPerSec - snap.carrierOmegaRadPerSec);

    // 安提基特拉机械（Freeth et al., Nature 2006）k1 / k2 双 64 齿偏心销槽机构（e/R ~ 1.1/9.85 ~ 0.1117）：
    // 下层 k1 轮携带距离轮心 R 的圆销，插入上层偏心距为 d = eRatio * R 的 k2 径向滑槽，模拟古巴比伦开普勒第一阶近点月角速度变化！
    // 几何关系：tan(psi) = (R * sin(phi)) / (R * cos(phi) - d) = sin(phi) / (cos(phi) - eps)
    // 对时间求导得到归一化瞬时角速度比 d_psi / d_phi = (1 - eps * cos(phi)) / (1 - 2*eps*cos(phi) + eps^2)
    // 注意在 phi = 0（近地点）时：d_psi / d_phi = (1 - eps) / (1 - eps)^2 = 1 / (1 - eps) > 1；
    // 在 phi = pi（远地点）时：d_psi / d_phi = 1 / (1 + eps) < 1！
    const double eps = clampFinite(pinSlotEccentricityRatio, 0.0, 0.45);
    double maxRate = 0.0;
    double minRate = 100.0;

    for (size_t i = 0; i < 64; ++i) {
        const double phi = (static_cast<double>(i) / 64.0) * kTwoPi;
        const double cosPhi = std::cos(phi);
        const double denom = std::max(1.0e-6, 1.0 - 2.0 * eps * cosPhi + eps * eps);
        const double velRatio = (1.0 - eps * cosPhi) / denom;
        snap.antikytheraVelocityProfile[i] = velRatio;
        maxRate = std::max(maxRate, velRatio);
        minRate = std::min(minRate, velRatio);
    }

    snap.apsidalVelocityRatio = maxRate / std::max(1.0e-6, minRate);
    return snap;
}

ChaosAndFoucaultAnalysisReport SternBrocotGearTrainAndChaosSolver::analyzeDoublePendulumChaosAndFoucault(
    double mass1Kg,
    double mass2Kg,
    double length1Meters,
    double length2Meters,
    double initialTheta1Rad,
    double initialTheta2Rad,
    double latitudeDegrees
) noexcept {
    ChaosAndFoucaultAnalysisReport report{};

    const double m1 = clampFinite(mass1Kg, 0.02, 25.0);
    const double m2 = clampFinite(mass2Kg, 0.02, 25.0);
    const double l1 = clampFinite(length1Meters, 0.05, 5.0);
    const double l2 = clampFinite(length2Meters, 0.05, 5.0);
    const double th10 = clampFinite(initialTheta1Rad, -kPi, kPi);
    const double th20 = clampFinite(initialTheta2Rad, -kPi, kPi);
    const double latRad = clampFinite(latitudeDegrees, -90.0, 90.0) * kDegToRad;

    // 傅科摆科里奥利平面进动率：Omega_F = Omega_Earth * sin(latitude)
    const double foucaultRadPerSec = kEarthSiderealOmega * std::sin(latRad);
    report.foucaultPrecessionDegPerHour = (foucaultRadPerSec * 3600.0) * (180.0 / kPi);
    if (std::fabs(report.foucaultPrecessionDegPerHour) > 1.0e-5) {
        report.foucaultFullPeriodHours = 360.0 / std::fabs(report.foucaultPrecessionDegPerHour);
    } else {
        report.foucaultFullPeriodHours = 0.0; // 赤道 0° 纬度不发生傅科进动
    }

    // Benettin 双轨切空间重整化算法测算最大李雅普诺夫指数 lambda_max
    constexpr double kInitialSeparation = 1.0e-7;
    constexpr double kDt = 0.0025; // 400 Hz 四阶 RK4 时间步
    constexpr int kRenormInterval = 10;
    constexpr int kRenormBlocks = 128; // 总积分步数 = 1280 步 = 3.20 秒物理时间
    constexpr int kTotalSteps = kRenormInterval * kRenormBlocks;

    PendulumState ref{ th10, th20, 0.0, 0.0 };
    PendulumState shadow{ th10 + kInitialSeparation, th20, 0.0, 0.0 };

    const double initialEnergy = std::max(1.0e-9, computePendulumHamiltonian(ref, m1, m2, l1, l2));
    double maxEnergyDriftAbs = 0.0;
    double logStretchSum = 0.0;

    const int sampleStride = kTotalSteps / 64;
    int sampleIdx = 0;

    for (int block = 0; block < kRenormBlocks; ++block) {
        for (int s = 0; s < kRenormInterval; ++s) {
            const int globalStep = block * kRenormInterval + s;
            if ((globalStep % sampleStride) == 0 && sampleIdx < 64) {
                const double eNow = computePendulumHamiltonian(ref, m1, m2, l1, l2);
                maxEnergyDriftAbs = std::max(maxEnergyDriftAbs, std::fabs(eNow - initialEnergy));
                report.trajectorySamples[static_cast<size_t>(sampleIdx)] = {
                    ref.th1,
                    ref.th2,
                    ref.om1,
                    ref.om2,
                    eNow
                };
                ++sampleIdx;
            }

            ref = rk4StepPendulum(ref, kDt, m1, m2, l1, l2);
            shadow = rk4StepPendulum(shadow, kDt, m1, m2, l1, l2);
        }

        const double dTh1 = shadow.th1 - ref.th1;
        const double dTh2 = shadow.th2 - ref.th2;
        const double dOm1 = (shadow.om1 - ref.om1) * 0.1; // 特征时间尺度无量纲化
        const double dOm2 = (shadow.om2 - ref.om2) * 0.1;
        const double dist = std::sqrt(dTh1 * dTh1 + dTh2 * dTh2 + dOm1 * dOm1 + dOm2 * dOm2);

        if (dist > 1.0e-15 && std::isfinite(dist)) {
            logStretchSum += std::log(dist / kInitialSeparation);
            const double scale = kInitialSeparation / dist;
            shadow.th1 = ref.th1 + dTh1 * scale;
            shadow.th2 = ref.th2 + dTh2 * scale;
            shadow.om1 = ref.om1 + (shadow.om1 - ref.om1) * scale;
            shadow.om2 = ref.om2 + (shadow.om2 - ref.om2) * scale;
        }
    }

    const double totalDuration = static_cast<double>(kTotalSteps) * kDt;
    const double rawMle = logStretchSum / totalDuration;
    report.maximalLyapunovExponentPerSec = clampFinite(rawMle, -5.0, 25.0);
    report.isChaoticRegime = (report.maximalLyapunovExponentPerSec > 0.15);
    report.predictabilityHorizonSeconds = (report.maximalLyapunovExponentPerSec > 0.02)
        ? (1.0 / report.maximalLyapunovExponentPerSec)
        : 999.0;
    report.energyConservationDriftPercent = (maxEnergyDriftAbs / initialEnergy) * 100.0;

    return report;
}

} // namespace kinematics
} // namespace polybox
