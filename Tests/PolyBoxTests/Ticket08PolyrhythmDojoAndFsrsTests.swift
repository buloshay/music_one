import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：记录桌面小组件快照写入序列的线程安全内存桩（供验证道场校准提交后异步刷新 `WidgetSnapshotBridge`）。
/// 【设计模式】：测试替身间谍桩（Thread-Safe Widget Snapshot Spy）。
/// 【设计原则】：遵循零 `@unchecked Sendable` 严格并发规范，使用 `NSLock` 与不可变值拷贝或纯值计数器隔离测试断言。
private final class RecordingWidgetBridgeSpy: WidgetSnapshotSyncing, Sendable {
    /// 【职责说明】：采用互斥锁封装最新小组件快照与写入计数的线程安全状态盒。
    /// 【设计模式】：内部同步监视器（Synchronized Monitor Box）。
    /// 【设计原则】：遵循单一职责原则（SRP），仅供单测验证并发 Actor 提交无丢更新。
    private actor StorageActor {
        var snapshots: [WidgetHorologyBundleSnapshot] = []
        func record(_ snap: WidgetHorologyBundleSnapshot) {
            snapshots.append(snap)
        }
        func all() -> [WidgetHorologyBundleSnapshot] { snapshots }
    }

    private let box = StorageActor()
    private let fallbackBridge: AppGroupWidgetSnapshotBridge

    init(directoryURL: URL) {
        self.fallbackBridge = AppGroupWidgetSnapshotBridge(overrideDirectoryURL: directoryURL)
    }

    func writeSnapshot(_ snapshot: WidgetHorologyBundleSnapshot) throws {
        try fallbackBridge.writeSnapshot(snapshot)
        let boxRef = box
        Task {
            await boxRef.record(snapshot)
        }
    }

    func readLatestSnapshot() throws -> WidgetHorologyBundleSnapshot {
        try fallbackBridge.readLatestSnapshot()
    }

    func recordedCount() async -> Int {
        await box.all().count
    }
}

/// 【职责说明】：Ticket 08（Piece 5：`PolyrhythmDojo` 复合律动双垫敲击道场、360° 玫瑰相位直方图、`GapAudiation` 静音内化状态机、FSRS v4.5 记忆排程与 Murphy-Brier 校准仪表）验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：逐条覆盖 Ticket 08 四项验收标准，定量验证五阶守卫拦截、亚毫秒双垫异步偏差与矢量集中度 $R$、$\text{BS} = \text{REL} - \text{RES} + \text{UNC}$ 恒等式及 `actor` 并发持久化零丢更新。
final class Ticket08PolyrhythmDojoAndFsrsTests: XCTestCase {

    // MARK: - Criterion 1: Guarded 5-Stage PolyrhythmDrillStateMachine Rejects Premature Jumps

