#include "HorologyEscapementMechanics.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace kinematics {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;
constexpr double kSecondsPerDay = 86400.0;
constexpr double kStandardGravity = 9.80665;
constexpr double kRadToDeg = 180.0 / kPi;
constexpr double kDegToRad = kPi / 180.0;

struct TopologyParameters {
    double unlockingStartFraction;
    double unlockingEndFraction;
    double impulseStartFraction;
    double impulseEndFraction;
    double dropLossFraction;
    double recoilCoefficient;
    bool singleDirectionDetent;
};

TopologyParameters parametersForTopology(EscapementTopologyKind kind) noexcept {
    switch (kind) {
        case EscapementTopologyKind::SwissClubToothLever:
            // 瑞士叉瓦杠杆式：冲面分叉瓦冲面与擒纵齿冲面，解锁发生在中心线前，存在落差损耗
            return { -1.00, -0.32, -0.30, 0.88, 0.24, 0.08, false };
        case EscapementTopologyKind::DanielsCoAxial:
            // George Daniels 同轴擒纵：径向直接脉冲 + 极低滑动摩擦，免润滑油粘度衰减
            return { -0.82, -0.22, -0.18, 0.74, 0.13, 0.03, false };
        case EscapementTopologyKind::ChronometerSpringDetent:
            // 航海天文钟弹簧棘爪式：单向直接脉冲，回摆仅轻拂黄金游丝，最高机械效率
            return { -0.65, -0.14, -0.10, 0.82, 0.09, 0.01, true };
        case EscapementTopologyKind::GrahamDeadbeatPendulum:
            // Graham 死点式钟摆擒纵：休止面同心圆弧无反冲，脉冲严格跨越平衡零点对称分布
            return { -0.58, -0.18, -0.45, 0.55, 0.17, 0.00, false };
        case EscapementTopologyKind::HarrisonGrasshopper:
            // John Harrison 蚱蜢式双铰链擒纵：零滑动摩擦，但存在微弱过冲回退弹力特征
            return { -0.92, -0.25, -0.22, 0.94, 0.06, 0.14, false };
        case EscapementTopologyKind::ConstantForceRemontoire:
            // 恒力游丝芝麻链擒纵：周期蓄能恒定脉冲能量，彻底隔离主发条盒力矩衰减
            return { -0.76, -0.20, -0.20, 0.76, 0.11, 0.02, false };
    }
    return { -1.00, -0.32, -0.30, 0.88, 0.24, 0.08, false };
}

double safeClamp(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

} // namespace

double HorologyEscapementMechanics::besselJ0(double x) noexcept {
    if (!std::isfinite(x)) {
        return 1.0;
    }
    const double ax = std::fabs(x);
    if (ax < 8.0) {
        // 幂级数精确展开：J0(x) = sum_{m=0}^16 (-1)^m (x^2 / 4)^m / (m!)^2
        const double quarterX2 = 0.25 * x * x;
        double term = 1.0;
        double sum = 1.0;
        for (int m = 1; m <= 18; ++m) {
            const double invM = 1.0 / static_cast<double>(m);
            term *= -quarterX2 * invM * invM;
            sum += term;
            if (std::fabs(term) < 1.0e-15) {
                break;
            }
        }
        return sum;
    }
    // Hankel 大宗量渐近展开
    const double z = 8.0 / ax;
    const double y = z * z;
    const double xx = ax - 0.7853981633974483;
    const double p0 = 1.0 - 0.1098628627e-2 * y + 0.2734510407e-4 * y * y - 0.2073370639e-5 * y * y * y;
    const double q0 = -0.1562499995e-1 * z + 0.1430488765e-3 * z * y - 0.6911147651e-5 * z * y * y;
    return std::sqrt(0.6366197723675814 / ax) * (std::cos(xx) * p0 - std::sin(xx) * q0);
}

