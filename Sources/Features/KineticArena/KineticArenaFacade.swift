import CoreGraphics
import Foundation
import Observation

/// 【职责说明】：封装“向指定旋转音腔投射带马格努斯自旋弹珠”的可撤销/重做具体命令（撤销时按最新生成槽 `254` 精确抽离该弹珠，重做时原轨道原自旋重投）。
/// 【设计模式】：命令模式具体实现（GoF Concrete Command — Reversible Marble Launch）。
/// 【设计原则】：遵循单一职责原则（SRP）与可逆对称原则，确保舞台每一次手势投珠均完整纳入 `HorologyCommandHistory`。
@MainActor
public final class LaunchMarbleHorologyCommand: UndoableHorologyCommand {
    /// 面向 Undo/Redo 历史条目的英文动作标题
    public let actionTitle: String
    /// 离散投珠动作禁止合并，恒为 nil
    public let coalescingKey: String? = nil
    /// 命令创建单调时间戳
    public let timestampSeconds: Double

    private let rotorIndex: Int
    private let archetype: MarbleArchetypeDescriptor
    private let position: CGPoint
    private let velocity: CGVector
    private let spinRadPerSec: Float
    private let audioBridge: any PolyAudioBridgeProtocol

    /// 【业务意图】：构造一颗带完整运动学初态与自旋角速度的可撤销投珠命令。
    /// 【边界条件】：转子与材质索引在命令内部自动安全钳位。
    /// 【副作用说明】：持有音频桥窄协议引用。
    public init(
        rotorIndex: Int,
        archetype: MarbleArchetypeDescriptor,
        position: CGPoint,
        velocity: CGVector,
        spinRadPerSec: Float,
        timestampSeconds: Double,
        audioBridge: any PolyAudioBridgeProtocol
    ) {
        self.rotorIndex = min(max(rotorIndex, 0), 4)
        self.archetype = archetype
        self.position = position
        self.velocity = velocity
        self.spinRadPerSec = spinRadPerSec
        self.timestampSeconds = timestampSeconds
        self.audioBridge = audioBridge
        self.actionTitle = "Launch \(archetype.englishName) (R\(self.rotorIndex + 1))"
    }

    /// 正向投射带马格努斯自旋的弹珠进入目标音腔
    public func applyForward() throws {
        try audioBridge.pushSpinningMarble(
            rotorIndex: rotorIndex,
            massProfileRaw: archetype.rawValue,
            posX: Float(position.x),
            posY: Float(position.y),
            velX: Float(velocity.dx),
            velY: Float(velocity.dy),
            spinRadPerSec: spinRadPerSec
        )
    }

    /// 逆向撤销：精确移除目标转子中最新投入的弹珠（特殊标记槽 `254`）
    public func revertBackward() throws {
        try audioBridge.pushRemoveMarble(rotorIndex: rotorIndex, slotWithinRotor: 254)
    }

    /// 离散投珠动作不合并
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：封装“双击移除舞台活跃弹珠”的可撤销/重做具体命令（捕获移除瞬间的二维坐标、速度与马格努斯自旋快照以便一键无损撤销复活）。
/// 【设计模式】：备忘录命令模式（GoF Memento Command — Reversible Marble Removal）。
/// 【设计原则】：遵循里氏替换原则（LSP），使误删核心律动弹珠的用户可随时通过全局 Undo 按钮原轨召回。
@MainActor
public final class RemoveMarbleHorologyCommand: UndoableHorologyCommand {
    /// 面向 Undo/Redo 历史条目的英文标题
    public let actionTitle: String
    /// 离散移除动作不合并
    public let coalescingKey: String? = nil
    /// 创建单调时间戳
    public let timestampSeconds: Double

    private let rotorIndex: Int
    private let slotWithinRotor: Int
    private let capturedSnapshot: PolyMarbleVisualC
    private let audioBridge: any PolyAudioBridgeProtocol

