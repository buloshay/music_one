import CoreGraphics
import Foundation
import Observation

/// 【职责说明】：封装在 `VectorMorphPadCanvas` 上拖拽并释放四象限光标后一次性恢复二维光标位置与全部 14 项插值连续声学参数的可逆命令。
/// 【设计模式】：命令模式具体实现（GoF Concrete Command — Reversible 2D Vector Scene Morph）。
/// 【设计原则】：遵循原子性原则，松手后在 `HorologyCommandHistory` 仅生成单条干净历史记录，Undo/Redo 同时还原光标与音频引擎快照。
@MainActor
public final class VectorSceneMorphCommand: UndoableHorologyCommand {
    /// 面向 Undo/Redo 历史栈的英文动作标题
    public let actionTitle: String
    /// 离散松手提交不自动跨手势合并，保证每次定点混音均可逐步回退
    public let coalescingKey: String? = nil
    /// 命令创建单调时间戳
    public let timestampSeconds: Double

    private let previousCursor: CGPoint
    private let previousParameters: [PolyParameterAddress: Double]
    private let targetCursor: CGPoint
    private let targetParameters: [PolyParameterAddress: Double]
    private let applyHandler: @MainActor (CGPoint, [PolyParameterAddress: Double]) -> Void

    /// 【业务意图】：捕获拖拽起止的二维归一化光标与 14 项连续声学参数字典构造可逆场景变形命令。
    /// 【边界条件】：参数字典在回放闭包内均经 `PolyParameterAddress.clamp` 保护。
    /// 【副作用说明】：持有主线程状态回写闭包。
    public init(
        actionTitle: String,
        timestampSeconds: Double,
        previousCursor: CGPoint,
        previousParameters: [PolyParameterAddress: Double],
        targetCursor: CGPoint,
        targetParameters: [PolyParameterAddress: Double],
        applyHandler: @escaping @MainActor (CGPoint, [PolyParameterAddress: Double]) -> Void
    ) {
        self.actionTitle = actionTitle
        self.timestampSeconds = timestampSeconds
        self.previousCursor = previousCursor
        self.previousParameters = previousParameters
        self.targetCursor = targetCursor
        self.targetParameters = targetParameters
        self.applyHandler = applyHandler
    }

    /// 正向应用变形目标光标与双线性混合参数集
    public func applyForward() throws {
        applyHandler(targetCursor, targetParameters)
    }

    /// 逆向撤销恢复拖拽前的光标坐标与原始声学参数快照
    public func revertBackward() throws {
        applyHandler(previousCursor, previousParameters)
    }

    /// 独立场景变形命令不跨次合并
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：统一编排 Piece 4（`SoundboxLooper` 水琴窟/8x8 FDN 空间声学舱、Schroeder `RT60` 谱仪、四象限 XY 矢量变形垫与无缝 WAV/MIDI 循环磁带台）的窄门面控制器。
/// 【设计模式】：外观模式与受保护状态机协调器（GoF Facade — `SoundboxLooperFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）与 `Canvas` 零数学求值铁律，所有 Schroeder 反向积分、亥姆霍兹瓮腔极点、双线性无拉链插值与 RIFF/SMF 母带解码均在门面层完成。
@MainActor
@Observable
public final class SoundboxLooperFacade: SoundboxLooperFacadeProtocol {
    // MARK: - Suikinkutsu Cistern & 8x8 FDN Chamber Acoustics State

    /// 水琴窟信乐烧埋地陶瓮蓄水池归一化水位 `[0.10, 0.80]`（水位越高，上部空气腔容积越小、亥姆霍兹共振音高越高）
    public private(set) var cisternWaterLevelNormalized: Double = 0.36
    /// 当前选中的共鸣箱/石窟壁面吸声材料（来自 16 种 `RoomMaterialAbsorptionCatalog`）
    public private(set) var activeWallMaterial: ChamberWallAbsorptionSpec
    /// 壁面木质/石材/毛毡高频阻尼吸收系数 `[0.06, 0.78]`（实时驱动底层 C++17 `Soundbox8x8FDNReverb`）
    public private(set) var wallHighFrequencyDamping: Double = 0.31
    /// 当前水滴等效气泡半径（毫米 `[1.55, 4.85]`）
    public private(set) var dropletBubbleRadiusMm: Double = 2.65
    /// 最新预计算的信乐烧陶瓮亥姆霍兹空腔几何蓝图
    public private(set) var helmholtzJarBlueprint: HelmholtzCavityBlueprint
    /// 最新预计算的单颗气泡三段 STFT 向上啁啾遥测快照
    public private(set) var bubbleChirpTelemetry: SuikinkutsuBubbleTelemetry
    /// 供 `SuikinkutsuCavityCanvas` 零计算绘制的上浮啁啾气泡粒子组
    public private(set) var cisternBubbleParticles: [CisternBubbleVisualParticle] = []

    // MARK: - Schroeder RT60 / EDT / C80 Spectrum State

