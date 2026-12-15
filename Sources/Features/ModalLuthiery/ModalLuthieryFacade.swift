import CoreGraphics
import Foundation
import Observation

/// 【职责说明】：封装制琴工坊二维敲击准星（`Strike Point`）与压电拾音准星（`Pickup Point`）联合移动的可撤销/重做命令。
/// 【设计模式】：命令模式具体实现（GoF Concrete Command — Reversible Strike & Pickup Placement）。
/// 【设计原则】：遵循单一职责原则（SRP）与原子性原则，拖拽或一键吸附克拉尼节线后可单步精确回退前态。
@MainActor
public final class LuthieryNodePlacementCommand: UndoableHorologyCommand {
    /// 面向 Undo/Redo 历史栈的英文动作标题
    public let actionTitle: String
    /// 离散准星释放或吸附动作不跨次合并
    public let coalescingKey: String? = nil
    /// 命令创建单调时间戳
    public let timestampSeconds: Double

    private let previousStrike: CGPoint
    private let previousPickup: CGPoint
    private let targetStrike: CGPoint
    private let targetPickup: CGPoint
    private let applyHandler: @MainActor (CGPoint, CGPoint) -> Void

    /// 【业务意图】：捕获移动前后的二维敲击点与拾音点坐标构造可逆制琴命令。
    /// 【边界条件】：坐标在命令应用闭包内自动执行 `[0.05, 0.95]` 合法域钳位。
    /// 【副作用说明】：持有主线程状态回写闭包。
    public init(
        actionTitle: String,
        timestampSeconds: Double,
        previousStrike: CGPoint,
        previousPickup: CGPoint,
        targetStrike: CGPoint,
        targetPickup: CGPoint,
        applyHandler: @escaping @MainActor (CGPoint, CGPoint) -> Void
    ) {
        self.actionTitle = actionTitle
        self.timestampSeconds = timestampSeconds
        self.previousStrike = previousStrike
        self.previousPickup = previousPickup
        self.targetStrike = targetStrike
        self.targetPickup = targetPickup
        self.applyHandler = applyHandler
    }

    /// 正向应用目标敲击点与拾音点坐标
    public func applyForward() throws {
        applyHandler(targetStrike, targetPickup)
    }

    /// 逆向撤销恢复至移动前的敲击点与拾音点坐标
    public func revertBackward() throws {
        applyHandler(previousStrike, previousPickup)
    }

    /// 离散节点落点命令不合并
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：统一编排 Piece 2（`ModalLuthiery` 物理模态制琴工坊）克拉尼二维驻波节线预计算、敲击/拾音节点抑制探针、24 种制琴材料选择、赫兹接触滞回曲线、三维等轴测模态衰减瀑布谱与制琴故障修复抽屉的窄门面控制器。
/// 【设计模式】：外观模式与预计算状态机协调器（GoF Facade — `ModalLuthieryFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）与 `Canvas` 零求根铁律，所有特征方程、Marching Squares 等值线、对数分贝与滞回功积分均在参数变更瞬间预计算为只读快照。
@MainActor
@Observable
public final class ModalLuthieryFacade: ModalLuthieryFacadeProtocol {
    /// 最新预计算的 8 阶连续介质本征模态频谱
    public private(set) var currentEigenSpectrum: ModalEigenSpectrum
    /// 在参考偏心腹点 `(0.29, 0.37)` 处求得的无节线抑制基准谱（用于实时对比计算每阶模态的节点衰减分贝数）
    public private(set) var referenceAntinodeSpectrum: ModalEigenSpectrum
    /// 当前聚焦泛音阶次（`0..7`）对应的二维克拉尼零振幅节线图预计算快照
    public private(set) var chladniSnapshot: ChladniPatternSnapshot
    /// 供三维等轴测瀑布谱直接零计算渲染的 8 阶模态衰减切片数组
    public private(set) var waterfallSlices: [WaterfallPartialSlice] = []
    /// 供赫兹接触力学画布直接零计算渲染的诊断报告
    public private(set) var hertzianReport: HertzianContactReport
    /// 归一化后的赫兹加载-卸载滞回环几何坐标集
    public private(set) var hysteresisPlot: HysteresisPlotGeometry
    /// 国际单位制（SI）制琴工程尺寸反演蓝图（毫米跨度、厚度、张力与热漂移）
    public private(set) var dimensionalBlueprint: LuthieryDimensionalBlueprint
    /// 当前匹配的制琴物理材料规格（来自 24 种 `MaterialMechanicsCatalog`）
    public private(set) var activeMaterial: AcousticMaterialSpec