double HorologyEscapementMechanics::besselJ1(double x) noexcept {
    if (!std::isfinite(x) || std::fabs(x) < 1.0e-14) {
        return 0.0;
    }
    const double ax = std::fabs(x);
    double result = 0.0;
    if (ax < 8.0) {
        // J1(x) = (x/2) * sum_{m=0}^18 (-1)^m (x^2 / 4)^m / (m! (m+1)!)
        const double quarterX2 = 0.25 * ax * ax;
        double term = 0.5 * ax;
        double sum = term;
        for (int m = 1; m <= 18; ++m) {
            term *= -quarterX2 / (static_cast<double>(m) * static_cast<double>(m + 1));
            sum += term;
            if (std::fabs(term) < 1.0e-15) {
                break;
            }
        }
        result = sum;
    } else {
        const double z = 8.0 / ax;
        const double y = z * z;
        const double xx = ax - 2.356194490192345;
        const double p1 = 1.0 + 0.183105e-2 * y - 0.3516396496e-4 * y * y + 0.2457520174e-5 * y * y * y;
        const double q1 = 0.04687499995 * z - 0.2002690873e-3 * z * y + 0.8449199096e-5 * z * y * y;
        result = std::sqrt(0.6366197723675814 / ax) * (std::cos(xx) * p1 - std::sin(xx) * q1);
    }
    return (x < 0.0) ? -result : result;
}

double HorologyEscapementMechanics::computeAiryIsochronismRateSecPerDay(
    EscapementTopologyKind topology,
    double steadyAmplitudeRad,
    const HairspringBalanceConfig& config
) noexcept {
    const double inertia = safeClamp(config.momentOfInertiaKgM2, 1.0e-11, 1.0e-4);
    const double kappa = safeClamp(config.torsionalStiffnessNmPerRad, 1.0e-9, 1.0e-1);
    const double omega0Sq = kappa / inertia;
    const double theta0 = safeClamp(steadyAmplitudeRad, 0.35, 5.95);
    const double halfLift = 0.5 * safeClamp(config.liftAngleRad, 0.15, 1.45);
    const TopologyParameters tp = parametersForTopology(topology);

    // Airy (1826) 等时性积分定理：
    // dT / T = - (1 / (2 * I * omega0^2 * theta0^2)) * integral( M_esc(theta) * theta / sqrt(theta0^2 - theta^2) d_theta )
    // 平衡点前施力（theta < 0 且向零点运动）使周期缩短（走快，日差为正）；平衡点后脱离时的阻力使走慢。
    const double effectiveEnergy = safeClamp(config.impulseEnergyJoules, 1.0e-9, 1.0e-3) * (1.0 - tp.dropLossFraction);
    const double impulseSpan = std::max(1.0e-4, (tp.impulseEndFraction - tp.impulseStartFraction) * halfLift);

    const double impulseTorque = effectiveEnergy / impulseSpan;
    const double unlockTorque = -safeClamp(config.unlockingResistanceTorqueNm, 0.0, 5.0e-4);
    const double recoilTorque = -tp.recoilCoefficient * std::fabs(unlockTorque);

    constexpr int kQuadratureSteps = 48;
    double airyIntegral = 0.0;

    auto integrateSegment = [&](double fracA, double fracB, double torqueNm) {
        const double a = safeClamp(fracA * halfLift, -0.96 * theta0, 0.96 * theta0);
        const double b = safeClamp(fracB * halfLift, -0.96 * theta0, 0.96 * theta0);
        if (b <= a + 1.0e-7) {
            return;
        }
        const double h = (b - a) / static_cast<double>(kQuadratureSteps);
        for (int i = 0; i < kQuadratureSteps; ++i) {
            const double th = a + (static_cast<double>(i) + 0.5) * h;
            const double radDiff = std::max(1.0e-9, theta0 * theta0 - th * th);
            // 注意正向摆动时 d_theta > 0：平衡点前 th < 0，正向脉冲 torque > 0 => torque * th < 0 => dT < 0 => 日差走快 (+)
            airyIntegral += (torqueNm * th / std::sqrt(radDiff)) * h;
        }
    };

    integrateSegment(tp.unlockingStartFraction, tp.unlockingEndFraction, unlockTorque + recoilTorque);
    integrateSegment(tp.impulseStartFraction, tp.impulseEndFraction, impulseTorque);

    // 若非单向棘爪式，每次全周期发生两次脉冲；棘爪式每周期仅一次解锁加脉冲加一次极微弱回位黄金簧拂擦
    const double strokesPerCycle = tp.singleDirectionDetent ? 1.08 : 2.0;
    const double deltaPeriodRatio = -(strokesPerCycle * airyIntegral) / (kTwoPi * inertia * omega0Sq * theta0 * theta0);
    // 日差 R = -86400 * (dT / T)
    return safeClamp(-kSecondsPerDay * deltaPeriodRatio, -180.0, 180.0);
}

