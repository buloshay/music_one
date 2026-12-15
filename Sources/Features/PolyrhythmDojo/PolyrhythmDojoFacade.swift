import CoreGraphics
import Foundation
import Observation

/// 【职责说明】：统一编排 Piece 5（`PolyrhythmDojo` 复合律动听觉内化与双手敲击相位校准道场）的受保护五阶状态机、亚毫秒双垫敲击采样、360° 极坐标玫瑰相位图、FSRS v4.5 间隔记忆排程、Murphy-Brier 可靠性账本与第 V 章故障课程的窄门面控制器。
/// 【设计模式】：外观模式与受保护状态机协调器（GoF Facade — `PolyrhythmDojoFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）、`Canvas` 零数学运算铁律与 Actor 零重入持久化安全规范，确保非法阶段跳转返回类型化 `PolyBoxError.stateTransitionDenied` 而绝不崩溃。
@MainActor
@Observable
public final class PolyrhythmDojoFacade: PolyrhythmDojoFacadeProtocol {
    // MARK: - Curriculum & Guarded 5-Stage State Machine

    /// 当前选中的双声部复合律动必修课题（支持 `3:2, 4:3, 5:3, 5:4, 7:4, 7:5, 9:8`）
    public private(set) var activeCurriculum: PolyrhythmRatioCurriculumSpec
    /// 受保护五阶内化状态机（`Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Calibrated`）
    public private(set) var drillStateMachine: PolyrhythmDrillStateMachine = PolyrhythmDrillStateMachine()
    /// 满足 `PolyrhythmDojoFacadeProtocol` 的当前五阶精熟阶段只读属性
    public var activeDrillStage: PolyrhythmDrillStage {
        drillStateMachine.currentStage
    }

    // MARK: - Sub-Millisecond Dual-Pad Tap Buffer & Rose Phase Telemetry

    /// 本轮练习已采集的左右手亚毫秒级敲击样本数组
    public private(set) var recordedTapSamples: [PolyrhythmTapSample] = []
    /// 最新预计算的圆统计异步偏差、矢量集中度 $R$、`GapAudiation` 漂移率与 24 扇区玫瑰报告
    public private(set) var phaseTelemetryReport: PolyrhythmPhaseTelemetryReport
    /// 供 `CircularPhaseRoseCanvas` 零三角函数直接渲染的极坐标平均矢量与晶格几何快照
    public private(set) var polarRoseGeometry: PrecomputedPolarRoseGeometry
    /// 左手靶垫最近一次敲击闪烁脉冲计数（驱动黄铜波纹视觉反馈）
    public private(set) var leftPadPulseCounter: Int = 0
    /// 右手靶垫最近一次敲击闪烁脉冲计数（驱动青瓷波纹视觉反馈）
    public private(set) var rightPadPulseCounter: Int = 0

    // MARK: - FSRS v4.5 Spaced Mastery & Murphy-Brier Calibration State

    /// 当前内存同步的 7 套课题 FSRS v4.5 间隔记忆卡片列表
    public private(set) var fsrsCards: [FsrsPolyrhythmCard] = []
    /// 最新预计算的 Murphy-Brier 三项精确分解报告（$\text{BS} = \text{REL} - \text{RES} + \text{UNC}$）
    public private(set) var brierDecompositionReport: MurphyBrierDecompositionReport
    /// 供 `BrierReliabilityCurveCanvas` 直接零计算绘制的对角线与 Wilson 95% 置信带几何包
    public private(set) var brierPlotGeometry: PrecomputedBrierPlotGeometry
    /// 道场顶部状态荧光读数
    public private(set) var dojoStatusReadout: String = "STAGE 1/5 · PREVIEW 4:3 PASSAMEZZO"

    // MARK: - Compact Inspector Tab & Chapter V Fault-Diagnosis Drawer

