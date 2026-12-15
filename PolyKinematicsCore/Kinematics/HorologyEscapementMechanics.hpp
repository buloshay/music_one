#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace kinematics {

/// 【职责说明】：标识六种经典机械钟表擒纵与恒力机构的动力学拓扑枚举。
/// 【设计模式】：策略选择器枚举（Escapement Topology Strategy Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），使 RK4 极限环求解器与 Airy 等时性积分器可无分支扩展多擒纵模型。
enum class EscapementTopologyKind : uint8_t {
    SwissClubToothLever     = 0,
    DanielsCoAxial          = 1,
    ChronometerSpringDetent = 2,
    GrahamDeadbeatPendulum  = 3,
    HarrisonGrasshopper     = 4,
    ConstantForceRemontoire = 5
};

/// 【职责说明】：描述游丝终端曲线（宝玑上绕 / Grossmann / Lossier）与摆轮静平衡参数的物理配置结构。
/// 【设计模式】：不可变物理参数值对象（Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），显式封装游丝刚度、外桩角与不平衡力矩参数，严禁魔术常数。
struct HairspringBalanceConfig {
    /// 摆轮转动惯量（kg·m^2，典型怀表/腕表级 1.2e-9 .. 4.5e-8）
    double momentOfInertiaKgM2 = 1.85e-8;
    /// 游丝有效扭转刚度（N·m/rad）
    double torsionalStiffnessNmPerRad = 7.29e-6;
    /// 机械粘滞品质因数 Q（典型空气与枢轴阻尼 180 .. 620）
    double mechanicalQualityFactor = 320.0;
    /// 擒纵脉冲升角（弧度，典型 36°..52° 折合 0.628 .. 0.907 rad）
    double liftAngleRad = 0.9075712110370514;
    /// 发条盒经轮系传递至擒纵叉的每次脉冲能量（焦耳，典型 0.4 .. 3.5 uJ）
    double impulseEnergyJoules = 1.45e-6;
    /// 擒纵解锁阻力矩（N·m）
    double unlockingResistanceTorqueNm = 2.8e-7;
    /// 游丝有效圈数（典型 11.5 .. 16.5 圈）
    double activeCoils = 13.75;
    /// 宝玑 Phillips 终端曲线修正系数（0 = 平游丝，1 = 严格满足 Phillips 重心公理）
    double phillipsTerminalCompliance = 0.94;
    /// 摆轮外缘静不平衡质量偏心矩（kg·m，用于垂直方位贝塞尔 J1 等时性差求解）
    double poiseEccentricityKgM = 2.4e-10;
    /// 空间方位相对重力倾角（弧度，0 为立放 Crown Up，pi/2 为平放 Dial Up）
    double gravityElevationRad = 0.0;
    /// 空间方位旋转相位角（弧度，0 = 12H Up, pi/2 = 3H Up, pi = 6H Up, 3pi/2 = 9H Up）
    double crownOrientationRad = 0.0;
    /// 环境摄氏温度（°C，COSC 标准测试点 8°C / 23°C / 38°C）
    double ambientTemperatureCelsius = 23.0;
    /// 游丝热弹性系数 CTE（ppm/°C，Nivarox-1 约 0.6，传统碳钢约 -115.0）
    double thermalElasticCoeffPpmPerC = 0.55;
};

/// 【职责说明】：承载单步相空间轨迹采样点（摆角、角速度、瞬时擒纵力矩与冲击耗散功率）。
/// 【设计模式】：遥测快照数据传输对象（Phase-Portrait Sample DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），为 UI 相图示波器提供紧凑无指针 POD 结构。
struct EscapementPhaseSample {
    /// 摆轮瞬时角位移（rad）
    double thetaRad = 0.0;
    /// 摆轮瞬时角速度（rad/s）
    double omegaRadPerSec = 0.0;
    /// 瞬时擒纵脉冲与解锁净力矩（N·m）
    double escapementTorqueNm = 0.0;
    /// 瞬时游丝恢复加重力偏心力矩（N·m）
    double restoringTorqueNm = 0.0;
    /// 累计机械总能量（J）
    double totalMechanicalEnergyJ = 0.0;
};

