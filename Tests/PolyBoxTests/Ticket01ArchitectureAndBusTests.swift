import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：提供单元测试专用的可编程确定性虚拟时钟，支持精确秒级推进以验证命令合并窗口与 FSRS 间隔演化。
/// 【设计模式】：测试替身模式（Deterministic Fake Clock）。
/// 【设计原则】：遵循里氏替换原则（LSP），完全实现 `HorologyClockProtocol` 且无真实线程 sleep 等待。
final class DeterministicTestClock: HorologyClockProtocol, @unchecked Sendable {
    private var currentEpoch: TimeInterval
    private var currentUptime: Double

    init(initialEpoch: TimeInterval = 1_765_500_000.0, initialUptime: Double = 100.0) {
        self.currentEpoch = initialEpoch
        self.currentUptime = initialUptime
    }

    func advance(bySeconds delta: Double) {
        currentEpoch += delta
        currentUptime += delta
    }

    func nowDate() -> Date {
        Date(timeIntervalSince1970: currentEpoch)
    }

    func monotonicSeconds() -> Double {
        currentUptime
    }
}

/// 【职责说明】：Ticket 01 核心架构、C++17 无锁跨线程总线、11 种微音律量化、6 大 GoF 模式与双主题 WCAG AA 对比度全覆盖测试套件。
/// 【设计模式】：行为导向公共接缝测试（Public Seam Behavioral Verification Suite）。
/// 【设计原则】：遵循可证伪行为断言原则，直接穿透 C++ 桥接层、状态机、命令历史栈与色彩学公式验证真实契约。
final class Ticket01ArchitectureAndBusTests: XCTestCase {

