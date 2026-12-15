#pragma once
#include "PolyEngineConstants.hpp"
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <type_traits>

namespace polybox::engine {

/// 【职责说明】：标识从主线程/传感器线程投递至实时音频线程的定长 POD 指令类型。
/// 【设计模式】：命令模式（Command Pattern — Real-Time POD Variant）。
/// 【设计原则】：遵循单一职责原则（SRP），保证所有跨线程状态变更经由显式定长命令完成。
enum class EngineCommandKind : uint8_t {
    SetParameter               = 0,
    SpawnMarble                = 1,
    RemoveMarble               = 2,
    ClearRotorMarbles          = 3,
    SetEdgeAcousticMode        = 4,
    CycleEdgeAcousticMode      = 5,
    ApplyRotorAngularImpulse   = 6,
    ConfigureEuclideanRotor    = 7,
    TriggerExternalMidiNote    = 8,
    ResetAllMechanisms         = 9,
    SetChamberWallDamping      = 10,
    TriggerSuikinkutsuDroplet  = 11
};

/// 【职责说明】：承载单条跨线程实时引擎控制指令的零堆分配 POD 数据包（固定紧凑内存布局）。
/// 【设计模式】：命令载荷值对象（POD Command Envelope）。
/// 【设计原则】：遵循里氏替换原则（LSP）与实时无锁约束，静态满足 trivially copyable。
struct EngineCommand {
    EngineCommandKind kind{EngineCommandKind::SetParameter};
    uint8_t rotorIndex{0};
    uint8_t secondaryIndex{0};
    uint8_t profileOrMode{0};
    uint16_t parameterAddress{0};
    uint16_t euclideanPulsesMask{0};
    float scalarA{0.0f};
    float scalarB{0.0f};
    float scalarC{0.0f};
    float scalarD{0.0f};

    /// 【业务意图】：构造一条参数更新指令。
    /// 【边界条件】：自动使用 PolyParameterCatalog 对数值执行 NaN/越界钳位。
    /// 【副作用说明】：纯值构造，无外部副作用。
    static constexpr EngineCommand makeSetParameter(uint16_t address, float rawValue) noexcept {
        EngineCommand cmd{};
        cmd.kind = EngineCommandKind::SetParameter;
        cmd.parameterAddress = address;
        cmd.scalarA = PolyParameterCatalog::specFor(address).clampSafe(rawValue);
        return cmd;
    }

    /// 【业务意图】：构造一条在指定转子腔内发射新刚体弹珠的指令。
    /// 【边界条件】：rotorIdx 约束在 [0, kMaxRotors - 1]，自旋与速度分量由消费端做物理包络保护。
    /// 【副作用说明】：纯值构造，无外部副作用。
    static constexpr EngineCommand makeSpawnMarble(
        uint8_t rotorIdx,
        MarbleMassProfile profile,
        float posX,
        float posY,
        float velX,
        float velY
    ) noexcept {
        EngineCommand cmd{};
        cmd.kind = EngineCommandKind::SpawnMarble;
        cmd.rotorIndex = static_cast<uint8_t>(rotorIdx % PolyEngineConstants::kMaxRotors);
        cmd.profileOrMode = static_cast<uint8_t>(profile);
        cmd.scalarA = posX;
        cmd.scalarB = posY;
        cmd.scalarC = velX;
        cmd.scalarD = velY;
        return cmd;
    }

    /// 【业务意图】：构造一条切换或显式指定多边形某条边声学模式的指令。
    /// 【边界条件】：rotorIdx 与 edgeIdx 在引擎消费侧按当前边数取模保护。
    /// 【副作用说明】：纯值构造，无外部副作用。
    static constexpr EngineCommand makeSetEdgeMode(
        uint8_t rotorIdx,
        uint8_t edgeIdx,
        EdgeAcousticMode mode,
        bool cycleNext
    ) noexcept {
        EngineCommand cmd{};
        cmd.kind = cycleNext ? EngineCommandKind::CycleEdgeAcousticMode : EngineCommandKind::SetEdgeAcousticMode;
        cmd.rotorIndex = rotorIdx;
        cmd.secondaryIndex = edgeIdx;
        cmd.profileOrMode = static_cast<uint8_t>(mode);
        return cmd;
    }