    /// 最新预计算的 8x8 FDN 共鸣箱 Schroeder 反向积分声学指标
    public private(set) var schroederMetrics: SchroederAcousticMetrics
    /// 供 `SchroederDecayCurveCanvas` 直接零对数绘制的衰减曲线与倍频程柱几何快照
    public private(set) var schroederPlotGeometry: PrecomputedSchroederPlotGeometry

    /// 满足 `SoundboxLooperFacadeProtocol` 的当前估算箱体 RT60 混响衰减秒数
    public var estimatedRT60Seconds: Double {
        schroederMetrics.rt60Seconds
    }

    // MARK: - Four-Quadrant XY Vector Scene Morph State

    /// 四象限双线性连续声学插值引擎（支持四角动态重绑定 48 套机芯中的任意 4 套）
    public private(set) var vectorMorphEngine: VectorSceneMorphEngine = VectorSceneMorphEngine()
    /// 当前 XY 矢量变形垫归一化光标位置 `[0, 1] x [0, 1]`
    public private(set) var morphCursorNormalized: CGPoint = CGPoint(x: 0.35, y: 0.35)
    /// 当前四角实时双线性混合权重 `[wNW, wNE, wSW, wSE]`（恒满足和为 `1.0`）
    public private(set) var activeCornerWeights: [Double] = [0.4225, 0.2275, 0.2275, 0.1225]
    /// 当前选中的待重绑定目标角落槽位（供四角机芯快速绑定条使用）
    public var selectedCornerForBinding: VectorMorphCornerSlot = .topLeftNW
    private var dragStartCursorSnapshot: CGPoint?
    private var dragStartParameterSnapshot: [PolyParameterAddress: Double]?

    // MARK: - Seamless Loop Tape Deck & Share Sheet State

    /// 受保护五阶循环磁带状态机（`Standby -> Live/Offline -> Seam Audit -> Master Ready`）
    public private(set) var tapeStateMachine: TapeLooperStateMachine = TapeLooperStateMachine(initialBars: 4)
    /// 当前选定的循环导出小节跨度（默认 `4 Bars` 满足验收主路径，同时支持 `1 / 2 / 4 / 8 Bars`）
    public var selectedLoopBarSpan: TapeLoopBarSpan = .fourBars
    /// 当前选定的母带位深格式（默认 `24-Bit Studio PCM`，支持 `16-Bit` 与 `32-Bit IEEE Float`）
    public var selectedBitDepth: WavExportBitDepth = .pcm24BitInt
    /// 最新一次完成 `< 1e-4` 过零校验并落盘的 WAV + Format-1 MIDI 母带包
    public private(set) var latestMasterPackage: CompletedTapeMasterPackage?
    /// 磁带机状态荧光条英文读数
    public private(set) var tapeStatusReadout: String = "ZERO-CROSS BOUNCE READY"

