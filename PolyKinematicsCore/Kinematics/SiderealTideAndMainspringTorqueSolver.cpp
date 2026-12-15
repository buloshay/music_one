#include "SiderealTideAndMainspringTorqueSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox::kinematics {

namespace {
constexpr double kPi = 3.14159265358979323846;
constexpr double kDegToRad = kPi / 180.0;

double normalizeDegrees360(double angleDeg) noexcept {
    double r = std::fmod(angleDeg, 360.0);
    if (r < 0.0) {
        r += 360.0;
    }
    return r;
}

double computeJulianDate(int32_t year, int32_t month, int32_t day, double utcHour) noexcept {
    int32_t y = year;
    int32_t m = month;
    if (m <= 2) {
        y -= 1;
        m += 12;
    }
    const int32_t a = y / 100;
    const int32_t b = 2 - a + (a / 4);
    const double jdBase = std::floor(365.25 * (y + 4716))
        + std::floor(30.6001 * (m + 1))
        + static_cast<double>(day) + static_cast<double>(b) - 1524.5;
    return jdBase + (utcHour / 24.0);
}
} // namespace

SiderealAndTideMetrologySummary SiderealTideAndMainspringTorqueSolver::evaluateSiderealAndTide(
    int32_t year,
    int32_t month,
    int32_t day,
    double utcHour,
    double longitudeDegrees,
    double hoursSinceEpoch
) noexcept {
    const double jd = computeJulianDate(year, month, day, utcHour);
    const double tCenturies = (jd - 2451545.0) / 36525.0;

    // Meeus 公式：格林尼治平恒星时（度）
    const double gmstRaw = 280.46061837
        + 360.98564736629 * (jd - 2451545.0)
        + 0.000387933 * tCenturies * tCenturies
        - (tCenturies * tCenturies * tCenturies) / 38710000.0;
    const double gmstDeg = normalizeDegrees360(gmstRaw);
    const double lstDeg = normalizeDegrees360(gmstDeg + longitudeDegrees);

    // 均时差（轨道偏心率 + 黄赤交角双分量分解，分钟）
    const double meanAnomalyDeg = normalizeDegrees360(357.52911 + 35999.05029 * tCenturies);
    const double meanLongDeg = normalizeDegrees360(280.46646 + 36000.76983 * tCenturies);
    const double mRad = meanAnomalyDeg * kDegToRad;
    const double lRad = meanLongDeg * kDegToRad;
    const double eccentricityComponentMin = -7.659 * std::sin(mRad) - 0.145 * std::sin(2.0 * mRad);
    const double obliquityComponentMin = 9.863 * std::sin(2.0 * lRad + 0.042);
    const double eotMinutes = eccentricityComponentMin + obliquityComponentMin;

    // 五大主要天文分潮（M2, S2, N2, K1, O1）角速度（度/小时）与标准参考振幅（米）
    constexpr double kSpeedsDegPerHr[5] = {28.9841042, 30.0000000, 28.4397295, 15.0410686, 13.9430356};
    constexpr double kAmpsMeters[5] = {1.12, 0.44, 0.21, 0.36, 0.27};
    constexpr double kPhasesDeg[5] = {18.0, 42.0, 5.0, 112.0, 96.0};

    double tideHeight = 0.0;
    double tideRate = 0.0;
    for (int i = 0; i < 5; ++i) {
        const double omegaRadPerHr = kSpeedsDegPerHr[i] * kDegToRad;
        const double arg = omegaRadPerHr * hoursSinceEpoch - kPhasesDeg[i] * kDegToRad;
        tideHeight += kAmpsMeters[i] * std::cos(arg);
        tideRate += -kAmpsMeters[i] * omegaRadPerHr * std::sin(arg);
    }

    return SiderealAndTideMetrologySummary{
        jd,
        gmstDeg,
        lstDeg,
        eotMinutes,
        tideHeight,
        tideRate
    };
}

MainspringAndGearTrainSummary SiderealTideAndMainspringTorqueSolver::evaluateMainspringAndGearTrain(
    double nominalBarrelTorqueNewtonMm,
    double stateOfWindNormalized,
    int32_t gearMeshStages,
    double singleStageEfficiency,
    bool hasFuseeChainCompensation
) noexcept {
    const double nominalTorque = std::max(0.5, nominalBarrelTorqueNewtonMm);
    const double wind = std::clamp(stateOfWindNormalized, 0.0, 1.0);
    const int32_t stages = std::clamp(gearMeshStages, 1, 8);
    const double eta = std::clamp(singleStageEfficiency, 0.70, 0.99);

    // S 形合金发条扭矩特性曲线：满链初期略高，中段平缓，末段快速跌落
    const double rawCurve = 0.56 + 0.58 * std::tanh(2.4 * wind) + 0.14 * std::pow(wind, 3.0);
    const double normalizedRaw = rawCurve / 1.24;

    // 宝塔轮锥形链补偿将扭矩波动压缩至约 4% 以内
    const double effectiveMultiplier = hasFuseeChainCompensation
        ? (0.98 + 0.04 * (wind - 0.5))
        : normalizedRaw;

    const double barrelTorque = nominalTorque * effectiveMultiplier;
    const double totalEff = std::pow(eta, static_cast<double>(stages));
    const double escapementTorque = barrelTorque * totalEff;
    const double droopPercent = hasFuseeChainCompensation ? 3.8 : 36.5;

    return MainspringAndGearTrainSummary{
        barrelTorque,
        escapementTorque,
        totalEff,
        droopPercent
    };
}

} // namespace polybox::kinematics