    /// 当前聚焦检视的模态泛音阶次索引（`0..7`，默认聚焦第 2 阶 `index = 1` 以直观呈现内部驻波节线）
    public private(set) var focusedPartialIndex: Int = 1
    /// 当前二维敲击准星归一化板域坐标 `[0.05, 0.95]^2`
    public private(set) var strikePoint: CGPoint
    /// 当前压电拾音器准星归一化板域坐标 `[0.05, 0.95]^2`
    public private(set) var pickupPoint: CGPoint = CGPoint(x: 0.27, y: 0.69)
    /// 赫兹试听与滞回曲线探测撞击力度 `[0.10, 1.00]`
    public private(set) var auditionImpactVelocity: Double = 0.85
    /// 紧凑视口当前激活的二级分析仪标签页
    public var activeInspectorTab: LuthieryInspectorTab = .modalWaterfall

    /// 制琴故障诊断修复抽屉当前载入的交互课程（覆盖第 I、II 章 `Lessons 01 ~ 12`）
    public private(set) var activeFaultLesson: InteractiveHorologyLesson?
    /// 当前故障课程的实时定量物理评估结果
    public private(set) var activeLessonEvaluation: LessonDiagnosisEvaluationResult?

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let audioBridge: any PolyAudioBridgeProtocol
    private let commandHistory: HorologyCommandHistory
    private let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    private let clock: any HorologyClockProtocol

    /// 制琴工坊专属的 12 节渐进式克拉尼节线与赫兹琴槌整音故障课程列表
    public var luthieryFaultLessons: [InteractiveHorologyLesson] {
        InteractiveHorologyCurriculum.lessons(in: .nodalLuthieryDiagnosis) +
        InteractiveHorologyCurriculum.lessons(in: .malletHertzianCalibration)
    }

    /// 当前选中的连续介质谐振体强类型描述符
    public var activeBodyDescriptor: ResonatorBodyDescriptor {
        let raw = Int(sessionCoordinator.value(for: .resonatorBodyKind).rounded())
        return ResonatorBodyDescriptor(rawValue: min(max(raw, 0), 2)) ?? .kirchhoffOrthotropicPlate
    }

    /// 当前聚焦泛音阶次相对偏心腹点的实测节点抑制分贝量（`> 35 dB` 表示已压在克拉尼节线上）
    public var focusedPartialSuppressionDecibels: Double {
        guard focusedPartialIndex >= 0 && focusedPartialIndex < waterfallSlices.count else {
            return 0.0
        }
        return waterfallSlices[focusedPartialIndex].nodalSuppressionDecibels
    }

