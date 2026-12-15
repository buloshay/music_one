#pragma once
#include "../Public/PolyEngineConstants.hpp"
#include "../Public/TripleFrameSnapshotBus.hpp"
#include "ChaosGravityAndPendulumField.hpp"
#include "MarbleCollisionSolver.hpp"
#include "PolygonCavityGeometry.hpp"
#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：统一调度同心三腔陀飞轮（`ConcentricTourbillon`）、5 轮无滑移啮合行星齿轮系（`PlanetaryGearTrain`）与双摆混沌引力场（`CoupledPendulumField`）的多拓扑旋转竞技场。
/// 【设计模式】：策略编排与物理外观聚合器（Multi-Topology Kinematic Arena Orchestrator）。
/// 【设计原则】：遵循开闭原则（OCP）与齿数反比无滑移运动学公理（omega_k = -omega_0 * N_0 / N_k），实现零累积相位漂移。
class MultiTopologyRotorArena {
public:
    /// 【业务意图】：构造默认挂载 `#01 Kyoto Tourbillon (3:4:5)` 同心陀飞轮与开箱初始弹珠轨道的多腔竞技场。
    /// 【边界条件】：所有 5 个转子与 16 个弹珠槽均在栈/静态内存就地初始化。
    /// 【副作用说明】：填充初始几何、边状态与默认声学弹珠。
    MultiTopologyRotorArena() noexcept;

    /// 【业务意图】：清空瞬态能量并恢复默认 3:4:5 陀飞轮与初始弹珠轨道。
    /// 【边界条件】：零动态堆分配。
    /// 【副作用说明】：重置转子相位、双摆力场与粒子池。
    void resetToFactoryOrbit() noexcept;

    /// 【业务意图】：切换竞技场几何传动拓扑（同心陀飞轮 / 5 轮行星齿轮系 / 双摆混沌引力场）并重新布局各腔圆心与节圆半径。
    /// 【边界条件】：拓扑切换时自动将各腔活跃弹珠平移映射至新腔心局部邻域，防止切换瞬间弹珠越出腔外。
    /// 【副作用说明】：更新 topology_ 并重排 5 个转子的世界中心与半径。
    void setTopologyKind(ArenaTopologyKind nextTopology) noexcept;

    /// 【业务意图】：设置指定转子（0..4）的正多边形边数（0..2 表示关闭该转子 OFF，3..12 表示激活对应正多边形）。
    /// 【边界条件】：若该转子从关闭变为激活且腔内尚无弹珠，自动补入 1 颗默认轨道玻璃弹珠以保证即时可听反馈。
    /// 【副作用说明】：更新 rotorActive_ 与 cavities_[rotorIndex] 几何顶点。
    void setRotorPolygonSides(uint8_t rotorIndex, uint8_t sidesOrZero) noexcept;

    /// 【业务意图】：将指定转子锻造为 Bjorklund 欧几里得异形或星形谐振腔。
    /// 【边界条件】：pulses in [3, 12], steps in [pulses, 16], starIndentation in [0, 0.42]。
    /// 【副作用说明】：激活该转子并写入异形顶点极角与极径表。
    void setRotorEuclideanGeometry(
        uint8_t rotorIndex,
        uint8_t pulses,
        uint8_t steps,
        float starIndentation
    ) noexcept;

    /// 【业务意图】：设置或循环推进某条多边形边的五态声学属性。
    /// 【边界条件】：edgeIndex 按 kMaxEdgesPerRotor 安全取模。
    /// 【副作用说明】：修改 edgeModes_[rotorIndex][edgeIndex]。
    void setOrCycleEdgeMode(
        uint8_t rotorIndex,
        uint8_t edgeIndex,
        EdgeAcousticMode explicitMode,
        bool cycleNext
    ) noexcept;

    /// 【业务意图】：向外圈搓盘施加瞬时角速度冲量（在行星齿轮模式下施加于太阳主驱动轴以保持全齿轮系严格无滑移啮合锁相）。
    /// 【边界条件】：瞬时冲量偏置按指数阻尼平滑回归主 BPM 锁相角速度。
    /// 【副作用说明】：叠加 transientOmegaOffset_。
    void applyAngularScrubImpulse(uint8_t rotorIndex, float deltaOmegaRadPerSec) noexcept;