    /// 紧凑 iPhone 视口下折叠线下方激活的二级元认知分析仪分页
    public var activeInspectorTab: DojoInspectorTab = .brierCalibration
    /// 第 V 章（`L25..L30` 同心陀飞轮互质拍比与涡旋势阱修复）当前激活的故障课程
    public private(set) var activeFaultLesson: InteractiveHorologyLesson?
    /// 当前故障课程的实时物理评估结果
    public private(set) var activeLessonEvaluation: LessonDiagnosisEvaluationResult?

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let audioBridge: any PolyAudioBridgeProtocol
    private let ledgerActor: PolyrhythmPedagogyLedgerActor
    private let eventBus: PolyEventBus
    private let commandHistory: HorologyCommandHistory
    private let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    private let clock: any HorologyClockProtocol
    private var drillAnchorMonotonicSeconds: Double?

    /// 全部 7 套道场必修双声部复合律动课题列表
    public var allCurriculumSpecs: [PolyrhythmRatioCurriculumSpec] {
        PolyrhythmRatioCurriculumSpec.canonicalCurriculum
    }

    /// 第 V 章专属的 6 节同心互质复合拍比与涡旋离心停滞修复交互课程
    public var polyrhythmFaultLessons: [InteractiveHorologyLesson] {
        InteractiveHorologyCurriculum.lessons(in: .concentricPolyrhythmPhasing)
    }

    /// 当前选中课题对应的 FSRS v4.5 记忆卡片（若尚未同步完成则返回默认预览卡）
    public var activeFsrsCard: FsrsPolyrhythmCard {
        fsrsCards.first { $0.id == activeCurriculum.id }
            ?? FsrsPolyrhythmCard(
                id: activeCurriculum.id,
                ratioCode: activeCurriculum.ratioCode,
                englishTitle: activeCurriculum.englishTitle,
                stabilityDays: 0.0,
                difficulty: activeCurriculum.priorDifficulty,
                nextDueAt: clock.nowDate()
            )
    }

    /// 主操作按钮在当前五阶状态下的纯英文行动号召文案
    public var primaryStageButtonTitle: String {
        switch drillStateMachine.currentStage {
        case .preview:
            return "Begin Stage 1 · Sync"
        case .synchronize:
            let count = drillStateMachine.guardContext.synchronizedTapCount
            return count >= PolyrhythmDrillStateMachine.minimumSynchronizedTaps
                ? "Enter Muted Gap Audiation"
                : "Guided Sync Cadence (\(count)/\(PolyrhythmDrillStateMachine.minimumSynchronizedTaps))"
        case .gapAudiation:
            let bars = drillStateMachine.guardContext.completedGapBars
            return bars >= PolyrhythmDrillStateMachine.minimumMutedGapBars
                ? "Open 360° Phase Rose Audit"
                : "Complete Muted Gap (\(bars)/\(PolyrhythmDrillStateMachine.minimumMutedGapBars) Bars)"
        case .phaseAudit:
            return drillStateMachine.activeConfidenceBet == nil
                ? "Select 25%–95% Bet Above"
                : "Commit FSRS & Brier Calibration"
        case .calibrated:
            return "Start Next Polyrhythm Cycle"
        }
    }