    /// 【业务意图】：通过依赖注入初始化物理模态制琴工坊门面并立即完成首帧克拉尼节线、瀑布谱与赫兹滞回环预计算。
    /// 【边界条件】：所有参数自动与 `PolyBoxSessionCoordinator` 当前机芯同步。
    /// 【副作用说明】：生成全套不可变绘图快照。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        audioBridge: any PolyAudioBridgeProtocol,
        commandHistory: HorologyCommandHistory,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        clock: any HorologyClockProtocol
    ) {
        self.sessionCoordinator = sessionCoordinator
        self.audioBridge = audioBridge
        self.commandHistory = commandHistory
        self.hapticsSynthesizer = hapticsSynthesizer
        self.clock = clock

        let initStrike = CGPoint(
            x: sessionCoordinator.value(for: .strikePositionX),
            y: sessionCoordinator.value(for: .strikePositionY)
        )
        self.strikePoint = initStrike

        let initStiffness = sessionCoordinator.value(for: .youngsModulusNormalized)
        let initMat = MaterialMechanicsCatalog.nearestMaterial(forNormalizedStiffness: initStiffness)
        self.activeMaterial = initMat

        // 占位初值随后由 recomputeAllPrecomputedSnapshots() 完整填充精确解
        let placeholderSpec = ModalEigenSpectrum(
            bodyKindRaw: 1,
            fundamentalHz: 261.63,
            partialRatios: [1.0],
            spatialCouplingAmplitudes: [1.0],
            decayMultipliers: [1.0]
        )
        self.currentEigenSpectrum = placeholderSpec
        self.referenceAntinodeSpectrum = placeholderSpec
        self.chladniSnapshot = ChladniPatternSnapshot(
            modeFormulaLabel: "Kirchhoff Plate (2, 1)",
            gridResolution: 56,
            nodalSegments: [],
            amplitudeAtStrikePoint: 0.5,
            amplitudeAtPickupPoint: 0.5
        )
        let initHertz = HertzianContactAnalyticsEngine.evaluateContactMechanics(
            sampleRate: 48_000.0,
            normalizedVelocity: 0.85,
            malletHardnessNormalized: sessionCoordinator.value(for: .malletHardness)
        )
        self.hertzianReport = initHertz
        self.hysteresisPlot = HysteresisPlotGeometry.build(from: initHertz)
        self.dimensionalBlueprint = DimensionalLuthieryCalculator.designOrthotropicPlateBlueprint(
            material: initMat,
            targetFundamentalHz: 261.63
        )

        recomputeAllPrecomputedSnapshots()
    }

    // MARK: - Precomputation Pipeline (Zero Math Inside Canvas!)