    /// 【业务意图】：捕获被双击命中的弹珠完整运动学快照并构造可逆移除命令。
    /// 【边界条件】：slotWithinRotor 对应转子内当前活跃槽序号 `0..3`。
    /// 【副作用说明】：持有值类型 `PolyMarbleVisualC` 备忘录。
    public init(
        rotorIndex: Int,
        slotWithinRotor: Int,
        capturedSnapshot: PolyMarbleVisualC,
        timestampSeconds: Double,
        audioBridge: any PolyAudioBridgeProtocol
    ) {
        let safeRotor = min(max(rotorIndex, 0), 4)
        self.rotorIndex = safeRotor
        self.slotWithinRotor = min(max(slotWithinRotor, 0), 3)
        self.capturedSnapshot = capturedSnapshot
        self.timestampSeconds = timestampSeconds
        self.audioBridge = audioBridge
        let arch = MarbleArchetypeDescriptor(rawValue: Int(capturedSnapshot.massProfile) % 6) ?? .borosilicateGlass
        self.actionTitle = "Remove \(arch.englishName) (R\(safeRotor + 1))"
    }

    /// 正向执行：从目标转子移除指定活跃槽位弹珠
    public func applyForward() throws {
        try audioBridge.pushRemoveMarble(rotorIndex: rotorIndex, slotWithinRotor: slotWithinRotor)
    }

    /// 逆向撤销：按被移除瞬间的坐标、线速度与马格努斯自旋角速度将弹珠重新投回原腔
    public func revertBackward() throws {
        try audioBridge.pushSpinningMarble(
            rotorIndex: rotorIndex,
            massProfileRaw: Int(capturedSnapshot.massProfile),
            posX: capturedSnapshot.posX,
            posY: capturedSnapshot.posY,
            velX: capturedSnapshot.velX,
            velY: capturedSnapshot.velY,
            spinRadPerSec: capturedSnapshot.spinRadPerSec
        )
    }

    /// 离散移除动作不合并
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：统一编排 Piece 1（`KineticArena`）120Hz 遥测帧拉取、三大齿轮传动拓扑切换、四大直觉触控手势（全量接入 `HorologyCommandHistory`）、`CoreMotion` 倾角场与 `CoreHaptics` 棘轮脉冲的窄门面控制器。
/// 【设计模式】：外观模式与命令发起者（GoF Facade & Command Invoker — `KineticArenaFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）与迪米特法则（LoD），将全部二维碰撞拾取、无锁指令投递与触觉节流收拢在门面内，确保 `View.body` 纯粹无计算。
@MainActor
@Observable
public final class KineticArenaFacade: KineticArenaFacadeProtocol {
    /// 最新从三缓冲无锁总线拉取的 120Hz 竞技场视觉遥测快照
    public private(set) var latestTelemetry: PolyArenaTelemetryFrameC
    /// 当前选中的待投射弹珠物理材质档位（默认硼硅玻璃珠）
    public var selectedMarbleArchetype: MarbleArchetypeDescriptor = .borosilicateGlass
    /// 当前外圈切向搓盘锁相策略（默认松手弹性回归原 BPM）
    public var rimPhaseLockMode: RimPhaseLockMode = .elasticTempoReturn
    /// 正在进行的弹弓蓄力瞄准预览状态（松手后自动置为 nil）
    public private(set) var activeSlingshotPreview: SlingshotLaunchPreviewState?
    /// 最近一次手势操作或撞壁触发的简洁英文 HUD 反馈铭牌
    public private(set) var lastInteractionHudReadout: String = "3 : 4 : 5 Tourbillon Ready"
    /// 拓扑切换平滑动画插值进度 `[0.0, 1.0]`
    public private(set) var topologyTransitionBlend: Double = 1.0
    /// 外圈切向搓盘累计跨过的 72 齿钟表棘爪刻度计数（供触觉与单测可证伪断言）
    public private(set) var totalRimRatchetDetentsFired: Int = 0

    /// 关联的重力倾角与 0.8s 桌面磁涡旋驱动器
    public let motionTiltDriver: CoreMotionTiltDriver
    /// 关联的钟表擒纵与刚体撞壁触觉瞬态合成器
    public let hapticsSynthesizer: CoreHapticsTransientSynthesizer

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let audioBridge: any PolyAudioBridgeProtocol
    private let commandHistory: HorologyCommandHistory
    private let eventBus: PolyEventBus
    private let clock: any HorologyClockProtocol

    /// 主线程本地镜像维护的 `5 x 16` 腔壁声学状态缓存，确保连续高频点边切换与撤销精确同步
    private var mirroredEdgeModes: [[EdgeAcousticModeDescriptor]] = Array(
        repeating: Array(repeating: .resonantBase, count: 16),
        count: 5
    )