    /// 【业务意图】：构造一条切向搓盘施加瞬时角速度冲量的指令。
    /// 【边界条件】：deltaOmegaRadPerSec 在消费侧限制在 [-18.0, +18.0] rad/s 安全转速内。
    /// 【副作用说明】：纯值构造，无外部副作用。
    static constexpr EngineCommand makeAngularImpulse(uint8_t rotorIdx, float deltaOmegaRadPerSec) noexcept {
        EngineCommand cmd{};
        cmd.kind = EngineCommandKind::ApplyRotorAngularImpulse;
        cmd.rotorIndex = rotorIdx;
        cmd.scalarA = deltaOmegaRadPerSec;
        return cmd;
    }
};

static_assert(std::is_trivially_copyable_v<EngineCommand>, "EngineCommand must remain trivially copyable for lock-free ring.");

/// 【职责说明】：描述音频线程刚体撞壁后向 CoreMIDI、触觉引擎与节奏道场输出的采样级打击事件。
/// 【设计模式】：领域事件值对象（Real-Time Strike Event DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），仅暴露外部 MIDI/触觉/相位校准所需的最小完备字段。
struct OutgoingStrikeEvent {
    uint8_t rotorIndex{0};
    uint8_t edgeIndex{0};
    uint8_t midiChannel{0};
    uint8_t midiNote{60};
    uint8_t velocity127{96};
    uint8_t marbleProfile{0};
    uint16_t sampleOffsetInSlice{0};
    float exactFrequencyHz{261.6256f};
    float normalizedImpulse{0.5f};
    uint64_t monotonicSampleTimestamp{0};
};

static_assert(std::is_trivially_copyable_v<OutgoingStrikeEvent>, "OutgoingStrikeEvent must remain trivially copyable.");

/// 【职责说明】：实现 64 字节缓存行物理隔离的单生产者单消费者（SPSC）无锁环形队列模板。
/// 【设计模式】：无锁并发缓冲模式（Wait-Free SPSC Ring Buffer）。
/// 【设计原则】：遵循单一职责原则（SRP），通过 acquire/release 原子内存序彻底消除伪共享（False Sharing）与互斥锁阻塞。
template <typename ElementT, size_t Capacity>
class SpscRingBuffer {
    static_assert(Capacity >= 4u && ((Capacity & (Capacity - 1u)) == 0u), "Capacity must be a power of two >= 4.");
    static_assert(std::is_trivially_copyable_v<ElementT>, "SpscRingBuffer element must be trivially copyable.");

public:
    SpscRingBuffer() noexcept = default;
    SpscRingBuffer(const SpscRingBuffer&) = delete;
    SpscRingBuffer& operator=(const SpscRingBuffer&) = delete;

    /// 【业务意图】：返回环形队列每次最多可容纳的有效元素上限（Capacity - 1）。
    /// 【边界条件】：编译期常量，恒等于 Capacity - 1。
    /// 【副作用说明】：无状态只读查询。
    static constexpr size_t usableCapacity() noexcept {
        return Capacity - 1u;
    }

    /// 【业务意图】：在单生产者线程非阻塞压入一条元素。
    /// 【边界条件】：当队列已满（可用槽位耗尽）时立即返回 false，绝不阻塞或覆盖未读数据。
    /// 【副作用说明】：写入缓冲槽并以 memory_order_release 发布新 writeIndex_。
    bool tryPush(const ElementT& item) noexcept {
        const size_t currentWrite = writeIndex_.load(std::memory_order_relaxed);
        const size_t nextWrite = (currentWrite + 1u) & kIndexMask;
        const size_t currentRead = readIndex_.load(std::memory_order_acquire);
        if (nextWrite == currentRead) {
            return false;
        }
        storage_[currentWrite] = item;
        writeIndex_.store(nextWrite, std::memory_order_release);
        return true;
    }

    /// 【业务意图】：在单消费者（实时音频或轮询）线程非阻塞弹出最早入队的一条元素。
    /// 【边界条件】：当队列为空时立即返回 false，outItem 保持原值不被污染。
    /// 【副作用说明】：读取当前槽位并以 memory_order_release 推进 readIndex_。
    bool tryPop(ElementT& outItem) noexcept {
        const size_t currentRead = readIndex_.load(std::memory_order_relaxed);
        const size_t currentWrite = writeIndex_.load(std::memory_order_acquire);
        if (currentRead == currentWrite) {
            return false;
        }
        outItem = storage_[currentRead];
        const size_t nextRead = (currentRead + 1u) & kIndexMask;
        readIndex_.store(nextRead, std::memory_order_release);
        return true;
    }

    /// 【业务意图】：估算当前队列中待消费的元素数量（供诊断与测试断言使用）。
    /// 【边界条件】：返回值恒位于 [0, Capacity - 1] 闭区间。
    /// 【副作用说明】：原子只读采样，不改变读写游标。
    size_t approximateCount() const noexcept {
        const size_t w = writeIndex_.load(std::memory_order_acquire);
        const size_t r = readIndex_.load(std::memory_order_acquire);
        return (w - r) & kIndexMask;
    }

    /// 【业务意图】：在消费者线程排空全部积压元素（仅限引擎重置或会话销毁阶段调用）。
    /// 【边界条件】：空队列调用时为 O(1) 无操作。
    /// 【副作用说明】：推进 readIndex_ 与当前 writeIndex_ 对齐。
    void clearFromConsumer() noexcept {
        const size_t currentWrite = writeIndex_.load(std::memory_order_acquire);
        readIndex_.store(currentWrite, std::memory_order_release);
    }

private:
    static constexpr size_t kIndexMask = Capacity - 1u;

    alignas(64) std::atomic<size_t> writeIndex_{0u};
    uint8_t padProducer_[64 - sizeof(std::atomic<size_t>)]{};

    alignas(64) std::atomic<size_t> readIndex_{0u};
    uint8_t padConsumer_[64 - sizeof(std::atomic<size_t>)]{};

    alignas(64) std::array<ElementT, Capacity> storage_{};
};

using SpscCommandQueue    = SpscRingBuffer<EngineCommand, PolyEngineConstants::kCommandRingCapacity>;
using SpscStrikeEventRing = SpscRingBuffer<OutgoingStrikeEvent, PolyEngineConstants::kStrikeRingCapacity>;

} // namespace polybox::engine