    /// 【业务意图】：在任一制琴参数（谐振体类型、杨氏模量、几何长宽/张力比、敲击/拾音坐标、琴槌刚度、聚焦阶次）变动时一次性刷新全部预计算图形快照。
    /// 【边界条件】：所有输入坐标与参数均安全钳位，保证输出零 `NaN/Inf`。
    /// 【副作用说明】：更新 `currentEigenSpectrum`、`chladniSnapshot`、`waterfallSlices`、`hertzianReport`、`dimensionalBlueprint` 及课程诊断评估。
    public func recomputeAllPrecomputedSnapshots(sampleRate: Double = 48_000.0) {
        let bodyRaw = activeBodyDescriptor.rawValue
        let modulus = sessionCoordinator.value(for: .youngsModulusNormalized)
        let aspect = sessionCoordinator.value(for: .plateAspectOrTension)
        let mallet = sessionCoordinator.value(for: .malletHardness)
        let baseDecay = sessionCoordinator.value(for: .modalDecaySeconds)
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let rootHz = 440.0 * Foundation.pow(2.0, Double(rootMidi - 69) / 12.0)

        self.strikePoint = CGPoint(
            x: PolyParameterAddress.strikePositionX.clamp(sessionCoordinator.value(for: .strikePositionX)),
            y: PolyParameterAddress.strikePositionY.clamp(sessionCoordinator.value(for: .strikePositionY))
        )
        self.activeMaterial = MaterialMechanicsCatalog.nearestMaterial(forNormalizedStiffness: modulus)

        let solver = ContinuumLuthieryAnalysisEngine.solver(forBodyKindRaw: bodyRaw)
        let liveSpec = solver.solveEigenSpectrum(
            fundamentalHz: rootHz,
            youngsModulusNormalized: modulus,
            aspectOrTension: aspect,
            strikePoint: strikePoint,
            pickupPoint: pickupPoint
        )
        // 选取避开全部前 8 阶有理节点（1/2, 1/3, 1/4, 0.2242）的无理黄金偏心参考腹点以定量测量节点抑制分贝
        let goldenAntinode = CGPoint(x: 0.371, y: 0.413)
        let refSpec = solver.solveEigenSpectrum(
            fundamentalHz: rootHz,
            youngsModulusNormalized: modulus,
            aspectOrTension: aspect,
            strikePoint: goldenAntinode,
            pickupPoint: CGPoint(x: 0.273, y: 0.689)
        )

        self.currentEigenSpectrum = liveSpec
        self.referenceAntinodeSpectrum = refSpec

        self.chladniSnapshot = ChladniNodalFieldSolver.solveEigenModePattern(
            bodyKindRaw: bodyRaw,
            partialIndex: focusedPartialIndex,
            youngsModulusNormalized: modulus,
            aspectOrTension: aspect,
            strikePoint: strikePoint,
            pickupPoint: pickupPoint,
            gridResolution: 56
        )

        let audibleMask = ContinuumLuthieryAnalysisEngine.audibleModeMaskBelowNyquist(
            spectrum: liveSpec,
            sampleRate: sampleRate
        )
        let peakRefAmp = max(1.0e-4, liveSpec.spatialCouplingAmplitudes.max() ?? 1.0, refSpec.spatialCouplingAmplitudes.max() ?? 1.0)
        let modeCount = min(8, liveSpec.partialRatios.count)
        let windowHorizonSec = min(max(baseDecay * 0.85, 0.25), 5.0)

        var builtSlices: [WaterfallPartialSlice] = []
        builtSlices.reserveCapacity(modeCount)

        for idx in 0..<modeCount {
            let ratio = liveSpec.partialRatios[idx]
            let freqHz = rootHz * ratio
            let isAudible = idx < audibleMask.count ? audibleMask[idx] : true
            let gain = isAudible ? liveSpec.spatialCouplingAmplitudes[idx] : 0.0
            let suppressionDb = ContinuumLuthieryAnalysisEngine.computeNodalSuppressionDecibels(
                modeIndex: idx,
                nodalStrikeSpectrum: liveSpec,
                referenceOffCenterSpectrum: refSpec
            )

            // 对数分贝高度映射 [-60 dB .. 0 dB] -> [0.03 .. 1.0]
            let relDb = 20.0 * Foundation.log10(max(1.0e-5, gain / peakRefAmp))
            let normHeight = isAudible ? min(max((relDb + 60.0) / 60.0, 0.03), 1.0) : 0.02
            let t60 = max(0.04, baseDecay * liveSpec.decayMultipliers[idx])

            var ribbons: [Double] = []
            ribbons.reserveCapacity(6)
            for step in 0..<6 {
                let tSec = (Double(step) / 5.0) * windowHorizonSec
                // T60 定义为衰减 60 dB（振幅乘 exp(-6.907755 * t / T60)）
                let decayDbDrop = 60.0 * (tSec / t60)
                let sliceDb = relDb - decayDbDrop
                let sliceNorm = isAudible ? min(max((sliceDb + 60.0) / 60.0, 0.015), 1.0) : 0.015
                ribbons.append(sliceNorm)
            }

            builtSlices.append(
                WaterfallPartialSlice(
                    partialIndex: idx,
                    shortAxisLabel: "M\(idx + 1)",
                    frequencyHz: freqHz,
                    frequencyRatio: ratio,
                    spatialGainLinear: gain,
                    normalizedBarHeight: normHeight,
                    nodalSuppressionDecibels: suppressionDb,
                    modeDecayT60Seconds: t60,
                    isMutedAboveNyquist: !isAudible,
                    timeRibbonHeights: ribbons
                )
            )
        }
        self.waterfallSlices = builtSlices

        let hertz = HertzianContactAnalyticsEngine.evaluateContactMechanics(
            sampleRate: sampleRate,
            normalizedVelocity: auditionImpactVelocity,
            malletHardnessNormalized: mallet,
            marbleProfileIndex: 0
        )
        self.hertzianReport = hertz
        self.hysteresisPlot = HysteresisPlotGeometry.build(from: hertz)

        switch activeBodyDescriptor {
        case .eulerBernoulliFreeBar:
            self.dimensionalBlueprint = DimensionalLuthieryCalculator.designFreeBarBlueprint(
                material: activeMaterial,
                targetFundamentalHz: rootHz,
                barThicknessMillimeters: 19.0,
                archUndercutRatio: min(max(aspect, 0.5), 1.0)
            )
        case .kirchhoffOrthotropicPlate:
            self.dimensionalBlueprint = DimensionalLuthieryCalculator.designOrthotropicPlateBlueprint(
                material: activeMaterial,
                targetFundamentalHz: rootHz,
                plateLengthMillimeters: 320.0,
                aspectRatioLxOverLy: aspect
            )
        case .besselCircularMembrane:
            self.dimensionalBlueprint = DimensionalLuthieryCalculator.designCircularMembraneBlueprint(
                material: activeMaterial,
                targetFundamentalHz: rootHz,
                diameterMillimeters: 360.0,
                membraneThicknessMillimeters: 0.24
            )
        }

        refreshActiveLessonEvaluation()
    }