    func testLockFreeSpscRingCapacityFifoAndTripleSlotTearFreeInvariants() {
        let adapter = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 256)
        XCTAssertEqual(adapter.usableCommandCapacity, 1023, "SPSC ring capacity<1024> must expose exactly 1023 usable slots.")
        XCTAssertTrue(
            adapter.verifyLockFreeInvariants(iterations: 12_000),
            "C++17 SPSC saturation guard, FIFO ordering, and 12,000-step TripleFrameSnapshotBus tear-free check must pass."
        )
    }

    func testSpscQueueSaturationThrowsTypedErrorAndDrainsOnOfflineRender() throws {
        let adapter = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 128)
        adapter.resetState()

        for step in 0..<1023 {
            let tempo = 60.0 + Double(step % 80)
            try adapter.pushParameter(.masterTempoBpm, value: tempo)
        }
        XCTAssertEqual(adapter.pendingCommandsCount, 1023)

        XCTAssertThrowsError(try adapter.pushParameter(.masterTempoBpm, value: 128.0)) { err in
            XCTAssertEqual(err as? PolyBoxError, .commandQueueSaturated(capacity: 1023))
        }

        _ = adapter.stepOfflineRender(frames: 128)
        XCTAssertEqual(adapter.pendingCommandsCount, 0, "Audio thread offline render must drain all 1023 queued SPSC commands.")
    }

    func testElevenMicrotonalTemperamentsAndExactJustFifthAndBohlenPierceTritave() {
        // 1. 验证 5-Limit 纯律下 C4 (MIDI 60) 到第 4 音级纯五度 G4 频率比严格等于 3/2 = 1.500000
        let fiveJust = NativeBridgedTemperamentStrategy(descriptor: .fiveLimitJust)
        let rootC4 = fiveJust.quantizePitch(degreeIndex: 0, periodShift: 0, rootMidi: 60, referenceA4Hz: 440.0)
        let fifthG4 = fiveJust.quantizePitch(degreeIndex: 4, periodShift: 0, rootMidi: 60, referenceA4Hz: 440.0)
        let measuredFifthRatio = fifthG4.frequencyHz / rootC4.frequencyHz
        XCTAssertEqual(measuredFifthRatio, 1.500000, accuracy: 1.0e-6)

        // 2. 验证 Bohlen-Pierce 奇异律的周期倍频严格等于 3:1（Tritave）而非 2:1 八度
        let bpStrategy = NativeBridgedTemperamentStrategy(descriptor: .bohlenPierceTritave)
        let bpBase = bpStrategy.quantizePitch(degreeIndex: 0, periodShift: 0, rootMidi: 60, referenceA4Hz: 440.0)
        let bpPeriodUp = bpStrategy.quantizePitch(degreeIndex: 0, periodShift: 1, rootMidi: 60, referenceA4Hz: 440.0)
        XCTAssertEqual(bpPeriodUp.frequencyHz / bpBase.frequencyHz, 3.000000, accuracy: 1.0e-5)

        // 3. 验证全部 11 种律制在正负跨周期音级下均返回有限正频率且无越界
        for descriptor in MicrotonalTemperamentDescriptor.allCases {
            let strategy = NativeBridgedTemperamentStrategy(descriptor: descriptor)
            for degree in -14...21 {
                let res = strategy.quantizePitch(degreeIndex: degree, periodShift: 0, rootMidi: 60, referenceA4Hz: 440.0)
                XCTAssertTrue(res.frequencyHz.isFinite && res.frequencyHz >= 24.0 && res.frequencyHz <= 12_500.0)
                XCTAssertGreaterThanOrEqual(res.nearestMidi, 12)
                XCTAssertLessThanOrEqual(res.nearestMidi, 127)
            }
        }

        // 4. 验证 Plomp-Levelt 拍频粗糙度核：同频零拍频 == 0，小二度近频产生显著粗糙度峰值
        let unisonRoughness = PolyComputePairRoughnessC(440.0, 1.0, 440.0, 1.0)
        let semitoneRoughness = PolyComputePairRoughnessC(440.0, 1.0, 466.16, 1.0)
        XCTAssertEqual(unisonRoughness, 0.0, accuracy: 1.0e-6)
        XCTAssertGreaterThan(semitoneRoughness, 0.12)
    }

    @MainActor
    func testCommandHistory64StepUndoRedoCoalescingAndAtomicCompositeRollback() throws {
        let history = HorologyCommandHistory(maxDepth: 96, coalescingWindowSeconds: 0.35)
        var simulatedTempo: Double = 96.0

        // 1. 验证时间窗内同一旋钮连续微调合并为单步 Undo，且回退直达最初起点 96.0
        for step in 1...10 {
            let prev = simulatedTempo
            let next = 96.0 + Double(step)
            let cmd = ValueSnapshotCommand<Double>(
                actionTitle: "Set Master Tempo",
                coalescingKey: "knob.tempo",
                timestampSeconds: 100.0 + Double(step) * 0.02,
                previousValue: prev,
                targetValue: next
            ) { val in
                simulatedTempo = val
            }
            try history.execute(cmd)
        }
        XCTAssertEqual(history.undoCount, 1, "Rapid knob drag within 0.35s window must coalesce into 1 undo step.")
        XCTAssertEqual(simulatedTempo, 106.0, accuracy: 1.0e-9)

        _ = try history.undoLast()
        XCTAssertEqual(simulatedTempo, 96.0, accuracy: 1.0e-9)
        _ = try history.redoNext()
        XCTAssertEqual(simulatedTempo, 106.0, accuracy: 1.0e-9)

        // 2. 验证超过 64 步独立离散编辑可完整逐级可逆回退
        history.clearAll()
        var rotorSides = 3
        for idx in 0..<70 {
            let prev = rotorSides
            let next = 3 + (idx % 6) + 1
            let cmd = ValueSnapshotCommand<Int>(
                actionTitle: "Step \(idx)",
                coalescingKey: nil,
                timestampSeconds: 200.0 + Double(idx),
                previousValue: prev,
                targetValue: next
            ) { val in
                rotorSides = val
            }
            try history.execute(cmd)
        }
        XCTAssertEqual(history.undoCount, 70)
        for _ in 0..<70 {
            _ = try history.undoLast()
        }
        XCTAssertEqual(rotorSides, 3)
        XCTAssertThrowsError(try history.undoLast()) { err in
            XCTAssertEqual(err as? PolyBoxError, .commandHistoryEmpty(direction: .undo))
        }

        // 3. 验证复合宏命令中途抛错时自动逆序原子回滚已执行的前置子命令
        var partA = 10
        let child1 = ValueSnapshotCommand<Int>(
            actionTitle: "Mutate A",
            timestampSeconds: 500.0,
            previousValue: 10,
            targetValue: 42
        ) { val in partA = val }

        let failingChild = ValueSnapshotCommand<Int>(
            actionTitle: "Failing Step",
            timestampSeconds: 500.0,
            previousValue: 0,
            targetValue: 1
        ) { _ in
            throw PolyBoxError.degeneratePolygonGeometry(vertexCount: 2, minimumRequired: 3)
        }

        let macro = CompositeHorologyCommand(
            actionTitle: "Atomic Macro",
            timestampSeconds: 500.0,
            children: [child1, failingChild]
        )
        XCTAssertThrowsError(try history.execute(macro))
        XCTAssertEqual(partA, 10, "Failed composite macro must atomically roll back earlier child mutations.")
    }

    func testPolyrhythmDojoGuardedStateMachineRejectsPrematureJumps() throws {
        var machine = HorologyStateMachines.makePolyrhythmDrillMachine()
        XCTAssertEqual(machine.currentStage, .preview)

        var ctx = PolyrhythmDrillGuardContext()
        // 禁止从 Preview 直接跳入 Calibrated
        XCTAssertThrowsError(try machine.transition(to: .calibrated, context: ctx))

        try machine.transition(to: .synchronize, context: ctx)
        // 跟拍不足 6 次时禁止进入 GapAudiation
        ctx.synchronizedTapCount = 4
        XCTAssertThrowsError(try machine.transition(to: .gapAudiation, context: ctx))

        ctx.synchronizedTapCount = 8
        try machine.transition(to: .gapAudiation, context: ctx)

        // 静音盲敲不足 2 小节时禁止进入 PhaseAudit
        ctx.completedGapBars = 1
        XCTAssertThrowsError(try machine.transition(to: .phaseAudit, context: ctx))

        ctx.completedGapBars = 2
        try machine.transition(to: .phaseAudit, context: ctx)

        // 未选择元认知把握度投注前禁止进入 Calibrated
        ctx.hasComputedPhaseReport = true
        ctx.selectedConfidenceBet = nil
        XCTAssertThrowsError(try machine.transition(to: .calibrated, context: ctx))

        ctx.selectedConfidenceBet = 0.75
        try machine.transition(to: .calibrated, context: ctx)
        XCTAssertEqual(machine.currentStage, .calibrated)
        XCTAssertEqual(machine.transitionTrail.count, 5)
    }

    func testDualThemeWcagAAContrastAuditIncludingTranslucentOverlays() {
        let darkViolations = PolyThemePalette.smokedObsidian.auditReadableContrast(minimumRatio: 4.5)
        XCTAssertTrue(
            darkViolations.isEmpty,
            "Smoked Obsidian must have 0 WCAG AA (<4.5:1) violations, found: \(darkViolations)"
        )

        let lightViolations = PolyThemePalette.ceramicDaylight.auditReadableContrast(minimumRatio: 4.5)
        XCTAssertTrue(
            lightViolations.isEmpty,
            "Ceramic Daylight must have 0 WCAG AA (<4.5:1) violations, found: \(lightViolations)"
        )
    }

    func testActorEventBusPubSubAndWidgetSnapshotAtomicRoundTrip() async throws {
        let bus = PolyEventBus(maxHistoryCapacity: 32)
        let counterBox = LockIsolatedCounter()

        let token = await bus.subscribe(label: "TestListener") { evt in
            if case .activeWorkbenchChanged = evt {
                counterBox.increment()
            }
        }
        await bus.publish(.activeWorkbenchChanged(workbenchSlug: "luthiery"))
        await bus.publish(.activeWorkbenchChanged(workbenchSlug: "microtonal"))
        XCTAssertEqual(counterBox.value, 2)

        let removed = await bus.unsubscribe(token)
        XCTAssertTrue(removed)
        await bus.publish(.activeWorkbenchChanged(workbenchSlug: "dojo"))
        XCTAssertEqual(counterBox.value, 2, "Unsubscribed listener must receive no further events.")

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxWidgetBridgeTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let bridge = AppGroupWidgetSnapshotBridge(overrideDirectoryURL: tempDir)
        let seeded = WidgetHorologyBundleSnapshot(
            activeThemeRaw: "light",
            activePresetID: "horology-12-gamelan-planetary",
            activePresetTitle: "Balinese Planetary 5:7",
            rotorRatioBadge: "5 : 7 : 4",
            temperamentBadge: "Slendro",
            tempoBpm: 108.0,
            luthieryMaterialBadge: "Temple Bronze Plate",
            duePolyrhythmCardCount: 5,
            nextDuePolyrhythmTitle: "7 : 4 Cross-Pulse",
            averagePhaseCoherenceR: 0.91,
            recentBrierCalibrationScore: 0.07
        )
        try bridge.writeSnapshot(seeded)
        let loaded = try bridge.readLatestSnapshot()
        XCTAssertEqual(loaded.activePresetTitle, "Balinese Planetary 5:7")
        XCTAssertEqual(loaded.rotorRatioBadge, "5 : 7 : 4")
        XCTAssertEqual(loaded.duePolyrhythmCardCount, 5)
    }

    @MainActor
    func testLaunchConfigLocksThemeAgainstBackgroundHydrationAndRoutesDeepLinks() {
        let cfg = PolyBoxLaunchConfig(arguments: ["PolyBoxHost", "-ui-theme", "light", "-ui-screen", "luthiery"])
        XCTAssertEqual(cfg.lockedThemeOverride, .ceramicDaylight)
        XCTAssertEqual(cfg.initialWorkbenchOverride, .modalLuthiery)

        let container = PolyBoxDependencyContainer(launchConfig: cfg)
        // 模拟后台非用户触发的持久化回写：必须被 -ui-theme 启动锁拦截
        container.sessionCoordinator.setThemeMode(.smokedObsidian, userInitiated: false)
        XCTAssertEqual(container.sessionCoordinator.themeMode, .ceramicDaylight)

        // 用户显式点击主题按钮则允许正常切换
        container.sessionCoordinator.setThemeMode(.smokedObsidian, userInitiated: true)
        XCTAssertEqual(container.sessionCoordinator.themeMode, .smokedObsidian)

        if let deepURL = URL(string: "polybox://open?workbench=dojo&theme=light") {
            container.sessionCoordinator.handleIncomingURL(deepURL)
            XCTAssertEqual(container.sessionCoordinator.activeWorkbench, .polyrhythmDojo)
            XCTAssertEqual(container.sessionCoordinator.themeMode, .smokedObsidian)
            XCTAssertTrue(container.sessionCoordinator.hasUnsavedUserThemeEdit)
        }

        // 无启动锁且无会话内未保存主题编辑的全新容器：显式携带 theme=light 的深链正常切换为日光白瓷且保持 hasUnsavedUserThemeEdit == false
        let unlockedContainer = PolyBoxDependencyContainer(
            launchConfig: PolyBoxLaunchConfig(arguments: ["PolyBoxHost"])
        )
        XCTAssertEqual(unlockedContainer.sessionCoordinator.themeMode, .smokedObsidian)
        XCTAssertFalse(unlockedContainer.sessionCoordinator.hasUnsavedUserThemeEdit)
        unlockedContainer.sessionCoordinator.handleIncomingURL(
            URL(string: "polybox://open?workbench=dojo&theme=light")!
        )
        XCTAssertEqual(unlockedContainer.sessionCoordinator.activeWorkbench, .polyrhythmDojo)
        XCTAssertEqual(unlockedContainer.sessionCoordinator.themeMode, .ceramicDaylight)
        XCTAssertFalse(unlockedContainer.sessionCoordinator.hasUnsavedUserThemeEdit)

        // 带 -ui-theme dark 启动锁且无用户手动编辑的全新容器：携带 theme=light 的深链仅切换工作舱并保持暗房黑曜石主题
        let darkLockedContainer = PolyBoxDependencyContainer(
            launchConfig: PolyBoxLaunchConfig(arguments: ["PolyBoxHost", "-ui-theme", "dark"])
        )
        XCTAssertFalse(darkLockedContainer.sessionCoordinator.hasUnsavedUserThemeEdit)
        darkLockedContainer.sessionCoordinator.handleIncomingURL(
            URL(string: "polybox://open?workbench=vault&theme=light")!
        )
        XCTAssertEqual(darkLockedContainer.sessionCoordinator.activeWorkbench, .horologyVault)
        XCTAssertEqual(darkLockedContainer.sessionCoordinator.themeMode, .smokedObsidian)
    }

    func testPbx2BinaryEnvelopeCrc32TamperRejectionAndSha256Determinism() throws {
        let sample = WidgetHorologyBundleSnapshot(
            generatedAt: Date(timeIntervalSince1970: 1_765_500_000.0),
            activeThemeRaw: "dark",
            activePresetID: "horology-01-kyoto-tourbillon",
            activePresetTitle: "Kyoto Tourbillon",
            rotorRatioBadge: "3 : 4 : 5"
        )
        let envelopeA = try AtomicChecksumCodec.sealBinaryEnvelope(sample, artifactName: "KyotoTourbillon.pbx")
        let envelopeB = try AtomicChecksumCodec.sealBinaryEnvelope(sample, artifactName: "KyotoTourbillon.pbx")
        XCTAssertEqual(
            AtomicChecksumCodec.computeSHA256Hex(envelopeA),
            AtomicChecksumCodec.computeSHA256Hex(envelopeB),
            "Sorted-key PBX2 binary sealing must produce bit-identical SHA-256 digests."
        )

        let restored = try AtomicChecksumCodec.unsealBinaryEnvelope(
            envelopeA,
            as: WidgetHorologyBundleSnapshot.self,
            artifactName: "KyotoTourbillon.pbx"
        )
        XCTAssertEqual(restored, sample)

        var tampered = envelopeA
        tampered[12] ^= 0x01
        XCTAssertThrowsError(
            try AtomicChecksumCodec.unsealBinaryEnvelope(
                tampered,
                as: WidgetHorologyBundleSnapshot.self,
                artifactName: "KyotoTourbillon.pbx"
            )
        ) { err in
            if case .integrityChecksumMismatch = (err as? PolyBoxError) {
                return
            }
            XCTFail("Single-byte flip must throw PolyBoxError.integrityChecksumMismatch, got: \(err)")
        }
    }
}

private final class LockIsolatedCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count: Int = 0

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }

    func increment() {
        lock.lock()
        count += 1
        lock.unlock()
    }
}