/// 【职责说明】：汇总擒纵极限环积分、Airy 等时性摄动与摆轮方位误差的精密计量报告。
/// 【设计模式】：复合计量结果值对象（Chronometric Analysis Summary）。
/// 【设计原则】：遵循单一职责原则（SRP），一次性输出稳态摆幅、日差、拍频误差与齿面摩擦损耗。
struct EscapementChronometryReport {
    /// 标称无阻尼本征频率（Hz，例如 4.0 Hz 对应 28,800 vph）
    double nominalFrequencyHz = 0.0;
    /// 标称每小时振次（vph）
    double nominalVibrationsPerHour = 0.0;
    /// 极限环稳态半摆幅（角度 deg，典型 245°..315°）
    double steadyAmplitudeDeg = 0.0;
    /// Airy 相位摄动导致的日差（秒/日 s/day）
    double airyEscapementRateSecPerDay = 0.0;
    /// 平游丝/宝玑终端曲线重心偏移导致的日差（s/day）
    double terminalCurveRateSecPerDay = 0.0;
    /// 贝塞尔 J1(theta0) 垂直方位静不平衡导致的日差（s/day）
    double poiseGravityRateSecPerDay = 0.0;
    /// 热弹性温度漂移导致的日差（s/day）
    double thermalDriftRateSecPerDay = 0.0;
    /// 合成净日差（s/day）
    double combinedDailyRateSecPerDay = 0.0;
    /// 左右半周期解锁不对称导致的拍频误差（Beat Error，毫秒 ms）
    double beatErrorMilliseconds = 0.0;
    /// 擒纵脉冲机械传递效率（0.0 .. 1.0）
    double mechanicalEfficiency = 0.0;
    /// 采样得到的稳态极限环相图轨迹（64 点闭合环）
    std::array<EscapementPhaseSample, 64> limitCyclePortrait{};
};

/// 【职责说明】：对比钟表外摆线齿廓（Cycloidal）与渐开线齿廓（Involute）啮合摩擦学的计算结果。
/// 【设计模式】：齿轮摩擦学分析快照（Gear Tribology Analysis Result）。
/// 【设计原则】：遵循单一职责原则（SRP），定量给出压力角变化、滑动速度比与传递力矩波动百分比。
struct GearToothTribologyReport {
    /// 传动比（从动轮齿数 / 主动齿轮齿数）
    double gearRatio = 1.0;
    /// 外摆线齿廓在一个啮合节距内的平均传动效率（0..1）
    double cycloidalMeanEfficiency = 0.0;
    /// 渐开线齿廓在一个啮合节距内的平均传动效率（0..1）
    double involuteMeanEfficiency = 0.0;
    /// 外摆线齿廓传递力矩纹波百分比（%）
    double cycloidalTorqueRipplePercent = 0.0;
    /// 渐开线齿廓传递力矩纹波百分比（%）
    double involuteTorqueRipplePercent = 0.0;
    /// 最小免根切小轮齿数建议值
    int recommendedMinimumPinionLeaves = 6;
    /// 32 点啮合相位效率曲线（外摆线）
    std::array<double, 32> cycloidalPhaseEfficiency{};
    /// 32 点啮合相位效率曲线（渐开线）
    std::array<double, 32> involutePhaseEfficiency{};
};

/// 【职责说明】：汇总 ISO 3159 COSC 瑞士官方天文台 6 方位 15 日认证模拟指标的证书结构。
/// 【设计模式】：天文台检验报告值对象（ISO 3159 COSC Certificate Snapshot）。
/// 【设计原则】：遵循开闭原则（OCP），完整涵盖 M, V, Vmax, D, P, C 六项法定天文台公差指标。
struct Iso3159CoscCertificate {
    /// 六个方位（CH, FH, 6H, 9H, 3H, 12H）的平均日差（s/day）
    std::array<double, 6> positionalRatesSecPerDay{};
    /// 前五方位 10 日平均日差 M（COSC 门禁：-4.0 <= M <= +6.0 s/day）
    double meanDailyRateM = 0.0;
    /// 五方位平均日差变差 V（COSC 门禁：<= 2.0 s/day）
    double meanVariationV = 0.0;
    /// 最大单方位变差 Vmax（COSC 门禁：<= 5.0 s/day）
    double greatestVariationVmax = 0.0;
    /// 平立差 D = H - V（COSC 门禁：-6.0 <= D <= +8.0 s/day）
    double horizontalVerticalDiffD = 0.0;
    /// 最大位置偏差 P（COSC 门禁：<= 10.0 s/day）
    double largestPositionalDeviationP = 0.0;
    /// 热补偿系数 C = (R_38C - R_8C) / 30（COSC 门禁：|C| <= 0.60 s/day/°C）
    double thermalCoefficientC = 0.0;
    /// 恢复差 R = Day15 - Mean(Day1, Day2)（COSC 门禁：|R| <= 5.0 s/day）
    double rateResumptionR = 0.0;
    /// 是否全部通过 ISO 3159 Category 1 机械腕表天文台门禁
    bool passesIso3159Chronometer = false;
};

