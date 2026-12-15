#include "TourbillonDifferentialAndEquationOfTimeSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace kinematics {

namespace {
constexpr double kPiTourb = 3.14159265358979323846;
constexpr double kTwoPiTourb = 6.28318530717958647692;
constexpr double kDegToRadTourb = kPiTourb / 180.0;
} // namespace

MultiAxisTourbillonReport TourbillonDifferentialAndEquationOfTimeSolver::analyzeMultiAxisTourbillon(
    int32_t axisCount,
    double poiseEccentricityMicroGramMm,
    double outerCagePeriodSec,
    double innerCagePeriodSec,
    double tiltElevationDeg
) noexcept {
    MultiAxisTourbillonReport rep{};
    const int32_t axes = std::clamp(axisCount, 1, 3);
    rep.axisCount = axes;

    const double poise = std::clamp(poiseEccentricityMicroGramMm, 0.05, 40.0);
    const double tOuter = std::clamp(outerCagePeriodSec, 12.0, 240.0);
    const double tInner = std::clamp(innerCagePeriodSec, 8.0, 180.0);
    const double tThird = tInner * 0.6180339;
    const double elevRad = std::clamp(tiltElevationDeg, 0.0, 90.0) * kDegToRadTourb;

    // 静态立位最坏情况下的重力偏心日差（约 0.85 s/d per microgram*mm）
    const double staticWorst = 0.85 * poise;
    rep.staticWorstCasePoiseErrorSecPerDay = staticWorst;

    // 重力方向向量（随表壳倾角 elevRad 分布于 Y-Z 平面）
    const double gx = 0.0;
    const double gy = std::cos(elevRad);
    const double gz = std::sin(elevRad);

    // 沿完整公倍周期采样 256 个姿态点积分投影重力力矩分量
    constexpr size_t kSteps = 256;
    const double totalSimSec = std::max(tOuter, tInner) * 3.0;
    double sumTorqueResidual = 0.0;

    for (size_t s = 0; s < kSteps; ++s) {
        const double t = (static_cast<double>(s) / static_cast<double>(kSteps)) * totalSimSec;
        const double phi1 = kTwoPiTourb * (t / tOuter);
        const double phi2 = (axes >= 2) ? (kTwoPiTourb * (t / tInner)) : 0.0;
        const double phi3 = (axes >= 3) ? (kTwoPiTourb * (t / tThird)) : 0.0;

        // 摆轮重心偏移单位矢量初始位于局部 +X 轴 (1, 0, 0)
        double rx = std::cos(phi1);
        double ry = std::sin(phi1);
        double rz = 0.0;

        if (axes >= 2) {
            const double ry2 = ry * std::cos(phi2) - rz * std::sin(phi2);
            const double rz2 = ry * std::sin(phi2) + rz * std::cos(phi2);
            ry = ry2;
            rz = rz2;
        }
        if (axes >= 3) {
            const double rx3 = rx * std::cos(phi3) + rz * std::sin(phi3);
            const double rz3 = -rx * std::sin(phi3) + rz * std::cos(phi3);
            rx = rx3;
            rz = rz3;
        }

        // 重力偏心导致的走时率扰动与 (r · g) 成正比
        const double dotRG = rx * gx + ry * gy + rz * gz;
        sumTorqueResidual += dotRG;

        if (s % 4 == 0) {
            const size_t idx = s / 4;
            rep.cageTraceX[idx] = rx;
            rep.cageTraceY[idx] = ry * 0.85 + rz * 0.52;
        }
    }

    const double meanDot = std::abs(sumTorqueResidual / static_cast<double>(kSteps));
    // 单轴仅在竖直平面完美抵消、倾斜平面留有 sin(elev) 残余；双/三轴在全三维球面高度平均
    const double axialLeakage = (axes == 1) ? (0.28 * std::sin(elevRad)) : ((axes == 2) ? 0.045 : 0.008);
    const double residual = staticWorst * std::min(1.0, meanDot + axialLeakage);

    rep.residualAveragedRateErrorSecPerDay = residual;
    rep.gravityErrorSuppressionRatio = staticWorst / std::max(1.0e-4, residual);
    rep.differentialVarianceReductionFactor = 0.70710678;
    return rep;
}

EquationOfTimeAndPerpetualReport TourbillonDifferentialAndEquationOfTimeSolver::solveEquationOfTimeAndCalendar(
    int32_t gregorianYear,
    int32_t month1To12,
    int32_t dayOfYear1To366
) noexcept {
    EquationOfTimeAndPerpetualReport rep{};
    const int32_t doy = std::clamp(dayOfYear1To366, 1, 366);
    rep.dayOfYear = doy;

    auto computeEoTComponents = [](double dayIdx) -> std::pair<double, double> {
        const double bRad = kTwoPiTourb * (dayIdx - 81.0) / 365.2422;
        // 经典天文展开：偏心率项约 -7.53 cos(B) - 1.5 sin(B)，黄赤交角项约 +9.87 sin(2B)
        const double eccMin = -7.53 * std::cos(bRad) - 1.50 * std::sin(bRad);
        const double oblMin = 9.87 * std::sin(2.0 * bRad);
        return { eccMin, oblMin };
    };

    const auto [ecc, obl] = computeEoTComponents(static_cast<double>(doy));
    rep.eccentricityComponentMinutes = ecc;
    rep.obliquityComponentMinutes = obl;
    rep.totalEquationOfTimeMinutes = ecc + obl;

    // 合成 64 点肾形均时差机械凸轮极坐标归一化半径（范围 [0.52, 0.96] 保证触杆压力角 < 28 deg 不卡滞）
    for (size_t i = 0; i < 64; ++i) {
        const double d = 1.0 + (static_cast<double>(i) / 64.0) * 365.2422;
        const auto [eVal, oVal] = computeEoTComponents(d);
        const double totalMin = eVal + oVal; // [-14.2, +16.4]
        const double norm = std::clamp((totalMin + 16.5) / 34.0, 0.0, 1.0);
        rep.kidneyCamNormalizedRadius64[i] = 0.52 + 0.44 * norm;
    }

    // 格里高利 400 年机械万年历闰年判定逻辑（4 年凸轮 + 百年抑制杆 + 400 年恢复凸轮）
    const bool div4 = (gregorianYear % 4 == 0);
    const bool div100 = (gregorianYear % 100 == 0);
    const bool div400 = (gregorianYear % 400 == 0);
    const bool isLeap = (div4 && !div100) || div400;
    rep.isGregorianLeapYear = isLeap;

    const int32_t m = std::clamp(month1To12, 1, 12);
    switch (m) {
        case 2:
            rep.daysInRequestedMonth = isLeap ? 29 : 28;
            break;
        case 4:
        case 6:
        case 9:
        case 11:
            rep.daysInRequestedMonth = 30;
            break;
        default:
            rep.daysInRequestedMonth = 31;
            break;
    }

    return rep;
}

} // namespace kinematics
} // namespace polybox
