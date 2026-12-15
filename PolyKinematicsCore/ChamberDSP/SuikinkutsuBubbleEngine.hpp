#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/IAcousticModule.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：描述单个水琴窟水滴气泡生命周期内早、中、晚三个短时傅里叶窗口（STFT）的主频测量结果。
/// 【设计模式】：声学物理验证值对象（Bubble Chirp STFT Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），供离线单测与水琴窟腔体剖面画布定量验证单调向上频率啁啾定律。
struct BubbleChirpVerificationReport {
    float initialMinnaertFreqHz{0.0f};
    float earlyWindowCentroidHz{0.0f};
    float midWindowCentroidHz{0.0f};
    float lateWindowCentroidHz{0.0f};
    float peakAmplitude{0.0f};
    bool isStrictlyMonotonicUpward{false};
};

/// 【职责说明】：模拟日本庭院信乐烧埋地陶瓮（水琴窟）中水滴坠落激发的 Minnaert 气泡空腔向上频率啁啾与亥姆霍兹瓮腔共鸣。
/// 【设计模式】：零分配复音流体声学激励池（Zero-Allocation Polyphonic Fluid-Bubble Synthesizer）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时无锁约束，12 复音气泡槽 + 3 阶瓮腔亥姆霍兹谐振器全部静态驻留内存（< 2 KB）。
class SuikinkutsuBubbleEngine final : public IAcousticModule {
public:
    /// 同时并发活跃的最大水滴气泡声部数量
    static constexpr size_t kMaxBubbleVoices = 12u;

    /// 【业务意图】：构造水琴窟气泡声学引擎并初始化确定性泊松水滴伪随机种子与陶瓮谐振极点。
    /// 【边界条件】：零动态堆分配。
    /// 【副作用说明】：初始化内部气泡池与陶瓮腔体滤波器。
    SuikinkutsuBubbleEngine() noexcept;
    ~SuikinkutsuBubbleEngine() override = default;

    void prepare(float sampleRate, uint32_t maxFramesPerSlice) noexcept override;
    void reset() noexcept override;
    void renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept override;

    /// 【业务意图】：更新水琴窟混入度 [0.0, 1.0]（同时调节泊松自然滴水速率与混入增益）与陶瓮空腔尺寸 [0.05, 1.0]。
    /// 【边界条件】：mix == 0.0 时完全静默直通，零额外 CPU 消耗。
    /// 【副作用说明】：更新滴水率阈值与陶瓮亥姆霍兹基频。
    void setBubbleMixAndJarSize(float bubbleMix, float jarCavitySize) noexcept;

    /// 【业务意图】：控制是否允许泊松自然水滴在静默待机或激活期间自动随机滴落。
    /// 【边界条件】：默认开启；在实时管线冷启动/复位后，由首次真实声学撞击或显式水滴指令激活，防止静音材质产生自发底噪。
    /// 【副作用说明】：更新内部 `autoDropsEnabled_` 开关状态。
    void setAutoDropsEnabled(bool enabled) noexcept;

    /// 【业务意图】：在主舞台刚体弹珠撞壁或用户手动点击水面时，确定性激发一颗指定等效半径（毫米）的水琴窟气泡。
    /// 【边界条件】：bubbleRadiusMm 钳位在 [1.35, 5.40] mm（对应 Minnaert 起始基频约 600Hz ~ 2415Hz）。
    /// 【副作用说明】：从 12 槽气泡池中分配空闲或最老槽位并注入瞬态水滴冲击。
    void triggerDropletBubble(float bubbleRadiusMm, float normalizedAmplitude, float stereoPan) noexcept;

    /// 【业务意图】：读取最近一帧气泡流体瞬态输出能量包络 [0.0, 1.0]（供 120Hz 视口与水琴窟剖面气泡动画驱动）。
    /// 【边界条件】：有限非负浮点数。
    /// 【副作用说明】：无。
    float latestBubbleEnergy() const noexcept { return latestBubbleEnergy_; }

    /// 【业务意图】：离线合成单颗水滴气泡完整生命周期（约 36ms）并在早/中/晚三段加窗 DFT 上定量检验向上频率啁啾特性。
    /// 【边界条件】：纯栈上静态缓冲计算，不影响当前实时引擎状态。
    /// 【副作用说明】：返回完整 `BubbleChirpVerificationReport`。
    static BubbleChirpVerificationReport verifySingleBubbleUpwardChirp(
        float sampleRate = 48000.0f,
        float bubbleRadiusMm = 2.85f
    ) noexcept;

private:
    struct BubbleVoice {
        bool isActive{false};
        float elapsedSec{0.0f};
        float durationSec{0.032f};
        float baseMinnaertHz{1140.0f};
        float chirpSpanRatio{0.28f};
        float phaseRadians{0.0f};
        float amplitude{0.5f};
        float panL{0.7071f};
        float panR{0.7071f};
    };

    struct JarHelmholtzMode {
        float a1{0.0f};
        float a2{0.0f};
        float gain{0.0f};
        float y1L{0.0f};
        float y2L{0.0f};
        float y1R{0.0f};
        float y2R{0.0f};

        void clear() noexcept {
            y1L = y2L = y1R = y2R = 0.0f;
        }
    };

    uint32_t nextDeterministicRandom() noexcept;
    float nextUnitFloat() noexcept;
    void rebuildJarHelmholtzFilters() noexcept;

    float sampleRate_{PolyEngineConstants::kDefaultSampleRate};
    float bubbleMix_{0.18f};
    float jarSize_{0.52f};
    bool autoDropsEnabled_{true};
    float samplesUntilNextAutoDrop_{24000.0f};
    float latestBubbleEnergy_{0.0f};
    uint32_t rngState_{0x51A7C0DEu};

    OnePoleParameterSmoother mixSmoother_{0.18f};
    std::array<BubbleVoice, kMaxBubbleVoices> bubbles_{};
    std::array<JarHelmholtzMode, 3> jarModes_{};
};

} // namespace polybox::engine
