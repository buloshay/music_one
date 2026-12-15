import CoreGraphics
import Foundation
import Observation

/// 【职责说明】：描述单个主舞台转子已注入的欧几里得异形配置快照（为 `nil` 表示该转子处于常规正多边形状态），用于支持完整的单步撤销与重做。
/// 【设计模式】：备忘录值对象（GoF Memento Value Snapshot for Euclidean Rotor Injection）。
/// 【设计原则】：遵循单一职责原则（SRP），完整捕获边数参数值与可选欧几里得几何参数。
public struct RotorGeometryMemento: Sendable, Equatable {
    /// 目标转子槽位
    public let slot: RotorInjectionSlot
    /// 该转子对应的多边形边数参数值
    public let regularSidesParameterValue: Double
    /// 若先前已注入欧几里得异形腔，保存其脉冲/步数/星形凹陷配置；否则为 `nil`
    public let customEuclideanSpec: (pulses: Int, steps: Int, starIndentation: Double)?

    /// 自定义判等（支持元组字段比较）
    public static func == (lhs: RotorGeometryMemento, rhs: RotorGeometryMemento) -> Bool {
        guard lhs.slot == rhs.slot &&
              abs(lhs.regularSidesParameterValue - rhs.regularSidesParameterValue) < 1.0e-6 else {
            return false
        }
        switch (lhs.customEuclideanSpec, rhs.customEuclideanSpec) {
        case (.none, .none):
            return true
        case let (.some(a), .some(b)):
            return a.pulses == b.pulses && a.steps == b.steps && abs(a.starIndentation - b.starIndentation) < 1.0e-6
        default:
            return false
        }
    }
}

/// 【职责说明】：封装将欧几里得异形/星形谐振腔一键注入主舞台任意转子（`Rotor 0..4`）的可逆命令。
/// 【设计模式】：命令模式具体实现（GoF Concrete Command — Reversible Euclidean Rotor Injection）。
/// 【设计原则】：遵循原子性原则，正向写入异形几何并在逆向撤销时精确恢复先前的正多边形或旧异形腔。
@MainActor
public final class EuclideanRotorInjectionCommand: UndoableHorologyCommand {
    /// 面向命令历史栈的英文标题
    public let actionTitle: String
    /// 离散转子注入动作不跨次合并
    public let coalescingKey: String? = nil
    /// 命令单调时间戳
    public let timestampSeconds: Double

    private let previousMemento: RotorGeometryMemento
    private let targetMemento: RotorGeometryMemento
    private let applyHandler: @MainActor (RotorGeometryMemento) throws -> Void

    /// 【业务意图】：捕获转子注入前后的几何备忘录构造可逆命令。
    /// 【边界条件】：若底层无锁环瞬时满载，透传结构化 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：持有主线程转子配置回放闭包。
    public init(
        actionTitle: String,
        timestampSeconds: Double,
        previousMemento: RotorGeometryMemento,
        targetMemento: RotorGeometryMemento,
        applyHandler: @escaping @MainActor (RotorGeometryMemento) throws -> Void
    ) {
        self.actionTitle = actionTitle
        self.timestampSeconds = timestampSeconds
        self.previousMemento = previousMemento
        self.targetMemento = targetMemento
        self.applyHandler = applyHandler
    }

    /// 正向应用新锻造的欧几里得异形谐振腔至目标转子
    public func applyForward() throws {
        try applyHandler(targetMemento)
    }

    /// 逆向撤销恢复目标转子先前的几何构型
    public func revertBackward() throws {
        try applyHandler(previousMemento)
    }

    /// 离散注入命令不合并
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：统一编排 Piece 3（`EuclideanMicrotonal` 欧几里得异形腔锻造、纯律 `Tonnetz` 晶格与 Sethares 拍频协和度实验台）的窄门面控制器。
/// 【设计模式】：外观模式与多态策略协调器（GoF Facade — `MicrotonalForgeFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）、开闭原则（OCP）与 `Canvas` 零数学求值铁律，11 种微音律全部经由 `TemperamentStrategyRegistry` 多态解析（零巨型 `switch`）。
@MainActor
@Observable
public final class MicrotonalForgeFacade: MicrotonalForgeFacadeProtocol {
    // MARK: - Euclidean Forge State (k in 2..12, n in 3..16)

    /// 当前欧几里得脉冲数 `k`（合法闭区间 `2...12`）
    public private(set) var forgePulses: Int = 5
    /// 当前欧几里得步进总数 `n`（合法闭区间 `3...16`）
    public private(set) var forgeSteps: Int = 8
    /// 当前相位旋转步进偏移 `0..<n`
    public private(set) var forgePhaseRotation: Int = 0
    /// 当前星形向心凹陷系数 `[0.0, 0.42]`
    public private(set) var forgeStarIndentation: Double = 0.22
    /// 当前选中的一键注入目标转子槽位（`Rotor 0..4`）
    public var targetInjectionRotor: RotorInjectionSlot = .rotor0
    /// 最新预计算的闭合无自交欧几里得腔体蓝图
    public private(set) var forgedBlueprint: EuclideanCavityBlueprint
    /// 最新预计算的计算几何拓扑与 `< 1e-6` 单位外法线精度审计报告
    public private(set) var forgedGeometryAudit: EuclideanGeometryAuditReport
    /// 记录五大转子当前已注入的自定义欧几里得几何记录（用于 UI 徽章与精确撤销恢复）
    public private(set) var injectedRotorSpecs: [RotorInjectionSlot: (pulses: Int, steps: Int, starIndentation: Double)] = [:]
    /// 最近一次锻造或注入状态英文读数
    public private(set) var lastForgeStatusReadout: String = "READY · E(5,8) STAR CAVITY"