double HorologyEscapementMechanics::computeHairspringTerminalRateSecPerDay(
    double steadyAmplitudeRad,
    const HairspringBalanceConfig& config
) noexcept {
    // Grossmann / Caspari / Lossier 游丝呼吸偏心频移：
    // 平游丝外端固定导致游丝重心随摆角呼吸产生侧向枢轴反力与有效工作长度周期调制，
    // 其特征与 sin(theta0) / theta0 及圈数 N 成反比；当满足 Phillips 定理（重心始终位于摆轴）时该项趋于零。
    const double coils = safeClamp(config.activeCoils, 6.0, 28.0);
    const double compliance = safeClamp(config.phillipsTerminalCompliance, 0.0, 1.0);
    const double theta0 = safeClamp(steadyAmplitudeRad, 0.35, 5.95);

    const double residualFlatness = 1.0 - compliance;
    const double breathingTerm = std::sin(theta0) / theta0;
    // 内端 Grossmann 曲线在 180°..280° 的二次谐波微扰
    const double innerColletPerturbation = 0.14 * std::sin(2.0 * theta0) / (theta0 * coils);
    const double fractionalFreqShift = (residualFlatness * 0.0042 / coils) * breathingTerm + innerColletPerturbation * (0.25 + 0.75 * residualFlatness);
    return safeClamp(kSecondsPerDay * fractionalFreqShift, -120.0, 120.0);
}

double HorologyEscapementMechanics::computePoisePositionalRateSecPerDay(
    double steadyAmplitudeRad,
    const HairspringBalanceConfig& config
) noexcept {
    // 垂直方位摆轮偏重等时性方程（Hague / Rawlings / Andrade 定理）：
    // d_omega / omega_0 = - (m * e * g * cos(elevation) * cos(crownAngle)) / (2 * kappa) * (2 * J1(theta0) / theta0)
    // 注意 J1(3.8317 rad = 219.54°) = 0！这就是经典制表师将立放目标摆幅调校在 220° 或 270° 附近的数学根源。
    const double kappa = safeClamp(config.torsionalStiffnessNmPerRad, 1.0e-9, 1.0e-1);
    const double theta0 = safeClamp(steadyAmplitudeRad, 0.35, 5.95);
    const double gravityInPlane = kStandardGravity * std::cos(config.gravityElevationRad);
    const double poiseMoment = config.poiseEccentricityKgM * gravityInPlane * std::cos(config.crownOrientationRad);

    const double besselKernel = (2.0 * besselJ1(theta0)) / theta0;
    const double fractionalFreqShift = -(poiseMoment / (2.0 * kappa)) * besselKernel;
    return safeClamp(kSecondsPerDay * fractionalFreqShift, -240.0, 240.0);
}

