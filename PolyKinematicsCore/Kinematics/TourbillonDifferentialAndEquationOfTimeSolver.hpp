#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace kinematics {

/// 【职责说明】：描述单轴、双轴与三轴球面陀飞轮（Gyrotourbillon）在 3D 重力偏心积分下的走时误差平均抑制报告。
/// 【设计模式】：陀飞轮球面重力抵消计量对象（Multi-Axis Tourbillon Gravity Averaging DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量比较静态立位偏心误差与多轴旋转积分后的残余日差（秒/日）。
struct MultiAxisTourbillonReport {
    /// 陀飞轮旋转轴数量（1=经典宝玑单轴，2=双轴，3=三轴球面陀飞轮）
    int32_t axisCount = 1;
    /// 静态无旋转立位下的最坏偏心重力日差（秒/日）
    double staticWorstCasePoiseErrorSecPerDay = 0.0;
    /// 经多轴周期旋转在三维球面上积分平均后的残余日差（秒/日）
    double residualAveragedRateErrorSecPerDay = 0.0;
    /// 重力偏心误差抑制倍率（dB 风格或线性倍数，三轴球面趋近完全抵消）
    double gravityErrorSuppressionRatio = 1.0;
    /// 球面差速器（Spherical Differential）将双摆轮平均后的合成走时方差缩减因子（理论 1/sqrt(2)）
    double differentialVarianceReductionFactor = 0.7071;
    /// 64 点内框架空间重心投影轨迹 X/Y（用于天文台 3D 投影绘图）
    std::array<double, 64> cageTraceX{};
    /// 64 点内框架空间重心投影轨迹 Y
    std::array<double, 64> cageTraceY{};
};

/// 【职责说明】：描述真太阳时与平太阳时之差——均时差（Equation of Time）肾形凸轮极坐标轮廓与格里高利 400 年万年历机械凸轮解算报告。
/// 【设计模式】：天文复杂功能凸轮综合值对象（Equation of Time Kidney Cam & Perpetual Calendar DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格分离轨道偏心率分量与黄赤交角分量，并精确覆盖 400 年闰年机械特例（1900 平年、2000 闰年、2100 平年）。
struct EquationOfTimeAndPerpetualReport {
    /// 目标一年中的第几天（1..366）
    int32_t dayOfYear = 1;
    /// 由地球椭圆轨道偏心率（e = 0.0167086）贡献的均时差分量（分钟 min）
    double eccentricityComponentMinutes = 0.0;
    /// 由黄赤交角（23.4393 deg）贡献的均时差分量（分钟 min）
    double obliquityComponentMinutes = 0.0;
    /// 合成均时差 EoT = 真太阳时 - 平太阳时（分钟 min，全年范围约 -14.2 .. +16.4 min）
    double totalEquationOfTimeMinutes = 0.0;
    /// 肾形凸轮在全年 365 天上的 64 点归一化极径轮廓（用于精密凸轮铣削与界面绘制）
    std::array<double, 64> kidneyCamNormalizedRadius64{};
    /// 万年历机械 48 月大凸轮（4-Year Cam）结合世纪轮判定的指定年份是否为闰年
    bool isGregorianLeapYear = false;
    /// 指定年月对应的机械月份天数（28 / 29 / 30 / 31）
    int32_t daysInRequestedMonth = 31;
};

/// 【职责说明】：实现多轴陀飞轮球面重力抵消、球面差速器、均时差肾形凸轮与 400 年格里高利万年历机械逻辑的 C++17 钟表动力学引擎。
/// 【设计模式】：无锁零堆分配高级复杂功能解算器（Grand Complication Kinematics Solver）。
/// 【设计原则】：遵循单一职责原则（SRP），所有三角函数与球面数值积分均采用栈定长循环，零动态内存分配。
class TourbillonDifferentialAndEquationOfTimeSolver {
public:
    /// 对 1/2/3 轴陀飞轮执行三维欧拉旋转球面积分，计算偏心摆轮重力残余日差与空间轨迹
    static MultiAxisTourbillonReport analyzeMultiAxisTourbillon(
        int32_t axisCount,
        double poiseEccentricityMicroGramMm,
        double outerCagePeriodSec = 60.0,
        double innerCagePeriodSec = 24.0,
        double tiltElevationDeg = 35.0
    ) noexcept;

    /// 精确合成均时差肾形凸轮 64 点极坐标曲线并校验格里高利 400 年万年历闰年与月长凸轮
    static EquationOfTimeAndPerpetualReport solveEquationOfTimeAndCalendar(
        int32_t gregorianYear,
        int32_t month1To12,
        int32_t dayOfYear1To366
    ) noexcept;
};

} // namespace kinematics
} // namespace polybox
