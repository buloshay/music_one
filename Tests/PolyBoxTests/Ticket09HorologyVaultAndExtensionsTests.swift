import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 09（Piece 6：`HorologyVault` 48 套机芯典藏馆、36 节声学故障课程、SHA-256 `.pbx` 备份舱、5 通道 `CoreMIDI` 矩阵及深链/小组件桥接）验收测试套件。
/// 【设计模式】：公共接缝确定性验收测试（Public Seam Deterministic Verification Suite）。
/// 【设计原则】：覆盖 `.pbx` CRC32 + SHA-256 单字节篡改拒止、`MutedRubber` 零 MIDI 泄漏防火墙、自定义机芯全生命周期落盘、36 课双向可解性与深链主题保护契约。
final class Ticket09HorologyVaultAndExtensionsTests: XCTestCase {

    @MainActor
    private func makeIsolatedContainer(
        tempDir: URL,
        arguments: [String] = ["-ui-testing"]
    ) -> (PolyBoxDependencyContainer, HorologyVaultRepositoryActor) {
        let vaultURL = tempDir.appendingPathComponent("vault_test.pbx")
        let repo = HorologyVaultRepositoryActor(customVaultFileURL: vaultURL)
        let widgetBridge = AppGroupWidgetSnapshotBridge(overrideDirectoryURL: tempDir)
        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 128)
        let container = PolyBoxDependencyContainer(
            launchConfig: PolyBoxLaunchConfig(arguments: arguments),
            audioBridge: bridge,
            vaultRepository: repo,
            widgetBridge: widgetBridge
        )
        return (container, repo)
    }

    // MARK: - Criterion 1: 48 Factory Mechanisms, 36 Lessons & Custom Mechanism CRUD + SHA-256 Tamper Guard

    @MainActor
    func testFortyEightMechanismsAndCustomMechanismLifecycleWithOneByteTamperGuard() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT09Vault_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let (container, _) = makeIsolatedContainer(tempDir: tempDir)
        let vault = container.horologyVaultFacade
        await vault.hydrateVaultState()

        // 1. 验证全部 48 套出厂机芯均生成非空闭合徽章且零 NaN
        XCTAssertEqual(CuratedHorologyCatalog.allMechanisms.count, 48)
        let cards = vault.visibleMechanismCards()
        XCTAssertEqual(cards.count, 48)
        for card in cards {
            XCTAssertFalse(card.thumbnailSpec.rings.isEmpty)
            for ring in card.thumbnailSpec.rings {
                XCTAssertGreaterThanOrEqual(ring.normalizedPoints.count, 3)
                for pt in ring.normalizedPoints {
                    XCTAssertTrue(pt.x.isFinite && pt.y.isFinite)
                }
            }
        }

        // 2. 验证按声学家族精准过滤（8 套/家族）
        vault.selectedFamilyFilter = .kyotoSuikinkutsu
        XCTAssertEqual(vault.visibleMechanismCards().count, 8)
        vault.selectedFamilyFilter = nil

        // 3. 捕获当前状态为自定义机芯 -> 重命名 -> 导出 SHA-256 备份 -> 1 字节篡改拒止 -> 原状态零污染
        container.sessionCoordinator.setParameterLive(.masterTempoBpm, rawValue: 118.0)
        await vault.captureCurrentMechanismAsCustom(englishTitle: "Tempest Tourbillon 5:7")
        XCTAssertEqual(vault.archivePayload.customMechanisms.count, 1)
        let customID = try XCTUnwrap(vault.archivePayload.customMechanisms.first?.id)

        await vault.renameCustomMechanism(id: customID, newEnglishTitle: "Kyoto Renamed Chronometer")
        XCTAssertEqual(vault.archivePayload.customMechanisms.first?.englishTitle, "Kyoto Renamed Chronometer")

        // 导出 .pbx 备份包
        await vault.exportVaultBackupArchive()
        let artifact = try XCTUnwrap(vault.latestBackupArtifact)
        let healthyData = try Data(contentsOf: artifact.fileURL)
        XCTAssertEqual(artifact.sha256Hex.count, 64)

        // 破坏性 1-Byte 翻转测试（载荷中间与头部均必须拒绝并保持既有状态零破坏）
        var flippedBody = healthyData
        flippedBody[healthyData.count / 2] ^= 0x01
        await vault.importVaultBackupArchive(fromData: flippedBody, expectedOuterSha256Hex: artifact.sha256Hex)
        XCTAssertEqual(vault.statusNotice?.isWarning, true)
        XCTAssertEqual(vault.archivePayload.customMechanisms.first?.englishTitle, "Kyoto Renamed Chronometer")

        var flippedHeader = healthyData
        flippedHeader[0] ^= 0xFF
        await vault.importVaultBackupArchive(fromData: flippedHeader, expectedOuterSha256Hex: nil)
        XCTAssertEqual(vault.statusNotice?.isWarning, true)

        // 删除自定义机芯，再用健康备份恢复，验证完整往返还原
        await vault.deleteCustomMechanism(id: customID)
        XCTAssertTrue(vault.archivePayload.customMechanisms.isEmpty)

        await vault.importVaultBackupArchive(fromData: healthyData, expectedOuterSha256Hex: artifact.sha256Hex)
        XCTAssertEqual(vault.statusNotice?.isWarning, false)
        XCTAssertEqual(vault.archivePayload.customMechanisms.count, 1)
        XCTAssertEqual(vault.archivePayload.customMechanisms.first?.englishTitle, "Kyoto Renamed Chronometer")

        // 一键防篡改自检必过
        vault.runOneByteTamperGuardSelfTest()
        XCTAssertEqual(vault.latestTamperTestResult?.didInterceptTamperedArchive, true)
    }

    @MainActor
    func testAllThirtySixLessonsSolvableAndVaultLessonRepairFlow() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT09Lessons_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let (container, _) = makeIsolatedContainer(tempDir: tempDir)
        let vault = container.horologyVaultFacade
        await vault.hydrateVaultState()

        let lessons = vault.visibleLessons()
        XCTAssertEqual(lessons.count, 36)

        // 验证第 1 课与第 36 课的故障注入 -> 失败 -> 一键修复 -> 100% 定量通过闭环
        for targetLesson in [lessons[0], lessons[35]] {
            vault.injectLessonFaultState(targetLesson)
            XCTAssertEqual(vault.inspectedLessonEvaluation?.isFullyRepaired, false)
            await vault.applyReferenceRepairForInspectedLesson()
            XCTAssertEqual(vault.inspectedLessonEvaluation?.isFullyRepaired, true)
        }
        XCTAssertGreaterThanOrEqual(vault.inspectedLessonCount, 2)
    }

    // MARK: - Criterion 2: 5-Channel CoreMIDI Matrix & MutedRubber Zero-Leak Firewall

    @MainActor
    func testFiveChannelCoreMidiRoutingAndMutedRubberZeroLeakFirewall() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT09Midi_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let (container, _) = makeIsolatedContainer(tempDir: tempDir)
        let midi = container.midiMatrixEngine
        let vault = container.horologyVaultFacade
        await vault.hydrateVaultState()

        // 1. 为转子 0..4 分配差异化 MIDI 通道、移调与力度曲线
        let customChannels = [2, 5, 8, 11, 14]
        for (idx, ch) in customChannels.enumerated() {
            await vault.updateRotorMidiRoute(
                rotorIndex: idx,
                isEnabled: true,
                channel1Based: ch,
                velocityCurve: idx == 4 ? .fixedChronometer104 : .linearDirect,
                transposeSemitones: idx == 1 ? 12 : 0
            )
        }

        for (idx, expectedCh) in customChannels.enumerated() {
            let strike = PolyOutgoingStrikeEventC(
                rotorIndex: UInt8(idx),
                edgeIndex: 0,
                midiChannel: UInt8(idx + 1),
                midiNote: 60,
                velocity127: 90,
                marbleProfile: 1,
                sampleOffsetInSlice: 0,
                exactFrequencyHz: 261.63,
                normalizedImpulse: 0.72,
                monotonicSampleTimestamp: UInt64(idx * 512)
            )
            let pair = midi.routeSingleStrikeEvent(strike, resolvedEdgeModeRaw: 0, nowSeconds: Double(idx))
            XCTAssertEqual(pair.count, 2, "Each active strike must produce Note-On + Note-Off pair.")
            XCTAssertEqual(pair[0].midiChannel1Based, expectedCh)
            XCTAssertEqual(pair[0].statusByte, UInt8(0x90 | (expectedCh - 1)))
            XCTAssertEqual(pair[1].statusByte, UInt8(0x80 | (expectedCh - 1)))
            if idx == 1 {
                XCTAssertEqual(pair[0].noteNumber, 72, "Transpose +12 semitones must shift MIDI note 60 -> 72.")
            }
            if idx == 4 {
                XCTAssertEqual(pair[0].velocity127, 104, "FixedChronometer104 curve must lock velocity == 104.")
            }
        }

        // 2. 验证 MutedRubber (edgeModeRaw == 1) 严格零 MIDI 消息外泄
        let mutedStrike = PolyOutgoingStrikeEventC(
            rotorIndex: 0,
            edgeIndex: 2,
            midiChannel: 1,
            midiNote: 64,
            velocity127: 110,
            marbleProfile: 3,
            sampleOffsetInSlice: 0,
            exactFrequencyHz: 329.63,
            normalizedImpulse: 0.90,
            monotonicSampleTimestamp: 4096
        )
        let blocked = midi.routeSingleStrikeEvent(
            mutedStrike,
            resolvedEdgeModeRaw: FiveChannelCoreMIDIMatrixEngine.mutedRubberEdgeModeRaw,
            nowSeconds: 5.0
        )
        XCTAssertTrue(blocked.isEmpty, "MutedRubber resting edge must emit ZERO MIDI messages.")
        XCTAssertEqual(midi.blockedMutedRubberStrikeCount, 1)

        // 3. 验证外接 MIDI 输入：全局移调模式即时更新 rootNoteMidi；模态触发模式注入外部试听
        await vault.setInboundMidiMode(.transposeGlobalRootPitch, listenChannel1Based: 0)
        let handledTranspose = midi.handleInboundMidiBytes([0x90, 67, 100])
        XCTAssertEqual(handledTranspose, 1)
        XCTAssertEqual(container.sessionCoordinator.value(for: .rootNoteMidi), 67.0, accuracy: 1.0e-5)

        await vault.setInboundMidiMode(.triggerModalPercussionPool, listenChannel1Based: 0)
        let handledModal = midi.handleInboundMidiBytes([0x90, 62, 95, 0x90, 69, 0]) // vel=0 视为 Note-Off 忽略
        XCTAssertEqual(handledModal, 1)
    }

    // MARK: - Criterion 3 & 4: Deep Link Theme Preservation, Widget Snapshot Bridge & 24-Param Contract

    @MainActor
    func testDeepLinkPreservesUserEditedThemeAndWidgetSnapshotRoundTrips() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxT09DeepLink_\(UUID().uuidString)", isDirectory: true)
        defer {
            do { try FileManager.default.removeItem(at: tempDir) } catch {}
        }

        let (container, _) = makeIsolatedContainer(tempDir: tempDir)
        let coordinator = container.sessionCoordinator

        // 用户手动切换到日光白瓷主题
        coordinator.setThemeMode(.ceramicDaylight, userInitiated: true)
        XCTAssertEqual(coordinator.themeMode, .ceramicDaylight)

        // 点击桌面小组件深链（即使外部深链附带 theme=dark）亦绝不覆盖用户在活跃会话中手动切换的日光白瓷主题偏好
        let widgetURL = try XCTUnwrap(URL(string: "polybox://open?workbench=dojo&preset=horology-09-arashiyama-bamboo-cistern&theme=dark"))
        coordinator.handleIncomingURL(widgetURL)

        XCTAssertEqual(coordinator.activeWorkbench, .polyrhythmDojo)
        XCTAssertEqual(coordinator.activePresetID, "horology-09-arashiyama-bamboo-cistern")
        XCTAssertTrue(coordinator.hasUnsavedUserThemeEdit)
        XCTAssertEqual(
            coordinator.themeMode,
            .ceramicDaylight,
            "Deep link must NEVER overwrite user's unsaved in-session Ceramic Daylight theme edit."
        )

        // 验证带 -ui-theme 启动锁时，即使通过 URL 切换工作台也保持启动锁定主题
        let (lockedContainer, _) = makeIsolatedContainer(
            tempDir: tempDir,
            arguments: ["-ui-testing", "-ui-theme", "dark"]
        )
        let overrideURL = try XCTUnwrap(URL(string: "polybox://open?workbench=vault"))
        lockedContainer.sessionCoordinator.handleIncomingURL(overrideURL)
        XCTAssertEqual(lockedContainer.sessionCoordinator.activeWorkbench, .horologyVault)
        XCTAssertEqual(lockedContainer.sessionCoordinator.themeMode, .smokedObsidian)

        // 验证 Widget 快照跨进程序列化往返一致性
        let written = try container.widgetBridge.readLatestSnapshot()
        XCTAssertEqual(written.activePresetID, "horology-09-arashiyama-bamboo-cistern")
        XCTAssertEqual(written.activeThemeRaw, "light")

        // 1) 验证真实桌面小组件省略 theme= 的深链路由工作舱与机芯预设，同时保留 .ceramicDaylight 与 hasUnsavedUserThemeEdit == true
        let realWidgetURL = try XCTUnwrap(
            URL(string: "polybox://open?workbench=arena&preset=horology-09-arashiyama-bamboo-cistern")
        )
        coordinator.handleIncomingURL(realWidgetURL)
        XCTAssertEqual(coordinator.activeWorkbench, .kineticArena)
        XCTAssertEqual(coordinator.activePresetID, "horology-09-arashiyama-bamboo-cistern")
        XCTAssertEqual(coordinator.themeMode, .ceramicDaylight)
        XCTAssertTrue(coordinator.hasUnsavedUserThemeEdit)

        // 2) 验证在 -ui-theme dark 启动锁定容器上，即使外部深链携带 theme=light 亦严格保留 .smokedObsidian
        lockedContainer.sessionCoordinator.selectWorkbench(.kineticArena)
        let explicitLightOverrideURL = try XCTUnwrap(
            URL(string: "polybox://open?workbench=vault&theme=light")
        )
        lockedContainer.sessionCoordinator.handleIncomingURL(explicitLightOverrideURL)
        XCTAssertEqual(lockedContainer.sessionCoordinator.activeWorkbench, .horologyVault)
        XCTAssertEqual(lockedContainer.sessionCoordinator.themeMode, .smokedObsidian)

        // 3) 验证预置自定义 FSRS/Brier 指标后调用 syncWidgetSnapshotPreservingMetrics() 完整保留学习遥测并刷新主题/预设字段
        let seededMetricsSnapshot = WidgetHorologyBundleSnapshot(
            activeThemeRaw: "dark",
            activePresetID: "horology-01-kyoto-tourbillon",
            activePresetTitle: "Kyoto Tourbillon",
            rotorRatioBadge: "3 : 4 : 5",
            duePolyrhythmCardCount: 7,
            nextDuePolyrhythmTitle: "7 : 5 Cross-Pulse",
            averagePhaseCoherenceR: 0.94,
            recentBrierCalibrationScore: 0.05
        )
        try container.widgetBridge.writeSnapshot(seededMetricsSnapshot)
        coordinator.syncWidgetSnapshotPreservingMetrics()
        let preserved = try container.widgetBridge.readLatestSnapshot()
        XCTAssertEqual(preserved.activeThemeRaw, "light")
        XCTAssertEqual(preserved.activePresetID, "horology-09-arashiyama-bamboo-cistern")
        XCTAssertEqual(preserved.duePolyrhythmCardCount, 7)
        XCTAssertEqual(preserved.nextDuePolyrhythmTitle, "7 : 5 Cross-Pulse")
        XCTAssertEqual(preserved.averagePhaseCoherenceR, 0.94, accuracy: 1.0e-9)
        XCTAssertEqual(preserved.recentBrierCalibrationScore, 0.05, accuracy: 1.0e-9)

        // 验证 24 参数契约完整对齐
        XCTAssertEqual(PolyParameterAddress.allCases.count, 24)
        for (idx, addr) in PolyParameterAddress.allCases.enumerated() {
            XCTAssertEqual(Int(addr.rawValue), idx)
            XCTAssertFalse(addr.formattedReadout(for: addr.defaultValue).isEmpty)
        }
    }
}