    // MARK: - Interactive Controls & Undoable Commands

    /// 【业务意图】：切换聚焦查看的克拉尼模态阶次（`0..7`）并立即刷新二维节线沙纹图。
    /// 【边界条件】：自动钳位在 `0...7`。
    /// 【副作用说明】：触发精细棘轮触觉并重算 `chladniSnapshot`。
    public func selectFocusedPartial(_ index: Int) {
        let clamped = min(max(index, 0), 7)
        guard focusedPartialIndex != clamped else { return }
        focusedPartialIndex = clamped
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        recomputeAllPrecomputedSnapshots()
    }

    /// 【业务意图】：切换谐振体边值几何结构（自由梁 / 正交薄板 / 贝塞尔圆膜）并压入可撤销历史栈。
    /// 【边界条件】：若目标与当前一致则幂等跳过。
    /// 【副作用说明】：提交 `ValueSnapshotCommand`、更新音频桥并重算克拉尼节线与瀑布谱。
    public func selectResonatorBody(_ descriptor: ResonatorBodyDescriptor) throws {
        let prevRaw = Double(activeBodyDescriptor.rawValue)
        let targetRaw = Double(descriptor.rawValue)
        guard abs(prevRaw - targetRaw) > 0.1 else { return }

        // 圆膜基频 M1 (0,1) 无内部节线，自动聚焦 M2 (1,1) 以立即展示清晰节径线
        if focusedPartialIndex == 0 && descriptor != .eulerBernoulliFreeBar {
            focusedPartialIndex = 1
        }

        let cmd = ValueSnapshotCommand<Double>(
            actionTitle: "Body · \(descriptor.compactBadge)",
            timestampSeconds: clock.monotonicSeconds(),
            previousValue: prevRaw,
            targetValue: targetRaw
        ) { [weak self] val in
            guard let self else { return }
            self.sessionCoordinator.setParameterLive(.resonatorBodyKind, rawValue: val)
            self.recomputeAllPrecomputedSnapshots()
        }
        try commandHistory.execute(cmd)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：从 24 种权威制琴材料库中应用选定材料（同步更新归一化杨氏模量与品质因数关联阻尼时长，并支持单步撤销）。
    /// 【边界条件】：所有参数经 `PolyParameterAddress.clamp` 安全钳位。
    /// 【副作用说明】：向 `HorologyCommandHistory` 压入宏事务并刷新制琴蓝图与音频桥。
    public func applyAcousticMaterial(_ material: AcousticMaterialSpec) throws {
        let now = clock.monotonicSeconds()
        let prevModulus = sessionCoordinator.value(for: .youngsModulusNormalized)
        let prevDecay = sessionCoordinator.value(for: .modalDecaySeconds)

        let targetModulus = material.normalizedEngineStiffness
        // 由真实内摩擦损耗角正切 tan(delta) 映射自然模态余韵秒数 [0.85s, 5.60s]
        let qLog = min(max(Foundation.log10(max(10.0, material.mechanicalQualityFactorQ)), 1.5), 4.0)
        let targetDecay = PolyParameterAddress.modalDecaySeconds.clamp(0.65 + (qLog - 1.5) * 1.85)

        let macro = CompositeHorologyCommand(
            actionTitle: "Material · \(material.englishName)",
            timestampSeconds: now,
            children: [
                ValueSnapshotCommand<Double>(
                    actionTitle: "Set Elastic Modulus",
                    timestampSeconds: now,
                    previousValue: prevModulus,
                    targetValue: targetModulus
                ) { [weak self] val in
                    self?.sessionCoordinator.setParameterLive(.youngsModulusNormalized, rawValue: val)
                },
                ValueSnapshotCommand<Double>(
                    actionTitle: "Set Material Q Decay",
                    timestampSeconds: now,
                    previousValue: prevDecay,
                    targetValue: targetDecay
                ) { [weak self] val in
                    guard let self else { return }
                    self.sessionCoordinator.setParameterLive(.modalDecaySeconds, rawValue: val)
                    self.recomputeAllPrecomputedSnapshots()
                }
            ]
        )
        try commandHistory.execute(macro)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：在手指连续拖拽克拉尼板面上的敲击准星或拾音准星期间实时更新无锁引擎与瀑布谱（不产生碎片化撤销项）。
    /// 【边界条件】：二维坐标自动钳位在 `[0.05, 0.95]^2`。
    /// 【副作用说明】：实时刷新 `strikePositionX/Y`、拾音点与 8 阶瀑布柱高度。
    public func scrubStrikeAndPickupLive(strike: CGPoint, pickup: CGPoint) {
        let clampedS = Self.clampNodePoint(strike)
        let clampedP = Self.clampNodePoint(pickup)
        pickupPoint = clampedP
        sessionCoordinator.setParameterLive(.strikePositionX, rawValue: Double(clampedS.x))
        sessionCoordinator.setParameterLive(.strikePositionY, rawValue: Double(clampedS.y))
        recomputeAllPrecomputedSnapshots()
    }

    /// 【业务意图】：满足 `ModalLuthieryFacadeProtocol`，将敲击点与拾音点正式变更作为单步可撤销命令提交至 `HorologyCommandHistory`。
    /// 【边界条件】：移动距离小于 `1e-4` 时幂等跳过。
    /// 【副作用说明】：压入 `LuthieryNodePlacementCommand` 并同步底层 C++17 模态核。
    public func updateStrikeAndPickupNodes(strike: CGPoint, pickup: CGPoint) throws {
        try commitStrikeAndPickupGesture(
            fromStrike: strikePoint,
            fromPickup: pickupPoint,
            toStrike: strike,
            toPickup: pickup,
            customTitle: "Move Luthiery Nodes"
        )
    }

    /// 【业务意图】：在克拉尼画布准星拖拽松手瞬间提交起止坐标快照以支持多步 Undo/Redo。
    /// 【边界条件】：起止总位移小于 `1e-4` 时不生成冗余历史项。
    /// 【副作用说明】：压入 `LuthieryNodePlacementCommand`。
    public func commitStrikeAndPickupGesture(
        fromStrike: CGPoint,
        fromPickup: CGPoint,
        toStrike: CGPoint,
        toPickup: CGPoint,
        customTitle: String = "Position Strike & Pickup"
    ) throws {
        let s0 = Self.clampNodePoint(fromStrike)
        let p0 = Self.clampNodePoint(fromPickup)
        let s1 = Self.clampNodePoint(toStrike)
        let p1 = Self.clampNodePoint(toPickup)

        let moved = hypot(s1.x - s0.x, s1.y - s0.y) + hypot(p1.x - p0.x, p1.y - p0.y)
        guard moved > 1.0e-4 else {
            recomputeAllPrecomputedSnapshots()
            return
        }

        let cmd = LuthieryNodePlacementCommand(
            actionTitle: customTitle,
            timestampSeconds: clock.monotonicSeconds(),
            previousStrike: s0,
            previousPickup: p0,
            targetStrike: s1,
            targetPickup: p1
        ) { [weak self] appliedStrike, appliedPickup in
            guard let self else { return }
            self.pickupPoint = appliedPickup
            self.sessionCoordinator.setParameterLive(.strikePositionX, rawValue: Double(appliedStrike.x))
            self.sessionCoordinator.setParameterLive(.strikePositionY, rawValue: Double(appliedStrike.y))
            self.recomputeAllPrecomputedSnapshots()
        }
        try commandHistory.execute(cmd)
    }

    /// 【业务意图】：一键将敲击十字准星精确吸附至当前聚焦模态阶次的最近克拉尼驻波节线上（验证该阶泛音实时下跌 `> 35 dB` 且完全可撤销）。
    /// 【边界条件】：若当前聚焦基频无内部节线（如薄板 M1 `(1,1)` 或圆膜 M1 `(0,1)`），自动先切换至含清晰内部节线的 M2 再执行吸附。
    /// 【副作用说明】：提交可撤销 `LuthieryNodePlacementCommand`，更新音频桥并触发棘爪触觉。
    public func snapStrikeToNearestFocusedNodalLine() throws {
        if chladniSnapshot.nodalSegments.isEmpty && activeBodyDescriptor != .eulerBernoulliFreeBar {
            focusedPartialIndex = 1
            recomputeAllPrecomputedSnapshots()
        }
        let targetNode: CGPoint
        if activeBodyDescriptor == .besselCircularMembrane && focusedPartialIndex > 0 {
            // 圆膜所有 m >= 1 的非轴对称节径线均严格交汇于中心节核 (0.50, 0.50)，在中心处 J_m(0) == 0 达成 > 60 dB 抑制
            let snapped = ChladniNodalFieldSolver.nearestPointOnNodalLines(to: strikePoint, in: chladniSnapshot)
            let checkSpec = ContinuumLuthieryAnalysisEngine.solver(forBodyKindRaw: 2).solveEigenSpectrum(
                fundamentalHz: currentEigenSpectrum.fundamentalHz,
                youngsModulusNormalized: sessionCoordinator.value(for: .youngsModulusNormalized),
                aspectOrTension: sessionCoordinator.value(for: .plateAspectOrTension),
                strikePoint: snapped,
                pickupPoint: pickupPoint
            )
            let snappedDrop = ContinuumLuthieryAnalysisEngine.computeNodalSuppressionDecibels(
                modeIndex: focusedPartialIndex,
                nodalStrikeSpectrum: checkSpec,
                referenceOffCenterSpectrum: referenceAntinodeSpectrum
            )
            targetNode = snappedDrop >= 35.0 ? snapped : CGPoint(x: 0.50, y: 0.50)
        } else {
            targetNode = ChladniNodalFieldSolver.nearestPointOnNodalLines(to: strikePoint, in: chladniSnapshot)
        }

        try commitStrikeAndPickupGesture(
            fromStrike: strikePoint,
            fromPickup: pickupPoint,
            toStrike: targetNode,
            toPickup: pickupPoint,
            customTitle: "Snap Strike to M\(focusedPartialIndex + 1) Node"
        )
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：调节赫兹接触检验台的撞击力度 `[0.10, 1.00]` 并即时重算滞回环面积与微秒接触时长。
    /// 【边界条件】：自动钳位在 `[0.10, 1.00]`。
    /// 【副作用说明】：刷新 `hertzianReport` 与 `hysteresisPlot`。
    public func setAuditionImpactVelocity(_ velocity: Double) {
        auditionImpactVelocity = min(max(velocity, 0.10), 1.00)
        recomputeAllPrecomputedSnapshots()
    }

    /// 【业务意图】：向底层 C++17 `ModalPercussionPool` 发送一次当前根音与试听力度下的真实制琴敲击试听脉冲。
    /// 【边界条件】：主音钳位在合法 MIDI 范围 `[36, 84]`。
    /// 【副作用说明】：压入 `TriggerExternalMidiNote` 指令并触发触觉反馈。
    public func triggerAuditionStrike() {
        let midi = UInt8(min(max(Int(sessionCoordinator.value(for: .rootNoteMidi).rounded()), 36), 84))
        do {
            try audioBridge.pushExternalAuditionNote(
                midiNote: Int(midi),
                velocity: Float(auditionImpactVelocity)
            )
            var strikeEvt = PolyOutgoingStrikeEventC()
            strikeEvt.marbleProfile = 0
            strikeEvt.normalizedImpulse = Float(auditionImpactVelocity)
            hapticsSynthesizer.triggerFromRealtimeStrike(
                strikeEvt,
                currentMalletHardness: sessionCoordinator.value(for: .malletHardness),
                monotonicNowSeconds: clock.monotonicSeconds()
            )
        } catch {
            // 满队列瞬态安全跳过
        }
    }

    // MARK: - Luthiery Fault-Diagnosis & Repair Drawer (Lessons L01 ~ L12)

    /// 【业务意图】：载入一节制琴声学故障诊断课程（应用其基准机芯与真实损坏初始参数，并开启实时定量修复进度监测）。
    /// 【边界条件】：自动同步克拉尼聚焦阶次至该课程检验的目标模态阶。
    /// 【副作用说明】：更新引擎参数并计算初始故障未通过明细。
    public func activateFaultDiagnosisLesson(_ lesson: InteractiveHorologyLesson) {
        activeFaultLesson = lesson
        HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        for rule in lesson.verificationConstraints {
            if case let .modalSpatialGainAtLeast(modeIdx, _, _) = rule {
                focusedPartialIndex = min(max(modeIdx, 0), 7)
            }
        }
        recomputeAllPrecomputedSnapshots()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：对当前激活的故障课程一键应用大师参考修复参数（并作为可撤销宏命令压入历史栈）。
    /// 【边界条件】：未激活课程时安全空操作。
    /// 【副作用说明】：通过 `HorologyCommandHistory` 执行参考修复并刷新评估绿灯。
    public func applyReferenceSolutionForActiveLesson() throws {
        try HorologyFaultLessonSessionHelper.applyReferenceRepairIfActive(
            activeLesson: activeFaultLesson,
            coordinator: sessionCoordinator,
            commandHistory: commandHistory,
            haptics: hapticsSynthesizer,
            timestampSeconds: clock.monotonicSeconds()
        ) { [weak self] in self?.recomputeAllPrecomputedSnapshots() }
    }

    /// 【业务意图】：退出当前故障诊断课程抽屉状态，保留当前工作台参数继续自由制琴。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：将 `activeFaultLesson` 与 `activeLessonEvaluation` 置空。
    public func clearActiveFaultLesson() {
        activeFaultLesson = nil
        activeLessonEvaluation = nil
    }

    private func refreshActiveLessonEvaluation() {
        activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            activeFaultLesson,
            using: sessionCoordinator
        )
    }

    private static func clampNodePoint(_ pt: CGPoint) -> CGPoint {
        CGPoint(
            x: min(max(Double(pt.x), 0.05), 0.95),
            y: min(max(Double(pt.y), 0.05), 0.95)
        )
    }
}