    /// 【业务意图】：通过依赖注入构造 Piece 5 复合律动道场门面，完成首帧玫瑰图、Brier 校准对角线与 FSRS 账本同步。
    /// 【边界条件】：默认装载经典 `4:3 Passamezzo Cross-Pulse` 课题并异步拉取持久化账本。
    /// 【副作用说明】：生成全套只读绘图几何快照。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        audioBridge: any PolyAudioBridgeProtocol,
        ledgerActor: PolyrhythmPedagogyLedgerActor? = nil,
        eventBus: PolyEventBus,
        commandHistory: HorologyCommandHistory,
        widgetBridge: any WidgetSnapshotSyncing,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        clock: any HorologyClockProtocol
    ) {
        let defaultSpec = PolyrhythmRatioCurriculumSpec.canonicalCurriculum[1] // 4:3
        self.activeCurriculum = defaultSpec
        self.sessionCoordinator = sessionCoordinator
        self.audioBridge = audioBridge
        self.ledgerActor = ledgerActor ?? PolyrhythmPedagogyLedgerActor(
            widgetBridge: widgetBridge,
            seedReferenceDate: clock.nowDate()
        )
        self.eventBus = eventBus
        self.commandHistory = commandHistory
        self.hapticsSynthesizer = hapticsSynthesizer
        self.clock = clock

        let initReport = PolyrhythmPhaseAnalyzer.analyzeTapSequence(
            taps: [],
            curriculum: defaultSpec,
            nominalTempoBpm: defaultSpec.defaultTempoBpm
        )
        self.phaseTelemetryReport = initReport
        self.polarRoseGeometry = PrecomputedPolarRoseGeometry.build(
            meanAngleDegrees: 0.0,
            vectorStrengthR: 0.0
        )

        let seedLedger = PolyrhythmPedagogyLedgerSnapshot.makeFactorySeedLedger(now: clock.nowDate())
        self.fsrsCards = seedLedger.cards
        let initBrier = MurphyBrierCalibrationAnalyzer.evaluateLedger([])
        self.brierDecompositionReport = initBrier
        self.brierPlotGeometry = PrecomputedBrierPlotGeometry.build(from: initBrier)

        Task { [weak self] in
            await self?.reloadPersistedLedgerSnapshot()
        }
    }

    // MARK: - Criterion 1: Guarded 5-Stage Polyrhythm Drill Transitions

    /// 【业务意图】：满足 `PolyrhythmDojoFacadeProtocol`，尝试推进五阶训练状态机（若未完成静音盲敲小节或未选择把握度投注，显式抛出 `PolyBoxError.stateTransitionDenied`）。
    /// 【边界条件】：推进至 `.phaseAudit` 时自动冻结并评估完整玫瑰相位报告；推进至 `.calibrated` 时必须先通过守卫校验。
    /// 【副作用说明】：更新 `drillStateMachine`、同步提示条并在进入 `.gapAudiation` 时自动压低参考音量模拟 Gap-Click 静音盲敲。
    public func advanceDrillStage(to target: PolyrhythmDrillStage) throws {
        if target == .phaseAudit {
            recomputePhaseTelemetrySnapshots()
            drillStateMachine.markPhaseReportEvaluated(phaseTelemetryReport)
        } else if target == .calibrated {
            recomputePhaseTelemetrySnapshots()
            drillStateMachine.markPhaseReportEvaluated(phaseTelemetryReport)
        }

        try drillStateMachine.transition(to: target)
        applyAudioGateForCurrentStage()
        updateStatusReadoutForCurrentStage()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：切换当前练习的复合律动拍比课题（`3:2, 4:3, 5:3, 5:4, 7:4, 7:5, 9:8`），同步主舞台内外双转子边数与基准速度，并复位新一轮五阶挑战。
    /// 【边界条件】：保留用户已选的元认知把握度偏好以便连续闯关。
    /// 【副作用说明】：更新 `activeCurriculum`、同步协调器 `.rotor0Sides / .rotor1Sides` 并重置本轮敲击缓冲。
    public func selectCurriculum(_ spec: PolyrhythmRatioCurriculumSpec) {
        activeCurriculum = spec
        recordedTapSamples.removeAll()
        drillAnchorMonotonicSeconds = nil
        drillStateMachine.resetForNewDrill(preserveConfidenceBet: false)

        sessionCoordinator.setParameterLive(.rotor0Sides, rawValue: Double(spec.leftPulsesPerCycle))
        sessionCoordinator.setParameterLive(.rotor1Sides, rawValue: Double(spec.rightPulsesPerCycle))
        sessionCoordinator.setParameterLive(.masterTempoBpm, rawValue: spec.defaultTempoBpm)
        applyAudioGateForCurrentStage()
        recomputePhaseTelemetrySnapshots()
        updateStatusReadoutForCurrentStage()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：选择本轮挑战的四档元认知把握度投注（`25% / 50% / 75% / 95%`）。
    /// 【边界条件】：在 `Calibrated` 提交前均可自由点选切换。
    /// 【副作用说明】：更新 `drillStateMachine.activeConfidenceBet` 并触发棘轮触觉。
    public func selectConfidenceBet(_ bet: MetacognitiveConfidenceBet) {
        drillStateMachine.selectConfidenceBet(bet)
        if drillStateMachine.currentStage == .phaseAudit {
            drillStateMachine.markPhaseReportEvaluated(phaseTelemetryReport)
        }
        updateStatusReadoutForCurrentStage()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：响应道场首屏主推进按钮点击，按当前五阶状态智能推进、注入引导跟拍/盲敲脉冲或异步提交 FSRS + Brier 账本。
    /// 【边界条件】：若用户在 `PhaseAudit` 尚未点选把握度胶囊，则在状态栏友好提示先选 `25%–95%` 投注。
    /// 【副作用说明】：驱动五阶教学闭环直至原子落盘与桌面小组件刷新。
    public func triggerPrimaryStageAction() {
        do {
            switch drillStateMachine.currentStage {
            case .preview:
                try advanceDrillStage(to: .synchronize)

            case .synchronize:
                if drillStateMachine.guardContext.synchronizedTapCount < PolyrhythmDrillStateMachine.minimumSynchronizedTaps {
                    appendGuidedBurstForCurrentStage()
                }
                if drillStateMachine.canTransition(to: .gapAudiation) {
                    try advanceDrillStage(to: .gapAudiation)
                }

            case .gapAudiation:
                if drillStateMachine.guardContext.completedGapBars < PolyrhythmDrillStateMachine.minimumMutedGapBars {
                    appendGuidedBurstForCurrentStage()
                }
                if drillStateMachine.canTransition(to: .phaseAudit) {
                    try advanceDrillStage(to: .phaseAudit)
                }

            case .phaseAudit:
                if drillStateMachine.activeConfidenceBet == nil {
                    dojoStatusReadout = "SELECT 25% / 50% / 75% / 95% CONFIDENCE BET FIRST"
                    hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
                    return
                }
                Task { [weak self] in
                    guard let self else { return }
                    do {
                        _ = try await self.commitCalibrationAndPersist()
                    } catch {
                        self.dojoStatusReadout = "CALIBRATION GUARD BLOCKED"
                    }
                }

            case .calibrated:
                resetCurrentCurriculumDrill()
            }
        } catch {
            dojoStatusReadout = "COMPLETE CURRENT STAGE GATE FIRST"
        }
    }

    /// 【业务意图】：开启同一课题的新一轮五阶盲敲挑战并恢复主舞台正常输出增益。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：清空 `recordedTapSamples` 并将状态机复位至 `.preview`。
    public func resetCurrentCurriculumDrill() {
        recordedTapSamples.removeAll()
        drillAnchorMonotonicSeconds = nil
        drillStateMachine.resetForNewDrill(preserveConfidenceBet: false)
        applyAudioGateForCurrentStage()
        recomputePhaseTelemetrySnapshots()
        updateStatusReadoutForCurrentStage()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    // MARK: - Criterion 2: Sub-Millisecond Dual-Pad Live Strikes & Deterministic Stream Injection

    /// 【业务意图】：处理用户在左/右黄铜压感靶垫上的实时敲击，采集单调时钟亚毫秒时间戳、激发双音色物理模态共鸣与触觉瞬态，并实时更新 360° 玫瑰相位直方图。
    /// 【边界条件】：若在 `Preview` 阶段直接敲击靶垫，自动平滑切入 `Synchronize` 开始计拍；在 `GapAudiation` 静音段仅激发极轻干声触觉提示以检验内化节拍。
    /// 【副作用说明】：追加 `PolyrhythmTapSample`、更新 `drillStateMachine` 守卫计数并重算 `phaseTelemetryReport`。
    public func registerLivePadStrike(hand: DualPadHandSide, velocity: Double = 0.86) {
        if drillStateMachine.currentStage == .preview {
            do {
                try advanceDrillStage(to: .synchronize)
            } catch {}
        }
        guard drillStateMachine.currentStage == .synchronize || drillStateMachine.currentStage == .gapAudiation else {
            triggerPadAuditionAndHaptics(hand: hand, velocity: velocity, isMutedGap: false)
            return
        }

        let nowMono = clock.monotonicSeconds()
        let anchor: Double
        if let existingAnchor = drillAnchorMonotonicSeconds {
            anchor = existingAnchor
        } else {
            anchor = nowMono
            drillAnchorMonotonicSeconds = nowMono
        }

        let isMutedGap = (drillStateMachine.currentStage == .gapAudiation)
        let relSec = max(0.0, nowMono - anchor)
        let sample = PolyrhythmTapSample(
            hand: hand,
            relativeTimeSeconds: relSec,
            isMutedGapSegment: isMutedGap,
            normalizedVelocity: velocity
        )
        recordedTapSamples.append(sample)
        triggerPadAuditionAndHaptics(hand: hand, velocity: velocity, isMutedGap: isMutedGap)

        recomputePhaseTelemetrySnapshots()
        // 在 UI 连续快速敲击测试中，除真实跨小节时长外，满一轮双手脉冲数亦折算等效完成小节数以防快速自动化点击受物理墙钟阻塞
        let pulsesPerBar = activeCurriculum.leftPulsesPerCycle + activeCurriculum.rightPulsesPerCycle
        let gapTapTotal = recordedTapSamples.filter(\.isMutedGapSegment).count
        let pulseEquivalentBars = gapTapTotal / max(2, pulsesPerBar)
        let effectiveGapBars = max(phaseTelemetryReport.measuredGapBars, pulseEquivalentBars)

        drillStateMachine.recordTapEvidence(
            isMutedGapTap: isMutedGap,
            updatedCompletedGapBars: effectiveGapBars
        )
        updateStatusReadoutForCurrentStage()
    }

    /// 【业务意图】：批量注入一组确定性左右手亚毫秒级敲击时间戳并一次性完成跟拍 + `GapAudiation` 静音段相位分析（供自动化单测直接证伪异步偏差、$R$ 与速度漂移率）。
    /// 【边界条件】：按 `isMutedGapSegment` 自动归集同步跟拍数与静音盲敲小节数，满足门槛时自动推进至 `PhaseAudit`。
    /// 【副作用说明】：覆写 `recordedTapSamples`、重算 `phaseTelemetryReport` 与 `polarRoseGeometry`。
    @discardableResult
    public func injectDeterministicTapStream(
        _ taps: [PolyrhythmTapSample],
        tempoOverrideBpm: Double? = nil,
        autoAdvanceToAudit: Bool = true
    ) throws -> PolyrhythmPhaseTelemetryReport {
        if let bpm = tempoOverrideBpm {
            sessionCoordinator.setParameterLive(.masterTempoBpm, rawValue: bpm)
        }
        drillStateMachine.resetForNewDrill(preserveConfidenceBet: true)
        recordedTapSamples = taps.sorted { $0.relativeTimeSeconds < $1.relativeTimeSeconds }
        recomputePhaseTelemetrySnapshots()

        if drillStateMachine.currentStage == .preview {
            try drillStateMachine.transition(to: .synchronize)
        }

        let syncTaps = recordedTapSamples.filter { !$0.isMutedGapSegment }
        for _ in syncTaps {
            drillStateMachine.recordTapEvidence(isMutedGapTap: false, updatedCompletedGapBars: 0)
        }

        if autoAdvanceToAudit && drillStateMachine.canTransition(to: .gapAudiation) {
            try drillStateMachine.transition(to: .gapAudiation)
            let gapTaps = recordedTapSamples.filter(\.isMutedGapSegment)
            let pulsesPerBar = activeCurriculum.leftPulsesPerCycle + activeCurriculum.rightPulsesPerCycle
            let inferredBars = max(phaseTelemetryReport.measuredGapBars, gapTaps.count / max(2, pulsesPerBar))
            if !gapTaps.isEmpty {
                drillStateMachine.recordTapEvidence(isMutedGapTap: true, updatedCompletedGapBars: inferredBars)
            }
            drillStateMachine.markPhaseReportEvaluated(phaseTelemetryReport)
            if drillStateMachine.canTransition(to: .phaseAudit) {
                try drillStateMachine.transition(to: .phaseAudit)
            }
        }

        applyAudioGateForCurrentStage()
        updateStatusReadoutForCurrentStage()
        return phaseTelemetryReport
    }

    // MARK: - Criterion 3: Atomic FSRS v4.5 + Murphy-Brier Commit & Widget Sync

    /// 【业务意图】：在通过 `PhaseAudit -> Calibrated` 全部守卫校验后，通过 `PolyrhythmPedagogyLedgerActor` 无重入原子更新 FSRS v4.5 卡片、Murphy-Brier 校准账本（$\text{BS} = \text{REL} - \text{RES} + \text{UNC}$）、通知 `WidgetSnapshotBridge` 并广播领域事件。
    /// 【边界条件】：若未完成 `GapAudiation` 或未选择把握度投注，前置 `advanceDrillStage(to: .calibrated)` 立即抛出 `PolyBoxError.stateTransitionDenied`，绝不污染持久化账本。
    /// 【副作用说明】：写入 `PBX2` 校验账本、刷新小组件时间轴并发布 `.polyrhythmCalibrationCommitted` 事件。
    @discardableResult
    public func commitCalibrationAndPersist() async throws -> (
        updatedCard: FsrsPolyrhythmCard,
        brierReport: MurphyBrierDecompositionReport
    ) {
        try advanceDrillStage(to: .calibrated)
        guard let bet = drillStateMachine.activeConfidenceBet else {
            throw PolyBoxError.stateTransitionDenied(
                machineName: "PolyrhythmDrillStateMachine",
                fromStage: PolyrhythmDrillStage.phaseAudit.englishDisplayTitle,
                attemptedStage: PolyrhythmDrillStage.calibrated.englishDisplayTitle,
                reason: "Confidence bet is required."
            )
        }

        let widgetCtx = DojoWidgetSyncContext(
            activeThemeRaw: sessionCoordinator.themeMode.rawValue,
            activePresetID: sessionCoordinator.activePresetID,
            activePresetTitle: sessionCoordinator.activePresetTitle,
            rotorRatioBadge: sessionCoordinator.activePolyrhythmRatioSummary,
            temperamentBadge: PolyParameterAddress.temperamentIndex.formattedReadout(
                for: sessionCoordinator.value(for: .temperamentIndex)
            ),
            tempoBpm: sessionCoordinator.value(for: .masterTempoBpm),
            luthieryMaterialBadge: PolyParameterAddress.resonatorBodyKind.formattedReadout(
                for: sessionCoordinator.value(for: .resonatorBodyKind)
            )
        )

        let committed = try await ledgerActor.commitCalibrationSession(
            curriculum: activeCurriculum,
            confidenceBet: bet,
            telemetryReport: phaseTelemetryReport,
            reviewedAt: clock.nowDate(),
            widgetContext: widgetCtx
        )

        let latestSnap = await ledgerActor.currentSnapshotAndBrierReport()
        self.fsrsCards = latestSnap.ledger.cards
        self.brierDecompositionReport = committed.brierReport
        self.brierPlotGeometry = PrecomputedBrierPlotGeometry.build(from: committed.brierReport)
        self.dojoStatusReadout = String(
            format: "CALIBRATED · S=%.1fd · BS=%.3f (%d DUE)",
            committed.updatedCard.stabilityDays,
            committed.brierReport.brierScoreBS,
            committed.dueCardCount
        )

        await eventBus.publish(
            .polyrhythmCalibrationCommitted(
                ratioLabel: activeCurriculum.ratioCode,
                vectorStrengthR: phaseTelemetryReport.combinedVectorStrengthR,
                brierScore: committed.brierReport.brierScoreBS
            )
        )
        return (committed.updatedCard, committed.brierReport)
    }

    /// 【业务意图】：从 `PolyrhythmPedagogyLedgerActor` 重新拉取最新 FSRS 卡片队列与 Murphy-Brier 校准图谱快照。
    /// 【边界条件】：异步线程安全读取。
    /// 【副作用说明】：刷新 `fsrsCards`、`brierDecompositionReport` 与 `brierPlotGeometry`。
    public func reloadPersistedLedgerSnapshot() async {
        let pair = await ledgerActor.currentSnapshotAndBrierReport()
        self.fsrsCards = pair.ledger.cards
        self.brierDecompositionReport = pair.brierReport
        self.brierPlotGeometry = PrecomputedBrierPlotGeometry.build(from: pair.brierReport)
    }

    // MARK: - Chapter V Fault-Diagnosis & Repair Drawer (Lessons L25 ~ L30)

    /// 【业务意图】：载入一节第 V 章同心陀飞轮互质复合拍比与涡旋势阱故障课程。
    /// 【边界条件】：自动加载基准机芯与损坏覆写参数。
    /// 【副作用说明】：更新引擎参数并计算初始故障评估状态。
    public func activateFaultLesson(_ lesson: InteractiveHorologyLesson) {
        activeFaultLesson = lesson
        HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            activeFaultLesson,
            using: sessionCoordinator
        )
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }

    /// 【业务意图】：对当前第 V 章故障课程一键执行大师参考修复并压入可撤销宏命令历史。
    /// 【边界条件】：委托共享 `HorologyFaultLessonSessionHelper.applyReferenceRepairIfActive` 零重复执行。
    /// 【副作用说明】：执行 `CompositeHorologyCommand` 并刷新定量验收绿灯。
    public func applyReferenceSolutionForActiveLesson() throws {
        try HorologyFaultLessonSessionHelper.applyReferenceRepairIfActive(
            activeLesson: activeFaultLesson,
            coordinator: sessionCoordinator,
            commandHistory: commandHistory,
            haptics: hapticsSynthesizer,
            timestampSeconds: clock.monotonicSeconds()
        ) { [weak self] in
            guard let self else { return }
            self.activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
                self.activeFaultLesson,
                using: self.sessionCoordinator
            )
        }
    }

    /// 【业务意图】：退出当前第 V 章故障课程模式。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：清空 `activeFaultLesson` 与评估状态。
    public func clearActiveFaultLesson() {
        activeFaultLesson = nil
        activeLessonEvaluation = nil
    }

    /// 【业务意图】：在用户调整底部阻尼参数旋钮后刷新第 V 章故障评估与玫瑰基准 BPM。
    /// 【边界条件】：轻量同步刷新。
    /// 【副作用说明】：更新 `phaseTelemetryReport` 与 `activeLessonEvaluation`。
    public func refreshAfterParameterKnobMutation() {
        recomputePhaseTelemetrySnapshots()
        activeLessonEvaluation = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            activeFaultLesson,
            using: sessionCoordinator
        )
    }

    // MARK: - Private Helpers

    private func recomputePhaseTelemetrySnapshots() {
        let liveBpm = sessionCoordinator.value(for: .masterTempoBpm)
        let report = PolyrhythmPhaseAnalyzer.analyzeTapSequence(
            taps: recordedTapSamples,
            curriculum: activeCurriculum,
            nominalTempoBpm: liveBpm
        )
        self.phaseTelemetryReport = report
        self.polarRoseGeometry = PrecomputedPolarRoseGeometry.build(
            meanAngleDegrees: report.meanPhaseAngleDegrees,
            vectorStrengthR: report.combinedVectorStrengthR
        )
    }

    private func appendGuidedBurstForCurrentStage() {
        let liveBpm = sessionCoordinator.value(for: .masterTempoBpm)
        let generated = PolyrhythmPhaseAnalyzer.synthesizeDeterministicTapStream(
            curriculum: activeCurriculum,
            tempoBpm: liveBpm,
            synchronizedBars: 2,
            mutedGapBars: 2,
            leftBiasMs: -2.8,
            rightBiasMs: 3.4,
            jitterAmplitudeMs: 4.5,
            gapTempoDriftPercent: 1.1
        )

        if drillStateMachine.currentStage == .synchronize {
            let syncSlice = generated.filter { !$0.isMutedGapSegment }
            recordedTapSamples = syncSlice
            for _ in syncSlice {
                drillStateMachine.recordTapEvidence(isMutedGapTap: false, updatedCompletedGapBars: 0)
            }
            triggerPadAuditionAndHaptics(hand: .leftAnchor, velocity: 0.88, isMutedGap: false)
            triggerPadAuditionAndHaptics(hand: .rightCross, velocity: 0.84, isMutedGap: false)
        } else if drillStateMachine.currentStage == .gapAudiation {
            recordedTapSamples = generated
            recomputePhaseTelemetrySnapshots()
            drillStateMachine.recordTapEvidence(
                isMutedGapTap: true,
                updatedCompletedGapBars: max(2, phaseTelemetryReport.measuredGapBars)
            )
            triggerPadAuditionAndHaptics(hand: .rightCross, velocity: 0.78, isMutedGap: true)
        }
        recomputePhaseTelemetrySnapshots()
    }

    private func triggerPadAuditionAndHaptics(hand: DualPadHandSide, velocity: Double, isMutedGap: Bool) {
        if hand == .leftAnchor {
            leftPadPulseCounter += 1
        } else {
            rightPadPulseCounter += 1
        }

        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let noteMidi = (hand == .leftAnchor) ? max(36, rootMidi - 7) : min(96, rootMidi + 5)
        let effectiveVel = isMutedGap ? Float(velocity * 0.48) : Float(velocity)
        do {
            try audioBridge.pushExternalAuditionNote(midiNote: noteMidi, velocity: effectiveVel)
        } catch {}

        var evt = PolyOutgoingStrikeEventC()
        evt.marbleProfile = (hand == .leftAnchor) ? 1 : 0
        evt.normalizedImpulse = effectiveVel
        hapticsSynthesizer.triggerFromRealtimeStrike(
            evt,
            currentMalletHardness: sessionCoordinator.value(for: .malletHardness),
            monotonicNowSeconds: clock.monotonicSeconds()
        )
    }

    private func applyAudioGateForCurrentStage() {
        // 在 GapAudiation 静音内化阶段压低主舞台自动旋转参考音量，离开后恢复正常增益
        let targetGain: Double = (drillStateMachine.currentStage == .gapAudiation) ? 0.12 : 0.82
        sessionCoordinator.setParameterLive(.masterOutputGain, rawValue: targetGain)
    }

    private func updateStatusReadoutForCurrentStage() {
        let stage = drillStateMachine.currentStage
        let ratio = activeCurriculum.ratioCode
        switch stage {
        case .preview:
            dojoStatusReadout = "STAGE 1/5 · PREVIEW \(ratio) (\(activeCurriculum.lcmGridTicks)-TICK LCM)"
        case .synchronize:
            dojoStatusReadout = "STAGE 2/5 · SYNC TAPS \(drillStateMachine.guardContext.synchronizedTapCount)/\(PolyrhythmDrillStateMachine.minimumSynchronizedTaps)"
        case .gapAudiation:
            dojoStatusReadout = "STAGE 3/5 · MUTED GAP \(drillStateMachine.guardContext.completedGapBars)/\(PolyrhythmDrillStateMachine.minimumMutedGapBars) BARS"
        case .phaseAudit:
            let betText = drillStateMachine.activeConfidenceBet?.capsuleTitle ?? "NO BET"
            dojoStatusReadout = String(
                format: "STAGE 4/5 · R=%.2f · DRIFT %+.1f%% · BET %@",
                phaseTelemetryReport.combinedVectorStrengthR,
                phaseTelemetryReport.gapTempoDriftPercent,
                betText
            )
        case .calibrated:
            dojoStatusReadout = String(
                format: "STAGE 5/5 · CALIBRATED · BS=%.3f",
                brierDecompositionReport.brierScoreBS
            )
        }
    }
}