    /// 【业务意图】：推进一个 32 采样亚帧物理时间步 dtSec，完成行星/陀飞轮无滑移旋转更新、双摆力场步进、弹珠碰撞并返回本步声学发声列表。
    /// 【边界条件】：在 PlanetaryGearTrain 模式下，从动行星轮角速度恒精确等于 -omega_0 * (N_0 / N_k)，相位角由主驱动轴连续累积角解析映射（零累积漂移）。
    /// 【副作用说明】：更新全部腔体世界矩阵、驻波能量与粒子状态，填充 outTriggers。
    size_t stepSubframe(
        float dtSec,
        float masterTempoBpm,
        float motionRateMultiplier,
        float gravityTiltX,
        float gravityTiltY,
        float magneticWellBlend,
        bool enableSteadySpeedEnvelope,
        std::array<AcousticStrikeTrigger, MarbleCollisionSolver::kMaxTriggersPerSubstep>& outTriggers
    ) noexcept;

    /// 【业务意图】：将当前 5 个转子与 16 颗弹珠的几何/驻波/运动状态完整导出至无锁视觉快照帧。
    /// 【边界条件】：零阻塞定长结构体拷贝。
    /// 【副作用说明】：覆写 snapshot 的 rotors、marbles 与拓扑字段。
    void exportArenaSnapshot(ArenaTelemetrySnapshot& outSnapshot) const noexcept;

    /// 【业务意图】：获取内部弹珠碰撞求解器可变引用（供发射/移除弹珠指令与单测直接操作）。
    /// 【边界条件】：仅在音频线程或离线单测线程访问。
    /// 【副作用说明】：返回成员引用。
    MarbleCollisionSolver& collisionSolver() noexcept { return collisionSolver_; }

    /// 【业务意图】：获取内部弹珠碰撞求解器只读引用。
    /// 【边界条件】：无副作用。
    /// 【副作用说明】：无。
    const MarbleCollisionSolver& collisionSolver() const noexcept { return collisionSolver_; }

    /// 【业务意图】：只读查询当前激活拓扑类别。
    /// 【边界条件】：无。
    /// 【副作用说明】：无。
    ArenaTopologyKind topologyKind() const noexcept { return topology_; }

    /// 【业务意图】：只读查询第 rotorIndex 个腔体几何实例（供离线单测检验精确角速度与顶点法线）。
    /// 【边界条件】：rotorIndex 按 kMaxRotors 取模保护。
    /// 【副作用说明】：无。
    const PolygonCavityGeometry& cavityAt(size_t rotorIndex) const noexcept {
        return cavities_[rotorIndex % PolyEngineConstants::kMaxRotors];
    }

private:
    void recomputeTopologyCentersAndRadii(bool relocateExistingMarbles) noexcept;
    void seedDefaultMarblesForActiveRotors() noexcept;

    ArenaTopologyKind topology_{ArenaTopologyKind::ConcentricTourbillon};
    double sunUnwrappedPhaseRad_{0.0};
    std::array<double, PolyEngineConstants::kMaxRotors> tourbillonUnwrappedPhases_{};
    std::array<float, PolyEngineConstants::kMaxRotors> transientOmegaOffsets_{};

    std::array<bool, PolyEngineConstants::kMaxRotors> rotorActive_{};
    std::array<float, PolyEngineConstants::kMaxRotors> layoutCenterX_{};
    std::array<float, PolyEngineConstants::kMaxRotors> layoutCenterY_{};
    std::array<float, PolyEngineConstants::kMaxRotors> layoutRadius_{};

    std::array<PolygonCavityGeometry, PolyEngineConstants::kMaxRotors> cavities_{};
    std::array<std::array<EdgeAcousticMode, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors> edgeModes_{};
    std::array<std::array<float, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors> edgeStandingWaves_{};

    ChaosGravityAndPendulumField forceField_{};
    MarbleCollisionSolver collisionSolver_{};
};

} // namespace polybox::engine
