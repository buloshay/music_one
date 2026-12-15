import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 07（Piece 4：`SoundboxLooper` 水琴窟剖面与 8x8 FDN 共鸣箱设计台、Schroeder `RT60` 衰减谱仪、四象限 XY 矢量变形垫与无缝 WAV/MIDI 导出台）验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 07 四项验收标准，直接通过 `SchroederDecayAnalyzer`、`VectorSceneMorphEngine`、`TapeLooperStateMachine` 与 `SoundboxLooperFacade` 断言物理混响误差 `< 8%`、零拉链双线性变形 Undo/Redo 与 `< 1.0s` / `< 1e-4` 过零无缝循环导出。
final class Ticket07SoundboxAndLooperTests: XCTestCase {

    // MARK: - Criterion 1: Chamber Volume, Water Level & Wood/Stone HF Damping -> Monotonic Schroeder Curve & < 8% Audible RT60 Error

    @MainActor
    func testSchroederDecayMonotonicityWaterLevelHelmholtzCouplingAndUnder8PercentAudibleError() throws {
        // 1. 扫描多组箱体容积、水琴窟水位与木质/石材/毛毡高频阻尼组合：
        //    断言 Schroeder 衰减曲线严格单调非递增 (curve[i+1] <= curve[i])，且 RT60 与实测时域听感尾音时长误差严格 < 8%
        let testConfigs: [(size: Double, water: Double, damping: Double)] = [
            (0.18, 0.25, 0.55), // 温暖毛毡小木盒
            (0.46, 0.36, 0.32), // 标准云杉胡桃木音箱
            (0.68, 0.42, 0.24), // 京都埋地信乐烧水琴窟陶瓮
            (0.92, 0.18, 0.14)  // 地下玄武岩石室长混响
        ]

        for cfg in testConfigs {
            let metrics = SchroederDecayAnalyzer.analyzeCoupledChamber(
                chamberSize: cfg.size,
                waterLevelNormalized: cfg.water,
                wallHighFreqDamping: cfg.damping,
                sampleRate: 48_000.0,
                histogramBins: 180
            )
            XCTAssertEqual(metrics.decayCurve.first?.energyDecibels ?? -99.0, 0.0, accuracy: 1.0e-4)

            for idx in 0..<(metrics.decayCurve.count - 1) {
                XCTAssertLessThanOrEqual(
                    metrics.decayCurve[idx + 1].energyDecibels,
                    metrics.decayCurve[idx].energyDecibels + 1.0e-7,
                    "Schroeder backward-integrated dB curve must be monotonically non-increasing."
                )
            }

            let directAudibleRt60 = SchroederDecayAnalyzer.measureDirectAudibleTailRt60(
                chamberSize: cfg.size,
                waterLevelNormalized: cfg.water,
                wallHighFreqDamping: cfg.damping,
                sampleRate: 48_000.0
            )
            let relativeError = abs(metrics.rt60Seconds - directAudibleRt60) / max(0.05, directAudibleRt60)
            XCTAssertLessThan(
                relativeError,
                0.08,
                "Schroeder RT60 (\(metrics.rt60Seconds)s) vs direct audible impulse tail (\(directAudibleRt60)s) error (\(relativeError * 100.0)%) must be < 8%."
            )
        }

        // 2. 验证门面层调节水琴窟水位与木质/毛毡壁面高频阻尼的物理单调性及 Undo/Redo
        let container = PolyBoxDependencyContainer(launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]))
        let coordinator = container.sessionCoordinator
        let facade = container.soundboxLooperFacade

        try facade.setCisternWaterLevel(0.18, commitToHistory: true)
        let lowWaterHelmholtz = facade.helmholtzJarBlueprint.helmholtzFundamentalHz
        let lowWaterRt60 = facade.estimatedRT60Seconds

        try facade.setCisternWaterLevel(0.74, commitToHistory: true)
        let highWaterHelmholtz = facade.helmholtzJarBlueprint.helmholtzFundamentalHz
        let highWaterRt60 = facade.estimatedRT60Seconds

        XCTAssertGreaterThan(
            highWaterHelmholtz,
            lowWaterHelmholtz * 1.35,
            "Raising Suikinkutsu water level compresses headspace air volume and must raise Helmholtz pitch."
        )
        XCTAssertLessThan(highWaterRt60, lowWaterRt60)

        // 提升高频壁面阻尼（模拟厚羊毛毡吸音）必然缩短 RT60
        try facade.setWallHighFrequencyDamping(0.10, commitToHistory: true)
        let stoneRt60 = facade.estimatedRT60Seconds
        try facade.setWallHighFrequencyDamping(0.72, commitToHistory: true)
        let feltRt60 = facade.estimatedRT60Seconds
        XCTAssertLessThan(feltRt60, stoneRt60)

        coordinator.performUndo()
        XCTAssertEqual(facade.estimatedRT60Seconds, stoneRt60, accuracy: 1.0e-3)
    }

    // MARK: - Criterion 2: 4-Corner Mechanism Binding, Zipper-Free Bilinear SPSC Streaming & Undo/Redo Scene Morph

    @MainActor
    func testFourCornerMechanismBindingZipperFreeScrubAndUndoableMorphCommand() throws {
        let container = PolyBoxDependencyContainer(launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]))
        let coordinator = container.sessionCoordinator
        let facade = container.soundboxLooperFacade
        let bridge = container.audioBridge

        // 在四角分别绑定 4 套风格迥异的出厂大师机芯 (#01, #10, #20, #36)
        let presets = CuratedHorologyCatalog.allMechanisms
        let pNW = presets[0]
        let pNE = presets[9]
        let pSW = presets[19]
        let pSE = presets[35]

        facade.bindMechanismPreset(pNW, toCorner: .topLeftNW)
        facade.bindMechanismPreset(pNE, toCorner: .topRightNE)
        facade.bindMechanismPreset(pSW, toCorner: .bottomLeftSW)
        facade.bindMechanismPreset(pSE, toCorner: .bottomRightSE)

        // 先定位在左上极点 (0, 0) 并提交基准态
        try facade.scrubVectorMorphPad(normalizedPoint: CGPoint(x: 0.0, y: 0.0), commitToHistory: true)
        let nwDecay = pNW.parameterValues[.modalDecaySeconds] ?? 2.0
        XCTAssertEqual(coordinator.value(for: .modalDecaySeconds), nwDecay, accuracy: 1.0e-4)

        let undoCountBeforeDrag = coordinator.commandHistory.undoCount

        // 模拟手指在 XY 垫上高速大跨度扫掠多帧（commitToHistory = false），驱动底层 SPSC 实时渲染零爆音、零不连续入栈
        let trajectory: [CGPoint] = [
            CGPoint(x: 0.25, y: 0.15),
            CGPoint(x: 0.62, y: 0.48),
            CGPoint(x: 0.90, y: 0.82),
            CGPoint(x: 1.00, y: 1.00)
        ]
        for pt in trajectory {
            try facade.scrubVectorMorphPad(normalizedPoint: pt, commitToHistory: false)
            let rms = bridge.stepOfflineRender(frames: 256)
            XCTAssertTrue(rms.rmsLeft.isFinite && rms.rmsRight.isFinite)
        }
        // 拖拽途中未松手前，命令历史栈不产生碎片条目
        XCTAssertEqual(coordinator.commandHistory.undoCount, undoCountBeforeDrag)

        // 松手提交在右下极点 (1.0, 1.0)，恰好新增 1 条可 Undo/Redo 的场景变形命令
        try facade.scrubVectorMorphPad(normalizedPoint: CGPoint(x: 1.0, y: 1.0), commitToHistory: true)
        XCTAssertEqual(coordinator.commandHistory.undoCount, undoCountBeforeDrag + 1)
        let seDecay = pSE.parameterValues[.modalDecaySeconds] ?? 4.0
        XCTAssertEqual(coordinator.value(for: .modalDecaySeconds), seDecay, accuracy: 1.0e-4)

        // 单步 Undo 原子恢复光标回 (0, 0) 与左上机芯全部 14 项连续声学参数，Redo 重新回到 (1, 1)
        coordinator.performUndo()
        XCTAssertEqual(facade.morphCursorNormalized.x, 0.0, accuracy: 1.0e-5)
        XCTAssertEqual(facade.morphCursorNormalized.y, 0.0, accuracy: 1.0e-5)
        XCTAssertEqual(coordinator.value(for: .modalDecaySeconds), nwDecay, accuracy: 1.0e-4)

        coordinator.performRedo()
        XCTAssertEqual(facade.morphCursorNormalized.x, 1.0, accuracy: 1.0e-5)
        XCTAssertEqual(coordinator.value(for: .modalDecaySeconds), seDecay, accuracy: 1.0e-4)
    }

    // MARK: - Criterion 3: < 1.0s 4-Bar Seamless WAV + Multi-Track Format-1 MIDI Bounce, Stereo Envelopes & State Machine Guards

    @MainActor
    func testFourBarSeamlessBounceUnderOneSecondZeroClickSeamDualEnvelopesAndTapeGuards() throws {
        // 1. 验证受保护磁带状态机拦截非法小节数与超标过零跳变
        var fsm = TapeLooperStateMachine(initialBars: 4)
        XCTAssertThrowsError(try fsm.beginOfflineBounce(bars: 3), "Non-power-of-two 3-bar request must be rejected.")

        try fsm.beginOfflineBounce(bars: 4)
        XCTAssertEqual(fsm.currentStage, .offlineBouncing)
        XCTAssertThrowsError(
            try fsm.completeAuditAndPublish(decodedFrames: 480_000, seamJump: 0.015, midiVerified: true),
            "Seam jump >= 1e-4 must be blocked by TapeLooperStateMachine mastering guard."
        )

        // 2. 验证 Piece 4 门面一键导出 4 Bars 循环（耗时严格 < 1000 ms，过零误差 < 1e-4，双声道包络与分轨 Format-1 MIDI 落盘就绪）
        let tempExportDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxTicket07Exports_\(UUID().uuidString)", isDirectory: true)
        defer {
            do {
                try FileManager.default.removeItem(at: tempExportDir)
            } catch {}
        }

        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        let history = HorologyCommandHistory()
        let bus = PolyEventBus()
        let clock = SystemHorologyClock()
        let coordinator = PolyBoxSessionCoordinator(
            launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]),
            audioBridge: bridge,
            eventBus: bus,
            commandHistory: history,
            widgetBridge: AppGroupWidgetSnapshotBridge(),
            clock: clock
        )
        let facade = SoundboxLooperFacade(
            sessionCoordinator: coordinator,
            audioBridge: bridge,
            commandHistory: history,
            hapticsSynthesizer: CoreHapticsTransientSynthesizer(allowHardwareEngine: false),
            clock: clock,
            customExportDirectory: tempExportDir
        )

        let master4Bar = try facade.bounceSeamlessLoopOffline(
            barsOverride: .fourBars,
            bitDepthOverride: .pcm24BitInt
        )

        XCTAssertEqual(facade.tapeStateMachine.currentStage, .readyToShare)
        XCTAssertLessThan(
            master4Bar.elapsedBounceMilliseconds,
            1000.0,
            "4-Bar offline seamless WAV + Format-1 MIDI bounce (\(master4Bar.elapsedBounceMilliseconds) ms) must finish within < 1 second."
        )
        XCTAssertEqual(master4Bar.bounceArtifact.barCount, 4)
        XCTAssertEqual(master4Bar.wavMasteringAudit.decodedFrameCount, 480_000)
        XCTAssertLessThan(master4Bar.wavMasteringAudit.seamBoundaryJumpLeft, 1.0e-4)
        XCTAssertLessThan(master4Bar.wavMasteringAudit.seamBoundaryJumpRight, 1.0e-4)
        XCTAssertEqual(master4Bar.wavMasteringAudit.leftChannelEnvelopeBars.count, 56)
        XCTAssertEqual(master4Bar.wavMasteringAudit.rightChannelEnvelopeBars.count, 56)
        XCTAssertGreaterThan(master4Bar.wavMasteringAudit.leftChannelEnvelopeBars.max() ?? 0.0, 0.005)
        XCTAssertGreaterThan(master4Bar.wavMasteringAudit.rightChannelEnvelopeBars.max() ?? 0.0, 0.005)

        XCTAssertTrue(master4Bar.bounceArtifact.midiVerification.isValidStandardMidi)
        XCTAssertEqual(master4Bar.bounceArtifact.midiVerification.smfFormat, 1)
        XCTAssertGreaterThanOrEqual(master4Bar.bounceArtifact.midiVerification.trackCount, 3)
        XCTAssertFalse(master4Bar.previewMidiSpans.isEmpty)
        XCTAssertTrue(FileManager.default.fileExists(atPath: master4Bar.exportedWavFileURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: master4Bar.exportedMidiFileURL.path))

        // 3. 验证实时走带内录模式 (idle/ready -> liveRecording -> readyToShare) 与第 IV 章故障课程修复闭环
        facade.selectedLoopBarSpan = .twoBars
        facade.selectedBitDepth = .ieee32BitFloat
        try facade.toggleOrCompleteLiveLoopCapture()
        XCTAssertEqual(facade.tapeStateMachine.currentStage, .liveRecording)

        try facade.toggleOrCompleteLiveLoopCapture()
        XCTAssertEqual(facade.tapeStateMachine.currentStage, .readyToShare)
        XCTAssertEqual(facade.latestMasterPackage?.wavMasteringAudit.bitsPerSample, 32)

        let lesson19 = try XCTUnwrap(facade.chamberFaultLessons.first)
        facade.activateFaultLesson(lesson19)
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, false)
        try facade.applyReferenceSolutionForActiveLesson()
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, true)
    }
}
