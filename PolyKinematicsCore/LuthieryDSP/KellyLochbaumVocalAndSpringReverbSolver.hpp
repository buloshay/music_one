#pragma once

#include <array>
#include <cstdint>

namespace polybox::luthiery {

/// 【职责说明】：汇总 16 段 Kelly-Lochbaum 声道格型滤波器、螺旋弹簧色散全通网络与 Koren 12AX7 三极管失真器在实时采样率下的综合声学指标。
/// 【设计模式】：C++17 无锁 POD 声学快照结构体（Plain-Old-Data DSP Summary）。
/// 【设计原则】：严格遵循零堆分配与固定尺寸数组原则，确保跨 Objective-C++ C-ABI 零拷贝安全传递。
struct VocalSpringAndTriodeDspSnapshot {
    /// 声道 16 段格型网络峰值输出幅值（归一化线性）
    double vocalTractPeakAmplitude = 0.0;
    /// 声道末级嘴唇辐射高通输出均方根能量（RMS）
    double vocalTractOutputRms = 0.0;
    /// 声道 15 级最大绝对反射系数（严格 < 0.995 证明无源稳定）
    double maxAbsReflectionCoeff = 0.0;
    /// 螺旋弹簧 6 级色散全通链脉冲峰值（归一化）
    double springDispersionPeak = 0.0;
    /// 螺旋弹簧混响 4 通道反馈槽尾音能量衰减比（dB）
    double springTankTailDecayDb = 0.0;
    /// Koren 12AX7 电子管级输出谐波饱和度（0..1）
    double triodeSaturationIndex = 0.0;
    /// 经过声道-弹簧-三极管串联链后的 16 点归一化瞬态包络
    std::array<double, 16> cascadeEnvelope16{};
};

/// 【职责说明】：实现 16 段一维 Kelly-Lochbaum 散射声道格型滤波器、6 级色散全通螺旋弹簧混响槽与 Koren 12AX7 三极管电子管饱和器的纯 C++17 实时内核。
/// 【设计模式】：无堆分配嵌入式 DSP 处理器（Lock-Free Real-Time DSP Kernel）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时音频线程无锁、零 `malloc` 铁律，所有反射系数与反馈增益均施加严格无源夹紧。
class KellyLochbaumVocalAndSpringReverbSolver final {
public:
    /// 默认构造函数，清零所有延迟线与散射状态寄存器
    KellyLochbaumVocalAndSpringReverbSolver() noexcept;

    /// 重置声道前向/后向行波缓冲及弹簧全通滤波器状态
    void reset() noexcept;

    /// 从 16 段声道截面积数组（cm^2）更新 15 级无源反射系数 k_i ∈ [-0.992, 0.992]
    void configureVocalTractAreas(const std::array<double, 16>& areaCm2) noexcept;

    /// 推进一步单样本声道 Kelly-Lochbaum 散射格型滤波并施加嘴唇辐射差分
    [[nodiscard]] double processVocalTractSample(double glottalSample) noexcept;

    /// 推进一步 6 级级联色散全通滤波器以模拟螺旋弹簧高频群延迟拉长啁啾
    [[nodiscard]] double processSpringDispersionSample(double inputSample, double allpassCoeff) noexcept;

    /// 以 Norman Koren 12AX7 三极管平滑非线性模型执行单样本暖音偶次谐波饱和
    [[nodiscard]] static double shapeKorenTriodeSample(double inputSample, double driveGain) noexcept;

    /// 运行 1024 样本确定性脉冲与声门激励基准，返回完整的实时声学快照
    [[nodiscard]] VocalSpringAndTriodeDspSnapshot evaluateCascadeBenchmark(
        int vowelPresetIndex,
        double springFeedback,
        double triodeDriveGain,
        double sampleRateHz
    ) noexcept;

private:
    std::array<double, 15> reflectionK_{};
    std::array<double, 16> forwardWave_{};
    std::array<double, 16> backwardWave_{};
    double prevLipSample_ = 0.0;

    std::array<double, 6> springApState_{};
    std::array<double, 64> springDelayRing_{};
    std::uint32_t springWriteIdx_ = 0;
};

}  // namespace polybox::luthiery