    /// 【业务意图】：将离线导带或实时内录过程中捕获的结构化错误显现至磁带机状态栏。
    /// 【边界条件】：保留状态机一致性并触发触觉提示。
    /// 【副作用说明】：更新 `tapeStatusReadout`。
    public func reportTapeDeckError(_ error: Error) {
        if let polyErr = error as? PolyBoxError {
            tapeStatusReadout = "ERR · \(polyErr.title.uppercased())"
        } else {
            tapeStatusReadout = "ERR · \(error.localizedDescription)"
        }
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    // MARK: - Compact Sub-Tab & Fault-Diagnosis Drawer State

    /// 紧凑 iPhone 视口下激活的二级声学仪器分页
    public var activeInspectorTab: SoundboxInspectorTab = .suikinkutsuCistern
    /// 第 IV 章（`L19..L24` 水琴窟与 8x8 FDN 明晰度修复）当前激活的故障课程
    public private(set) var activeFaultLesson: InteractiveHorologyLesson?
    /// 当前故障课程的实时物理评估结果
    public private(set) var activeLessonEvaluation: LessonDiagnosisEvaluationResult?

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let audioBridge: any PolyAudioBridgeProtocol
    private let loopExportService: SeamlessLoopExportService
    private let commandHistory: HorologyCommandHistory
    private let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    private let clock: any HorologyClockProtocol
    private let exportDirectoryURL: URL
    private var bubbleAnimationPhase: Double = 0.25

    /// 第 IV 章专属的 6 节水琴窟气泡浑浊度与 Schroeder `C80 / RT60` 故障修复课程
    public var chamberFaultLessons: [InteractiveHorologyLesson] {
        InteractiveHorologyCurriculum.lessons(in: .chamberSuikinkutsuAcoustics)
    }

    /// 【业务意图】：通过依赖注入初始化 Piece 4 空间声学舱与无缝磁带台门面，并完成首帧陶瓮剖面、Schroeder RT60 谱与四角权重预计算。
    /// 【边界条件】：默认导出目录位于沙盒 `temporaryDirectory/PolyBoxExports`，支持测试注入独立临时目录。
    /// 【副作用说明】：生成全套只读绘图快照。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        audioBridge: any PolyAudioBridgeProtocol,
        loopExportService: SeamlessLoopExportService = SeamlessLoopExportService(),
        commandHistory: HorologyCommandHistory,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        clock: any HorologyClockProtocol,
        customExportDirectory: URL? = nil
    ) {
        self.sessionCoordinator = sessionCoordinator
        self.audioBridge = audioBridge
        self.loopExportService = loopExportService
        self.commandHistory = commandHistory
        self.hapticsSynthesizer = hapticsSynthesizer
        self.clock = clock
        self.exportDirectoryURL = customExportDirectory
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("PolyBoxSeamlessExports", isDirectory: true)

        let initBoxSize = sessionCoordinator.value(for: .soundboxFDNSize)
        let initWall = RoomMaterialAbsorptionCatalog.nearestWallMaterial(forEngineBoxSize: initBoxSize)
        self.activeWallMaterial = initWall
        self.wallHighFrequencyDamping = min(max(0.14 + initWall.alpha4000Hz * 0.78, 0.08), 0.78)

        self.helmholtzJarBlueprint = RoomMaterialAbsorptionCatalog.designSuikinkutsuHelmholtzJar(
            volumeLiters: 54.0,
            apertureDiameterMm: 38.0,
            wallThicknessMm: 16.0
        )
        self.bubbleChirpTelemetry = SuikinkutsuAcousticsInspector.inspectSingleBubble(
            bubbleRadiusMm: 2.65,
            jarCavitySize: initBoxSize
        )
        let initSchroeder = SchroederDecayAnalyzer.analyzeCoupledChamber(
            chamberSize: initBoxSize,
            waterLevelNormalized: 0.36,
            wallHighFreqDamping: 0.31,
            sampleRate: 48_000.0,
            histogramBins: 160
        )
        self.schroederMetrics = initSchroeder
        self.schroederPlotGeometry = PrecomputedSchroederPlotGeometry(
            maxTimeAxisSeconds: 4.0,
            schroederPolyline: [],
            rt60SlopeSegment: (CGPoint.zero, CGPoint(x: 1.0, y: 1.0)),
            directAudibleTailRt60Seconds: initSchroeder.rt60Seconds,
            relativeErrorAgainstAudiblePercent: 0.0,
            octaveBandBars: []
        )

        recomputeAllPrecomputedSnapshots()
    }

    // MARK: - Precomputation Pipeline (Zero Math Inside Canvas!)

    /// 【业务意图】：在箱体容积、水琴窟水位、壁面吸声材料或干湿比变动时一次性刷新陶瓮亥姆霍兹极点、上浮啁啾气泡与 Schroeder RT60 谱快照。
    /// 【边界条件】：所有计算均带有限数与物理边界钳位，确保 `Canvas` 零对数运算。
    /// 【副作用说明】：更新 `helmholtzJarBlueprint`、`bubbleChirpTelemetry`、`schroederMetrics`、`schroederPlotGeometry` 及故障评估。
    public func recomputeAllPrecomputedSnapshots() {
        let boxSize = sessionCoordinator.value(for: .soundboxFDNSize)
        let airFraction = max(0.15, 1.0 - cisternWaterLevelNormalized)
        let totalJarLiters = 22.0 + boxSize * 118.0
        let effectiveAirLiters = max(8.5, totalJarLiters * airFraction)
        let apertureMm = 26.0 + boxSize * 24.0

        self.helmholtzJarBlueprint = RoomMaterialAbsorptionCatalog.designSuikinkutsuHelmholtzJar(
            volumeLiters: effectiveAirLiters,
            apertureDiameterMm: apertureMm,
            wallThicknessMm: 15.0,
            jarHeightMm: 360.0 + boxSize * 340.0
        )

        let effectiveSize = SchroederDecayAnalyzer.effectiveCoupledChamberSize(
            chamberSize: boxSize,
            waterLevelNormalized: cisternWaterLevelNormalized
        )
        self.bubbleChirpTelemetry = SuikinkutsuAcousticsInspector.inspectSingleBubble(
            bubbleRadiusMm: dropletBubbleRadiusMm,
            jarCavitySize: effectiveSize,
            sampleRate: 48_000.0
        )

        rebuildBubbleVisualParticles()
        rebuildSchroederPlotSnapshots(rawBoxSize: boxSize, effectiveSize: effectiveSize)
        activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            activeFaultLesson,
            using: sessionCoordinator
        )
    }

    // MARK: - Criterion 1: Chamber Volume, Suikinkutsu Water Level & Wood/Stone HF Damping Controls