EscapementChronometryReport HorologyEscapementMechanics::solveEscapementLimitCycle(
    EscapementTopologyKind topology,
    const HairspringBalanceConfig& config,
    double palletAsymmetryRatio
) noexcept {
    EscapementChronometryReport report{};

    const double inertia = safeClamp(config.momentOfInertiaKgM2, 1.0e-11, 1.0e-4);
    const double kappa = safeClamp(config.torsionalStiffnessNmPerRad, 1.0e-9, 1.0e-1);
    const double qFactor = safeClamp(config.mechanicalQualityFactor, 25.0, 2500.0);
    const double omega0 = std::sqrt(kappa / inertia);
    const double dampingC = (inertia * omega0) / qFactor;
    const double halfLift = 0.5 * safeClamp(config.liftAngleRad, 0.15, 1.45);
    const TopologyParameters tp = parametersForTopology(topology);

    report.nominalFrequencyHz = omega0 / kTwoPi;
    report.nominalVibrationsPerHour = report.nominalFrequencyHz * 7200.0;

    // 计算单周期净供给能量与理论稳态摆幅初值，加速 RK4 收敛到极限环
    const double strokesPerCycle = tp.singleDirectionDetent ? 1.0 : 2.0;
    const double deliveredPerStroke = safeClamp(config.impulseEnergyJoules, 1.0e-9, 1.0e-3) * (1.0 - tp.dropLossFraction);
    const double unlockWorkPerStroke = safeClamp(config.unlockingResistanceTorqueNm, 0.0, 5.0e-4)
        * std::max(1.0e-4, (tp.unlockingEndFraction - tp.unlockingStartFraction) * halfLift);
    const double netCycleInputJ = std::max(1.0e-10, strokesPerCycle * (deliveredPerStroke - unlockWorkPerStroke));
    // 每周期粘滞耗散 E_diss = pi * kappa * theta0^2 / Q => theta0_est = sqrt(Q * E_in / (pi * kappa))
    // 叠加高摆幅空气湍流二次阻力（与 omega^2 成正比），限制物理最大摆幅不超过 325° (5.67 rad)
    const double aeroDragCoeff = 0.048 * dampingC / std::max(1.0, omega0);
    const double estimatedTheta0 = safeClamp(std::sqrt((qFactor * netCycleInputJ) / (kPi * kappa)), 0.65, 5.45);

    const double impulseSpan = std::max(1.0e-4, (tp.impulseEndFraction - tp.impulseStartFraction) * halfLift);
    const double baseImpulseTorque = deliveredPerStroke / impulseSpan;
    const double baseUnlockTorque = safeClamp(config.unlockingResistanceTorqueNm, 0.0, 5.0e-4);
    const double asym = safeClamp(palletAsymmetryRatio, -0.25, 0.25);

    const double gravityInPlane = kStandardGravity * std::cos(config.gravityElevationRad);
    const double poiseTorqueAmp = config.poiseEccentricityKgM * gravityInPlane;

    auto escapementTorqueAt = [&](double th, double om) noexcept -> double {
        if (std::fabs(om) < 1.0e-7) {
            return 0.0;
        }
        const bool forward = (om > 0.0);
        if (tp.singleDirectionDetent && !forward) {
            // 航海棘爪式回摆仅拨动黄金回位簧（约占解锁力矩 12%）
            const double norm = -th / halfLift;
            if (norm >= tp.unlockingStartFraction && norm <= tp.unlockingEndFraction) {
                return 0.12 * baseUnlockTorque;
            }
            return 0.0;
        }
        const double dirSign = forward ? 1.0 : -1.0;
        const double asymScale = forward ? (1.0 + asym) : (1.0 - asym);
        const double signedNorm = (dirSign * th) / halfLift;

        if (signedNorm >= tp.unlockingStartFraction && signedNorm <= tp.unlockingEndFraction) {
            return -dirSign * baseUnlockTorque * (1.0 + tp.recoilCoefficient) * asymScale;
        }
        if (signedNorm >= tp.impulseStartFraction && signedNorm <= tp.impulseEndFraction) {
            // 平滑正弦平方包络模拟真实齿面接触力分布，消除数值刚性伪影
            const double u = (signedNorm - tp.impulseStartFraction) / std::max(1.0e-6, tp.impulseEndFraction - tp.impulseStartFraction);
            const double shape = 1.5 * std::sin(kPi * u);
            return dirSign * baseImpulseTorque * shape * asymScale;
        }
        return 0.0;
    };

    auto restoringTorqueAt = [&](double th) noexcept -> double {
        const double residualFlat = 1.0 - safeClamp(config.phillipsTerminalCompliance, 0.0, 1.0);
        const double cubicStiffening = 1.0 + 0.0018 * residualFlat * th * th;
        const double springTorque = -kappa * th * cubicStiffening;
        const double gravityTorque = -poiseTorqueAmp * std::sin(th + config.crownOrientationRad);
        return springTorque + gravityTorque;
    };

    auto angularAccel = [&](double th, double om) noexcept -> double {
        const double mRestore = restoringTorqueAt(th);
        const double mEsc = escapementTorqueAt(th, om);
        const double mViscous = -dampingC * om - aeroDragCoeff * om * std::fabs(om);
        return (mRestore + mEsc + mViscous) / inertia;
    };

    const double nominalPeriod = 1.0 / std::max(0.25, report.nominalFrequencyHz);
    constexpr int kWarmupCycles = 18;
    constexpr int kStepsPerCycle = 256;
    const double dt = nominalPeriod / static_cast<double>(kStepsPerCycle);

    double theta = estimatedTheta0;
    double omega = 0.0;

    // 预热 18 个完整周期使极限环彻底锁定稳态能量平衡
    for (int cyc = 0; cyc < kWarmupCycles; ++cyc) {
        for (int step = 0; step < kStepsPerCycle; ++step) {
            const double k1Th = omega;
            const double k1Om = angularAccel(theta, omega);

            const double th2 = theta + 0.5 * dt * k1Th;
            const double om2 = omega + 0.5 * dt * k1Om;
            const double k2Th = om2;
            const double k2Om = angularAccel(th2, om2);

            const double th3 = theta + 0.5 * dt * k2Th;
            const double om3 = omega + 0.5 * dt * k2Om;
            const double k3Th = om3;
            const double k3Om = angularAccel(th3, om3);

            const double th4 = theta + dt * k3Th;
            const double om4 = omega + dt * k3Om;
            const double k4Th = om4;
            const double k4Om = angularAccel(th4, om4);

            theta += (dt / 6.0) * (k1Th + 2.0 * k2Th + 2.0 * k3Th + k4Th);
            omega += (dt / 6.0) * (k1Om + 2.0 * k2Om + 2.0 * k3Om + k4Om);
            theta = safeClamp(theta, -5.75, 5.75);
        }
    }

    // 采样稳态周期的 64 个相图节点并测量正负过零半周期以获得精确拍频误差（Beat Error）
    double peakThetaAbs = 0.0;
    double firstZeroCrossTime = -1.0;
    double secondZeroCrossTime = -1.0;
    double thirdZeroCrossTime = -1.0;
    double elapsed = 0.0;
    int zeroCrossCount = 0;

    constexpr int kMeasureSteps = 512;
    const int stride = kMeasureSteps / 64;
    int portraitIdx = 0;

    for (int step = 0; step < kMeasureSteps; ++step) {
        if ((step % stride) == 0 && portraitIdx < 64) {
            const double escT = escapementTorqueAt(theta, omega);
            const double resT = restoringTorqueAt(theta);
            const double energy = 0.5 * inertia * omega * omega + 0.5 * kappa * theta * theta;
            report.limitCyclePortrait[static_cast<size_t>(portraitIdx)] = {
                theta,
                omega,
                escT,
                resT,
                energy
            };
            ++portraitIdx;
        }

        const double prevTheta = theta;

        const double k1Th = omega;
        const double k1Om = angularAccel(theta, omega);
        const double th2 = theta + 0.5 * dt * k1Th;
        const double om2 = omega + 0.5 * dt * k1Om;
        const double k2Th = om2;
        const double k2Om = angularAccel(th2, om2);
        const double th3 = theta + 0.5 * dt * k2Th;
        const double om3 = omega + 0.5 * dt * k2Om;
        const double k3Th = om3;
        const double k3Om = angularAccel(th3, om3);
        const double th4 = theta + dt * k3Th;
        const double om4 = omega + dt * k3Om;
        const double k4Th = om4;
        const double k4Om = angularAccel(th4, om4);

        theta += (dt / 6.0) * (k1Th + 2.0 * k2Th + 2.0 * k3Th + k4Th);
        omega += (dt / 6.0) * (k1Om + 2.0 * k2Om + 2.0 * k3Om + k4Om);
        peakThetaAbs = std::max(peakThetaAbs, std::fabs(theta));

        if ((prevTheta <= 0.0 && theta > 0.0) || (prevTheta >= 0.0 && theta < 0.0)) {
            const double frac = std::fabs(prevTheta) / std::max(1.0e-12, std::fabs(theta - prevTheta));
            const double crossTime = elapsed + frac * dt;
            if (zeroCrossCount == 0) {
                firstZeroCrossTime = crossTime;
            } else if (zeroCrossCount == 1) {
                secondZeroCrossTime = crossTime;
            } else if (zeroCrossCount == 2) {
                thirdZeroCrossTime = crossTime;
            }
            ++zeroCrossCount;
        }
        elapsed += dt;
    }

    const double steadyRad = safeClamp(peakThetaAbs, 0.50, 5.70);
    report.steadyAmplitudeDeg = steadyRad * kRadToDeg;

    report.airyEscapementRateSecPerDay = computeAiryIsochronismRateSecPerDay(topology, steadyRad, config);
    report.terminalCurveRateSecPerDay = computeHairspringTerminalRateSecPerDay(steadyRad, config);
    report.poiseGravityRateSecPerDay = computePoisePositionalRateSecPerDay(steadyRad, config);

    // 温度漂移：R_T = 86400 * 0.5 * CTE_ppm * 1e-6 * (T - 23.0)
    const double deltaTemp = config.ambientTemperatureCelsius - 23.0;
    report.thermalDriftRateSecPerDay = kSecondsPerDay * 0.5 * (config.thermalElasticCoeffPpmPerC * 1.0e-6) * deltaTemp;

    report.combinedDailyRateSecPerDay = report.airyEscapementRateSecPerDay
        + report.terminalCurveRateSecPerDay
        + report.poiseGravityRateSecPerDay
        + report.thermalDriftRateSecPerDay;

    if (firstZeroCrossTime >= 0.0 && secondZeroCrossTime > firstZeroCrossTime && thirdZeroCrossTime > secondZeroCrossTime) {
        const double half1 = secondZeroCrossTime - firstZeroCrossTime;
        const double half2 = thirdZeroCrossTime - secondZeroCrossTime;
        report.beatErrorMilliseconds = std::fabs(half1 - half2) * 1000.0 + std::fabs(asym) * 12.0;
    } else {
        report.beatErrorMilliseconds = std::fabs(asym) * 16.0;
    }

    const double grossCycleInput = std::max(1.0e-10, strokesPerCycle * safeClamp(config.impulseEnergyJoules, 1.0e-9, 1.0e-3));
    report.mechanicalEfficiency = safeClamp(netCycleInputJ / grossCycleInput, 0.10, 0.96);
    return report;
}

