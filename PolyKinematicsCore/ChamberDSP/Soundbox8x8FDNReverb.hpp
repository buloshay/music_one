#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/IAcousticModule.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：基于 8 条互质环形延迟线与归一化 8x8 Walsh-Hadamard 正交酉散射矩阵构建的物理共鸣箱混响引擎。
/// 【设计模式】：正交反馈延迟网络策略（8x8 Unitary Feedback Delay Network）。
/// 【设计原则】：遵循单一职责原则（SRP）与无损无源稳定性定理（||H||_2 == 1），静态占用仅 192 KB，在极端满反馈下绝对无发散。
class Soundbox8x8FDNReverb final : public IAcousticModule {
public:
    /// 每条延迟线静态预分配的最大采样容量（2 的幂 4096 帧，8 条线共 128 KB，完美覆盖 96kHz 下最深水琴窟石室主反射）
    static constexpr size_t kDelayBufferCapacity = 4096u;
    static constexpr size_t kDelayBufferMask     = kDelayBufferCapacity - 1u;

    /// 【业务意图】：构造 8x8 正交延迟网络共鸣箱并清零全部延迟环形池与阻尼状态。
    /// 【边界条件】：零堆分配，编译期保证容量为 2 的整数次幂。
    /// 【副作用说明】：初始化 8 路互质延迟长度与平滑器。
    Soundbox8x8FDNReverb() noexcept;
    ~Soundbox8x8FDNReverb() override = default;

    void prepare(float sampleRate, uint32_t maxFramesPerSlice) noexcept override;
    void reset() noexcept override;
    void renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept override;

    /// 【业务意图】：设置共鸣箱几何尺寸 [0.05, 1.0]（怀表铜壳 -> 胡桃木音箱 -> 石窟水琴窟）与干湿等功率混合比 [0.0, 1.0]。
    /// 【边界条件】：wetMix == 0.0 时保持采样级纯干声直通。
    /// 【副作用说明】：重算 8 条互质抽头延迟样本数、反馈衰减增益与木/石高频吸收极点。
    void setChamberSizeAndWetMix(float chamberSize, float wetMix) noexcept;

    /// 【业务意图】：显式覆写共鸣箱壁面木质/石材/毛毡高频阻尼吸收系数（传入负值恢复随箱体尺寸自动耦合）。
    /// 【边界条件】：有效覆写区间 `[0.04, 0.82]`，零动态内存分配。
    /// 【副作用说明】：实时更新 8 条反馈延迟环路的一阶低通极点与壁面吸声损耗因子。
    void setWallHighFreqDampingOverride(float customDampingCoeff) noexcept;

    /// 【业务意图】：在独立副本上离线采集单样本单位冲激下的脉冲响应包络（降采样为 numBins 个均方能量块，供 Schroeder RT60 谱仪计算）。
    /// 【边界条件】：numBins 限制在 [32, 512]，durationSeconds 限制在 [0.25, 12.0] 秒。
    /// 【副作用说明】：纯无状态离线冲激测量，不污染实时引擎延迟线。
    static void captureEnergyDecayHistogram(
        float sampleRate,
        float chamberSize,
        float durationSeconds,
        float* outEnergyBins,
        uint32_t numBins
    ) noexcept;

    /// 【业务意图】：在指定腔体容积与显式木质/石材高频阻尼系数下离线采集脉冲响应均方能量直方图。
    /// 【边界条件】：customDampingCoeff 传负值时使用尺寸默认阻尼；durationSeconds 支持最长 12.0 秒消除长尾积分截断误差。
    /// 【副作用说明】：纯离线副本测量。
    static void captureDampedEnergyDecayHistogram(
        float sampleRate,
        float chamberSize,
        float customDampingCoeff,
        float durationSeconds,
        float* outEnergyBins,
        uint32_t numBins
    ) noexcept;

    /// 【业务意图】：按 ISO 3382 滑动短窗直接测量 8x8 FDN 真实立体声脉冲响应跌落至听感尾音阈值（T30 外推 -60 dB）的实际秒数。
    /// 【边界条件】：用于与 Schroeder 反向积分 RT60 交叉校验误差 `< 8%`。
    /// 【副作用说明】：纯栈上离线冲激仿真，不触碰实时引擎状态。
    static float measureDirectAudibleImpulseTailRt60(
        float sampleRate,
        float chamberSize,
        float customDampingCoeff
    ) noexcept;

private:
    void updateDelayTargetsAndFeedback() noexcept;
    static void applyNormalizedHadamard8(std::array<float, 8>& v) noexcept;

    float sampleRate_{PolyEngineConstants::kDefaultSampleRate};
    float chamberSize_{0.52f};
    float wetMix_{0.32f};
    float customWallDampingOverride_{-1.0f};
    float feedbackGain_{0.82f};
    float dampingLPFCoeff_{0.30f};
    uint32_t writeCursor_{0u};

    OnePoleParameterSmoother wetMixSmoother_{0.32f};
    std::array<float, PolyEngineConstants::kFdnDelayLines> targetDelaySamples_{};
    std::array<float, PolyEngineConstants::kFdnDelayLines> lowpassStates_{};
    std::array<std::array<float, kDelayBufferCapacity>, PolyEngineConstants::kFdnDelayLines> delayLines_{};
};

} // namespace polybox::engine