    private var rimScrubAccumulatedRadians: Double = 0.0
    private var rimScrubLastToothBucket: Int?
    private var rimScrubInitialTempoBpm: Double = 96.0
    private var rimScrubPeakDeltaOmega: Double = 0.0

    /// 当前多腔传动拓扑枚举原始索引（`0=Concentric, 1=Planetary, 2=Pendulum`）
    public var topologyModeIndex: Int {
        let raw = Int(sessionCoordinator.value(for: .arenaTopologyMode).rounded())
        return min(max(raw, 0), 2)
    }

    /// 当前多腔传动拓扑强类型描述符
    public var activeTopologyDescriptor: ArenaTopologyDescriptor {
        ArenaTopologyDescriptor(rawValue: topologyModeIndex) ?? .concentricTourbillon
    }

    /// 【业务意图】：通过依赖注入组装 Piece 1 主舞台门面并拉取首帧 `#01 Kyoto Tourbillon` 遥测快照。
    /// 【边界条件】：冷启动零延迟拉取三槽位首帧快照，确保首屏 0.3s 内立即可渲染。
    /// 【副作用说明】：同步初始腔壁边声学状态缓存。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        audioBridge: any PolyAudioBridgeProtocol,
        commandHistory: HorologyCommandHistory,
        eventBus: PolyEventBus,
        motionTiltDriver: CoreMotionTiltDriver,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        clock: any HorologyClockProtocol
    ) {
        self.sessionCoordinator = sessionCoordinator
        self.audioBridge = audioBridge
        self.commandHistory = commandHistory
        self.eventBus = eventBus
        self.motionTiltDriver = motionTiltDriver
        self.hapticsSynthesizer = hapticsSynthesizer
        self.clock = clock
        let initialSnap = audioBridge.pullLatestTelemetry()
        self.latestTelemetry = initialSnap
        syncMirroredEdgeModes(from: initialSnap)
    }

    /// 【业务意图】：在 120Hz `MTKView` 或显示刷新周期中拉取最新无锁快照、排空撞壁触觉脉冲并平滑推进拓扑过渡动画。
    /// 【边界条件】：单帧最多弹出 8 条打击事件驱动触觉，绝不阻塞主线程渲染预算。
    /// 【副作用说明】：更新 `latestTelemetry` 并按需触发 `CoreHaptics` 物理撞壁脉冲。
    public func pollRealtimeFrameTick(dtSeconds: Double = 1.0 / 120.0) {
        let snap = audioBridge.pullLatestTelemetry()
        latestTelemetry = snap

        if topologyTransitionBlend < 1.0 {
            topologyTransitionBlend = min(1.0, topologyTransitionBlend + max(0.004, dtSeconds * 4.5))
        }

        let hardness = sessionCoordinator.value(for: .malletHardness)
        let nowSec = clock.monotonicSeconds()
        var drained = 0
        while drained < 8, let strike = audioBridge.popStrikeEvent() {
            drained += 1
            hapticsSynthesizer.triggerFromRealtimeStrike(
                strike,
                currentMalletHardness: hardness,
                monotonicNowSeconds: nowSec
            )
        }
    }

    // MARK: - Topology Switching (Reversible Command)