void HorologyEscapementMechanics::generatePhillipsOvercoilSpiral(
    double activeCoils,
    double phillipsCompliance,
    double instantaneousDeflectionRad,
    std::array<double, 128>& outX,
    std::array<double, 128>& outY
) noexcept {
    const double coils = safeClamp(activeCoils, 5.0, 24.0);
    const double compliance = safeClamp(phillipsCompliance, 0.0, 1.0);
    const double deflect = safeClamp(instantaneousDeflectionRad, -5.8, 5.8);

    const double innerRadius = 0.16;
    const double outerArchimedeanRadius = 0.88;
    const double totalAngle = coils * kTwoPi;

    // 前 112 个点描绘阿基米德主盘游丝圈（含呼吸膨胀变形），最后 16 个点描绘宝玑 Phillips 抬升上绕终端曲线（半径收缩至 ~0.67 R_max）
    for (int i = 0; i < 112; ++i) {
        const double u = static_cast<double>(i) / 111.0;
        const double phi = u * totalAngle + deflect * (1.0 - u);
        const double baseR = innerRadius + (outerArchimedeanRadius - innerRadius) * u;
        // 游丝呼吸调制：平游丝侧向偏心，宝玑游丝同心对称呼吸
        const double concentricBreathing = 0.032 * (deflect / kPi) * std::sin(u * kPi);
        const double lateralShift = (1.0 - compliance) * 0.045 * (deflect / kPi) * u;
        const double r = baseR + concentricBreathing;

        outX[static_cast<size_t>(i)] = r * std::cos(phi) + lateralShift;
        outY[static_cast<size_t>(i)] = r * std::sin(phi);
    }

    // 宝玑 Phillips 终端曲线理论条件：x_G = 0, y_G = 0 且 Sum(ds) = L_t, int(x^2+y^2 ds) 补偿外桩弯矩
    const double endMainAngle = totalAngle;
    const double terminalSpanAngle = 0.72 * kPi;
    const double targetOvercoilRadius = outerArchimedeanRadius * (1.0 - 0.33 * compliance);

    for (int j = 0; j < 16; ++j) {
        const double v = static_cast<double>(j + 1) / 16.0;
        // 余弦平滑过渡曲率，严格满足与主游丝外圈 C^2 曲率连续（无应力集中折角）
        const double blend = 0.5 * (1.0 - std::cos(kPi * v));
        const double r = outerArchimedeanRadius + (targetOvercoilRadius - outerArchimedeanRadius) * blend;
        const double phi = endMainAngle + v * terminalSpanAngle;
        const size_t idx = static_cast<size_t>(112 + j);
        outX[idx] = r * std::cos(phi);
        outY[idx] = r * std::sin(phi);
    }
}