/// 【职责说明】：执行高阶钟表擒纵 RK4 极限环积分、Airy 等时性定理求解、宝玑游丝重心积分、贝塞尔方位误差及齿轮啮合摩擦学的核心物理求解器。
/// 【设计模式】：无状态纯函数物理策略引擎（Stateless Metrological Physics Solver）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时无堆分配铁律，所有数值积分完全在栈上确定性收敛。
class HorologyEscapementMechanics {
public:
    /// 计算一阶第一类贝塞尔函数 J1(x)，用于精确求解垂直方位摆轮重力不平衡日差零点（约 219.54°）
    static double besselJ1(double x) noexcept;

    /// 计算零阶第一类贝塞尔函数 J0(x)，用于大摆幅非线性单摆与游丝高阶频移修正
    static double besselJ0(double x) noexcept;

    /// 基于 Airy (1826) 相位摄动积分求解不同擒纵机构在解锁与脉冲区间的瞬时日差贡献（s/day）
    static double computeAiryIsochronismRateSecPerDay(
        EscapementTopologyKind topology,
        double steadyAmplitudeRad,
        const HairspringBalanceConfig& config
    ) noexcept;

    /// 基于 Grossmann & Lossier 游丝外端重心偏移理论求解平游丝/宝玑上绕游丝在给定摆幅下的日差（s/day）
    static double computeHairspringTerminalRateSecPerDay(
        double steadyAmplitudeRad,
        const HairspringBalanceConfig& config
    ) noexcept;

    /// 求解垂直立放方位下摆轮静不平衡偏心矩通过 J1(theta_0)/theta_0 引起的重力方位日差（s/day）
    static double computePoisePositionalRateSecPerDay(
        double steadyAmplitudeRad,
        const HairspringBalanceConfig& config
    ) noexcept;

    /// 采用四阶 Runge-Kutta (RK4) 积分推进擒纵-摆轮-游丝耦合微分方程直至极限环收敛，生成 64 点相图与计量报告
    static EscapementChronometryReport solveEscapementLimitCycle(
        EscapementTopologyKind topology,
        const HairspringBalanceConfig& config,
        double palletAsymmetryRatio = 0.015
    ) noexcept;

    /// 生成宝玑 Phillips 外端曲线螺旋线的归一化二维平面坐标（128 个采样点，供计量画布直接绘制）
    static void generatePhillipsOvercoilSpiral(
        double activeCoils,
        double phillipsCompliance,
        double instantaneousDeflectionRad,
        std::array<double, 128>& outX,
        std::array<double, 128>& outY
    ) noexcept;

    /// 对比钟表外摆线齿廓（EP Epicycloid / Hypocycloid）与标准 20° 渐开线齿廓在给定轮齿数与摩擦系数下的效率与纹波
    static GearToothTribologyReport analyzeGearToothTribology(
        int wheelTeeth,
        int pinionLeaves,
        double coulombFrictionMu = 0.11,
        double involutePressureAngleDeg = 20.0
    ) noexcept;

    /// 执行完整 ISO 3159 COSC 六方位 × 三温度（8°C, 23°C, 38°C）15 日天文台认证模拟测试
    static Iso3159CoscCertificate simulateIso3159CoscTrial(
        EscapementTopologyKind topology,
        const HairspringBalanceConfig& baselineConfig
    ) noexcept;
};

} // namespace kinematics
} // namespace polybox
