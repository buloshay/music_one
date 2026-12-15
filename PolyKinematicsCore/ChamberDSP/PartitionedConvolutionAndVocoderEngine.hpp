#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace chamber {

/// 【职责说明】：汇总零延迟直接头加均匀分区重叠保留频域延迟线（FDL）卷积混响与天鹅绒噪声（Velvet Noise）双耳互相关度 IACC 的诊断报告。
/// 【设计模式】：分区卷积与空间相关性审计值对象（Partitioned Convolution & IACC Report）。
/// 【设计原则】：遵循单一职责原则（SRP），定量验证零样本算法群延迟（0 samples）与时域参考直接卷积的数值一致性误差（< -100 dB）。
struct PartitionedConvolutionReport {
    /// 算法引入的前向缓冲延迟（样本数，零延迟直接头设计恒等于 0）
    int algorithmicLatencySamples = 0;
    /// 与精确时域直接线性卷积对比的归一化均方根重构误差（dB，目标 <= -90 dB）
    double reconstructionErrorVsDirectDb = -120.0;
    /// 早期（0..80 ms）双耳互相关系数峰值 IACC_E3（0..1，越低代表越宽广的音乐厅空间感，典型金色大厅约 0.32..0.48）
    double earlyInterauralCrossCorrelationIacc = 1.0;
    /// 天鹅绒稀疏脉冲序列的平均非零脉冲密度（impulses/sec）
    double velvetPulseDensityPerSec = 0.0;
    /// 卷积处理后的 128 帧左声道输出样本
    std::array<float, 128> convolvedLeftPreview{};
    /// 卷积处理后的 128 帧右声道输出样本
    std::array<float, 128> convolvedRightPreview{};
};

/// 【职责说明】：汇总 4x-COLA 根号汉宁窗（sqrt-Hann）相位锁定声码器频谱冻结（Spectral Crystal Freeze）与希尔伯特 Bode 移频器的指标报告。
/// 【设计模式】：相位声码器与解析移频遥测对象（Phase Vocoder & Bode Shifter Report）。
/// 【设计原则】：遵循开闭原则（OCP），可定量验证恒定重叠相加（COLA）单位增益恒等重构精度及相位锁定（Identity Phase Locking）瞬态保持度。
struct PhaseVocoderAndBodeReport {
    /// 4x 重叠根号汉宁分析-合成窗往返 COLA 恒等重构最大幅度误差（dB，目标 < 1e-5 dB）
    double colaUnityReconstructionErrorDb = 0.0;
    /// 频谱水晶冻结态下的频域稳态能量守恒比（理想约 1.0）
    double spectralFreezeEnergyRetention = 1.0;
    /// Bode 希尔伯特解析单边带移频后的实测主峰值频率（Hz，理论等于 f_in + shiftHz）
    double bodeShiftedPeakFrequencyHz = 0.0;
    /// 镜像负边带抑制比（Sideband Rejection dB，验证四级正交全通希尔伯特网络的正交精度）
    double unwantedSidebandRejectionDb = 0.0;
    /// 128 帧相位锁定频谱冻结加微移频合成输出预览
    std::array<float, 128> processedPreviewSamples{};
};

/// 【职责说明】：实现零延迟 64 抽头时域头 + 多分区重叠保留频域卷积、参数化天鹅绒噪声双耳 IR 综合及 4x-COLA 相位锁定声码器与 Bode 解析移频的 C++17 核心引擎。
/// 【设计模式】：零分配混合时频卷积与相位声码处理引擎（Hybrid Time-Frequency Convolution & Vocoder Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与音频线程零堆分配铁律，所有 FFT 分区与全通移相器均完全驻留于定长栈结构。
class PartitionedConvolutionAndVocoderEngine {
public:
    /// 生成立体声指数衰减天鹅绒稀疏脉冲响应（Velvet-Noise IR），评估早期 IACC_E3，并验证零延迟分区重叠保留卷积对精确直接卷积的重构误差
    static PartitionedConvolutionReport synthesizeVelvetIrAndAuditPartitionedConvolution(
        const float* dryInputMono,
        size_t inputFrames,
        double targetRt60Seconds,
        double stereoDecorrelationAmount, // 0.0 = 完全单声道同相，1.0 = 独立正交天鹅绒双耳退相关
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 运行 256 点 4x-COLA 根号汉宁 STFT 峰值区域相位锁定频谱冻结（Laroche & Dolson 1999）及 8 极点椭圆全通希尔伯特 Bode 单边带移频器
    static PhaseVocoderAndBodeReport runPhaseLockedVocoderAndBodeShifter(
        const float* inputSamples,
        size_t frameCount,
        bool engageSpectralCrystalFreeze,
        double bodeFrequencyShiftHz,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace chamber
} // namespace polybox
