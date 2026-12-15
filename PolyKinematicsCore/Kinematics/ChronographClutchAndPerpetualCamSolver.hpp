#pragma once

#include <array>
#include <cstdint>

namespace polybox::kinematics {

/// 【职责说明】：汇总导柱轮垂直/水平计时离合器啮合冲击、飞返心形凸轮归零角速度、跳秒（Seconde Morte）星轮定位簧能量及地理纬度日出日落天文凸轮求解结果。
/// 【设计模式】：C++17 无锁 POD 复杂计时机芯快照（Horological Chronograph & Astronomy Cam POD）。
/// 【设计原则】：严格遵循零堆分配与国际单位制计量规范，支持跨 Objective-C++ 边界零拷贝传递。
struct ChronographAndSunriseCamSnapshot {
    /// 是否为垂直摩擦离合器（true = 垂直离合无齿隙跳针；false = 传统水平齿轮啮合）
    bool isVerticalClutch = true;
    /// 计时启动瞬间摆轮振幅瞬时跌落量（度，垂直离合 < 3°，水平离合可达 14..24°）
    double balanceAmplitudeDropDeg = 0.0;
    /// 水平啮合齿隙引起的计时秒针初动抖动（毫秒，垂直离合为 0.0 ms）
    double engagementStutterMs = 0.0;
    /// 心形归零凸轮（Heart Cam）飞返重置耗时（毫秒，典型 14..28 ms）
    double flybackHeartCamResetMs = 0.0;
    /// 归零锤敲击心形凸轮产生的峰值复位扭矩（微牛·米，uN*m）
    double heartCamPeakResetTorqueMicroNm = 0.0;
    /// 跳秒（Seconde Morte）定位簧每秒释放的机械脉冲能量（微焦耳，uJ）
    double deadBeatSecondsPulseMicroJ = 0.0;
    /// 当日太阳赤纬角（度，-23.44 .. +23.44°）
    double solarDeclinationDeg = 0.0;
    /// 给定地理纬度与年积日下的地方真太阳时日出时刻（小时，0..12）
    double localSolarSunriseHours = 6.0;
    /// 给定地理纬度与年积日下的地方真太阳时日落时刻（小时，12..24）
    double localSolarSunsetHours = 18.0;
    /// 白昼总时长（小时，0..24）
    double daylightDurationHours = 12.0;
    /// 12 月天文日出凸轮归一化极径轮廓（12 点，用于钟表盘面凸轮渲染）
    std::array<double, 12> annualSunriseCamRadii12{};
};

/// 【职责说明】：实现高级制表复杂计时与天文凸轮运动学求解器，涵盖导柱轮垂直/水平离合冲击、飞返心形凸轮归零动力学、跳秒星轮定位簧及太阳赤纬日出日落方程凸轮。
/// 【设计模式】：无状态钟表复杂功能运动学求解器（Horological Complication Kinematics Solver）。
/// 【设计原则】：遵循单一职责原则（SRP）与确定性纯函数计算准则，所有反三角函数输入均施加安全夹紧以杜绝极昼极夜 NaN。
class ChronographClutchAndPerpetualCamSolver final {
public:
    /// 综合求解计时离合冲击、飞返心形凸轮归零、跳秒脉冲能量与天文日出日落凸轮极径轮廓
    [[nodiscard]] static ChronographAndSunriseCamSnapshot evaluateChronographAndAstronomyCam(
        bool isVerticalClutch,
        double flybackStartAngleDeg,
        double latitudeDeg,
        int dayOfYear1To365
    ) noexcept;

    /// 根据心形阿基米德螺线凸轮当前偏角（0..180°），计算归零锤接触法向复位力臂比
    [[nodiscard]] static double computeHeartCamLeverRatio(double deflectionFromZeroDeg) noexcept;
};

}  // namespace polybox::kinematics
