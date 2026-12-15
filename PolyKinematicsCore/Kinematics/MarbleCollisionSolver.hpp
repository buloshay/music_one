#pragma once
#include "../Public/PolyEngineConstants.hpp"
#include "../Public/TripleFrameSnapshotBus.hpp"
#include "ChaosGravityAndPendulumField.hpp"
#include "PolygonCavityGeometry.hpp"
#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：描述单颗声学刚体弹珠在物理求解器内部的完整运动学、自旋角速度、分频计数与历史轨迹状态。
/// 【设计模式】：内部可变实体状态（Internal Rigid-Body Particle State）。
/// 【设计原则】：遵循单一职责原则（SRP），静态驻留于定长对象池中，彻底杜绝运行期动态分配。
struct KineticMarbleEntity {
    bool isActive{false};
    uint8_t rotorIndex{0u};
    MarbleMassProfile profile{MarbleMassProfile::BorosilicateGlass};
    uint8_t lastEdgeHit{0u};
    uint16_t wallCooldownSubsteps{0u};
    uint32_t validWallHitCount{0u};
    uint64_t spawnSequence{0u};

    float radius{0.026f};
    float mass{1.0f};
    float posX{0.0f};
    float posY{0.0f};
    float velX{0.0f};
    float velY{0.0f};
    float spinRadPerSec{0.0f};
    float impactFlash{0.0f};

    uint8_t trailWriteCursor{0u};
    uint8_t trailSubstepDivider{0u};
    std::array<float, PolyEngineConstants::kMarbleTrailPoints> trailX{};
    std::array<float, PolyEngineConstants::kMarbleTrailPoints> trailY{};
};

/// 【职责说明】：描述一次由刚体撞壁（或三连音分裂回声）产出的模态打击发声请求包。
/// 【设计模式】：内部事件触发载荷（Acoustic Strike Trigger Request）。
/// 【设计原则】：遵循接口隔离原则（ISP），解耦二维几何碰撞求解器与下游 24 复音模态合成池。
struct AcousticStrikeTrigger {
    uint8_t rotorIndex{0u};
    uint8_t edgeIndex{0u};
    MarbleMassProfile marbleProfile{MarbleMassProfile::BorosilicateGlass};
    EdgeAcousticMode edgeMode{EdgeAcousticMode::ResonantBase};
    int32_t scaleDegreeIndex{0};
    int32_t octaveOffset{0};
    float normalizedVelocity{0.5f};
    float stereoPan{0.0f};
    bool isFeltDamperStrike{false};
    bool isTripletSubPulse{false};
};

/// 【职责说明】：驱动所有活跃弹珠的马格努斯自旋升力、磁偶极排斥、同腔二维动量守恒弹性散射、五态旋转壁反射及三连音分裂调度的核心力学求解器。
/// 【设计模式】：物理子步积分与事件缓冲器模式（Subframe Rigid-Body & Impulse Solver）。
/// 【设计原则】：遵循单一职责原则（SRP）与动量守恒物理公理，提供直接的二维碰撞与马格努斯轨迹确定性验证接口。
class MarbleCollisionSolver {
public:
    /// 最大单步可产出的声学发声触发队列上限
    static constexpr size_t kMaxTriggersPerSubstep = 32u;
    /// 静态预留的三连音分裂次级回声槽数量
    static constexpr size_t kTripletEchoPoolSize = 24u;

    /// 【业务意图】：构造弹珠碰撞求解器并初始化全部粒子槽为空闲状态。
    /// 【边界条件】：零堆内存分配。
    /// 【副作用说明】：复位内部粒子池与分裂定时器槽。
    MarbleCollisionSolver() noexcept;

    /// 【业务意图】：清空全部弹珠、三连音回声队列与动态根音移调累加偏移。
    /// 【边界条件】：可在任意采样率重配时安全调用。
    /// 【副作用说明】：所有粒子槽标记为非活跃。
    void resetAll() noexcept;

    /// 【业务意图】：在指定转子腔内按给定局部偏移、速度与初始自旋发射一颗新弹珠；若该腔已满 4 颗则平滑回收该腔最老弹珠。
    /// 【边界条件】：单腔活跃弹珠严格 <= kMaxMarblesPerRotor (4)，全局严格 <= kMaxMarblesTotal (16)。
    /// 【副作用说明】：写入粒子池槽位并递增全局 spawnSequenceCounter_。
    size_t spawnMarble(
        uint8_t rotorIndex,
        MarbleMassProfile profile,
        float worldPosX,
        float worldPosY,
        float velX,
        float velY,
        float initialSpinRadPerSec = 0.0f
    ) noexcept;

    /// 【业务意图】：移除指定转子内给定局部槽号（或全局槽号）的活跃弹珠。
    /// 【边界条件】：越界或已空闲槽号幂等忽略。
    /// 【副作用说明】：将匹配粒子的 isActive 置为 false。
    void removeMarbleInRotor(uint8_t rotorIndex, uint8_t slotWithinRotor) noexcept;

    /// 【业务意图】：清空指定转子（rotorIndex == 255 时清空全部转子）内的所有弹珠。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：释放对应转子的活跃粒子槽。
    void clearRotorMarbles(uint8_t rotorIndex) noexcept;

