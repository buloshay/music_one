#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace chamber {

/// 【职责说明】：汇总 1024 点 Blackman-Harris 高动态频谱分析、QIFFT 二次插值分音追踪、YIN 亚音分音高检测及 ITU-R BS.1770-4 响度计量的快照结构。
/// 【设计模式】：高精度声学频谱与广播响度报告值对象（Spectral & Loudness Metrology Report）。
/// 【设计原则】：遵循单一职责原则（SRP），为制琴调音与母带导出提供零分配高精度离线/准实时测量输出。
struct SpectralAndLoudnessReport {
    /// YIN 累积均值归一化差分加抛物线插值测得的基频（Hz，无周期信号时为 0）
    double yinEstimatedPitchHz = 0.0;
    /// YIN 非周期性误差度（0 = 纯周期谐波，1 = 白噪声）
    double yinAperiodicityRatio = 1.0;
    /// QIFFT 在 92dB 旁瓣抑制 Blackman-Harris 窗上插值提取的最强前 8 个分音峰值频率（Hz）
    std::array<double, 8> trackedPeakFrequenciesHz{};
    /// 最强前 8 个分音峰值幅度（dBFS）
    std::array<double, 8> trackedPeakMagnitudesDbfs{};
    /// 频谱质心频率（Spectral Centroid Hz）
    double spectralCentroidHz = 0.0;
    /// 频谱平坦度 Wiener 熵（0 = 纯正弦，1 = 平坦噪声）
    double spectralFlatnessWiener = 0.0;
    /// ITU-R BS.1770-4 K 加权积分响度（Integrated Loudness LUFS）
    double integratedLoudnessLufs = -70.0;
    /// 4 倍多相 FIR 过采样实测真实峰值电平（True-Peak dBTP）
    double truePeakDbtp = -96.0;
    /// 64 个对数倍频程频带（20 Hz .. 20 kHz）的显示幅度（dBFS）
    std::array<double, 64> logSpectrumBinsDbfs{};
};

/// 【职责说明】：承载 24 频带 × 16 时间切片的复 Morlet 连续小波变换（CWT）瞬态尺度图与薄板弯曲波色散先驱啁啾延迟报告。
/// 【设计模式】：时频小波瞬态分析快照（Complex Morlet Wavelet Scalogram DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），捕捉欧拉-伯努利梁与金属弹簧混响中高频群速度先于低频到达（c_g = 2*sqrt(omega)）的色散啁啾特征。
struct MorletWaveletScalogramReport {
    /// 24 个几何分布中心频率（80 Hz .. 12.8 kHz）
    std::array<double, 24> bandCenterFrequenciesHz{};
    /// 各频带瞬态包络峰值到达时间（毫秒 ms）
    std::array<double, 24> bandPeakArrivalTimeMs{};
    /// 高频（8 kHz）相对低频（160 Hz）的弯曲波色散先驱超前时间（毫秒 ms，色散板/弹簧为正值）
    double dispersivePrecursorLeadMs = 0.0;
    /// 24 频带 × 16 时间帧（展开为 384 元素行优先矩阵）的归一化小波模值（dB，[-60, 0]）
    std::array<double, 384> scalogramMagnitudeDb{};
};

/// 【职责说明】：描述全通相位补偿四频段 24dB/oct Linkwitz-Riley (LR4) 多段动态分频器与前瞻砖墙限幅器的母带传递特性报告。
/// 【设计模式】：母带分频与动态控制诊断值对象（LR4 Multiband Mastering Report）。
/// 【设计原则】：遵循开闭原则（OCP），可定量验证全频段平坦重构纹波（< 0.02 dB）与四个子频带的 RMS 压缩增益衰减量。
struct LinkwitzRileyMasteringReport {
    /// 三个分频节点频率（Hz，典型 140 Hz, 920 Hz, 4600 Hz）
    std::array<double, 3> crossoverFrequenciesHz = { 140.0, 920.0, 4600.0 };
    /// 全通相位对齐后四路单位增益相加在 20 Hz .. 20 kHz 上的最大幅度纹波（dB，严格验证 LR4 全通重构 < 0.02 dB）
    double flatSumMaxRippleDb = 0.0;
    /// 四个频段（Sub-Bass, Low-Mid, Presence, Air）的平均增益压缩衰减量（dB，负值表示压缩）
    std::array<double, 4> bandGainReductionDb{};
    /// 低频椭圆单声道化（Elliptical Bass Mono-Maker < 140 Hz）后的低频立体声相关系数（逼近 +1.0 防黑胶/俱乐部反相抵消）
    double subBassStereoCorrelation = 1.0;
    /// 限幅输出峰值裕度（dBFS，严格不越过 ceilingDbfs）
    double postLimiterPeakDbfs = -1.0;
    /// 64 点四段叠加总传递幅度响应（dB）
    std::array<double, 64> summedMagnitudeResponseDb{};
};

/// 【职责说明】：集成零分配基 2 Blackman-Harris FFT/QIFFT、YIN 音高追踪、复 Morlet 连续小波尺度图、四段全通补偿 LR4 分频母带与 ITU-R BS.1770-4 K 加权 LUFS/True-Peak 测量的 C++17 核心引擎。
/// 【设计模式】：无堆分配频谱计量与多段动态处理引擎（Stateless Spectral & Mastering DSP Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有 FFT 蝶形旋转与小波卷积均在确定性栈缓冲内完成。
class SpectralWaveletAndMasteringEngine {
public:
    /// 对输入单/双声道音频帧执行 1024 点 Blackman-Harris FFT、QIFFT 分音插值、YIN 亚音分基频估计与 ITU-R BS.1770-4 K 加权 LUFS + 4x True-Peak 分析
    static SpectralAndLoudnessReport analyzeSpectrumPitchAndItuLoudness(
        const float* leftSamples,
        const float* rightSamples,
        size_t frameCount,
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 对瞬态敲击信号执行 24 频带 × 16 时间切片的解析复 Morlet 小波变换，测定弯曲波高频色散超前时间与时频瀑布图
    static MorletWaveletScalogramReport computeMorletTransientScalogram(
        const float* monoSamples,
        size_t frameCount,
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 验证并运行全通相位补偿四段 24dB/oct Linkwitz-Riley (LR4) 分频动态处理、低频单声道化与 32 样本前瞻砖墙限幅
    static LinkwitzRileyMasteringReport processAndAuditLr4MultibandStage(
        float* inOutLeft,
        float* inOutRight,
        size_t frameCount,
        double lowCrossHz = 140.0,
        double midCrossHz = 920.0,
        double highCrossHz = 4600.0,
        double ceilingDbfs = -0.3,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace chamber
} // namespace polybox