    /// 【业务意图】：调节水琴窟信乐烧陶瓮内部蓄水水位 `[0.10, 0.80]`（同步压缩空气腔容积、提升亥姆霍兹共振音高并更新 Schroeder RT60 曲线）。
    /// 【边界条件】：支持压入可撤销历史栈或连续微调。
    /// 【副作用说明】：同步微调底层等效腔体参数并重算全部预计算声学快照。
    public func setCisternWaterLevel(_ waterLevel: Double, commitToHistory: Bool = true) throws {
        let clamped = min(max(waterLevel, 0.10), 0.80)
        let prev = cisternWaterLevelNormalized
        guard abs(clamped - prev) > 1.0e-4 else { return }

        if commitToHistory {
            let cmd = ValueSnapshotCommand<Double>(
                actionTitle: String(format: "Cistern Water %.0f%%", clamped * 100.0),
                coalescingKey: nil,
                timestampSeconds: clock.monotonicSeconds(),
                previousValue: prev,
                targetValue: clamped
            ) { [weak self] val in
                guard let self else { return }
                self.cisternWaterLevelNormalized = val
                self.pushEffectiveChamberParametersToAudioBridge()
                self.recomputeAllPrecomputedSnapshots()
            }
            try commandHistory.execute(cmd)
        } else {
            cisternWaterLevelNormalized = clamped
            pushEffectiveChamberParametersToAudioBridge()
            recomputeAllPrecomputedSnapshots()
        }
    }

    /// 【业务意图】：调节木质/石材/毛毡壁面高频阻尼吸收系数 `[0.06, 0.78]` 并实时同步至底层 C++17 `Soundbox8x8FDNReverb`。
    /// 【边界条件】：超出区间自动钳位，支持 Undo/Redo。
    /// 【副作用说明】：发送 `enqueueChamberWallDamping` 实时无锁命令并重算 Schroeder 衰减谱。
    public func setWallHighFrequencyDamping(_ damping: Double, commitToHistory: Bool = true) throws {
        let clamped = min(max(damping, 0.06), 0.78)
        let prev = wallHighFrequencyDamping
        guard abs(clamped - prev) > 1.0e-4 else { return }

        if commitToHistory {
            let cmd = ValueSnapshotCommand<Double>(
                actionTitle: String(format: "Wall HF Damping %.0f%%", clamped * 100.0),
                coalescingKey: nil,
                timestampSeconds: clock.monotonicSeconds(),
                previousValue: prev,
                targetValue: clamped
            ) { [weak self] val in
                guard let self else { return }
                self.wallHighFrequencyDamping = val
                self.pushEffectiveChamberParametersToAudioBridge()
                self.recomputeAllPrecomputedSnapshots()
            }
            try commandHistory.execute(cmd)
        } else {
            wallHighFrequencyDamping = clamped
            pushEffectiveChamberParametersToAudioBridge()
            recomputeAllPrecomputedSnapshots()
        }
    }