    @MainActor
    func testFiveStageDrillGuardsBlockMissingGapAudiationOrMissingConfidenceBet() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT08Guard_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let widgetBridge = AppGroupWidgetSnapshotBridge(overrideDirectoryURL: tempDir)
        let ledgerURL = tempDir.appendingPathComponent("guard_ledger.pbx")
        let ledgerActor = PolyrhythmPedagogyLedgerActor(
            customStorageFileURL: ledgerURL,
            widgetBridge: widgetBridge
        )
        let container = PolyBoxDependencyContainer(
            launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]),
            pedagogyLedgerActor: ledgerActor,
            widgetBridge: widgetBridge
        )
        let facade = container.polyrhythmDojoFacade

        XCTAssertEqual(facade.activeDrillStage, .preview)

        // 1. 从 Preview 直接跳入 GapAudiation、PhaseAudit 或 Calibrated 均必须抛出 stateTransitionDenied
        XCTAssertThrowsError(try facade.advanceDrillStage(to: .gapAudiation)) { err in
            guard case PolyBoxError.stateTransitionDenied = err else {
                return XCTFail("Expected stateTransitionDenied, got \(err)")
            }
        }
        XCTAssertThrowsError(try facade.advanceDrillStage(to: .calibrated))

        // 2. 进入 Synchronize 后，未满 6 次同步敲击前禁止进入 GapAudiation
        try facade.advanceDrillStage(to: .synchronize)
        facade.registerLivePadStrike(hand: .leftAnchor)
        facade.registerLivePadStrike(hand: .rightCross)
        XCTAssertThrowsError(try facade.advanceDrillStage(to: .gapAudiation))

        // 3. 注入仅含跟拍段、不含静音 GapAudiation 小节的流，验证禁止绕过盲敲进 PhaseAudit 或 Calibrated
        let spec54 = PolyrhythmRatioCurriculumSpec.resolve(identifierOrCode: "5:4")
        facade.selectCurriculum(spec54)
        let syncOnlyStream = PolyrhythmPhaseAnalyzer.synthesizeDeterministicTapStream(
            curriculum: spec54,
            tempoBpm: 90.0,
            synchronizedBars: 2,
            mutedGapBars: 0
        )
        _ = try facade.injectDeterministicTapStream(syncOnlyStream, autoAdvanceToAudit: true)
        XCTAssertEqual(facade.activeDrillStage, .gapAudiation)
        XCTAssertThrowsError(
            try facade.advanceDrillStage(to: .phaseAudit),
            "Must forbid entering PhaseAudit before completing >= 2 muted GapAudiation bars."
        )

        // 4. 注入含 2 小节完整 GapAudiation 盲敲的流进入 PhaseAudit，但未选择把握度投注前严禁提交 Calibrated
        let fullStream = PolyrhythmPhaseAnalyzer.synthesizeDeterministicTapStream(
            curriculum: spec54,
            tempoBpm: 90.0,
            synchronizedBars: 2,
            mutedGapBars: 2
        )
        _ = try facade.injectDeterministicTapStream(fullStream, autoAdvanceToAudit: true)
        XCTAssertEqual(facade.activeDrillStage, .phaseAudit)

        do {
            _ = try await facade.commitCalibrationAndPersist()
            XCTFail("Must reject committing to Calibrated without selecting a confidence bet.")
        } catch let err as PolyBoxError {
            guard case .stateTransitionDenied = err else {
                XCTFail("Expected stateTransitionDenied, got \(err)")
                return
            }
        }

        // 5. 选择 75% 把握度投注后，合法推进至 Calibrated 终态
        facade.selectConfidenceBet(.confident75)
        let result = try await facade.commitCalibrationAndPersist()
        XCTAssertEqual(facade.activeDrillStage, .calibrated)
        XCTAssertGreaterThan(result.updatedCard.stabilityDays, 0.2)
    }

    // MARK: - Criterion 2: Sub-Millisecond Mean Asynchrony, Vector Strength R, Gap Drift & Non-Overflowing Polar Rose

    func testSubMillisecondAsynchronyCircularVectorStrengthGapDriftAndRoseSectorBounds() throws {
        // 覆盖全部 7 套必修课题 (3:2, 4:3, 5:3, 5:4, 7:4, 7:5, 9:8)
        XCTAssertEqual(PolyrhythmRatioCurriculumSpec.canonicalCurriculum.count, 7)

        for spec in PolyrhythmRatioCurriculumSpec.canonicalCurriculum {
            // 零抖动、左手固定提前 -6.0 ms、右手固定滞后 +8.0 ms、静音段加速 +5.0%
            let stream = PolyrhythmPhaseAnalyzer.synthesizeDeterministicTapStream(
                curriculum: spec,
                tempoBpm: 96.0,
                synchronizedBars: 2,
                mutedGapBars: 3,
                leftBiasMs: -6.0,
                rightBiasMs: 8.0,
                jitterAmplitudeMs: 0.0,
                gapTempoDriftPercent: 5.0
            )
            // 先在零漂移跟拍段验证精确毫秒偏差与近乎满值的矢量集中度 R
            let syncOnly = stream.filter { !$0.isMutedGapSegment }
            let syncReport = PolyrhythmPhaseAnalyzer.analyzeTapSequence(
                taps: syncOnly,
                curriculum: spec,
                nominalTempoBpm: 96.0
            )

            XCTAssertEqual(syncReport.leftMeanAsynchronyMs, -6.0, accuracy: 0.05)
            XCTAssertEqual(syncReport.rightMeanAsynchronyMs, 8.0, accuracy: 0.05)
            XCTAssertGreaterThan(syncReport.leftVectorStrengthR, 0.995)
            XCTAssertGreaterThan(syncReport.rightVectorStrengthR, 0.995)
            XCTAssertGreaterThan(syncReport.combinedVectorStrengthR, 0.97)

            // 在含静音盲敲 +5.0% 加速的全流上验证 GapAudiation 漂移率反演精度与 24 扇区零溢出
            let fullReport = PolyrhythmPhaseAnalyzer.analyzeTapSequence(
                taps: stream,
                curriculum: spec,
                nominalTempoBpm: 96.0
            )
            XCTAssertEqual(fullReport.gapTempoDriftPercent, 5.0, accuracy: 0.25)
            XCTAssertGreaterThanOrEqual(fullReport.measuredGapBars, 2)
            XCTAssertEqual(fullReport.roseSectors.count, 24)

            for sector in fullReport.roseSectors {
                XCTAssertGreaterThanOrEqual(sector.normalizedOuterRadius, 0.0)
                XCTAssertLessThanOrEqual(sector.normalizedOuterRadius, 1.0)
                XCTAssertLessThanOrEqual(sector.normalizedLeftRadius, sector.normalizedOuterRadius + 1.0e-9)
                XCTAssertLessThan(sector.startScreenRadians, sector.endScreenRadians)
            }

            // 验证四周标签锚点两两间距充足（归一化欧氏距离 > 0.45），零重叠碰撞
            let roseGeo = PrecomputedPolarRoseGeometry.build(
                meanAngleDegrees: fullReport.meanPhaseAngleDegrees,
                vectorStrengthR: fullReport.combinedVectorStrengthR
            )
            XCTAssertEqual(roseGeo.cardinalLabels.count, 4)
            for i in 0..<roseGeo.cardinalLabels.count {
                let p1 = roseGeo.cardinalLabels[i].anchor
                XCTAssertTrue(p1.x >= 0.05 && p1.x <= 0.95 && p1.y >= 0.05 && p1.y <= 0.95)
                for j in (i + 1)..<roseGeo.cardinalLabels.count {
                    let p2 = roseGeo.cardinalLabels[j].anchor
                    XCTAssertGreaterThan(hypot(p1.x - p2.x, p1.y - p2.y), 0.45)
                }
            }
        }
    }

    // MARK: - Criterion 3: FSRS v4.5 Scheduling, Exact BS = REL - RES + UNC, Wilson CI & Non-Reentrant Actor Concurrency

    func testFsrsV45MonotonicityExactMurphyBrierIdentityWidgetSyncAndConcurrentActorSafety() async throws {
        // 1. 验证 FSRS v4.5 幂律遗忘曲线 R(S, S) == 0.90 与四档评分稳定度严格单调递增
        let scheduler = FsrsV45SpacedMasteryScheduler()
        XCTAssertEqual(
            FsrsV45SpacedMasteryScheduler.powerLawRetrievability(elapsedDays: 5.0, stabilityDays: 5.0),
            0.90,
            accuracy: 1.0e-9
        )

        let sAgain = scheduler.scheduleNextReview(currentStabilityDays: 0.0, currentDifficulty: 5.0, elapsedDays: 0.0, grade: 1)
        let sHard = scheduler.scheduleNextReview(currentStabilityDays: 0.0, currentDifficulty: 5.0, elapsedDays: 0.0, grade: 2)
        let sGood = scheduler.scheduleNextReview(currentStabilityDays: 0.0, currentDifficulty: 5.0, elapsedDays: 0.0, grade: 3)
        let sEasy = scheduler.scheduleNextReview(currentStabilityDays: 0.0, currentDifficulty: 5.0, elapsedDays: 0.0, grade: 4)
        XCTAssertLessThan(sAgain.nextStabilityDays, sHard.nextStabilityDays)
        XCTAssertLessThan(sHard.nextStabilityDays, sGood.nextStabilityDays)
        XCTAssertLessThan(sGood.nextStabilityDays, sEasy.nextStabilityDays)

        // 复习强化后若再次遗忘 (grade = 1)，稳定度必须严格回落收缩
        let reinforced = scheduler.scheduleNextReview(
            currentStabilityDays: sGood.nextStabilityDays,
            currentDifficulty: sGood.nextDifficulty,
            elapsedDays: 4.0,
            grade: 3
        )
        XCTAssertGreaterThan(reinforced.nextStabilityDays, sGood.nextStabilityDays)
        let lapsed = scheduler.scheduleNextReview(
            currentStabilityDays: reinforced.nextStabilityDays,
            currentDifficulty: reinforced.nextDifficulty,
            elapsedDays: 5.0,
            grade: 1
        )
        XCTAssertLessThan(lapsed.nextStabilityDays, reinforced.nextStabilityDays)

        // 2. 并发启动 24 个任务同时向 PolyrhythmPedagogyLedgerActor 写入校准结果：
        //    断言零重入丢更新（24 笔记录一笔不落）、严格满足 BS == REL - RES + UNC、Wilson 95% 区间合法且 Widget 快照同步落盘
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT08Concurrency_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let ledgerURL = tempDir.appendingPathComponent("concurrent_ledger.pbx")
        let widgetSpy = RecordingWidgetBridgeSpy(directoryURL: tempDir)
        let baseDate = Date(timeIntervalSince1970: 1_765_000_000)
        let actor = PolyrhythmPedagogyLedgerActor(
            customStorageFileURL: ledgerURL,
            scheduler: scheduler,
            widgetBridge: widgetSpy,
            seedReferenceDate: baseDate
        )

        let specs = PolyrhythmRatioCurriculumSpec.canonicalCurriculum
        let bets = MetacognitiveConfidenceBet.allCases

        try await withThrowingTaskGroup(of: Void.self) { group in
            for trialIdx in 0..<24 {
                group.addTask {
                    let spec = specs[trialIdx % specs.count]
                    let bet = bets[trialIdx % bets.count]
                    let shouldPass = (trialIdx % 3 != 0)
                    let stream = PolyrhythmPhaseAnalyzer.synthesizeDeterministicTapStream(
                        curriculum: spec,
                        tempoBpm: 88.0,
                        synchronizedBars: 2,
                        mutedGapBars: 2,
                        leftBiasMs: shouldPass ? -2.0 : -35.0,
                        rightBiasMs: shouldPass ? 2.5 : 42.0,
                        jitterAmplitudeMs: shouldPass ? 3.5 : 52.0,
                        gapTempoDriftPercent: shouldPass ? 0.8 : 14.0
                    )
                    let report = PolyrhythmPhaseAnalyzer.analyzeTapSequence(
                        taps: stream,
                        curriculum: spec,
                        nominalTempoBpm: 88.0
                    )
                    let ctx = DojoWidgetSyncContext(rotorRatioBadge: spec.ratioCode, tempoBpm: 88.0)
                    _ = try await actor.commitCalibrationSession(
                        curriculum: spec,
                        confidenceBet: bet,
                        telemetryReport: report,
                        reviewedAt: baseDate.addingTimeInterval(Double(trialIdx) * 3600.0),
                        widgetContext: ctx
                    )
                }
            }
            try await group.waitForAll()
        }

        let (persistedSnap, brier) = await actor.currentSnapshotAndBrierReport()
        XCTAssertEqual(
            brier.totalTrials,
            24,
            "Actor persistence must suffer zero lost updates under 24-way concurrent TaskGroup commits."
        )
        let totalCardReviews = persistedSnap.cards.reduce(0) { $0 + $1.reviewCount }
        XCTAssertEqual(totalCardReviews, 24)

        // 严格代数恒等式校验：BS = REL - RES + UNC
        let reconstructedBS = brier.reliabilityREL - brier.resolutionRES + brier.uncertaintyUNC
        XCTAssertEqual(
            brier.brierScoreBS,
            reconstructedBS,
            accuracy: 1.0e-12,
            "Murphy-Brier decomposition must strictly satisfy BS == REL - RES + UNC."
        )

        for bin in brier.bins {
            XCTAssertEqual(bin.sampleCount, 6)
            XCTAssertGreaterThanOrEqual(bin.wilson95LowerBound, 0.0)
            XCTAssertLessThanOrEqual(bin.wilson95UpperBound, 1.0)
            XCTAssertLessThan(bin.wilson95LowerBound, bin.wilson95UpperBound)
        }

        // 验证磁盘 PBX2 CRC32 二进制文件可由全新 Actor 实例无损解封还原，且小组件共享快照已同步更新
        let reloadedActor = PolyrhythmPedagogyLedgerActor(
            customStorageFileURL: ledgerURL,
            scheduler: scheduler,
            widgetBridge: widgetSpy,
            seedReferenceDate: baseDate
        )
        let reloaded = await reloadedActor.currentSnapshotAndBrierReport()
        XCTAssertEqual(reloaded.brierReport.totalTrials, 24)
        XCTAssertEqual(reloaded.brierReport.brierScoreBS, brier.brierScoreBS, accuracy: 1.0e-12)

        let latestWidgetSnap = try widgetSpy.readLatestSnapshot()
        XCTAssertEqual(latestWidgetSnap.recentBrierCalibrationScore, brier.brierScoreBS, accuracy: 1.0e-6)
        XCTAssertGreaterThan(latestWidgetSnap.averagePhaseCoherenceR, 0.1)
    }
}