    // MARK: - 11 OCP Temperaments & Sethares Dissonance State

    /// 当前用于求解 Sethares 粗糙度曲线的泛音谱输入源模式
    public private(set) var spectrumSource: DissonanceSpectrumSource = .liveLuthieryResonator
    /// 当前是否已启用“Snap Scale to Minima Valleys”零拍频凹槽吸附音阶覆盖
    public private(set) var isScaleSnappedToValleys: Bool = false
    /// 最新预计算的粗糙度曲线采样点数组
    public private(set) var roughnessCurveSamples: [RoughnessCurveSample] = []
    /// 最新预提取的显著局部协和极小值凹槽列表
    public private(set) var consonanceValleys: [ConsonanceValleyMinimum] = []
    /// 最新预计算的凹槽吸附寻优与 `.scl` 调音表报告
    public private(set) var scaleOptimizationReport: SnappedScaleOptimizationReport
    /// 供 `SensoryDissonanceCurveCanvas` 直接零计算绘制的几何坐标快照
    public private(set) var dissonancePlotGeometry: PrecomputedDissonancePlotGeometry

    // MARK: - 5-Limit / 7-Limit Tonnetz Harmonic Lattice State

    /// 当前纯律音网谐波上限模式（5-Limit 欧拉晶格 vs 7-Limit 自然七度晶格）
    public private(set) var tonnetzLimitMode: TonnetzLimitMode = .fiveLimitEuler
    /// 最新预计算的纯律音网节点、连边与可点按和弦三角形拓扑快照
    public private(set) var tonnetzTopology: TonnetzTopologySnapshot
    /// 当前在音网上点选激活的节点/和弦三角形与高亮连边状态
    public private(set) var tonnetzSelection: TonnetzSelectionSnapshot

    // MARK: - Compact Sub-Tab & Fault-Diagnosis Repair Drawer

    /// 紧凑 iPhone 单栏视口下的当前二级仪器标签
    public var activeInspectorTab: MicrotonalInspectorTab = .tonnetzLattice
    /// 当前激活的微音律或欧几里得故障诊断课程（覆盖第 III 章 `L13..L18` 与第 VI 章 `L31..L36`）
    public private(set) var activeFaultLesson: InteractiveHorologyLesson?
    /// 当前故障课程的实时物理评估结果
    public private(set) var activeLessonEvaluation: LessonDiagnosisEvaluationResult?

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let luthieryFacade: ModalLuthieryFacade
    private let audioBridge: any PolyAudioBridgeProtocol
    private let commandHistory: HorologyCommandHistory
    private let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    private let clock: any HorologyClockProtocol
    private let strategyRegistry: TemperamentStrategyRegistry

    /// 当前引擎激活的微音律强类型描述符
    public var activeTemperament: MicrotonalTemperamentDescriptor {
        let raw = Int(sessionCoordinator.value(for: .temperamentIndex).rounded())
        let clamped = min(max(raw, 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
        return MicrotonalTemperamentDescriptor(rawValue: clamped) ?? .fiveLimitJust
    }

    /// 通过 `TemperamentStrategyRegistry` 多态获取的当前生效音律策略（若开启凹槽吸附则返回 `CustomValleySnappedTemperamentStrategy`，零巨型 `switch`）
    public var activeTemperamentStrategy: any TemperamentTuningStrategy {
        if isScaleSnappedToValleys {
            return scaleOptimizationReport.snappedStrategy
        }
        return strategyRegistry.strategy(for: activeTemperament)
    }

    /// 已通过 OCP 注册表装载的全部 11 种历史与世界微音律策略实例
    public var registeredTemperamentStrategies: [any TemperamentTuningStrategy] {
        strategyRegistry.allRegisteredStrategies
    }

    /// 微音律狼音消解（`L13..L18`）与欧几里得齿轮切分（`L31..L36`）专属交互故障课程集
    public var microtonalAndEuclideanLessons: [InteractiveHorologyLesson] {
        InteractiveHorologyCurriculum.lessons(in: .microtonalBeatingResolution) +
        InteractiveHorologyCurriculum.lessons(in: .planetaryEuclideanEscapement)
    }

    /// 【业务意图】：通过构造器依赖注入组装 Piece 3 门面并立即完成欧几里得腔体、纯律音网与 Sethares 粗糙度曲线的首帧预计算。
    /// 【边界条件】：所有参数与 `PolyBoxSessionCoordinator`、`ModalLuthieryFacade` 实时同步。
    /// 【副作用说明】：生成全套只读绘图快照。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        luthieryFacade: ModalLuthieryFacade,
        audioBridge: any PolyAudioBridgeProtocol,
        commandHistory: HorologyCommandHistory,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        clock: any HorologyClockProtocol,
        strategyRegistry: TemperamentStrategyRegistry = .shared
    ) {
        self.sessionCoordinator = sessionCoordinator
        self.luthieryFacade = luthieryFacade
        self.audioBridge = audioBridge
        self.commandHistory = commandHistory
        self.hapticsSynthesizer = hapticsSynthesizer
        self.clock = clock
        self.strategyRegistry = strategyRegistry

        let initialBp: EuclideanCavityBlueprint
        do {
            initialBp = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
                pulses: 5,
                steps: 8,
                phaseRotationSteps: 0,
                starIndentation: 0.22
            )
        } catch {
            initialBp = EuclideanCavityBlueprint(
                pulses: 3,
                steps: 3,
                phaseRotationSteps: 0,
                starIndentation: 0.0,
                binaryNecklaceNotation: "x x x",
                stepPulseMask: [true, true, true],
                vertexAnglesRadians: [0.0, 2.094395, 4.188790],
                vertices: [
                    CGPoint(x: 0.82, y: 0.0),
                    CGPoint(x: -0.41, y: 0.71014),
                    CGPoint(x: -0.41, y: -0.71014)
                ],
                outwardUnitNormals: [
                    CGVector(dx: 0.5, dy: 0.8660254),
                    CGVector(dx: -1.0, dy: 0.0),
                    CGVector(dx: 0.5, dy: -0.8660254)
                ],
                interOnsetStepIntervals: [1, 1, 1],
                enclosedArea: 0.8735,
                billiardMeanFreePath: 0.642
            )
        }
        self.forgedBlueprint = initialBp
        self.forgedGeometryAudit = EuclideanCavityForgeEngine.auditBlueprintGeometry(initialBp)

        let initRoot = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let initTopo = TonnetzLatticeBuilder.buildTopology(
            limitMode: .fiveLimitEuler,
            rootMidi: initRoot,
            fifthRadius: 2,
            thirdRadius: 1
        )
        self.tonnetzTopology = initTopo
        self.tonnetzSelection = Self.makeDefaultCenterSelection(in: initTopo)

        let initSpec = luthieryFacade.currentEigenSpectrum
        let initOpt = SensoryDissonanceAnalyzer.optimizeScaleToMinimaValleys(
            temperament: .fiveLimitJust,
            rootMidi: initRoot,
            spectrum: initSpec
        )
        self.scaleOptimizationReport = initOpt
        self.dissonancePlotGeometry = PrecomputedDissonancePlotGeometry(
            maxDisplayedRatio: 2.25,
            terrainPolyline: [],
            valleyMarkers: [],
            scalePins: []
        )

        recomputeAllPrecomputedSnapshots()
    }