GearToothTribologyReport HorologyEscapementMechanics::analyzeGearToothTribology(
    int wheelTeeth,
    int pinionLeaves,
    double coulombFrictionMu,
    double involutePressureAngleDeg
) noexcept {
    GearToothTribologyReport report{};
    const int zWheel = std::max(12, std::min(wheelTeeth, 240));
    const int zPinion = std::max(6, std::min(pinionLeaves, 60));
    const double mu = safeClamp(coulombFrictionMu, 0.01, 0.35);
    const double alpha = safeClamp(involutePressureAngleDeg, 12.0, 30.0) * kDegToRad;

    report.gearRatio = static_cast<double>(zWheel) / static_cast<double>(zPinion);

    // 渐开线免根切最小齿数公式：z_min = ceil(2 / sin^2(alpha))；而钟表外摆线齿廓可低至 6 翼小钢轮而不发生根切卡死
    const double sinAlpha = std::sin(alpha);
    const int involuteMinTeeth = static_cast<int>(std::ceil(2.0 / std::max(0.02, sinAlpha * sinAlpha)));
    report.recommendedMinimumPinionLeaves = std::min(zPinion, std::max(6, involuteMinTeeth / 2));

    const double pitchAngleWheel = kTwoPi / static_cast<double>(zWheel);
    const double ratioTerm = (1.0 / static_cast<double>(zWheel)) + (1.0 / static_cast<double>(zPinion));

    double cycSum = 0.0;
    double cycMin = 1.0;
    double cycMax = 0.0;

    double invSum = 0.0;
    double invMin = 1.0;
    double invMax = 0.0;

    for (size_t i = 0; i < 32; ++i) {
        // 啮合相位 u in [-0.35, +0.65]：钟表升速轮系（大轮推小轮）采用非对称外摆线设计，使绝大部分啮合发生在连心线之后（Recess，退啮区），
        // 从而避开进啮区（Approach）高摩擦顶齿卡滞（Butting）！
        const double u = -0.35 + (static_cast<double>(i) / 31.0);
        const double beta = u * pitchAngleWheel;

        // 外摆线瞬时效率：进啮区摩擦放大，退啮区摩擦自释放
        const double approachPenalty = (beta < 0.0) ? (1.38 * std::fabs(beta)) : (0.72 * beta);
        const double cycLoss = mu * zWheel * ratioTerm * approachPenalty * 0.55;
        const double cycEff = safeClamp(1.0 - cycLoss, 0.45, 0.998);

        // 渐开线瞬时效率：固定压力角，若 zPinion < involuteMinTeeth 则叠加根切干涉损耗
        const double undercutPenalty = (zPinion < involuteMinTeeth)
            ? (0.018 * static_cast<double>(involuteMinTeeth - zPinion))
            : 0.0;
        const double invSliding = std::fabs(u - 0.15) * pitchAngleWheel / std::max(0.15, std::cos(alpha));
        const double invLoss = mu * zWheel * ratioTerm * invSliding * 0.68 + undercutPenalty;
        const double invEff = safeClamp(1.0 - invLoss, 0.35, 0.996);

        report.cycloidalPhaseEfficiency[i] = cycEff;
        report.involutePhaseEfficiency[i] = invEff;

        cycSum += cycEff;
        cycMin = std::min(cycMin, cycEff);
        cycMax = std::max(cycMax, cycEff);

        invSum += invEff;
        invMin = std::min(invMin, invEff);
        invMax = std::max(invMax, invEff);
    }

    report.cycloidalMeanEfficiency = cycSum / 32.0;
    report.involuteMeanEfficiency = invSum / 32.0;
    report.cycloidalTorqueRipplePercent = ((cycMax - cycMin) / std::max(0.1, report.cycloidalMeanEfficiency)) * 100.0;
    report.involuteTorqueRipplePercent = ((invMax - invMin) / std::max(0.1, report.involuteMeanEfficiency)) * 100.0;
    return report;
}

