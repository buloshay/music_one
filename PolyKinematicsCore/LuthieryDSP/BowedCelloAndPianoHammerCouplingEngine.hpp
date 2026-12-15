#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace luthiery {

/// 【职责说明】：承载非线性 Hunt-Crossley 钢琴毡槌击弦耦合色散刚性弦与双工共鸣段（Duplex Scale）的物理接触与频谱报告。
/// 【设计模式】：击弦接触力学计量值对象（Hunt-Crossley Piano Hammer Contact DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量输出峰值接触力、接触时长、多次反弹次数、高频亮度滚降斜率与 64 点锤弦接触力时域波形。
struct PianoHammerContactReport {
    /// 峰值毡槌接触力 F_peak（牛顿 N）
    double peakContactForceNewtons = 0.0;
    /// 毡槌与琴弦保持非零压缩接触的总时长（毫秒 ms）
    double contactDurationMs = 0.0;
    /// 击弦过程中发生毡槌二次/多次微反弹（Multiple Rebound）的次数
    int32_t multipleReboundCount = 0;
    /// 毡槌滞回阻尼消耗的能量占初始动能的百分比（%）
    double feltHysteresisLossPercent = 0.0;
    /// 考虑刚性系数 B 后的第 8 泛音拉伸音分偏移（cents）
    double eighthPartialStretchCents = 0.0;
    /// 前桥双工泛音段（Duplex Scale Aliquot）在高频区贡献的能量增益（dB）
    double duplexAliquotBrillianceDb = 0.0;
    /// 64 点归一化锤弦接触力时域曲线（用于天文台波形示波器）
    std::array<float, 64> contactForceCurve64{};
};

/// 【职责说明】：描述 3 自由度大提琴琴马—面板—f 孔亥姆霍兹空气腔耦合声导纳模型与狼音（Wolf Note）双峰拍频诊断报告。
/// 【设计模式】：弓弦共鸣箱耦合导纳报告对象（Cello Bridge-Body Admittance & Wolf Note DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），精确量化琴马 Hill 侧翼高频共振（~2.4 kHz）与 B1+ 面板模态诱发的狼音最小失稳弓压。
struct CelloBridgeAndWolfReport {
    /// 亥姆霍兹 f 孔空气共振峰 A0 频率（Hz，大提琴典型 ~65 Hz）
    double helmholtzAirModeA0Hz = 0.0;
    /// 主木板弯曲模态 B1- 与 B1+ 耦合峰值频率（Hz，大提琴典型 ~125 Hz / ~175 Hz）
    double bodyModeB1MinusHz = 0.0;
    /// 主木板强辐射模态 B1+ 峰值频率（Hz）
    double bodyModeB1PlusHz = 0.0;
    /// 琴马面内摇摆共振峰（Bridge Hill Frequency, Hz，典型 2200..2800 Hz）
    double bridgeHillFrequencyHz = 0.0;
    /// 当演奏基频逼近 B1+ 模态时由本征态排斥产生的狼音拍频（Hz）
    double wolfNoteBeatFrequencyHz = 0.0;
    /// 抑制狼音所需的最小弓压下限（牛顿 N，低于此值进入狼音周期倍增颤抖）
    double wolfSuppressionMinBowForceN = 0.0;
    /// 50 Hz .. 4500 Hz 对数分布的 64 点琴马横向导纳幅频响应曲线（dB re 1 s/kg）
    std::array<double, 64> bridgeAdmittanceCurve64Db{};
};

/// 【职责说明】：实现非线性 Hunt-Crossley 钢琴毡槌—刚性弦耦合求解器与 3-DOF 大提琴琴马声导纳/狼音分析引擎。
/// 【设计模式】：零堆分配弦乐接触力学与声导纳求解器（Zero-Allocation Piano Hammer & Cello Body Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与音频线程无锁确定性规范，全部状态变量均在栈空间求解。
class BowedCelloAndPianoHammerCouplingEngine {
public:
    /// 采用辛二阶 Verlet 积分耦合非线性 Hunt-Crossley 滞回毡槌与 12 阶色散刚性钢琴弦，输出接触力与双工共鸣指标
    static PianoHammerContactReport simulateHuntCrossleyPianoHammer(
        double fundamentalHz,
        double hammerVelocityMps,
        double hammerMassGrams,
        double feltStiffnessK,
        double feltExponentP,
        double strikePositionRatio = 0.125,
        double stringInharmonicityB = 0.00035,
        double sampleRateHz = 96000.0
    ) noexcept;

    /// 求解 3 自由度大提琴琴马—面板—f 孔亥姆霍兹腔耦合机械导纳谱并评估给定演奏基频处的狼音拍频与抑狼弓压
    static CelloBridgeAndWolfReport analyzeCelloBridgeAdmittanceAndWolf(
        double playedFundamentalHz,
        double topPlateMassGrams,
        double helmholtzA0Hz,
        double bodyB1PlusHz,
        double bridgeHillHz,
        double wolfSuppressorDamping = 0.035
    ) noexcept;
};

} // namespace luthiery
} // namespace polybox