    /// 【业务意图】：在 `Concentric Tourbillon`、`Planetary Gear Train` 与 `Coupled Pendulum` 之间切换并压入可撤销历史栈。
    /// 【边界条件】：目标拓扑与当前一致时幂等跳过；越界索引抛出 `PolyBoxError.nonFiniteOrOutOfDomain`。
    /// 【副作用说明】：在行星模式下若从动轮 4/5 尚未开启则自动组合激活 6 边形与 8 边形啮合从动轮，触发重凸轮落锁触觉。
    public func selectTopologyMode(_ modeIndex: Int) throws {
        guard (0...2).contains(modeIndex) else {
            throw PolyBoxError.nonFiniteOrOutOfDomain(
                parameterName: "ArenaTopologyMode",
                receivedValue: Double(modeIndex),
                validMin: 0.0,
                validMax: 2.0
            )
        }
        let prevMode = topologyModeIndex
        guard prevMode != modeIndex else { return }

        let now = clock.monotonicSeconds()
        let prevR3 = sessionCoordinator.value(for: .rotor3Sides)
        let prevR4 = sessionCoordinator.value(for: .rotor4Sides)
        let needSatelliteActivation = (modeIndex == 1) && (prevR3 < 3.0 || prevR4 < 3.0)
        let targetR3 = needSatelliteActivation ? max(6.0, prevR3) : prevR3
        let targetR4 = needSatelliteActivation ? max(8.0, prevR4) : prevR4

        let targetDesc = ArenaTopologyDescriptor(rawValue: modeIndex) ?? .concentricTourbillon
        var subCommands: [any UndoableHorologyCommand] = [
            ValueSnapshotCommand<Double>(
                actionTitle: "Topology · \(targetDesc.fullTitle)",
                timestampSeconds: now,
                previousValue: Double(prevMode),
                targetValue: Double(modeIndex)
            ) { [weak self] applied in
                self?.sessionCoordinator.setParameterLive(.arenaTopologyMode, rawValue: applied)
            }
        ]

        if needSatelliteActivation {
            subCommands.append(
                ValueSnapshotCommand<Double>(
                    actionTitle: "Enable Planet IV",
                    timestampSeconds: now,
                    previousValue: prevR3,
                    targetValue: targetR3
                ) { [weak self] applied in
                    self?.sessionCoordinator.setParameterLive(.rotor3Sides, rawValue: applied)
                }
            )
            subCommands.append(
                ValueSnapshotCommand<Double>(
                    actionTitle: "Enable Planet V",
                    timestampSeconds: now,
                    previousValue: prevR4,
                    targetValue: targetR4
                ) { [weak self] applied in
                    self?.sessionCoordinator.setParameterLive(.rotor4Sides, rawValue: applied)
                }
            )
        }

        let macro = CompositeHorologyCommand(
            actionTitle: "Engage \(targetDesc.fullTitle)",
            timestampSeconds: now,
            children: subCommands
        )
        try commandHistory.execute(macro)

        topologyTransitionBlend = 0.0
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        lastInteractionHudReadout = "\(targetDesc.fullTitle) Engaged"
    }

    // MARK: - Gesture 1: Swipe Slingshot Marble Launch (with Magnus Spin & Undo/Redo)

    /// 【业务意图】：满足 `KineticArenaFacadeProtocol` 标准接口，向指定转子投射默认零自旋声学弹珠并入栈可撤销历史。
    /// 【边界条件】：自动钳位转子与材质范围。
    /// 【副作用说明】：入栈 `LaunchMarbleHorologyCommand` 并触发清脆触觉反馈。
    public func launchMarble(
        inRotor rotorIndex: Int,
        profileIndex: Int,
        position: CGPoint,
        velocity: CGVector
    ) throws {
        try launchSpinningMarble(
            inRotor: rotorIndex,
            profileIndex: profileIndex,
            position: position,
            velocity: velocity,
            spinRadPerSec: 0.0
        )
    }

    /// 【业务意图】：向指定旋转腔发射附带马格努斯自旋角速度的新弹珠，并完整压入 `HorologyCommandHistory` 支持 Undo/Redo。
    /// 【边界条件】：无锁环满载时透传 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：压入 `LaunchMarbleHorologyCommand`、触发发射触觉并更新 HUD 读数。
    public func launchSpinningMarble(
        inRotor rotorIndex: Int,
        profileIndex: Int,
        position: CGPoint,
        velocity: CGVector,
        spinRadPerSec: Float
    ) throws {
        let arch = MarbleArchetypeDescriptor(rawValue: ((profileIndex % 6) + 6) % 6) ?? .borosilicateGlass
        let cmd = LaunchMarbleHorologyCommand(
            rotorIndex: rotorIndex,
            archetype: arch,
            position: position,
            velocity: velocity,
            spinRadPerSec: spinRadPerSec,
            timestampSeconds: clock.monotonicSeconds(),
            audioBridge: audioBridge
        )
        try commandHistory.execute(cmd)
        activeSlingshotPreview = nil
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        lastInteractionHudReadout = String(
            format: "Launched %@ · Spin %+.1f rad/s",
            arch.compactChipTitle,
            spinRadPerSec
        )
    }