    // MARK: - Precomputation Pipeline (Zero Math Inside Canvas!)

    /// 【业务意图】：在微音律、主音、制琴模态谱、频谱源或音网模式变更时一次性刷新粗糙度地形、凹槽标记、音网拓扑与课程评估快照。
    /// 【边界条件】：所有输入数值自动安全钳位，输出 100% 有限浮点数。
    /// 【副作用说明】：刷新 `forgedBlueprint`、`roughnessCurveSamples`、`consonanceValleys`、`dissonancePlotGeometry` 与 `tonnetzTopology`。
    public func recomputeAllPrecomputedSnapshots() {
        luthieryFacade.recomputeAllPrecomputedSnapshots()
        rebuildEuclideanBlueprint()
        rebuildTonnetzSnapshots()
        rebuildDissonanceAndScaleSnapshots()
        refreshActiveLessonEvaluation()
    }

    // MARK: - Criterion 1: Euclidean Polygon Forge (k in [2, 12], n in [3, 16]) & Rotor 0..4 Injection

    /// 【业务意图】：满足 `MicrotonalForgeFacadeProtocol`，锻造并返回欧几里得 $E(k, n)$ 异形腔顶点极角序列（弧度）。
    /// 【边界条件】：`pulses < 2` 或 `steps < 3` 时显式抛出 `PolyBoxError.degeneratePolygonGeometry`。
    /// 【副作用说明】：同步更新当前锻造盘蓝图快照。
    public func forgeEuclideanVertexAngles(pulses: Int, steps: Int) throws -> [Double] {
        let bp = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
            pulses: pulses,
            steps: steps,
            phaseRotationSteps: forgePhaseRotation,
            starIndentation: forgeStarIndentation
        )
        self.forgePulses = bp.pulses
        self.forgeSteps = bp.steps
        self.forgedBlueprint = bp
        self.forgedGeometryAudit = EuclideanCavityForgeEngine.auditBlueprintGeometry(bp)
        return bp.vertexAnglesRadians
    }

