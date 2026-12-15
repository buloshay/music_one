#pragma once
#include "PolyEngineConstants.hpp"
#include <array>
#include <atomic>
#include <cstdint>
#include <type_traits>

namespace polybox::engine {

/// 【职责说明】：描述单个多边形旋转音腔在某一视觉时刻的几何顶点、旋转相位与腔壁一维驻波振幅状态。
/// 【设计模式】：只读遥测快照值对象（Immutable Telemetry Value Slice）。
/// 【设计原则】：遵循接口隔离原则（ISP），向 120Hz Metal SDF 着色器提供零指针、定长连续数组。
struct RotorVisualTelemetry {
    uint8_t isActive{0};
    uint8_t numSides{3};
    uint8_t isEuclideanCustom{0};
    uint8_t reservedPad{0};
    float centerX{0.0f};
    float centerY{0.0f};
    float circumradius{0.75f};
    float rotationRadians{0.0f};
    float angularVelocityRadPerSec{0.0f};
    std::array<uint8_t, PolyEngineConstants::kMaxEdgesPerRotor> edgeModes{};
    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> edgeStandingWaveEnergy{};
    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> customVertexAnglesRadians{};
};

/// 【职责说明】：描述单颗声学刚体弹珠的归一化位置、自旋角速度、撞击闪光与 4 帧历史残影轨迹。
/// 【设计模式】：粒子视觉快照结构（Particle Telemetry POD）。
/// 【设计原则】：遵循单一职责原则（SRP），仅承载 GPU 绘制光学折射与轨迹拖尾所需的纯运动学字段。
struct MarbleVisualTelemetry {
    uint8_t isActive{0};
    uint8_t rotorIndex{0};
    uint8_t massProfile{0};
    uint8_t lastEdgeHit{0};
    float posX{0.0f};
    float posY{0.0f};
    float velX{0.0f};
    float velY{0.0f};
    float spinRadPerSec{0.0f};
    float impactFlashEnvelope{0.0f};
    std::array<float, PolyEngineConstants::kMarbleTrailPoints> trailX{};
    std::array<float, PolyEngineConstants::kMarbleTrailPoints> trailY{};
};

/// 【职责说明】：封装音频线程每帧向 120Hz Metal 舞台与遥测仪表原子发布的完整声光状态快照。
/// 【设计模式】：全量帧快照模式（Atomic Frame Snapshot）。
/// 【设计原则】：遵循迪米特法则（LoD），使 UI 与 GPU 渲染层通过单次快照拷贝获取一致时间切面的全部状态。
struct ArenaTelemetrySnapshot {
    uint64_t frameSequence{0u};
    uint64_t renderedSampleCount{0u};
    uint8_t topologyKind{0u};
    uint8_t activeVoiceCount{0u};
    uint8_t activeMarbleCount{0u};
    uint8_t reservedFlags{0u};

    float masterRmsLeft{0.0f};
    float masterRmsRight{0.0f};
    float masterPeakLevel{0.0f};
    float suikinkutsuBubbleEnergy{0.0f};
    float effectiveGravityX{0.0f};
    float effectiveGravityY{0.0f};
    float magneticWellBlend{0.75f};
    float currentRootFrequencyHz{261.6256f};

    std::array<RotorVisualTelemetry, PolyEngineConstants::kMaxRotors> rotors{};
    std::array<MarbleVisualTelemetry, PolyEngineConstants::kMaxMarblesTotal> marbles{};
    std::array<float, PolyEngineConstants::kModesPerVoice> activeModalEnergies{};
};

static_assert(std::is_trivially_copyable_v<ArenaTelemetrySnapshot>, "ArenaTelemetrySnapshot must remain POD.");

/// 【职责说明】：实现音频写线程（~375Hz）与 120Hz Metal/UI 读线程之间的三槽位无锁原子快照交换总线。
/// 【设计模式】：三缓冲无锁发布订阅快照模式（Triple-Slot Wait-Free Snapshot Bus）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时无锁约束，物理隔离 writeSlot、readySlot 与 readSlot，彻底杜绝半帧画面撕裂。
class TripleFrameSnapshotBus {
public:
    /// 【业务意图】：初始化三块物理隔离的快照槽并赋予递增初始状态，确保冷启动首帧读取即合法。
    /// 【边界条件】：writeSlot_=0, readySlot_=1, readSlot_=2 互不重叠。
    /// 【副作用说明】：初始化内部静态数组内存。
    TripleFrameSnapshotBus() noexcept
        : writeSlot_(0u), readySlot_(1u), readSlot_(2u), hasFreshReadyFrame_(false) {
        for (auto& slot : slots_) {
            slot.frameSequence = 0u;
            slot.rotors[0].isActive = 1u;
            slot.rotors[0].numSides = 3u;
            slot.rotors[0].circumradius = 0.88f;
            slot.rotors[1].isActive = 1u;
            slot.rotors[1].numSides = 4u;
            slot.rotors[1].circumradius = 0.58f;
            slot.rotors[2].isActive = 1u;
            slot.rotors[2].numSides = 5u;
            slot.rotors[2].circumradius = 0.32f;
        }
    }

    TripleFrameSnapshotBus(const TripleFrameSnapshotBus&) = delete;
    TripleFrameSnapshotBus& operator=(const TripleFrameSnapshotBus&) = delete;

    /// 【业务意图】：供实时音频线程获取当前独占写入槽的可变引用以填充新快照。
    /// 【边界条件】：仅允许单音频写线程调用；writeSlot_ 恒处于 [0, 2] 且不等于 readySlot_ 或 readSlot_。
    /// 【副作用说明】：无原子总线交换，直至调用 publishWriteSlot()。
    ArenaTelemetrySnapshot& acquireWriteSlot() noexcept {
        return slots_[writeSlot_];
    }

    /// 【业务意图】：音频帧填充完毕后，递增单调帧序号并以单条原子 exchange 指令将写槽晋升为就绪槽。
    /// 【边界条件】：即使 UI 读线程长时间未拉取，音频线程也仅在 writeSlot_ 与 readySlot_ 间无锁轮转，绝不污染 readSlot_。
    /// 【副作用说明】：递增 publishedSequence_ 并设置 hasFreshReadyFrame_ 原子标志。
    void publishWriteSlot() noexcept {
        const uint64_t nextSeq = ++publishedSequence_;
        slots_[writeSlot_].frameSequence = nextSeq;
        writeSlot_ = readySlot_.exchange(writeSlot_, std::memory_order_acq_rel);
        hasFreshReadyFrame_.store(true, std::memory_order_release);
    }

    /// 【业务意图】：供 120Hz Metal 渲染线程或主线程遥测抽样器零等待拉取最新完整只读帧。
    /// 【边界条件】：若自上次读取后有新帧发布则原子换入 readSlot_，否则直接返回上一完整帧。
    /// 【副作用说明】：可能消费 hasFreshReadyFrame_ 并交换 readSlot_ 与 readySlot_ 索引。
    const ArenaTelemetrySnapshot& pullLatestReadSlot() noexcept {
        if (hasFreshReadyFrame_.exchange(false, std::memory_order_acquire)) {
            readSlot_ = readySlot_.exchange(readSlot_, std::memory_order_acq_rel);
        }
        return slots_[readSlot_];
    }

private:
    alignas(64) std::array<ArenaTelemetrySnapshot, 3> slots_{};
    uint8_t writeSlot_;
    uint8_t readSlot_;
    uint64_t publishedSequence_{0u};
    alignas(64) std::atomic<uint8_t> readySlot_;
    std::atomic<bool> hasFreshReadyFrame_;
};

} // namespace polybox::engine
