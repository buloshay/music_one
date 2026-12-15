#include "ChronographClutchAndPerpetualCamSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox::kinematics {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kDegToRad = kPi / 180.0;
constexpr double kRadToDeg = 180.0 / kPi;

/// 由年积日（1..365）估算太阳赤纬角（度，Spencer / Cooper 简明历表近似）
double solarDeclinationForDay(int dayOfYear) noexcept {
    const int d = std::clamp(dayOfYear, 1, 365);
    const double gamma = 2.0 * kPi * static_cast<double>(d - 81) / 365.0;
    return 23.44 * std::sin(gamma);
}

/// 由地理纬度与太阳赤纬求解半昼弧小时角（小时，安全处理极昼 12h 与极夜 0h）
double halfDaylightHours(double latitudeDeg, double declinationDeg) noexcept {
    const double latRad = std::clamp(latitudeDeg, -89.5, 89.5) * kDegToRad;
    const double decRad = declinationDeg * kDegToRad;
    // 含标准大气折射 -0.833° 的日出天顶距 90.833°
    const double cosZenith = std::cos(90.833 * kDegToRad);
    const double denom = std::max(1e-6, std::cos(latRad) * std::cos(decRad));
    const double cosH0 = (cosZenith - std::sin(latRad) * std::sin(decRad)) / denom;
    if (cosH0 <= -1.0) {
        return 12.0;  // 极昼
    }
    if (cosH0 >= 1.0) {
        return 0.0;  // 极夜
    }
    const double hourAngleDeg = std::acos(cosH0) * kRadToDeg;
    return hourAngleDeg / 15.0;
}

}  // namespace

double ChronographClutchAndPerpetualCamSolver::computeHeartCamLeverRatio(
    double deflectionFromZeroDeg
) noexcept {
    // 折叠至 [0, 180°]，0° 为心尖归零稳态点，180° 为心凹死点（真实制表常做微偏心避免死点）
    double wrapped = std::fmod(std::abs(deflectionFromZeroDeg), 360.0);
    if (wrapped > 180.0) {
        wrapped = 360.0 - wrapped;
    }
    const double thetaRad = wrapped * kDegToRad;
    // 阿基米德心形凸轮切向复位力矩近似与 sin(theta/2) * (1 - 0.12*cos(theta)) 成正比
    return std::sin(0.5 * thetaRad) * (1.0 - 0.12 * std::cos(thetaRad));
}

ChronographAndSunriseCamSnapshot
ChronographClutchAndPerpetualCamSolver::evaluateChronographAndAstronomyCam(
    bool isVerticalClutch,
    double flybackStartAngleDeg,
    double latitudeDeg,
    int dayOfYear1To365
) noexcept {
    ChronographAndSunriseCamSnapshot snap{};
    snap.isVerticalClutch = isVerticalClutch;

    // 1. 导柱轮垂直摩擦离合 vs 传统水平齿轮啮合的振幅跌落与初动抖动
    if (isVerticalClutch) {
        snap.balanceAmplitudeDropDeg = 2.4;
        snap.engagementStutterMs = 0.0;
    } else {
        // 水平离合驱动轮与计时秒轮齿顶碰撞引起约 18.5° 瞬态振幅跌落及约 42 ms 齿隙抖动
        snap.balanceAmplitudeDropDeg = 18.5;
        snap.engagementStutterMs = 42.0;
    }

    // 2. 飞返心形凸轮归零动力学：以 4-阶简化能量积分估算归零锤把指针拨回 12 点位的时间与扭矩
    double absAngle = std::fmod(std::abs(flybackStartAngleDeg), 360.0);
    if (absAngle > 180.0) {
        absAngle = 360.0 - absAngle;
    }
    const double leverRatio = computeHeartCamLeverRatio(absAngle);
    const double hammerSpringForceMicroNm = 420.0;
    snap.heartCamPeakResetTorqueMicroNm = hammerSpringForceMicroNm * std::max(0.18, leverRatio);
    // 飞返角度越大归零行程越长，典型 12..29 ms
    snap.flybackHeartCamResetMs = 11.5 + 17.5 * (absAngle / 180.0);

    // 3. 跳秒（Seconde Morte）每整秒 5 齿星轮跳动释放的恒力定位簧脉冲能量（典型 14.8 uJ）
    snap.deadBeatSecondsPulseMicroJ = isVerticalClutch ? 14.8 : 16.4;

    // 4. 地理纬度与年积日天文日出/日落方程求解
    const double clampedLat = std::clamp(latitudeDeg, -72.0, 72.0);
    const double declDeg = solarDeclinationForDay(dayOfYear1To365);
    const double halfDayH = halfDaylightHours(clampedLat, declDeg);

    snap.solarDeclinationDeg = declDeg;
    snap.localSolarSunriseHours = 12.0 - halfDayH;
    snap.localSolarSunsetHours = 12.0 + halfDayH;
    snap.daylightDurationHours = 2.0 * halfDayH;

    // 生成全年 12 个月（每月中旬）的日出天文凸轮归一化极径（0.35 .. 1.0）
    for (int month = 0; month < 12; ++month) {
        const int midDay = 15 + month * 30;
        const double mDecl = solarDeclinationForDay(midDay);
        const double mSunrise = 12.0 - halfDaylightHours(clampedLat, mDecl);
        // 将日出时刻（3h..9h）映射至凸轮极径（0.35..0.95）
        const double radius = std::clamp(0.35 + (mSunrise - 3.0) * 0.10, 0.25, 0.98);
        snap.annualSunriseCamRadii12[static_cast<std::size_t>(month)] = radius;
    }

    return snap;
}

}  // namespace polybox::kinematics