    /// 【业务意图】：从 16 种权威共鸣箱与石窟建筑吸声材料库中切换腔壁材质（原子同步箱体建议容积与高频吸声阻尼，支持单步撤销）。
    /// 【边界条件】：所有参数经合法域安全钳位。
    /// 【副作用说明】：提交可逆命令、更新底层 8x8 FDN 并刷新六倍频程 Eyring 与 Schroeder 图谱。
    public func applyChamberWallMaterial(_ material: ChamberWallAbsorptionSpec) throws {
        let prevSize = sessionCoordinator.value(for: .soundboxFDNSize)
        let prevDamp = wallHighFrequencyDamping
        let prevMat = activeWallMaterial

        let targetSize = PolyParameterAddress.soundboxFDNSize.clamp(material.suggestedEngineBoxSize)
        let targetDamp = min(max(0.10 + material.alpha4000Hz * 0.80, 0.06), 0.78)
        let now = clock.monotonicSeconds()

        let cmd = ValueSnapshotCommand<ChamberWallMutationSnapshot>(
            actionTitle: "Chamber · \(material.englishName)",
            timestampSeconds: now,
            previousValue: ChamberWallMutationSnapshot(material: prevMat, boxSize: prevSize, damping: prevDamp),
            targetValue: ChamberWallMutationSnapshot(material: material, boxSize: targetSize, damping: targetDamp)
        ) { [weak self] (state: ChamberWallMutationSnapshot) in
            guard let self else { return }
            self.activeWallMaterial = state.material
            self.sessionCoordinator.setParameterLive(.soundboxFDNSize, rawValue: state.boxSize)
            self.wallHighFrequencyDamping = state.damping
            self.pushEffectiveChamberParametersToAudioBridge()
            self.recomputeAllPrecomputedSnapshots()
        }
        try commandHistory.execute(cmd)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：在水琴窟剖面画布点按水面或点击 `Drop Water` 时，实时向底层 C++17 `SuikinkutsuBubbleEngine` 投射一颗向上频率啁啾的水滴并推进气泡动画相位。
    /// 【边界条件】：若当前水琴窟混入度为 `0`，自动临时提升至可听阈值 `0.26` 以便用户立即听见清脆水滴声。
    /// 【副作用说明】：压入 `TriggerSuikinkutsuDroplet` 无锁指令并触发细腻流体触觉。
    public func triggerSuikinkutsuDroplet(horizontalPan: Float = 0.0, radiusOverrideMm: Double? = nil) {
        if let r = radiusOverrideMm {
            dropletBubbleRadiusMm = min(max(r, 1.55), 4.85)
        }
        if sessionCoordinator.value(for: .suikinkutsuBubbleMix) < 0.06 {
            sessionCoordinator.setParameterLive(.suikinkutsuBubbleMix, rawValue: 0.26)
        }
        bubbleAnimationPhase = (bubbleAnimationPhase + 0.19).truncatingRemainder(dividingBy: 1.0)
        do {
            try audioBridge.pushSuikinkutsuDroplet(
                radiusMm: Float(dropletBubbleRadiusMm),
                velocity: 0.88,
                stereoPan: horizontalPan
            )
        } catch {
            // 满环瞬态忽略
        }
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        recomputeAllPrecomputedSnapshots()
    }

    // MARK: - Criterion 2: 4-Corner Mechanism Binding & Zipper-Free Bilinear Vector Morph with Undo/Redo

    /// 【业务意图】：将 48 套出厂机芯中的任意一套连续声学快照绑定至 `VectorMorphPadCanvas` 的指定角落（`NW / NE / SW / SE`）。
    /// 【边界条件】：自动剥离离散边数键以确保四象限快速扫掠绝对零拉链咔嗒声。
    /// 【副作用说明】：更新 `vectorMorphEngine` 并按当前光标重算四角插值输出。
    public func bindMechanismPreset(_ preset: HorologyMechanismPreset, toCorner slot: VectorMorphCornerSlot) {
        let cornerScene = VectorMorphCornerScene.fromMechanismPreset(preset, cornerID: slot.sceneKey)
        vectorMorphEngine = vectorMorphEngine.replacingCorner(at: slot.rawValue, with: cornerScene)
        applyInterpolatedMorphParametersLive(at: morphCursorNormalized)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：将当前工作台实时调校的 14 项连续声学参数直接捕获存入指定角落槽位。
    /// 【边界条件】：所有参数经 `PolyParameterAddress.clamp` 保护。
    /// 【副作用说明】：更新对应角落场景标题与参数快照。
    public func captureLiveSceneToCorner(_ slot: VectorMorphCornerSlot, customTitle: String? = nil) {
        var captured: [PolyParameterAddress: Double] = [:]
        for addr in VectorMorphCornerScene.interpolatableAddresses {
            captured[addr] = sessionCoordinator.value(for: addr)
        }
        let scene = VectorMorphCornerScene(
            id: slot.sceneKey,
            cornerTitle: customTitle ?? "Live Scene \(slot.quadrantCode)",
            continuousParameters: captured
        )
        vectorMorphEngine = vectorMorphEngine.replacingCorner(at: slot.rawValue, with: scene)
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：满足 `SoundboxLooperFacadeProtocol`，以无拉链噪声的平滑亚步双线性插值驱动底层 `SpscCommandQueue`，并在 `commitToHistory == true`（松手）时记录单条可 Undo/Redo 的场景变形命令。
    /// 【边界条件】：快速大跨度拖拽时自动切分为最大步长 `0.06` 的平滑连续插值亚步，彻底杜绝参数阶跃拉链噪声。
    /// 【副作用说明】：实时写入 `SpscCommandQueue`，松手时向 `HorologyCommandHistory` 压入 `VectorSceneMorphCommand`。
    public func scrubVectorMorphPad(normalizedPoint: CGPoint, commitToHistory: Bool) throws {
        let clampedTarget = CGPoint(
            x: min(max(Double(normalizedPoint.x), 0.0), 1.0),
            y: min(max(Double(normalizedPoint.y), 0.0), 1.0)
        )

        if dragStartCursorSnapshot == nil {
            dragStartCursorSnapshot = morphCursorNormalized
            dragStartParameterSnapshot = snapshotCurrentInterpolatableParameters()
        }

        // 无拉链噪声平滑亚步细分：若单帧跳变距离 > 0.06，自动沿线段均匀插值馈入 SPSC 队列
        let prevPt = morphCursorNormalized
        let dist = hypot(Double(clampedTarget.x - prevPt.x), Double(clampedTarget.y - prevPt.y))
        let substeps = min(12, max(1, Int(ceil(dist / 0.06))))

        for step in 1...substeps {
            let alpha = Double(step) / Double(substeps)
            let interPt = CGPoint(
                x: Double(prevPt.x) + (Double(clampedTarget.x) - Double(prevPt.x)) * alpha,
                y: Double(prevPt.y) + (Double(clampedTarget.y) - Double(prevPt.y)) * alpha
            )
            applyInterpolatedMorphParametersLive(at: interPt)
        }

        if commitToHistory {
            let originCursor = dragStartCursorSnapshot ?? prevPt
            let originParams = dragStartParameterSnapshot ?? vectorMorphEngine.evaluateBilinearParameters(at: originCursor)
            let finalParams = vectorMorphEngine.evaluateBilinearParameters(at: clampedTarget)
            dragStartCursorSnapshot = nil
            dragStartParameterSnapshot = nil

            let totalMove = hypot(Double(clampedTarget.x - originCursor.x), Double(clampedTarget.y - originCursor.y))
            guard totalMove > 1.0e-4 else {
                recomputeAllPrecomputedSnapshots()
                return
            }

            let cmd = VectorSceneMorphCommand(
                actionTitle: String(format: "Morph XY (%.2f, %.2f)", clampedTarget.x, clampedTarget.y),
                timestampSeconds: clock.monotonicSeconds(),
                previousCursor: originCursor,
                previousParameters: originParams,
                targetCursor: clampedTarget,
                targetParameters: finalParams
            ) { [weak self] appliedCursor, appliedParams in
                guard let self else { return }
                self.morphCursorNormalized = appliedCursor
                self.activeCornerWeights = self.vectorMorphEngine.bilinearWeights(at: appliedCursor)
                for (addr, val) in appliedParams.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
                    self.sessionCoordinator.setParameterLive(addr, rawValue: val)
                }
                self.recomputeAllPrecomputedSnapshots()
            }
            try commandHistory.execute(cmd)
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        }
    }

    // MARK: - Criterion 3: < 1s Offline & Live Bar-Quantized Seamless WAV + Format-1 MIDI Bounce & Share

    /// 【业务意图】：执行 `1 / 2 / 4 / 8 Bars` 超高速离线无缝循环并轨，1 秒内同步生成过零对齐立体声 `.wav` 与按转子分轨的 Format-1 `.mid`，完成双声道包络解码与 `< 1e-4` 过零门禁审计并落盘供系统分享。
    /// 【边界条件】：严格受 `TapeLooperStateMachine` 守卫约束；若过零误差或 SMF 头异常则显式抛出结构化错误。
    /// 【副作用说明】：写入沙盒导出目录并刷新 `latestMasterPackage`。
    @discardableResult
    public func bounceSeamlessLoopOffline(
        barsOverride: TapeLoopBarSpan? = nil,
        bitDepthOverride: WavExportBitDepth? = nil
    ) throws -> CompletedTapeMasterPackage {
        if let b = barsOverride { selectedLoopBarSpan = b }
        if let d = bitDepthOverride { selectedBitDepth = d }

        let bars = selectedLoopBarSpan.rawValue
        let startMono = CFAbsoluteTimeGetCurrent()

        try tapeStateMachine.beginOfflineBounce(bars: bars)
        let pkg = try performCoreSeamlessRenderAndAudit(bars: bars, bitDepth: selectedBitDepth, startWallTime: startMono)
        latestMasterPackage = pkg
        tapeStatusReadout = String(
            format: "%d BARS READY · %.0f ms · SEAM %.5f",
            bars,
            pkg.elapsedBounceMilliseconds,
            pkg.bounceArtifact.maxBoundaryAmplitudeJump
        )
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        return pkg
    }

    /// 【业务意图】：切换或完成实时小节量化内录走带（点击启动 `.liveRecording`，再次点击或周期满载时自动封口过零交叉淡化并产出无缝 WAV + Format-1 MIDI）。
    /// 【边界条件】：遵循 `TapeLooperStateMachine` 状态流转（`idleReady -> liveRecording -> masteringAudit -> readyToShare`）。
    /// 【副作用说明】：产出与离线并轨同等 `< 1e-4` 过零标准的无缝循环文件包。
    public func toggleOrCompleteLiveLoopCapture() throws {
        let bars = selectedLoopBarSpan.rawValue
        if tapeStateMachine.currentStage == .liveRecording {
            let startMono = CFAbsoluteTimeGetCurrent()
            tapeStateMachine.updateLiveCaptureProgress(1.0)
            let pkg = try performCoreSeamlessRenderAndAudit(bars: bars, bitDepth: selectedBitDepth, startWallTime: startMono)
            latestMasterPackage = pkg
            tapeStatusReadout = String(
                format: "LIVE %d BARS SEALED · SEAM %.5f",
                bars,
                pkg.bounceArtifact.maxBoundaryAmplitudeJump
            )
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        } else {
            try tapeStateMachine.beginLiveCapture(bars: bars)
            tapeStateMachine.updateLiveCaptureProgress(0.35)
            tapeStatusReadout = "ARMED · CAPTURING \(bars) BARS LIVE..."
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        }
    }

    // MARK: - Chapter IV Fault-Diagnosis & Repair Drawer (Lessons L19 ~ L24)

    /// 【业务意图】：载入一节第 IV 章水琴窟与 8x8 FDN 混响明晰度故障诊断课程。
    /// 【边界条件】：自动加载基准机芯与损坏覆写参数。
    /// 【副作用说明】：刷新 Schroeder RT60 / C80 谱仪并开启实时达标校验。
    public func activateFaultLesson(_ lesson: InteractiveHorologyLesson) {
        activeFaultLesson = lesson
        HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        wallHighFrequencyDamping = -1.0
        do {
            try audioBridge.pushChamberWallDamping(-1.0)
        } catch {}
        let boxSize = sessionCoordinator.value(for: .soundboxFDNSize)
        activeWallMaterial = RoomMaterialAbsorptionCatalog.nearestWallMaterial(forEngineBoxSize: boxSize)
        wallHighFrequencyDamping = min(max(0.14 + activeWallMaterial.alpha4000Hz * 0.78, 0.08), 0.78)
        recomputeAllPrecomputedSnapshots()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：对当前第 IV 章故障课程一键执行大师参考修复并压入可撤销宏命令历史。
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

    /// 【业务意图】：退出当前故障诊断课程抽屉状态。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：清空 `activeFaultLesson` 与评估结果。
    public func clearActiveFaultLesson() {
        activeFaultLesson = nil
        activeLessonEvaluation = nil
    }

    // MARK: - Private Builders & Helpers

    private func performCoreSeamlessRenderAndAudit(
        bars: Int,
        bitDepth: WavExportBitDepth,
        startWallTime: CFAbsoluteTime
    ) throws -> CompletedTapeMasterPackage {
        do {
            let bounce = try loopExportService.bounceSeamlessLoop(
                using: audioBridge,
                barCount: bars,
                sampleRate: 48_000.0,
                bitDepth: bitDepth
            )
            let wavAudit = try RiffWaveAndSmfInspector.auditRiffWaveAudio(bounce.wavData, overviewBarCount: 56)
            let midiSpans = try RiffWaveAndSmfInspector.disassembleMidiNoteTimeline(bounce.midiData)

            let maxSeam = max(
                bounce.maxBoundaryAmplitudeJump,
                max(wavAudit.seamBoundaryJumpLeft, wavAudit.seamBoundaryJumpRight)
            )
            try tapeStateMachine.completeAuditAndPublish(
                decodedFrames: wavAudit.decodedFrameCount,
                seamJump: maxSeam,
                midiVerified: bounce.midiVerification.isValidStandardMidi
            )

            let bpmInt = Int(bounce.tempoBpm.rounded())
            let stem = "PolyBox_\(sessionCoordinator.activePresetID)_\(bars)Bars_\(bpmInt)BPM"
            let urls = try loopExportService.writeBounceArtifactToDirectory(
                bounce,
                fileStem: stem,
                directoryURL: exportDirectoryURL
            )
            let elapsedMs = max(0.5, (CFAbsoluteTimeGetCurrent() - startWallTime) * 1000.0)

            return CompletedTapeMasterPackage(
                bounceArtifact: bounce,
                wavMasteringAudit: wavAudit,
                previewMidiSpans: Array(midiSpans.prefix(96)),
                exportedWavFileURL: urls.wavURL,
                exportedMidiFileURL: urls.midiURL,
                elapsedBounceMilliseconds: elapsedMs
            )
        } catch {
            tapeStateMachine.resetToStandby(bars: bars)
            throw error
        }
    }

    private func pushEffectiveChamberParametersToAudioBridge() {
        let rawSize = sessionCoordinator.value(for: .soundboxFDNSize)
        let effSize = SchroederDecayAnalyzer.effectiveCoupledChamberSize(
            chamberSize: rawSize,
            waterLevelNormalized: cisternWaterLevelNormalized
        )
        do {
            try audioBridge.pushParameter(.soundboxFDNSize, value: effSize)
            try audioBridge.pushChamberWallDamping(Float(wallHighFrequencyDamping))
        } catch {
            // 满队列瞬态由协调器统一监控
        }
    }

    private func applyInterpolatedMorphParametersLive(at pt: CGPoint) {
        morphCursorNormalized = pt
        activeCornerWeights = vectorMorphEngine.bilinearWeights(at: pt)
        let blended = vectorMorphEngine.evaluateBilinearParameters(at: pt)
        for (addr, val) in blended.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
            sessionCoordinator.setParameterLive(addr, rawValue: val)
        }
        // 高频拖拽期间轻量同步壁面材质与气泡位置，在松手或低频变化时更新 Schroeder 谱
        let boxSize = blended[.soundboxFDNSize] ?? sessionCoordinator.value(for: .soundboxFDNSize)
        activeWallMaterial = RoomMaterialAbsorptionCatalog.nearestWallMaterial(forEngineBoxSize: boxSize)
        rebuildBubbleVisualParticles()
    }

    private func snapshotCurrentInterpolatableParameters() -> [PolyParameterAddress: Double] {
        var dict: [PolyParameterAddress: Double] = [:]
        for addr in VectorMorphCornerScene.interpolatableAddresses {
            dict[addr] = sessionCoordinator.value(for: addr)
        }
        return dict
    }

    private func rebuildBubbleVisualParticles() {
        let baseHz = bubbleChirpTelemetry.initialMinnaertFrequencyHz
        let lateHz = max(baseHz * 1.18, bubbleChirpTelemetry.lateCentroidHz)
        let offsets: [CGFloat] = [-0.26, -0.09, 0.07, 0.23, -0.16]

        var particles: [CisternBubbleVisualParticle] = []
        particles.reserveCapacity(5)
        for idx in 0..<5 {
            let rise = ((Double(idx) * 0.21) + bubbleAnimationPhase).truncatingRemainder(dividingBy: 1.0)
            let instHz = baseHz + (lateHz - baseHz) * rise
            let radiusPt = CGFloat(3.6 + (1.0 - rise) * 3.4)
            particles.append(
                CisternBubbleVisualParticle(
                    id: idx,
                    horizontalOffsetNormalized: offsets[idx],
                    buoyancyRiseProgress: CGFloat(rise),
                    visualRadiusPt: radiusPt,
                    instantaneousChirpHz: instHz
                )
            )
        }
        self.cisternBubbleParticles = particles
    }

    private func rebuildSchroederPlotSnapshots(rawBoxSize: Double, effectiveSize: Double) {
        let activeLessonDamping: Double? = (activeFaultLesson == nil) ? wallHighFrequencyDamping : nil
        let activeLessonWater: Double? = (activeFaultLesson == nil) ? cisternWaterLevelNormalized : nil

        let metrics = SchroederDecayAnalyzer.analyzeCoupledChamber(
            chamberSize: rawBoxSize,
            waterLevelNormalized: activeLessonWater,
            wallHighFreqDamping: activeLessonDamping,
            sampleRate: 48_000.0,
            histogramBins: 160
        )
        self.schroederMetrics = metrics

        let directAudible = SchroederDecayAnalyzer.measureDirectAudibleTailRt60(
            chamberSize: rawBoxSize,
            waterLevelNormalized: activeLessonWater,
            wallHighFreqDamping: activeLessonDamping,
            sampleRate: 48_000.0
        )
        let relErrPct = (abs(metrics.rt60Seconds - directAudible) / max(0.05, directAudible)) * 100.0

        let maxAxisSec = max(0.6, min(9.0, metrics.decayCurve.last?.timeSeconds ?? (metrics.rt60Seconds * 1.35)))
        let polyline: [CGPoint] = metrics.decayCurve.map { pt in
            let nx = min(max(pt.timeSeconds / maxAxisSec, 0.0), 1.0)
            // 0 dB 在顶端 (y = 0.06)，-60 dB 在底端 (y = 0.94)
            let clampedDb = min(0.0, max(-60.0, pt.energyDecibels))
            let ny = 0.06 + ((-clampedDb) / 60.0) * 0.88
            return CGPoint(x: nx, y: ny)
        }

        let rt60EndX = min(1.0, metrics.rt60Seconds / maxAxisSec)
        let rt60EndDb = -60.0 * min(1.0, maxAxisSec / max(0.08, metrics.rt60Seconds))
        let rt60EndY = 0.06 + ((-rt60EndDb) / 60.0) * 0.88

        // 六倍频程 Eyring RT60 对比柱
        let charLengthM = 0.22 + effectiveSize * 3.40
        let octaveRt60s = RoomMaterialAbsorptionCatalog.computeSixOctaveEyringRT60(
            material: activeWallMaterial,
            characteristicLengthMeters: charLengthM
        )
        let peakBand = max(0.25, octaveRt60s.max() ?? 1.0)
        let labels = ["125", "250", "500", "1k", "2k", "4k"]
        let bars: [PrecomputedOctaveRt60Bar] = (0..<min(6, octaveRt60s.count)).map { idx in
            PrecomputedOctaveRt60Bar(
                id: labels[idx],
                rt60Seconds: octaveRt60s[idx],
                normalizedHeight: CGFloat(min(max(octaveRt60s[idx] / peakBand, 0.08), 1.0))
            )
        }

        self.schroederPlotGeometry = PrecomputedSchroederPlotGeometry(
            maxTimeAxisSeconds: maxAxisSec,
            schroederPolyline: polyline,
            rt60SlopeSegment: (CGPoint(x: 0.0, y: 0.06), CGPoint(x: rt60EndX, y: rt60EndY)),
            directAudibleTailRt60Seconds: directAudible,
            relativeErrorAgainstAudiblePercent: relErrPct,
            octaveBandBars: bars
        )
    }
}

/// 【职责说明】：封装共鸣箱壁材切换时的材质规格、容积与高频吸声阻尼三元组，供可撤销命令历史栈提供 `Equatable` 值快照。
/// 【设计模式】：命令状态备忘录值对象（Undoable Wall State Snapshot）。
/// 【设计原则】：遵循单一职责原则（SRP），替代非 `Equatable` 元组。
private struct ChamberWallMutationSnapshot: Equatable, Sendable {
    let material: ChamberWallAbsorptionSpec
    let boxSize: Double
    let damping: Double
}
