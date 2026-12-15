#pragma once

#include <cstdint>

namespace polybox::kinematics {

/// 【职责说明】封装天文钟恒星时、均时差与五分潮谐波潮汐表盘的高精度计算结果。
/// 【设计模式】值对象结构体（POD Value Object）。
/// 【设计原则】单一职责原则（SRP）：分离天文星历力学与机械发条扭矩求解。
struct SiderealAndTideMetrologySummary {
    /// 儒略日（Julian Date，TT/UTC 近似）。
    double julianDate;
    /// 格林尼治平恒星时（度，0 至 360）。
    double greenwichMeanSiderealDegrees;
    /// 地方恒星时（度，0 至 360）。
    double localSiderealDegrees;
    /// 均时差（真太阳时减平太阳时，分钟）。
    double equationOfTimeMinutes;
    /// 五分潮叠加瞬时潮位（米）。
    double harmonicTideMeters;
    /// 潮位上升速率（米/小时）。
    double tideRateMetersPerHour;
};

/// 【职责说明】封装机械钟表发条盒、宝塔轮（Fusee）与传动轮系效率的扭矩平坦度评估结果。
/// 【设计模式】值对象结构体（POD Value Object）。
/// 【设计原则】物理量纲显式化原则：所有扭矩均采用牛·毫米，效率为无量纲比值。
struct MainspringAndGearTrainSummary {
    /// 当前上链状态下的发条盒输出扭矩（牛·毫米）。
    double barrelTorqueNewtonMm;
    /// 经由传动轮系后抵达擒纵轮的净扭矩（牛·毫米）。
    double escapementTorqueNewtonMm;
    /// 总轮系传动效率 $\eta^N$。
    double cumulativeEfficiency;
    /// 全动力储存周期内的扭矩波动率（百分比，宝塔轮可大幅降低该值）。
    double torqueDroopPercent;
};

/// 【职责说明】C++17 天文恒星时、五分潮谐波表盘与钟表发条/宝塔轮扭矩求解器。
/// 【设计模式】静态无状态物理求解器（Stateless Physics Solver）。
/// 【设计原则】高精度浮点原则：全程使用 IEEE-754 双精度避免儒略日截断误差。
class SiderealTideAndMainspringTorqueSolver {
public:
    /// 计算给定日期时间、经度与格林尼治偏移时刻的恒星时、均时差与五分潮潮汐高度。
    static SiderealAndTideMetrologySummary evaluateSiderealAndTide(
        int32_t year,
        int32_t month,
        int32_t day,
        double utcHour,
        double longitudeDegrees,
        double hoursSinceEpoch
    ) noexcept;

    /// 计算发条盒在指定上链比例与轮系啮合级数下的擒纵轮净扭矩与动力平坦度。
    static MainspringAndGearTrainSummary evaluateMainspringAndGearTrain(
        double nominalBarrelTorqueNewtonMm,
        double stateOfWindNormalized,
        int32_t gearMeshStages,
        double singleStageEfficiency,
        bool hasFuseeChainCompensation
    ) noexcept;
};

} // namespace polybox::kinematics