    /// 【业务意图】：对两颗自由空间弹珠直接执行一次精确二维法向弹性碰撞解析步（供物理单元测试直接验证质量加权动量守恒）。
    /// 【边界条件】：restitution 钳位在 [0.0, 1.0]；当两球未重叠或正在分离时不施加错误吸力冲量。
    /// 【副作用说明】：原地更新 marbleA 与 marbleB 的位置（去穿透）与二维线速度矢量。
    static void resolvePairwiseElasticCollision(
        KineticMarbleEntity& marbleA,
        KineticMarbleEntity& marbleB,
        float restitution = 1.0f
    ) noexcept;

    /// 【业务意图】：推进一个亚帧 dtSec：积分外力与马格努斯升力、求解磁偶极排斥与同腔珠间散射、执行旋转腔壁碰撞并收集声学触发事件。
    /// 【边界条件】：输出触发数量严格不超过 kMaxTriggersPerSubstep。
    /// 【副作用说明】：更新全部活跃弹珠状态、腔壁驻波振幅缓存、动态根音移调量并填充 outTriggers。
    size_t stepArenaSubframe(
        float dtSec,
        float masterTempoBpm,
        bool enableSteadySpeedEnvelope,
        const std::array<PolygonCavityGeometry, PolyEngineConstants::kMaxRotors>& cavities,
        const std::array<bool, PolyEngineConstants::kMaxRotors>& rotorActiveFlags,
        const std::array<std::array<EdgeAcousticMode, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors>& edgeModes,
        std::array<std::array<float, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors>& inOutEdgeWaveEnergy,
        const ChaosGravityAndPendulumField& forceField,
        float gravityTiltX,
        float gravityTiltY,
        float magneticWellBlend,
        ArenaTopologyKind topology,
        std::array<AcousticStrikeTrigger, kMaxTriggersPerSubstep>& outTriggers
    ) noexcept;

    /// 【业务意图】：查询指定物理质量类别的标准无量纲惯性质量。
    /// 【边界条件】：TungstenCore 为 2.6f，BorosilicateGlass 为 1.0f。
    /// 【副作用说明】：纯只读映射。
    static constexpr float massForProfile(MarbleMassProfile profile) noexcept {
        switch (profile) {
            case MarbleMassProfile::BorosilicateGlass: return 1.00f;
            case MarbleMassProfile::TungstenCore:      return 2.60f;
            case MarbleMassProfile::GhostDivider:      return 1.00f;
            case MarbleMassProfile::TripletFission:    return 1.35f;
            case MarbleMassProfile::DipoleMagnet:      return 1.45f;
            case MarbleMassProfile::FeltDamper:        return 0.82f;
        }
        return 1.00f;
    }

    /// 【业务意图】：查询指定质量类别的标准碰撞半径（归一化腔体单位）。
    /// 【边界条件】：重核钨钢珠半径略大，轻质玻璃珠紧凑灵动。
    /// 【副作用说明】：纯只读映射。
    static constexpr float radiusForProfile(MarbleMassProfile profile) noexcept {
        switch (profile) {
            case MarbleMassProfile::TungstenCore:   return 0.031f;
            case MarbleMassProfile::TripletFission: return 0.028f;
            case MarbleMassProfile::DipoleMagnet:   return 0.027f;
            default:                                return 0.024f;
        }
    }

    /// 【业务意图】：导出全部 16 个弹珠槽的视觉快照供 120Hz Metal 渲染器读取。
    /// 【边界条件】：返回活跃弹珠总数 [0, 16]。
    /// 【副作用说明】：写入 outMarbles 连续数组。
    uint8_t exportVisualTelemetry(
        std::array<MarbleVisualTelemetry, PolyEngineConstants::kMaxMarblesTotal>& outMarbles
    ) const noexcept;

    /// 【业务意图】：只读访问第 slotIndex 个粒子实体（供离线单测检验精确坐标、速度与撞击计数）。
    /// 【边界条件】：slotIndex 按 kMaxMarblesTotal 安全取模。
    /// 【副作用说明】：无。
    const KineticMarbleEntity& entityAt(size_t slotIndex) const noexcept {
        return marbles_[slotIndex % PolyEngineConstants::kMaxMarblesTotal];
    }

    /// 【业务意图】：读取由 `RootTransposeTrigger` 腔壁边累计触发的半音移调偏移量（限制在 [-12, +12] 半音循环五度圈内）。
    /// 【边界条件】：默认值为 0。
    /// 【副作用说明】：无。
    int32_t dynamicRootTransposeSemitones() const noexcept { return dynamicTransposeSemitones_; }

private:
    struct TripletEchoSlot {
        bool isPending{false};
        float remainingSeconds{0.0f};
        AcousticStrikeTrigger payload{};
    };

    void scheduleTripletSubPulses(const AcousticStrikeTrigger& primaryStrike, float masterTempoBpm) noexcept;

    uint64_t spawnSequenceCounter_{0u};
    int32_t dynamicTransposeSemitones_{0};
    std::array<KineticMarbleEntity, PolyEngineConstants::kMaxMarblesTotal> marbles_{};
    std::array<TripletEchoSlot, kTripletEchoPoolSize> tripletEchoes_{};
};

} // namespace polybox::engine