    /// 【业务意图】：在用户按住舞台腔内拖拽蓄力期间实时更新弹弓瞄准预览（零音频队列写入，仅驱动 120Hz 着色器瞄准线）。
    /// 【边界条件】：自动解析包含起点的活跃音腔索引。
    /// 【副作用说明】：更新 `activeSlingshotPreview`。
    public func updateSlingshotPreview(anchorArenaPoint: CGPoint, currentArenaPoint: CGPoint, midArenaPoint: CGPoint?) {
        let targetRotor = ArenaHitTestGeometry.resolveContainingRotorForLaunch(
            at: anchorArenaPoint,
            in: latestTelemetry
        )
        let kin = ArenaHitTestGeometry.computeSlingshotKinematics(
            anchor: anchorArenaPoint,
            release: currentArenaPoint,
            midPointSample: midArenaPoint
        )
        activeSlingshotPreview = SlingshotLaunchPreviewState(
            anchorPoint: anchorArenaPoint,
            currentDragPoint: currentArenaPoint,
            targetRotorIndex: targetRotor,
            launchVelocity: kin.velocity,
            inducedSpinRadPerSec: kin.spinRadPerSec
        )
    }

    /// 【业务意图】：在弹弓拖拽松手瞬间正式提交当前选定材质弹珠的可撤销发射指令。
    /// 【边界条件】：自动清除 `activeSlingshotPreview`。
    /// 【副作用说明】：调用 `launchSpinningMarble`。
    public func commitSlingshotRelease(anchorArenaPoint: CGPoint, releaseArenaPoint: CGPoint, midArenaPoint: CGPoint?) throws {
        let targetRotor = ArenaHitTestGeometry.resolveContainingRotorForLaunch(
            at: anchorArenaPoint,
            in: latestTelemetry
        )
        let kin = ArenaHitTestGeometry.computeSlingshotKinematics(
            anchor: anchorArenaPoint,
            release: releaseArenaPoint,
            midPointSample: midArenaPoint
        )
        activeSlingshotPreview = nil
        try launchSpinningMarble(
            inRotor: targetRotor,
            profileIndex: selectedMarbleArchetype.rawValue,
            position: anchorArenaPoint,
            velocity: kin.velocity,
            spinRadPerSec: kin.spinRadPerSec
        )
    }

    // MARK: - Gesture 2: Double-Tap Marble Removal (with Full Memento Undo/Redo)

    /// 【业务意图】：检测归一化竞技场坐标处的活跃弹珠并提交可撤销的 `RemoveMarbleHorologyCommand`。
    /// 【边界条件】：若双击位置附近无弹珠，安全返回 `false` 而不污染命令历史栈。
    /// 【副作用说明】：命中时移除弹珠、入栈备忘录命令并更新 HUD。
    @discardableResult
    public func removeMarbleNearArenaPoint(_ arenaPoint: CGPoint, hitRadius: Double = 0.16) throws -> Bool {
        let freshSnap = audioBridge.pullLatestTelemetry()
        latestTelemetry = freshSnap
        guard let hit = ArenaHitTestGeometry.hitTestActiveMarble(
            at: arenaPoint,
            in: freshSnap,
            maxHitRadius: hitRadius
        ) else {
            return false
        }

        let cmd = RemoveMarbleHorologyCommand(
            rotorIndex: hit.rotorIndex,
            slotWithinRotor: hit.slotWithinRotor,
            capturedSnapshot: hit.marble,
            timestampSeconds: clock.monotonicSeconds(),
            audioBridge: audioBridge
        )
        try commandHistory.execute(cmd)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        lastInteractionHudReadout = cmd.actionTitle
        return true
    }

    // MARK: - Gesture 3: Single-Tap 5-State Edge Acoustic Mode Cycling (Undoable)

    /// 【业务意图】：将指定转子与边索引的声学状态循环推进至下一档（`Base -> +8va -> +5th -> MutedRubber -> Transpose`）并入栈可撤销历史。
    /// 【边界条件】：转子限制在 `0..4`，边索引限制在 `0..15`。
    /// 【副作用说明】：入栈 `ValueSnapshotCommand`、无锁更新底层腔壁状态并触发棘爪触觉。
    public func cycleEdgeAcousticMode(rotorIndex: Int, edgeIndex: Int) throws {
        let safeR = min(max(rotorIndex, 0), 4)
        let safeE = min(max(edgeIndex, 0), 15)
        let prevMode = mirroredEdgeModes[safeR][safeE]
        let nextMode = prevMode.nextCycledMode

        let cmd = ValueSnapshotCommand<EdgeAcousticModeDescriptor>(
            actionTitle: "R\(safeR + 1) Edge \(safeE + 1) -> \(nextMode.shortBadge)",
            coalescingKey: nil,
            timestampSeconds: clock.monotonicSeconds(),
            previousValue: prevMode,
            targetValue: nextMode
        ) { [weak self] target in
            guard let self else { return }
            self.mirroredEdgeModes[safeR][safeE] = target
            try self.audioBridge.pushEdgeMode(
                rotorIndex: safeR,
                edgeIndex: safeE,
                modeRaw: target.rawValue,
                cycleNext: false
            )
        }

        try commandHistory.execute(cmd)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        lastInteractionHudReadout = "R\(safeR + 1) Wall #\(safeE + 1) · \(nextMode.englishTitle)"
    }