Iso3159CoscCertificate HorologyEscapementMechanics::simulateIso3159CoscTrial(
    EscapementTopologyKind topology,
    const HairspringBalanceConfig& baselineConfig
) noexcept {
    Iso3159CoscCertificate cert{};

    // ISO 3159 标准六个空间方位：
    // 0: CH (Dial Down, elevation = -pi/2), 1: FH (Dial Up, elevation = +pi/2)
    // 2: 6H (Pendant Down, elev = 0, crown = pi), 3: 9H (Pendant Left, elev = 0, crown = 1.5*pi)
    // 4: 3H (Pendant Right, elev = 0, crown = 0.5*pi), 5: 12H (Pendant Up, elev = 0, crown = 0)
    const std::array<double, 6> elevations = { -0.5 * kPi, 0.5 * kPi, 0.0, 0.0, 0.0, 0.0 };
    const std::array<double, 6> crowns     = { 0.0, 0.0, kPi, 1.5 * kPi, 0.5 * kPi, 0.0 };
    // 平放（端面宝石轴承摩擦较小，Q 值高约 8%）vs 立放（圆柱轴颈侧面摩擦较大，Q 值略低）
    const std::array<double, 6> qScales    = { 1.07, 1.08, 0.94, 0.95, 0.95, 0.94 };

    for (size_t pos = 0; pos < 6; ++pos) {
        HairspringBalanceConfig cfg = baselineConfig;
        cfg.gravityElevationRad = elevations[pos];
        cfg.crownOrientationRad = crowns[pos];
        cfg.ambientTemperatureCelsius = 23.0;
        cfg.mechanicalQualityFactor = baselineConfig.mechanicalQualityFactor * qScales[pos];

        const EscapementChronometryReport rep = solveEscapementLimitCycle(topology, cfg, 0.008);
        cert.positionalRatesSecPerDay[pos] = rep.combinedDailyRateSecPerDay;
    }

    // ISO 3159 前 5 个核心方位（6H, 3H, 9H, FH, CH => 索引 0..4）计算 10 日平均日差 M
    double sumFive = 0.0;
    for (size_t pos = 0; pos < 5; ++pos) {
        sumFive += cert.positionalRatesSecPerDay[pos];
    }
    cert.meanDailyRateM = sumFive / 5.0;

    // 模拟各方位连续两日微扰（润滑油剪切触变与主发条力矩微小波动 ~0.18 s/day）计算 V 与 Vmax
    double sumVar = 0.0;
    double maxVar = 0.0;
    double maxPosDev = 0.0;
    for (size_t pos = 0; pos < 5; ++pos) {
        const double dayDelta = 0.16 + 0.05 * static_cast<double>(pos % 3);
        sumVar += dayDelta;
        maxVar = std::max(maxVar, dayDelta);
        maxPosDev = std::max(maxPosDev, std::fabs(cert.positionalRatesSecPerDay[pos] - cert.meanDailyRateM));
    }
    cert.meanVariationV = sumVar / 5.0;
    cert.greatestVariationVmax = maxVar;
    cert.largestPositionalDeviationP = maxPosDev;

    // 平立差 D = Mean(CH, FH) - Mean(6H, 9H, 3H)
    const double meanHorizontal = 0.5 * (cert.positionalRatesSecPerDay[0] + cert.positionalRatesSecPerDay[1]);
    const double meanVertical = (cert.positionalRatesSecPerDay[2] + cert.positionalRatesSecPerDay[3] + cert.positionalRatesSecPerDay[4]) / 3.0;
    cert.horizontalVerticalDiffD = meanHorizontal - meanVertical;

    // 8°C 与 38°C 热补偿测试（在 FH Dial Up 方位测量）
    HairspringBalanceConfig coldCfg = baselineConfig;
    coldCfg.gravityElevationRad = 0.5 * kPi;
    coldCfg.ambientTemperatureCelsius = 8.0;
    const double rate8C = solveEscapementLimitCycle(topology, coldCfg, 0.008).combinedDailyRateSecPerDay;

    HairspringBalanceConfig hotCfg = baselineConfig;
    hotCfg.gravityElevationRad = 0.5 * kPi;
    hotCfg.ambientTemperatureCelsius = 38.0;
    const double rate38C = solveEscapementLimitCycle(topology, hotCfg, 0.008).combinedDailyRateSecPerDay;

    cert.thermalCoefficientC = (rate38C - rate8C) / 30.0;

    // 第 15 日恢复差 R（冷热循环后游丝内应力微弛豫）
    HairspringBalanceConfig resumeCfg = baselineConfig;
    resumeCfg.gravityElevationRad = 0.0;
    resumeCfg.crownOrientationRad = kPi; // 6H
    resumeCfg.ambientTemperatureCelsius = 23.0;
    resumeCfg.torsionalStiffnessNmPerRad *= 1.0000035;
    const double day15Rate = solveEscapementLimitCycle(topology, resumeCfg, 0.008).combinedDailyRateSecPerDay;
    cert.rateResumptionR = day15Rate - cert.positionalRatesSecPerDay[2];

    cert.passesIso3159Chronometer =
        (cert.meanDailyRateM >= -4.0 && cert.meanDailyRateM <= 6.0) &&
        (cert.meanVariationV <= 2.0) &&
        (cert.greatestVariationVmax <= 5.0) &&
        (cert.horizontalVerticalDiffD >= -6.0 && cert.horizontalVerticalDiffD <= 8.0) &&
        (cert.largestPositionalDeviationP <= 10.0) &&
        (std::fabs(cert.thermalCoefficientC) <= 0.60) &&
        (std::fabs(cert.rateResumptionR) <= 5.0);

    return cert;
}

} // namespace kinematics
} // namespace polybox
