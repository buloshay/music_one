#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace kinematics {

/// 【职责说明】：承载 Stern-Brocot 连分数逼近与双级复合轮齿分解得到的精确钟表齿轮组蓝图。
/// 【设计模式】：不可变机械轮系解算结果值对象（Compound Gear Train Synthesis DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式输出主从动轮齿数、实际有理传动比与相对 ppm 误差。
struct CompoundGearTrainBlueprint {
    /// 目标无理数或高精度传动比（例如朔望月 29.530588853 或无理律动比 pi/e）
    double targetRatio = 1.0;
    /// Stern-Brocot 最优有理逼近分子 P
    int64_t rationalNumeratorP = 1;
    /// Stern-Brocot 最优有理逼近分母 Q
    int64_t rationalDenominatorQ = 1;
    /// 第一级主动大轮齿数 Z1（限制在可车削物理区间 12..240）
    int stage1WheelTeeth = 24;
    /// 第一级从动小钢轮翼数 z1（限制在 6..120）
    int stage1PinionLeaves = 24;
    /// 第二级同轴主动大轮齿数 Z2（单级即可精确表达时 Z2 == z2 == 1）
    int stage2WheelTeeth = 1;
    /// 第二级从动小钢轮翼数 z2
    int stage2PinionLeaves = 1;
    /// 复合轮系实际实现的精确传动比 (Z1 * Z2) / (z1 * z2)
    double realizedRatio = 1.0;
    /// 相对误差（百万分率 ppm）
    double relativeErrorPpm = 0.0;
    /// 连分数展开深度步数
    int continuedFractionDepth = 0;
};

/// 【职责说明】：描述周转行星差速轮系（Willis 方程）与安提基特拉 64:64 偏心销槽月球不等速机构的瞬时运动学快照。
/// 【设计模式】：多端口机械差速遥测值对象（Epicyclic & Pin-Slot Kinematics Snapshot）。
/// 【设计原则】：遵循接口隔离原则（ISP），同时输出行星架差速角速度与近地点/远地点角速度调制包络。
struct EpicyclicAndAntikytheraSnapshot {
    /// 太阳轮角速度（rad/s）
    double sunOmegaRadPerSec = 0.0;
    /// 内齿圈角速度（rad/s）
    double ringOmegaRadPerSec = 0.0;
    /// Willis 方程解出的行星架输出角速度（rad/s）
    double carrierOmegaRadPerSec = 0.0;
    /// 行星自转轮相对行星架的局部角速度（rad/s）
    double planetLocalOmegaRadPerSec = 0.0;
    /// 安提基特拉 k1/k2 偏心销槽机构在 360° 轨道相位上的 64 点归一化角速度曲线
    std::array<double, 64> antikytheraVelocityProfile{};
    /// 近地点峰值角速度与远地点谷值角速度之比（真实月球约 1.246）
    double apsidalVelocityRatio = 1.0;
};

/// 【职责说明】：描述拉格朗日双摆在相空间中的单帧状态点。
/// 【设计模式】：相空间采样点 POD 结构（Double Pendulum Trajectory Point）。
/// 【设计原则】：遵循单一职责原则（SRP），零虚表零堆分配。
struct DoublePendulumPhasePoint {
    /// 内摆臂相对铅垂线偏角 theta1（rad）
    double theta1Rad = 0.0;
    /// 外摆臂相对铅垂线偏角 theta2（rad）
    double theta2Rad = 0.0;
    /// 内摆臂角速度 omega1（rad/s）
    double omega1RadPerSec = 0.0;
    /// 外摆臂角速度 omega2（rad/s）
    double omega2RadPerSec = 0.0;
    /// 系统总机械能 H = T + V（J）
    double hamiltonianEnergyJ = 0.0;
};

/// 【职责说明】：汇总混沌双摆 Benettin 最大李雅普诺夫指数（MLE）与傅科摆纬度进动速率的动力学分析报告。
/// 【设计模式】：非线性混沌与科里奥利进动汇总对象（Chaos & Precession Report）。
/// 【设计原则】：遵循开闭原则（OCP），可定量判定系统处于周期规则态（lambda_max <= 0）还是指数发散混沌态（lambda_max > 0）。
struct ChaosAndFoucaultAnalysisReport {
    /// Benettin 正交重整化算法测得的最大李雅普诺夫指数 lambda_max（1/s）
    double maximalLyapunovExponentPerSec = 0.0;
    /// 李雅普诺夫可预测时间视界 T_predict = 1 / max(eps, lambda_max)（s）
    double predictabilityHorizonSeconds = 0.0;
    /// RK4 积分全程最大能量漂移百分比（验证辛稳定性，目标 < 0.05%）
    double energyConservationDriftPercent = 0.0;
    /// 当前地理纬度下傅科摆平面每小时顺时针进动角（deg/hour，北纬正值）
    double foucaultPrecessionDegPerHour = 0.0;
    /// 傅科摆完成一整周 360° 摆面进动所需的恒星小时数（hours）
    double foucaultFullPeriodHours = 0.0;
    /// 是否处于强混沌机制（lambda_max > 0.15 s^-1）
    bool isChaoticRegime = false;
    /// 64 点庞加莱截面或轨迹采样序列
    std::array<DoublePendulumPhasePoint, 64> trajectorySamples{};
};

/// 【职责说明】：提供 Stern-Brocot 复合齿轮组有理逼近综合、Willis 周转差速与安提基特拉偏心销槽月球变速、以及拉格朗日双摆混沌李雅普诺夫指数求解的 C++17 核心引擎。
/// 【设计模式】：无状态数学与刚体动力学工具引擎（Stateless Rigid-Body & Number-Theoretic Solver）。
/// 【设计原则】：遵循单一职责原则（SRP），所有搜索与微分积分均在固定上限循环内确定性终止。
class SternBrocotGearTrainAndChaosSolver {
public:
    /// 利用连分数与 Stern-Brocot 树受限因子搜索，将任意正实数目标比合成为两级可制造钟表齿轮齿数（齿数上限 maxWheelTeeth）
    static CompoundGearTrainBlueprint synthesizeCompoundGearTrain(
        double targetRatio,
        int minPinionLeaves = 7,
        int maxWheelTeeth = 180
    ) noexcept;

    /// 求解三端口周转行星齿轮差速器（Willis 基本方程）与公元前 100 年安提基特拉机械 k1/k2 偏心销槽变速轮曲线
    static EpicyclicAndAntikytheraSnapshot solveWillisAndAntikytheraMechanism(
        int sunTeeth,
        int ringInternalTeeth,
        double sunOmegaRadPerSec,
        double ringOmegaRadPerSec,
        double pinSlotEccentricityRatio = 0.1117
    ) noexcept;

    /// 采用精确拉格朗日方程 + 四阶 RK4 + Benettin 切空间扰动重整化法求解双摆轨迹、最大李雅普诺夫指数与傅科进动
    static ChaosAndFoucaultAnalysisReport analyzeDoublePendulumChaosAndFoucault(
        double mass1Kg,
        double mass2Kg,
        double length1Meters,
        double length2Meters,
        double initialTheta1Rad,
        double initialTheta2Rad,
        double latitudeDegrees = 46.2044 // 日内瓦天文台纬度 46.2044° N
    ) noexcept;
};

} // namespace kinematics
} // namespace polybox