    /// 【业务意图】：在竞技场归一化单击坐标处自动拾取最近的多边形腔壁边并循环切换其五态声学模式。
    /// 【边界条件】：未命中任何边壁时安全返回 `nil`。
    /// 【副作用说明】：命中时调用 `cycleEdgeAcousticMode` 并返回切换后的新声学模式描述符。
    @discardableResult
    public func cycleNearestEdgeAtArenaPoint(
        _ arenaPoint: CGPoint,
        tolerance: Double = 0.12
    ) throws -> EdgeAcousticModeDescriptor? {
        let freshSnap = audioBridge.pullLatestTelemetry()
        latestTelemetry = freshSnap
        syncMirroredEdgeModes(from: freshSnap)

        guard let hit = ArenaHitTestGeometry.hitTestNearestPolygonEdge(
            at: arenaPoint,
            in: freshSnap,
            maxEdgeTolerance: tolerance
        ) else {
            return nil
        }
        try cycleEdgeAcousticMode(rotorIndex: hit.rotorIndex, edgeIndex: hit.edgeIndex)
        return mirroredEdgeModes[hit.rotorIndex][hit.edgeIndex]
    }

    /// 【业务意图】：查询主线程镜像缓存中指定转子边的当前声学状态。
    /// 【边界条件】：越界安全返回 `.resonantBase`。
    /// 【副作用说明】：纯只读查询。
    public func currentMirroredEdgeMode(rotorIndex: Int, edgeIndex: Int) -> EdgeAcousticModeDescriptor {
        guard (0..<5).contains(rotorIndex), (0..<16).contains(edgeIndex) else {
            return .resonantBase
        }
        return mirroredEdgeModes[rotorIndex][edgeIndex]
    }

    // MARK: - Gesture 4: Tangential Outer-Rim Scrubbing (72-Tooth Haptics + Phase-Lock BPM Return)

    /// 【业务意图】：开始外圈游标刻度环切向搓盘手势，记录起始角度桶与基准 `MasterTempoBpm`。
    /// 【边界条件】：任意竞技场坐标均可安全计算极角 `atan2`。
    /// 【副作用说明】：重置单次搓盘累积弧度与峰值角速度。
    public func beginOuterRimScrub(at arenaPoint: CGPoint) {
        let angle = Foundation.atan2(arenaPoint.y, arenaPoint.x)
        rimScrubAccumulatedRadians = 0.0
        rimScrubPeakDeltaOmega = 0.0
        rimScrubInitialTempoBpm = sessionCoordinator.value(for: .masterTempoBpm)
        rimScrubLastToothBucket = Self.toothBucket(forAngleRadians: angle)
    }