    /// 【业务意图】：实时调节欧几里得脉冲数 `k in [2, 12]`、步数 `n in [3, 16]`、相位偏移或星形凹陷系数 `[0.0, 0.42]`。
    /// 【边界条件】：当 `steps` 缩小时自动将 `pulses` 安全限制在 `min(12, steps)` 以保证有效多边形拓扑。
    /// 【副作用说明】：立即重算闭合多边形蓝图与单位外法线审计报告。
    public func updateForgeParameters(
        pulses: Int? = nil,
        steps: Int? = nil,
        phaseRotation: Int? = nil,
        starIndentation: Double? = nil
    ) {
        let nextSteps = min(max(steps ?? forgeSteps, 3), 16)
        let requestedPulses = pulses ?? forgePulses
        let nextPulses = min(max(requestedPulses, 2), min(12, nextSteps))
        let nextRot = ((phaseRotation ?? forgePhaseRotation) % nextSteps + nextSteps) % nextSteps
        let nextStar = min(max(starIndentation ?? forgeStarIndentation, 0.0), 0.42)

        guard nextSteps != forgeSteps ||
              nextPulses != forgePulses ||
              nextRot != forgePhaseRotation ||
              abs(nextStar - forgeStarIndentation) > 1.0e-5 else {
            return
        }

        forgeSteps = nextSteps
        forgePulses = nextPulses
        forgePhaseRotation = nextRot
        forgeStarIndentation = nextStar
        rebuildEuclideanBlueprint()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：一键套用世界传统打击乐或钟表擒纵欧几里得项链原型。
    /// 【边界条件】：自动对齐 `pulses`、`steps`、默认旋转步数与推荐星形凹陷度。
    /// 【副作用说明】：刷新 `forgedBlueprint` 与 HUD 状态读数。
    public func applyCuratedNecklace(_ archetype: EuclideanNecklaceArchetype) {
        forgeSteps = min(max(archetype.steps, 3), 16)
        forgePulses = min(max(archetype.pulses, 2), min(12, forgeSteps))
        forgePhaseRotation = archetype.defaultRotation
        forgeStarIndentation = min(max(archetype.recommendedStarIndentation, 0.0), 0.42)
        rebuildEuclideanBlueprint()
        lastForgeStatusReadout = "LOADED · \(archetype.englishTitle.uppercased())"
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：将当前锻造完毕的闭合无自交欧几里得谐振腔一键注入主舞台任意转子（`Rotor 0..4`），并记录可多步 Undo/Redo 的命令历史。
    /// 【边界条件】：若目标转子原本处于关闭态（`sides < 3`），注入时自动激活其声学边数并补投一颗硼硅玻璃试听弹珠。
    /// 【副作用说明】：压入 `EuclideanRotorInjectionCommand`、推送无锁 `ConfigureEuclideanRotor` 指令并触发凸轮触觉。
    public func injectForgedCavityIntoRotor(_ slot: RotorInjectionSlot? = nil) throws {
        let resolvedSlot = slot ?? targetInjectionRotor
        targetInjectionRotor = resolvedSlot

        let addr = resolvedSlot.sidesParameterAddress
        let prevSidesVal = sessionCoordinator.value(for: addr)
        let prevCustom = injectedRotorSpecs[resolvedSlot]

        let prevMemento = RotorGeometryMemento(
            slot: resolvedSlot,
            regularSidesParameterValue: prevSidesVal,
            customEuclideanSpec: prevCustom
        )

        let activeRegularEquivalent = Double(min(max(forgedBlueprint.vertices.count, 3), 12))
        let targetSpec = (
            pulses: forgedBlueprint.pulses,
            steps: forgedBlueprint.steps,
            starIndentation: forgedBlueprint.starIndentation
        )
        let targetMemento = RotorGeometryMemento(
            slot: resolvedSlot,
            regularSidesParameterValue: activeRegularEquivalent,
            customEuclideanSpec: targetSpec
        )

        let title = "Inject E(\(targetSpec.pulses),\(targetSpec.steps)) -> \(resolvedSlot.shortLabel)"
        let cmd = EuclideanRotorInjectionCommand(
            actionTitle: title,
            timestampSeconds: clock.monotonicSeconds(),
            previousMemento: prevMemento,
            targetMemento: targetMemento
        ) { [weak self] applied in
            guard let self else { return }
            let paramAddr = applied.slot.sidesParameterAddress
            self.sessionCoordinator.setParameterLive(paramAddr, rawValue: applied.regularSidesParameterValue)
            if let euc = applied.customEuclideanSpec {
                try self.audioBridge.pushEuclideanRotor(
                    rotorIndex: applied.slot.rawValue,
                    pulses: euc.pulses,
                    steps: euc.steps,
                    starIndentation: Float(euc.starIndentation)
                )
                self.injectedRotorSpecs[applied.slot] = euc
                self.lastForgeStatusReadout = String(
                    format: "INJECTED E(%d,%d) -> %@",
                    euc.pulses,
                    euc.steps,
                    applied.slot.shortLabel
                )
            } else {
                // setParameterLive(.rotorKSides) 在底层 C++17 自动调用 setRotorPolygonSides 恢复正多边形
                self.injectedRotorSpecs.removeValue(forKey: applied.slot)
                self.lastForgeStatusReadout = "RESTORED \(applied.slot.shortLabel) REGULAR"
            }
        }

        try commandHistory.execute(cmd)

        // 若该转子此前处于 OFF (< 3 边)，自动播入一颗初始切向弹珠使其立即发声旋转
        if prevSidesVal < 2.5 {
            try audioBridge.pushSpawnMarble(
                rotorIndex: resolvedSlot.rawValue,
                massProfileRaw: 0,
                posX: 0.08,
                posY: 0.06,
                velX: 1.35,
                velY: -0.92
            )
        }
        sessionCoordinator.focusedRotorIndex = resolvedSlot.rawValue
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    // MARK: - Criterion 4 & 2: 11 OCP Temperament Strategies & Sethares Valley Snapping

    /// 【业务意图】：满足 `MicrotonalForgeFacadeProtocol`，通过多态策略表切换微音律并同步无锁实时引擎与可撤销命令栈。
    /// 【边界条件】：切换基准律制时自动解除旧的凹槽吸附覆盖，并在策略支持 7-Limit 时联动切入 `7-Limit Septimal` 音网视角。
    /// 【副作用说明】：提交 `ValueSnapshotCommand`、更新 `.temperamentIndex` 并重算粗糙度与音阶阶梯。
    public func applyTemperament(_ temperament: MicrotonalTemperamentDescriptor) throws {
        let prevRaw = sessionCoordinator.value(for: .temperamentIndex)
        let targetRaw = Double(temperament.rawValue)
        let wasSnapped = isScaleSnappedToValleys

        if abs(prevRaw - targetRaw) < 1.0e-5 && !wasSnapped {
            return
        }

        let polyStrategy = strategyRegistry.strategy(for: temperament)
        let cmd = ValueSnapshotCommand<Double>(
            actionTitle: "Tuning · \(temperament.shortBadge)",
            timestampSeconds: clock.monotonicSeconds(),
            previousValue: prevRaw,
            targetValue: targetRaw
        ) { [weak self] appliedVal in
            guard let self else { return }
            self.isScaleSnappedToValleys = false
            self.sessionCoordinator.setParameterLive(.temperamentIndex, rawValue: appliedVal)
            let appliedDesc = MicrotonalTemperamentDescriptor(rawValue: Int(appliedVal.rounded())) ?? .fiveLimitJust
            let resolvedStrat = self.strategyRegistry.strategy(for: appliedDesc)
            if resolvedStrat.supportsSeptimalHarmony {
                self.tonnetzLimitMode = .sevenLimitSeptimal
            }
            self.recomputeAllPrecomputedSnapshots()
        }

        try commandHistory.execute(cmd)
        if polyStrategy.supportsSeptimalHarmony {
            tonnetzLimitMode = .sevenLimitSeptimal
            rebuildTonnetzSnapshots()
        }
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：切换馈入 Sethares 拍频粗糙度分析器的泛音谱来源（实时制琴谐振体 / 理想整数谐波列 / 拉伸青铜甘美兰板）。
    /// 【边界条件】：切换后若已处于凹槽吸附态则同步在新泛音谱上重新吸附凹槽。
    /// 【副作用说明】：立即重算 `roughnessCurveSamples`、`consonanceValleys` 与 `dissonancePlotGeometry`。
    public func setSpectrumSource(_ source: DissonanceSpectrumSource) {
        guard spectrumSource != source else { return }
        spectrumSource = source
        rebuildDissonanceAndScaleSnapshots()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：执行一键“Snap Scale to Minima Valleys”，将当前音阶各音级对齐至当前泛音谱的局部粗糙度极小值凹槽并记录可撤销历史。
    /// 【边界条件】：支持多步 Undo/Redo 在原生律制与零拍频凹槽吸附音阶之间无损往返切换。
    /// 【副作用说明】：压入 `ValueSnapshotCommand<Bool>`、激活 `CustomValleySnappedTemperamentStrategy` 并立即触发零拍频双音/三音试听。
    public func snapScaleToMinimaValleys() throws {
        let prevFlag = isScaleSnappedToValleys
        let targetFlag = !prevFlag
        let cmdTitle = targetFlag
            ? "Snap \(activeTemperament.shortBadge) to Minima Valleys"
            : "Restore Nominal \(activeTemperament.shortBadge)"

        let cmd = ValueSnapshotCommand<Bool>(
            actionTitle: cmdTitle,
            timestampSeconds: clock.monotonicSeconds(),
            previousValue: prevFlag,
            targetValue: targetFlag
        ) { [weak self] snapped in
            guard let self else { return }
            self.isScaleSnappedToValleys = snapped
            self.rebuildDissonanceAndScaleSnapshots()
        }

        try commandHistory.execute(cmd)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        auditionActiveScaleChord()
    }

    /// 【业务意图】：按当前生效的多态微音律策略（原生律制或凹槽吸附定制律制）触发主和弦骨架精确赫兹模态试听。
    /// 【边界条件】：直接发送未舍入的精确浮点赫兹频率至底层 `ModalPercussionPool`。
    /// 【副作用说明】：向无锁音频桥投递 3 至 4 条精确频率敲击指令。
    public func auditionActiveScaleChord() {
        let strategy = activeTemperamentStrategy
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let midDeg = max(1, strategy.degreesPerPeriod / 2)
        let fifthDeg = min(strategy.degreesPerPeriod, max(2, (strategy.degreesPerPeriod * 2) / 3))
        let degreesToPlay = [0, midDeg, fifthDeg, strategy.degreesPerPeriod]
        let pans: [Float] = [-0.45, -0.15, 0.18, 0.48]

        for (idx, deg) in degreesToPlay.enumerated() {
            let pitch = strategy.quantizePitch(
                degreeIndex: deg,
                periodShift: 0,
                rootMidi: rootMidi,
                referenceA4Hz: 440.0
            )
            do {
                try audioBridge.pushExternalFrequencyHz(
                    pitch.frequencyHz,
                    velocity: Float(0.82 - Double(idx) * 0.05),
                    stereoPan: pans[idx % pans.count]
                )
            } catch {
                break
            }
        }
    }

    // MARK: - Criterion 3: Tonnetz 5-Limit / 7-Limit Node & Chord Triangle Tap Audition

    /// 【业务意图】：切换 `Tonnetz` 晶格的素数谐波维度（`5-Limit Euler` vs `7-Limit Septimal`）。
    /// 【边界条件】：切换至 `7-Limit` 时自动展示 `7:4` 自然小七度谐波边与 `4:5:6:7` 自然七和弦三角形。
    /// 【副作用说明】：重建 `tonnetzTopology` 并默认聚焦中心纯律和弦。
    public func setTonnetzLimitMode(_ mode: TonnetzLimitMode) {
        guard tonnetzLimitMode != mode else { return }
        tonnetzLimitMode = mode
        rebuildTonnetzSnapshots()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：处理用户在 `TonnetzLatticeCanvas` 上的归一化坐标点按，自动识别单节点或纯律和弦三角形，高亮纯五度/大三度/自然七度连接边并立即并发激发纯律模态和弦试听。
    /// 【边界条件】：当点击落在空白边缘时自动吸附至最近有理节点，保证每次点按均有即时纯律声学响应。
    /// 【副作用说明】：更新 `tonnetzSelection`、触发棘爪触觉并向音频桥发送精确整数比赫兹脉冲组。
    public func handleTonnetzTap(at normalizedPoint: CGPoint) {
        let clamped = CGPoint(
            x: min(max(normalizedPoint.x, 0.0), 1.0),
            y: min(max(normalizedPoint.y, 0.0), 1.0)
        )
        let hit = TonnetzLatticeBuilder.hitTest(normalizedTap: clamped, in: tonnetzTopology)
        if let node = hit.hitNode {
            activateTonnetzNode(node, triggerAudio: true)
        } else if let tri = hit.hitTriangle {
            activateTonnetzTriangle(tri, triggerAudio: true)
        } else if let nearest = tonnetzTopology.nodes.min(by: {
            hypot($0.normalizedPosition.x - clamped.x, $0.normalizedPosition.y - clamped.y) <
            hypot($1.normalizedPosition.x - clamped.x, $1.normalizedPosition.y - clamped.y)
        }) {
            activateTonnetzNode(nearest, triggerAudio: true)
        }
    }

    /// 【业务意图】：按节点 ID 显式选中并激发纯律晶格节点（同时高亮其关联的全部 `3:2` / `5:4` / `6:5` / `7:4` 连接边）。
    /// 【边界条件】：ID 不存在时安全空操作。
    /// 【副作用说明】：更新 `tonnetzSelection` 并按需触发与主音 `1/1` 的纯律双音共鸣试听。
    public func selectTonnetzNode(withID nodeID: String, triggerAudio: Bool = true) {
        guard let node = tonnetzTopology.nodes.first(where: { $0.id == nodeID }) else { return }
        activateTonnetzNode(node, triggerAudio: triggerAudio)
    }

    /// 【业务意图】：按三角形 ID 显式选中并并发试听纯律三和弦或自然七和弦三角形（`4:5:6`、`10:12:15` 或 `4:5:6:7`）。
    /// 【边界条件】：ID 不存在时安全空操作。
    /// 【副作用说明】：高亮围成该和弦三角形的全部谐波连边并触发多声部纯律模态发声。
    public func selectTonnetzChordTriangle(withID triangleID: String, triggerAudio: Bool = true) {
        guard let tri = tonnetzTopology.triangles.first(where: { $0.id == triangleID }) else { return }
        activateTonnetzTriangle(tri, triggerAudio: triggerAudio)
    }

    // MARK: - Fault-Diagnosis & Repair Drawer (Chapters III & VI)

    /// 【业务意图】：载入一节微音律拍频或欧几里得行星切分故障课程。
    /// 【边界条件】：自动加载基准机芯与损坏覆写参数。
    /// 【副作用说明】：刷新全部预计算图谱并开启实时达标校验。
    public func activateFaultLesson(_ lesson: InteractiveHorologyLesson) {
        activeFaultLesson = lesson
        isScaleSnappedToValleys = false
        HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        recomputeAllPrecomputedSnapshots()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：对当前故障课程一键执行大师参考修复并压入可撤销宏命令历史。
    /// 【边界条件】：未激活课程时安全返回。
    /// 【副作用说明】：执行 `CompositeHorologyCommand` 并刷新定量验收绿灯。
    public func applyReferenceSolutionForActiveLesson() throws {
        try HorologyFaultLessonSessionHelper.applyReferenceRepairIfActive(
            activeLesson: activeFaultLesson,
            coordinator: sessionCoordinator,
            commandHistory: commandHistory,
            haptics: hapticsSynthesizer,
            timestampSeconds: clock.monotonicSeconds()
        ) { [weak self] in self?.recomputeAllPrecomputedSnapshots() }
    }

    /// 【业务意图】：退出当前故障课程抽屉模式。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：清空 `activeFaultLesson` 与评估状态。
    public func clearActiveFaultLesson() {
        activeFaultLesson = nil
        activeLessonEvaluation = nil
    }

    // MARK: - Private Snapshot Builders

    private func activeEvaluationSpectrum() -> (spectrum: ModalEigenSpectrum, label: String) {
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let rootHz = 440.0 * Foundation.pow(2.0, Double(rootMidi - 69) / 12.0)

        switch spectrumSource {
        case .liveLuthieryResonator:
            return (luthieryFacade.currentEigenSpectrum, luthieryFacade.activeBodyDescriptor.compactBadge)
        case .idealHarmonicSeries:
            return (.idealHarmonicSeries(fundamentalHz: rootHz, partialCount: 8), "Harmonic 1..8")
        case .stretchedBronzePlate:
            return (.stretchedGamelanBronzePlate(fundamentalHz: rootHz, stretchExponent: 0.048, partialCount: 8), "Stretched Bronze")
        }
    }

    private func rebuildEuclideanBlueprint() {
        do {
            let bp = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
                pulses: forgePulses,
                steps: forgeSteps,
                phaseRotationSteps: forgePhaseRotation,
                starIndentation: forgeStarIndentation
            )
            self.forgedBlueprint = bp
            self.forgedGeometryAudit = EuclideanCavityForgeEngine.auditBlueprintGeometry(bp)
        } catch {
            // 参数在入口已钳位至 k in [2,12], n in [3,16]，安全保留上一帧有效蓝图
        }
    }

    private func rebuildTonnetzSnapshots() {
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let topo = TonnetzLatticeBuilder.buildTopology(
            limitMode: tonnetzLimitMode,
            rootMidi: rootMidi,
            fifthRadius: 2,
            thirdRadius: 1
        )
        self.tonnetzTopology = topo

        // 若旧选中三角形或节点在新拓扑中依然存在则无损延续其频率与高亮边
        if let activeTriID = tonnetzSelection.activeTriangleID,
           let matchedTri = topo.triangles.first(where: { $0.id == activeTriID }) {
            activateTonnetzTriangle(matchedTri, triggerAudio: false)
        } else if let primaryNodeID = tonnetzSelection.highlightedNodeIDs.first,
                  tonnetzSelection.activeTriangleID == nil,
                  let matchedNode = topo.nodes.first(where: { $0.id == primaryNodeID }) {
            activateTonnetzNode(matchedNode, triggerAudio: false)
        } else {
            self.tonnetzSelection = Self.makeDefaultCenterSelection(in: topo)
        }
    }

    private func rebuildDissonanceAndScaleSnapshots() {
        let (spec, specLabel) = activeEvaluationSpectrum()
        let temp = activeTemperament
        let baseStrategy = strategyRegistry.strategy(for: temp)
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let maxDispRatio = baseStrategy.periodRatio > 2.4 ? 3.12 : 2.25

        let (curve, valleys) = SensoryDissonanceAnalyzer.computeRoughnessCurveAndValleys(
            spectrum: spec,
            maxRatio: maxDispRatio,
            sampleCount: 191
        )
        self.roughnessCurveSamples = curve
        self.consonanceValleys = valleys

        let opt = SensoryDissonanceAnalyzer.optimizeScaleToMinimaValleys(
            temperament: temp,
            rootMidi: rootMidi,
            spectrum: spec,
            resonatorLabel: specLabel
        )
        self.scaleOptimizationReport = opt

        // 预计算归一化画布几何 [0, 1] x [0, 1]，杜绝在 Canvas 内部调用 log2
        let maxCents = max(1.0, 1200.0 * Foundation.log2(maxDispRatio))
        func normX(forRatio r: Double) -> CGFloat {
            let c = 1200.0 * Foundation.log2(max(1.0, r))
            return CGFloat(min(max(c / maxCents, 0.0), 1.0))
        }
        func normY(forNormalizedRoughness nr: Double) -> CGFloat {
            // 粗糙度越高越靠近画布顶端 (0.08)，零拍频谷底靠近底端 (0.92)
            CGFloat(0.92 - min(max(nr, 0.0), 1.0) * 0.82)
        }

        let polyline: [CGPoint] = curve.map { sample in
            CGPoint(x: normX(forRatio: sample.frequencyRatio), y: normY(forNormalizedRoughness: sample.normalizedRoughness))
        }

        let peakRaw = max(1.0e-9, curve.map(\.rawRoughness).max() ?? 1.0)
        var builtMarkers: [PrecomputedValleyMarker] = []
        for (idx, valley) in valleys.prefix(8).enumerated() {
            let shortLabel = Self.compactValleyTag(for: valley)
            builtMarkers.append(
                PrecomputedValleyMarker(
                    id: valley.id,
                    normalizedX: normX(forRatio: valley.frequencyRatio),
                    normalizedY: normY(forNormalizedRoughness: valley.valleyDepthNormalized),
                    frequencyRatio: valley.frequencyRatio,
                    shortTag: shortLabel,
                    staggerRow: idx % 2
                )
            )
        }

        let pins: [PrecomputedScaleDegreePin] = opt.degreeEntries.map { entry in
            let nomRoughNorm = SensoryDissonanceAnalyzer.evaluateDyadRoughness(
                spectrum: spec,
                intervalRatio: entry.nominalRatio
            ) / peakRaw
            let snapRoughNorm = SensoryDissonanceAnalyzer.evaluateDyadRoughness(
                spectrum: spec,
                intervalRatio: entry.modalSnappedRatio
            ) / peakRaw
            let shifted = abs(1200.0 * Foundation.log2(entry.modalSnappedRatio / max(1.0, entry.nominalRatio))) >= 1.5
            return PrecomputedScaleDegreePin(
                id: entry.degreeIndex,
                nominalX: normX(forRatio: entry.nominalRatio),
                nominalY: normY(forNormalizedRoughness: nomRoughNorm),
                snappedX: normX(forRatio: entry.modalSnappedRatio),
                snappedY: normY(forNormalizedRoughness: snapRoughNorm),
                didShiftToValley: shifted
            )
        }

        self.dissonancePlotGeometry = PrecomputedDissonancePlotGeometry(
            maxDisplayedRatio: maxDispRatio,
            terrainPolyline: polyline,
            valleyMarkers: builtMarkers,
            scalePins: pins
        )
    }

    private func activateTonnetzNode(_ node: TonnetzLatticeNode, triggerAudio: Bool) {
        let incidentEdges = tonnetzTopology.edges.filter {
            $0.fromNodeID == node.id || $0.toNodeID == node.id
        }
        var neighborNodes: Set<String> = [node.id]
        var edgeIDs = Set<String>()
        var axisNames: [String] = []

        for edge in incidentEdges {
            edgeIDs.insert(edge.id)
            neighborNodes.insert(edge.fromNodeID)
            neighborNodes.insert(edge.toNodeID)
            if !axisNames.contains(edge.axisKind.rawValue) {
                axisNames.append(edge.axisKind.rawValue)
            }
        }

        let centerUnison = tonnetzTopology.nodes.first {
            $0.fifthAxisStep == 0 && $0.majorThirdAxisStep == 0 && $0.septimalAxisStep == 0
        }
        let freqs: [Double]
        if let unison = centerUnison, unison.id != node.id {
            freqs = [unison.frequencyHz, node.frequencyHz]
        } else {
            freqs = [node.frequencyHz]
        }

        tonnetzSelection = TonnetzSelectionSnapshot(
            headlineReadout: String(
                format: "NODE %@ · %@ (%+.1fc)",
                node.rationalLabel,
                node.noteNameLabel,
                node.centsDeviationFrom12Tet
            ),
            highlightedIntervalsReadout: axisNames.isEmpty ? "Unison 1:1" : axisNames.joined(separator: " · "),
            activeTriangleID: nil,
            highlightedNodeIDs: neighborNodes,
            highlightedEdgeIDs: edgeIDs,
            auditionFrequenciesHz: freqs
        )

        if triggerAudio {
            dispatchPureRatioChordAudition(frequenciesHz: freqs)
        }
    }

    private func activateTonnetzTriangle(_ tri: TonnetzChordTriangle, triggerAudio: Bool) {
        let edgeSet = Set(tri.boundingEdgeIDs)
        let matchedAxes = tonnetzTopology.edges
            .filter { edgeSet.contains($0.id) }
            .map(\.axisKind.rawValue)
        var uniqueAxes: [String] = []
        for name in matchedAxes where !uniqueAxes.contains(name) {
            uniqueAxes.append(name)
        }

        tonnetzSelection = TonnetzSelectionSnapshot(
            headlineReadout: tri.chordTitle,
            highlightedIntervalsReadout: uniqueAxes.joined(separator: " · "),
            activeTriangleID: tri.id,
            highlightedNodeIDs: Set(tri.vertexNodeIDs),
            highlightedEdgeIDs: edgeSet,
            auditionFrequenciesHz: tri.chordFrequenciesHz
        )

        if triggerAudio {
            dispatchPureRatioChordAudition(frequenciesHz: tri.chordFrequenciesHz)
        }
    }

    private func dispatchPureRatioChordAudition(frequenciesHz: [Double]) {
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        let count = max(1, frequenciesHz.count)
        for (idx, hz) in frequenciesHz.enumerated() {
            let pan: Float = count == 1 ? 0.0 : Float(-0.45 + (0.90 * Double(idx) / Double(count - 1)))
            do {
                try audioBridge.pushExternalFrequencyHz(hz, velocity: 0.80, stereoPan: pan)
            } catch {
                break
            }
        }
    }

    private func refreshActiveLessonEvaluation() {
        activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            activeFaultLesson,
            using: sessionCoordinator
        )
    }

    private static func makeDefaultCenterSelection(in topo: TonnetzTopologySnapshot) -> TonnetzSelectionSnapshot {
        if let sepTri = topo.triangles.first(where: { $0.id == "tri_sep7_0" }) {
            return TonnetzSelectionSnapshot(
                headlineReadout: sepTri.chordTitle,
                highlightedIntervalsReadout: "Fifth 3:2 · HarmonicSeventh 7:4",
                activeTriangleID: sepTri.id,
                highlightedNodeIDs: Set(sepTri.vertexNodeIDs),
                highlightedEdgeIDs: Set(sepTri.boundingEdgeIDs),
                auditionFrequenciesHz: sepTri.chordFrequenciesHz
            )
        }
        if let centerMaj = topo.triangles.first(where: { $0.id == "tri_maj_0_0" }) {
            return TonnetzSelectionSnapshot(
                headlineReadout: centerMaj.chordTitle,
                highlightedIntervalsReadout: "Fifth 3:2 · MajorThird 5:4 · MinorThird 6:5",
                activeTriangleID: centerMaj.id,
                highlightedNodeIDs: Set(centerMaj.vertexNodeIDs),
                highlightedEdgeIDs: Set(centerMaj.boundingEdgeIDs),
                auditionFrequenciesHz: centerMaj.chordFrequenciesHz
            )
        }
        return TonnetzSelectionSnapshot(
            headlineReadout: "1/1 Just Unison",
            highlightedIntervalsReadout: "Fifth 3:2 · MajorThird 5:4",
            activeTriangleID: nil,
            highlightedNodeIDs: ["f0_t0"],
            highlightedEdgeIDs: [],
            auditionFrequenciesHz: [261.6256]
        )
    }

    private static func compactValleyTag(for valley: ConsonanceValleyMinimum) -> String {
        let firstToken = valley.acousticRatioAnnotation.split(separator: " ").first.map(String.init) ?? ""
        if firstToken.contains("/") {
            return firstToken
        }
        return String(format: "%.2fx", valley.frequencyRatio)
    }
}
