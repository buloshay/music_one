#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace luthiery {

/// 【职责说明】：标识二维正交各向异性 Kirchhoff-Love 薄板的四类物理边界支撑条件枚举。
/// 【设计模式】：边界算子选择器枚举（Plate Boundary Stencil Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），使四阶双调和差分算子可按简支、固支、自由或点支撑钟磬切换边界条件。
enum class PlateBoundaryCondition : uint8_t {
    SimplySupportedHinged = 0,
    ClampedRigidRim       = 1,
    FreeFloatingSoundboard = 2,
    CenterBossCymbalMount = 3
};

/// 【职责说明】：封装二维正交各向异性薄板（云杉音板、青铜磬板、熔融石英板）的本构弹性与频变阻尼参数。
/// 【设计模式】：连续介质材料参数值对象（Orthotropic Plate Parameter DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式区分顺纹 Ex 与横纹 Ey 弹性模量以忠实还原木材各向异性波速。
struct OrthotropicPlateConfig {
    /// 板长 Lx（米，典型 0.18 .. 0.85 m）
    double lengthXMeters = 0.42;
    /// 板宽 Ly（米，典型 0.14 .. 0.65 m）
    double lengthYMeters = 0.28;
    /// 板厚 h（米，典型 0.0022 .. 0.012 m）
    double thicknessMeters = 0.0032;
    /// 体密度 rho（kg/m^3，欧洲云杉约 415，钟青铜约 8650）
    double densityKgPerM3 = 415.0;
    /// 顺纹杨氏模量 Ex（Pa，欧洲云杉约 1.35e10 Pa）
    double youngsModulusXPa = 1.35e10;
    /// 横纹杨氏模量 Ey（Pa，欧洲云杉约 9.2e8 Pa）
    double youngsModulusYPa = 9.2e8;
    /// 平面剪切模量 Gxy（Pa）
    double shearModulusXYPa = 8.4e8;
    /// 主泊松比 nu_xy
    double poissonRatioXY = 0.37;
    /// 低频粘滞阻尼系数 sigma0（1/s）
    double airViscousDampingPerSec = 1.85;
    /// 高频热弹性色散阻尼系数 sigma1（m^2/s）
    double thermoelasticBiharmonicDamping = 0.0038;
    /// 边界支撑条件
    PlateBoundaryCondition boundaryCondition = PlateBoundaryCondition::SimplySupportedHinged;
};

/// 【职责说明】：汇总二维 Kirchhoff-Love 薄板 FDTD 波场快照、CFL 数值稳定性裕度与拾音点脉冲响应的分析结果。
/// 【设计模式】：时域波场与脉冲遥测值对象（2D FDTD Wavefield Snapshot）。
/// 【设计原则】：遵循接口隔离原则（ISP），提供定长 16×16 归一化位移场与 128 点音频脉冲供 SwiftUI Canvas 直接绘制。
struct KirchhoffFdtdSnapshot {
    /// 顺纹弯曲抗弯刚度 Dx（N·m）
    double flexuralRigidityDx = 0.0;
    /// 横纹弯曲抗弯刚度 Dy（N·m）
    double flexuralRigidityDy = 0.0;
    /// Courant-Friedrichs-Lewy 双调和稳定性无量纲参数 mu_cfl（必须 <= 0.25）
    double cflStabilityNumber = 0.0;
    /// 自动选取的安全子步采样频率（Hz）
    double effectiveInternalSampleRateHz = 48000.0;
    /// 解析估算首阶基频 f_(1,1)（Hz）
    double analyticalFundamentalHz = 0.0;
    /// 波场总机械动能加弯曲应变能（焦耳 J）
    double totalStrainAndKineticEnergyJ = 0.0;
    /// 16×16 空间网格归一化横向位移热力矩阵（[-1.0, +1.0]）
    std::array<double, 256> normalizedDisplacementGrid{};
    /// 拾音探针位置记录的 128 点归一化速度脉冲波形
    std::array<float, 128> pickupVelocityWaveform{};
};