    /// 【业务意图】：推进一帧外圈切向搓盘角度变化，每跨越 1 枚 72 齿钟表棘爪即触发 `CoreHaptics` 微脉冲，并向底层转子注入角速度冲量。
    /// 【边界条件】：自动处理 `±pi` 极角跨越卷绕，防止 `2*pi` 假跳变。
    /// 【副作用说明】：推送 `pushRotorAngularImpulse`，跨越棘齿时递增 `totalRimRatchetDetentsFired`。
    public func stepOuterRimScrub(
        from previousArenaPoint: CGPoint,
        to currentArenaPoint: CGPoint,
        dtSeconds: Double
    ) throws {
        let prevTheta = Foundation.atan2(previousArenaPoint.y, previousArenaPoint.x)
        let currTheta = Foundation.atan2(currentArenaPoint.y, currentArenaPoint.x)
        var deltaTheta = currTheta - prevTheta
        while deltaTheta > Double.pi { deltaTheta -= 2.0 * Double.pi }
        while deltaTheta < -Double.pi { deltaTheta += 2.0 * Double.pi }

        rimScrubAccumulatedRadians += deltaTheta
        let safeDt = max(1.0 / 240.0, min(dtSeconds, 0.1))
        let instantOmega = min(max(deltaTheta / safeDt, -14.0), 14.0)
        if abs(instantOmega) > abs(rimScrubPeakDeltaOmega) {
            rimScrubPeakDeltaOmega = instantOmega
        }

        // 每跨过 2*pi / 72 (5 度) 游标刻度齿即触发清脆钟表棘轮触觉脉冲
        let currentBucket = Self.toothBucket(forAngleRadians: currTheta)
        if let lastBucket = rimScrubLastToothBucket, lastBucket != currentBucket {
            let crossed = min(6, abs(currentBucket - lastBucket))
            for _ in 0..<max(1, crossed) {
                totalRimRatchetDetentsFired += 1
                hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
            }
        }
        rimScrubLastToothBucket = currentBucket

        let focused = min(max(sessionCoordinator.focusedRotorIndex, 0), 4)
        try audioBridge.pushRotorAngularImpulse(
            rotorIndex: focused,
            deltaOmegaRadPerSec: Float(deltaTheta * 6.5)
        )

        if rimPhaseLockMode == .tempoNudgeCommit {
            let nudgedTempo = PolyParameterAddress.masterTempoBpm.clamp(
                rimScrubInitialTempoBpm + rimScrubAccumulatedRadians * 14.0
            )
            sessionCoordinator.setParameterLive(.masterTempoBpm, rawValue: nudgedTempo)
            lastInteractionHudReadout = String(format: "Rim Tempo Scrub · %.1f BPM", nudgedTempo)
        } else {
            lastInteractionHudReadout = String(format: "Phase Scrub %+.0f° (Locking BPM)", rimScrubAccumulatedRadians * 180.0 / Double.pi)
        }
    }

    /// 【业务意图】：结束外圈切向搓盘手势：在 `elasticTempoReturn` 模式下由底层阻尼平滑回归锁相 `MasterTempoBpm`；在 `tempoNudgeCommit` 模式下将新 `BPM` 正式提交至可撤销命令栈。
    /// 【边界条件】：微小抖动（`< 0.2 BPM`）不生成冗余撤销记录。
    /// 【副作用说明】：按锁相策略恢复基准 BPM 或提交 `commitParameterMutation`。
    public func endOuterRimScrub() {
        defer {
            rimScrubLastToothBucket = nil
            rimScrubAccumulatedRadians = 0.0
            rimScrubPeakDeltaOmega = 0.0
        }

        switch rimPhaseLockMode {
        case .elasticTempoReturn:
            sessionCoordinator.setParameterLive(.masterTempoBpm, rawValue: rimScrubInitialTempoBpm)
            lastInteractionHudReadout = String(
                format: "Phase-Locked Return · %.1f BPM",
                rimScrubInitialTempoBpm
            )
        case .tempoNudgeCommit:
            let finalTempo = PolyParameterAddress.masterTempoBpm.clamp(
                rimScrubInitialTempoBpm + rimScrubAccumulatedRadians * 14.0
            )
            sessionCoordinator.commitParameterMutation(
                .masterTempoBpm,
                from: rimScrubInitialTempoBpm,
                to: finalTempo
            )
            lastInteractionHudReadout = String(format: "Committed %.1f BPM", finalTempo)
        }
    }

    private func syncMirroredEdgeModes(from frame: PolyArenaTelemetryFrameC) {
        let rotors = ArenaHitTestGeometry.unpackRotors(from: frame)
        for (rIdx, rotor) in rotors.enumerated() where rIdx < 5 {
            for eIdx in 0..<16 {
                let raw = ArenaHitTestGeometry.readEdgeMode(of: rotor, edgeIndex: eIdx)
                mirroredEdgeModes[rIdx][eIdx] = EdgeAcousticModeDescriptor(rawValue: raw % 5) ?? .resonantBase
            }
        }
    }

    private static func toothBucket(forAngleRadians theta: Double) -> Int {
        let normalized = (theta + Double.pi) / (2.0 * Double.pi)
        return Int(Foundation.floor(normalized * 72.0))
    }
}
