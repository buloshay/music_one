#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace luthiery {

/// 【职责说明】：承载 16 弦共鸣琴马耦合波导（Weinreich 双斜率余音与西塔琴 Taraf 共振弦簇）的能量转移与色散遥测报告。
/// 【设计模式】：多弦耦合声导纳计量值对象（Sympathetic Bridge Coupling Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量分离主拨奏弦双斜率衰减与未拨奏泛音共振弦群的感应能量。
struct SympatheticStringBridgeReport {
    /// 主拨奏弦前 40 ms 快速初始衰减斜率（Prompt Decay Rate, dB/s）
    double promptDecaySlopeDbPerSec = 0.0;
    /// 耦合反相本征态主导的慢速长余音衰减斜率（Aftersound Decay Rate, dB/s；Weinreich 双斜率比 > 2.0）
    double aftersoundDecaySlopeDbPerSec = 0.0;
    /// 未直接拨奏的 15 根共鸣弦经柔性琴马吸收并再辐射的峰值能量占比（0..1）
    double sympatheticEnergyTransferRatio = 0.0;
    /// 抛物线 Jawari 掠射琴马碰撞激发的高频泛音质心抬升量（Hz）
    double jawariCentroidBoostHz = 0.0;
    /// 16 根弦（第 0 根为主拨弦，第 1..15 根为微音律泛音共鸣弦）各自的感应均方根振幅分布
    std::array<double, 16> perStringSympatheticRms{};
    /// 128 点琴马横向合力辐射输出立体声左/右交错预览样本（64 立体声帧）
    std::array<float, 128> bridgeStereoPreview128{};
};

/// 【职责说明】：描述 12 阶非线性自参量内共振钹片/铜钵（1:2 与三波耦合能量级联）瞬态高频闪烁演化报告。
/// 【设计模式】：非线性壳体波湍流级联遥测对象（Modal Cymbal Energy Cascade Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），追踪击打瞬间低频主模态向高频非谐簇的自发级联时间常数与频谱质心跃迁。
struct CymbalModalCascadeReport {
    /// 击打后前 8 ms 初始低频弯曲频谱质心（Hz）
    double initialStrikeCentroidHz = 0.0;
    /// 经二次/三次几何大挠度耦合级联成熟后的峰值高频闪烁频谱质心（Hz）
    double bloomPeakCentroidHz = 0.0;
    /// 高频闪烁能量达到峰值所需的级联爬升延迟时间（毫秒 ms）
    double cascadeRiseTimeMs = 0.0;
    /// 总机械能在无阻尼极限下的辛积分相对漂移百分比（验证数值稳定性，< 0.5%）
    double symplecticEnergyDriftPercent = 0.0;
    /// 12 阶壳体非谐模态在级联成熟期的归一化能量分布（0..1）
    std::array<double, 12> matureModalEnergies12{};
    /// 128 点非线性钹片辐射声压归一化波形
    std::array<float, 128> cymbalWaveform128{};
};

/// 【职责说明】：实现 16 弦全通色散波导柔性琴马导纳矩阵耦合（Weinreich 双斜率与 Jawari 掠射）及 12 阶非线性钹片波湍流级联的 C++17 引擎。
/// 【设计模式】：零分配多体耦合弦器与薄壳合成器（Zero-Allocation Sympathetic & Nonlinear Shell Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与无锁实时安全规范，全部波导环与模态状态均采用固定栈内存布局。
class SympatheticHarpAndCymbalCouplingEngine {
public:
    /// 模拟 16 根带 Thiran 全通刚度色散与可选 Jawari 抛物线限幅琴马的数字波导弦通过有限机械导纳琴马发生的共振耦合
    static SympatheticStringBridgeReport simulate16StringSympatheticBridge(
        double primaryFundamentalHz,
        double bridgeComplianceNormalized,
        double jawariCurvatureAmount,
        double stringInharmonicityB = 0.00045,
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 采用辛 Störmer-Verlet 积分求解 12 阶几何非线性三波耦合钹片/铜钵模态方程，量化低频向高频闪烁的波湍流级联
    static CymbalModalCascadeReport simulate12ModeCymbalCascade(
        double fundamentalShellHz,
        double strikeImpulseNewtons,
        double nonlinearCouplingStrength,
        double internalDampingLoss = 0.0004,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace luthiery
} // namespace polybox