/// 【职责说明】：描述定音鼓圆形薄膜与封闭铜釜空气腔（Kettle Helmholtz-Bessel Coupling）耦合声学的模态频移报告。
/// 【设计模式】：声固耦合模态分析结果对象（Timpani Membrane-Kettle Coupling Report）。
/// 【设计原则】：遵循单一职责原则（SRP），定量揭示轴对称 (0,1) 膜模态被釜腔空气刚度大幅推高、非轴对称 (1,1)..(5,1) 逼近 1 : 1.5 : 2 : 2.5 : 3 谐波列的物理机制。
struct TimpaniKettleModalReport {
    /// 无釜腔真空薄膜首阶轴对称模态 (0,1) 频率（Hz）
    double vacuumMode01Hz = 0.0;
    /// 耦合封闭铜釜空气刚度并计入外部辐射附加空气质量后的 (0,1) 频率（Hz）
    double kettleCoupledMode01Hz = 0.0;
    /// 决定定音鼓主观音高的主振模态 (1,1) 频率（Hz）
    double principalPitchMode11Hz = 0.0;
    /// 前 8 阶定音鼓实测耦合模态频率（(0,1), (1,1), (2,1), (0,2), (3,1), (1,2), (4,1), (5,1)）
    std::array<double, 8> coupledModalFrequenciesHz{};
    /// 前 8 阶相对于主音 (1,1) 的实测频率比（理想交响定音鼓 (1,1):(2,1):(3,1):(4,1):(5,1) 逼近 1.00 : 1.50 : 1.98 : 2.44 : 2.90）
    std::array<double, 8> harmonicRatiosToMode11{};
    /// 辐射效率修正后的前 8 阶模态 RT60 衰减时间（秒 s）
    std::array<double, 8> radiationDampedRt60Sec{};
    /// (2,1) 与 (1,1) 之间的纯五度协和度偏差（音分 cents，距离 701.955 cents 的偏差）
    double fifthIntervalDeviationCents = 0.0;
};

/// 【职责说明】：描述冯·卡门（Föppl-von Kármán）几何大挠度非线性铜锣/钹（Tam-Tam / Opera Gong）能量级联与音高滑移报告。
/// 【设计模式】：非线性波湍流与音高滑移快照（Nonlinear Gong Wave-Turbulence Report）。
/// 【设计原则】：遵循单一职责原则（SRP），同时捕捉中国京剧虎音锣（向下滑音）或小锣（向上滑音）的曲率拱高立方/二次刚度耦合特征。
struct NonlinearGongCascadeReport {
    /// 小振幅线性基频 f0（Hz）
    double smallAmplitudeFundamentalHz = 0.0;
    /// 强击瞬时峰值瞬态基频 f_peak（Hz，拱壳浅曲率竞争决定向上或向下滑移）
    double peakAmplitudeFundamentalHz = 0.0;
    /// 击打初瞬至稳态余振的总音高滑移量（音分 cents，正值为上滑小锣，负值为下滑奉锣/大锣）
    double pitchGlideSpanCents = 0.0;
    /// 高频波湍流（Wave Turbulence Shimmer）谱质心爬升峰值频率（Hz）
    double peakSpectralCentroidHz = 0.0;
    /// 波湍流高频能量涌现延迟时间（毫秒 ms，典型大铜锣约 140..420 ms "bloom" 绽放延迟）
    double shimmerBloomDelayMs = 0.0;
    /// 32 帧时间演化的归一化高频波湍流能量包络
    std::array<double, 32> turbulenceBloomEnvelope{};
    /// 128 点合成非线性铜锣瞬态音频样本
    std::array<float, 128> synthesizedPreviewSamples{};
};

/// 【职责说明】：实现二维正交各向异性 Kirchhoff-Love 薄板 Störmer-Verlet FDTD 求解、定音鼓釜腔空气耦合贝塞尔模态求解与冯·卡门非线性铜锣波湍流级联的 C++17 核心声学引擎。
/// 【设计模式】：连续介质力学有限差分与模态摄动引擎（Continuum FDTD & Perturbation Solver）。
/// 【设计原则】：遵循单一职责原则（SRP）与 CFL 绝对稳定性守卫原则，严禁任何发散或动态堆内存分配。
class KirchhoffPlateAndTimpaniFdtdSolver {
public:
    /// 在 16×16 内点网格上运行满足 CFL 条件的四阶正交各向异性薄板显式时间步进，输出波场快照与拾音点脉冲
    static KirchhoffFdtdSnapshot simulateOrthotropicPlateImpulse(
        const OrthotropicPlateConfig& config,
        double strikeNormX,
        double strikeNormY,
        double pickupNormX,
        double pickupNormY,
        double strikeVelocityMetersPerSec = 1.8,
        int simulationAudioFrames = 128
    ) noexcept;

    /// 求解张紧迈拉/小牛皮圆形鼓膜与半球/抛物面铜釜空气腔（体积 V_kettle）及外部空气辐射质量的耦合本征频谱
    static TimpaniKettleModalReport solveTimpaniAirKettleCoupling(
        double membraneRadiusMeters,
        double membraneTensionNPerM,
        double membraneAreaDensityKgPerM2,
        double kettleVolumeCubicMeters,
        double atmosphericTempCelsius = 21.0
    ) noexcept;

    /// 基于 Föppl-von Kármán 浅球壳曲率恢复力（二次软化 + 三次硬化）及三波共振能量级联求解铜锣音高滑移与高频绽放
    static NonlinearGongCascadeReport simulateVonKarmanGongCascade(
        double linearFundamentalHz,
        double domeArchCurvatureDepthMm,
        double plateThicknessMm,
        double strikeImpulseNewtons,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace luthiery
} // namespace polybox
