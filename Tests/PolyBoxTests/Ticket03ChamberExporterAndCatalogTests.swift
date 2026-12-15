import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 03 水琴窟 Minnaert 气泡向上频率啁啾、8x8 正交 FDN 共鸣箱、小节过零无缝 WAV/Format-1 MIDI 导出器、零 ARC 音频桥 `< 512 KB` 内存边界与 48 机芯 / 36 交互课程验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 03 的四项验收标准，拒绝私有状态打桩，全部通过 C++17 音频桥与 Swift 6 领域服务做端到端数学与二进制断言。
final class Ticket03ChamberExporterAndCatalogTests: XCTestCase {

    // MARK: - Criterion 1: Suikinkutsu Upward Frequency Chirp & 8x8 FDN Unitary Bounded Stability

    func testSuikinkutsuSingleBubbleMonotonicUpwardChirpAndFdnBoundedStability() {
        // 1. 验证不同水滴气泡半径（小水滴 1.85mm、中水滴 2.85mm、大水滴 4.20mm）在 44.1 / 48 / 96kHz 下均呈现严格单调向上 STFT 啁啾
        for sampleRate in [44_100.0, 48_000.0, 96_000.0] {
            for radiusMm in [1.85, 2.85, 4.20] {
                let telemetry = SuikinkutsuAcousticsInspector.inspectSingleBubble(
                    bubbleRadiusMm: radiusMm,
                    jarCavitySize: 0.58,
                    sampleRate: sampleRate
                )
                XCTAssertTrue(
                    telemetry.isStrictlyMonotonicUpwardChirp,
                    "Bubble (R=\(radiusMm)mm @ \(sampleRate)Hz) must exhibit strictly monotonic upward frequency chirp across early/mid/late STFT windows."
                )
                XCTAssertLessThan(telemetry.earlyCentroidHz, telemetry.midCentroidHz)
                XCTAssertLessThan(telemetry.midCentroidHz, telemetry.lateCentroidHz)
                XCTAssertEqual(telemetry.jarHelmholtzModeFrequenciesHz.count, 3)
            }
        }

        // 验证 Minnaert 反比定律：气泡半径越小，起始共振基频越高
        let smallBubble = SuikinkutsuAcousticsInspector.inspectSingleBubble(bubbleRadiusMm: 1.80)
        let largeBubble = SuikinkutsuAcousticsInspector.inspectSingleBubble(bubbleRadiusMm: 4.10)
        XCTAssertGreaterThan(smallBubble.initialMinnaertFrequencyHz, largeBubble.initialMinnaertFrequencyHz * 2.0)

        // 2. 验证馈入 8x8 Hadamard FDN 共鸣箱在极端反馈与干湿混合比下能量有界（软限幅后 <= 1.0）且零 NaN/Inf
        for chamberSize in [0.05, 0.52, 1.00] {
            for wetMix in [0.0, 0.5, 1.0] {
                let stability = SuikinkutsuAcousticsInspector.verifyBubbleToFdnBoundedStability(
                    sampleRate: 48_000.0,
                    bubbleRadiusMm: 2.65,
                    chamberSize: chamberSize,
                    wetMix: wetMix,
                    frames: 72_000
                )
                XCTAssertTrue(stability.isAllFinite, "8x8 Hadamard FDN output must contain zero NaN or Inf samples.")
                XCTAssertLessThanOrEqual(
                    stability.peakAmplitude,
                    1.00001,
                    "Soft-clipped Suikinkutsu -> 8x8 FDN chain must remain strictly <= 1.0 at size=\(chamberSize), wet=\(wetMix)."
                )
            }
        }
    }

    func testSchroederBackwardIntegrationMonotonicityAndVectorMorphBilinearContinuity() {
        // 验证小怀表铜壳（0.12）相对深埋石窟（0.92）拥有更短的 RT60 与更高的早期明晰度 C80
        let smallCaseMetrics = SchroederDecayAnalyzer.analyzeChamber(chamberSize: 0.12, sampleRate: 48_000.0)
        let largeCisternMetrics = SchroederDecayAnalyzer.analyzeChamber(chamberSize: 0.92, sampleRate: 48_000.0)

        XCTAssertLessThan(smallCaseMetrics.rt60Seconds, largeCisternMetrics.rt60Seconds)
        XCTAssertGreaterThan(smallCaseMetrics.clarityC80Decibels, largeCisternMetrics.clarityC80Decibels)
        XCTAssertEqual(smallCaseMetrics.decayCurve.first?.energyDecibels ?? -99.0, 0.0, accuracy: 1.0e-4)

        // 验证 XY 四象限矢量变形垫在四角精确还原锚点值，中心点严格等于四角算术平均
        let morph = VectorSceneMorphEngine()
        let atNW = morph.evaluateBilinearParameters(at: CGPoint(x: 0.0, y: 0.0))
        let atSE = morph.evaluateBilinearParameters(at: CGPoint(x: 1.0, y: 1.0))
        let atCenter = morph.evaluateBilinearParameters(at: CGPoint(x: 0.5, y: 0.5))

        XCTAssertEqual(atNW[.suikinkutsuBubbleMix] ?? -1.0, 0.00, accuracy: 1.0e-6)
        XCTAssertEqual(atSE[.soundboxFDNSize] ?? -1.0, 0.94, accuracy: 1.0e-6)

        let expectedCenterSize = (0.14 + 0.66 + 0.38 + 0.94) * 0.25
        XCTAssertEqual(atCenter[.soundboxFDNSize] ?? -1.0, expectedCenterSize, accuracy: 1.0e-6)
    }

    // MARK: - Criterion 2: Seamless 24-Bit WAV & Multi-Track Format-1 MIDI Loop Exporter

    func testSeamlessLoopTwoBar96BpmExactFrameCountZeroClickSpliceAndFormat1MidiRoundTrip() throws {
        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        bridge.resetState()

        // 载入默认 #01 Kyoto Tourbillon (3:4:5 @ 96.0 BPM)
        try CuratedHorologyCatalog.defaultFlagshipMechanism.applyToAudioBridge(bridge)
        _ = bridge.stepOfflineRender(frames: 256)

        let exporter = SeamlessLoopExportService()
        let sampleRate = 48_000.0
        let bars = 2
        let artifact = try exporter.bounceSeamlessLoop(
            using: bridge,
            barCount: bars,
            sampleRate: sampleRate,
            bitDepth: .pcm24BitInt
        )

        // 1. 精确校验总帧数：4 * 2 * (60 / 96.0) * 48000 == 240,000 帧
        let expectedFrames = SeamlessLoopExportService.expectedLoopFrames(
            barCount: bars,
            tempoBpm: 96.0,
            sampleRate: sampleRate
        )
        XCTAssertEqual(expectedFrames, 240_000)
        XCTAssertEqual(artifact.exactFrameCount, expectedFrames)

        // 校验 RIFF WAVE 24-bit 二进制头与数据块字节长度（240,000 * 2 声道 * 3 字节 = 1,440,000 字节）
        let wavHeader = try SeamlessLoopExportService.inspectRiffWaveHeader(
            artifact.wavData,
            expectedBitDepth: .pcm24BitInt
        )
        XCTAssertEqual(wavHeader.numChannels, 2)
        XCTAssertEqual(wavHeader.sampleRateHz, 48_000)
        XCTAssertEqual(wavHeader.frameCount, expectedFrames)
        XCTAssertEqual(wavHeader.dataChunkBytes, expectedFrames * 6)

        // 2. 校验无缝循环首帧与末帧衔接幅值跃变差严格 < 1e-4（零咔嗒声）
        XCTAssertLessThan(
            artifact.maxBoundaryAmplitudeJump,
            1.0e-4,
            "Periodic cosine crossfade must guarantee loop seam amplitude jump < 1e-4 (got \(artifact.maxBoundaryAmplitudeJump))."
        )

        // 3. 校验 Format-1 多轨 .mid 包含标准 MThd + 指挥轨与分转子独立 MTrk 且 NoteOn/NoteOff 严格成对无损回读
        XCTAssertTrue(artifact.midiVerification.isValidStandardMidi)
        XCTAssertEqual(artifact.midiVerification.smfFormat, 1)
        XCTAssertGreaterThanOrEqual(artifact.midiVerification.trackCount, 3, "Format-1 MIDI must contain conductor track plus separate rotor MTrk tracks.")
        XCTAssertEqual(artifact.midiVerification.ticksPerQuarterNote, 960)
        XCTAssertEqual(artifact.midiVerification.detectedTempoBpm, 96.0, accuracy: 0.05)
        XCTAssertGreaterThan(artifact.midiVerification.totalNoteOnCount, 0)
        XCTAssertEqual(
            artifact.midiVerification.totalNoteOnCount,
            artifact.midiVerification.totalNoteOffCount,
            "Every NoteOn event must have a matching clamped NoteOff before loop boundary."
        )

        // 验证磁盘原子写入与文件可读性
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("PolyBoxTicket03Export_\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }
        let written = try exporter.writeBounceArtifactToDirectory(artifact, fileStem: "Kyoto Tourbillon 96BPM", directoryURL: tempDir)
        XCTAssertTrue(FileManager.default.fileExists(atPath: written.wavURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: written.midiURL.path))
    }

    // MARK: - Criterion 3: Zero-ARC Audio Bridge, Multi-Rate Cold Start (<0.3s) & <512 KB Static Memory

    @MainActor
    func testZeroArcRealtimeBridgeStaticFootprintUnder512KBAndMultiRateColdStartWaveform() throws {
        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)

        // 1. 断言单实例 C++17 PolyRealtimeContext 静态内存占用严格 < 512 KB (524,288 bytes)
        let staticBytes = bridge.realtimeContextStaticBytes
        XCTAssertGreaterThan(staticBytes, 131_072, "Must include static 8x8 FDN coprime ring buffers.")
        XCTAssertLessThan(
            staticBytes,
            512 * 1024,
            "PolyRealtimeContext single-instance static memory (\(staticBytes) B) must stay strictly < 512 KB."
        )
        XCTAssertEqual(Int(PolyQueryRealtimeContextStaticBytesC()), staticBytes)

        // 2. 验证默认挂载 #01 Kyoto Tourbillon (3:4:5) 在 44.1 / 48 / 96kHz 下冷启动 0.3s 窗口内稳定输出非零立体声波形且零 NaN/Inf
        for rate in [44_100.0, 48_000.0, 96_000.0] {
            let rateBridge = NativePolyAudioBridgeAdapter(sampleRate: rate, maxFramesPerSlice: 512)
            rateBridge.resetState()
            try CuratedHorologyCatalog.defaultFlagshipMechanism.applyToAudioBridge(rateBridge)

            let coldStartWindowFrames = Int((rate * 0.30).rounded())
            let rawAddr = rateBridge.rawContextAddress
            var leftBuf = [Float](repeating: 0.0, count: 256)
            var rightBuf = [Float](repeating: 0.0, count: 256)

            var rendered = 0
            var peakEnergy: Float = 0.0
            var allSamplesFinite = true

            while rendered < coldStartWindowFrames {
                for i in 0..<256 {
                    leftBuf[i] = 0.0
                    rightBuf[i] = 0.0
                }
                // 直接通过零 ARC 纯 C 裸地址入口驱动渲染，模拟真实 AVAudioSourceNode / AUv3 回调
                PolyEngineRenderRealtimeByAddress(rawAddr, &leftBuf, &rightBuf, 256)
                for i in 0..<256 {
                    if !leftBuf[i].isFinite || !rightBuf[i].isFinite {
                        allSamplesFinite = false
                    }
                    peakEnergy = max(peakEnergy, max(abs(leftBuf[i]), abs(rightBuf[i])))
                }
                rendered += 256
            }

            XCTAssertTrue(allSamplesFinite, "Cold-start stereo render @ \(rate) Hz must produce 100% finite samples.")
            XCTAssertGreaterThan(
                peakEnergy,
                0.005,
                "Default #01 Kyoto Tourbillon must emit audible stereo waveform within 0.3s cold start @ \(rate) Hz."
            )
            XCTAssertLessThanOrEqual(peakEnergy, 1.0001)
        }

        // 3. 验证自愈式 LiveAudioSessionDriver 在路由热插拔（44.1 -> 96 -> 48kHz）与系统中断恢复后的状态机闭环
        let bus = PolyEventBus()
        let driver = LiveAudioSessionDriver(
            audioBridge: bridge,
            eventBus: bus,
            enableHardwareGraph: false,
            initialSampleRate: 44_100.0
        )
        try driver.startEngine(preferredSampleRate: 44_100.0)
        XCTAssertTrue(driver.status.isRunning)
        XCTAssertEqual(driver.status.activeSampleRate, 44_100.0, accuracy: 0.1)

        try driver.handleHardwareRouteReconfiguration(targetSampleRate: 96_000.0, reasonLabel: "USB-C DAC Attached")
        XCTAssertEqual(driver.status.activeSampleRate, 96_000.0, accuracy: 0.1)
        XCTAssertEqual(driver.status.routeRecoveryCount, 1)

        try driver.handleSystemInterruption(isBegan: true, shouldResume: false)
        XCTAssertFalse(driver.status.isRunning)

        try driver.handleSystemInterruption(isBegan: false, shouldResume: true)
        XCTAssertTrue(driver.status.isRunning)
        XCTAssertEqual(driver.status.interruptionRecoveryCount, 1)
    }

    // MARK: - Criterion 4: 48 Curated Factory Mechanisms & 36 Interactive Fault-Diagnosis Lessons

    func testCuratedCatalogDelivers48DistinctMechanismsAnd36SolvableInteractiveLessons() {
        let mechanisms = CuratedHorologyCatalog.allMechanisms
        XCTAssertEqual(mechanisms.count, 48, "CuratedHorologyCatalog must provide exactly 48 factory mechanisms.")

        // 校验 48 套机芯 ID、编号 1..48 唯一性、24 项参数完整性、六大家族各 8 套均衡分布及参数签名互异性
        let uniqueIDs = Set(mechanisms.map(\.id))
        let uniqueNumbers = Set(mechanisms.map(\.catalogNumber))
        XCTAssertEqual(uniqueIDs.count, 48)
        XCTAssertEqual(uniqueNumbers, Set(1...48))

        for family in HorologyAcousticFamily.allCases {
            let familyGroup = CuratedHorologyCatalog.mechanisms(in: family)
            XCTAssertEqual(
                familyGroup.count,
                8,
                "Acoustic family \(family.englishTitle) must contain 8 curated mechanisms."
            )
        }

        let validMaterialIDs = Set(MaterialMechanicsCatalog.allMaterials.map(\.id))
        var parameterSignatures = Set<String>()

        for preset in mechanisms {
            XCTAssertFalse(preset.englishTitle.isEmpty)
            XCTAssertFalse(preset.subtitle.isEmpty)
            XCTAssertFalse(preset.provenanceNote.isEmpty)
            XCTAssertTrue(
                validMaterialIDs.contains(preset.luthieryMaterialID),
                "Preset \(preset.id) references unknown luthiery material \(preset.luthieryMaterialID)."
            )
            XCTAssertEqual(preset.parameterValues.count, PolyParameterAddress.allCases.count)
            XCTAssertFalse(preset.marbleOrbits.isEmpty, "Preset \(preset.id) must ship with active marble orbits.")

            let sig = PolyParameterAddress.allCases
                .map { String(format: "%.3f", preset.parameterValues[$0] ?? 0.0) }
                .joined(separator: "|")
            parameterSignatures.insert(sig)
        }
        XCTAssertEqual(parameterSignatures.count, 48, "All 48 factory mechanisms must possess distinct parameter configurations.")

        // 校验 36 节渐进式故障诊断课程：六大章节各 6 节，且每一节在物理求解器下均满足“故障初态必败、参考修复态 100% 通过”
        let lessons = InteractiveHorologyCurriculum.allLessons
        XCTAssertEqual(lessons.count, 36, "InteractiveHorologyCurriculum must provide 36 progressive lessons.")

        let uniqueLessonIDs = Set(lessons.map(\.id))
        let uniqueLessonNums = Set(lessons.map(\.lessonNumber))
        XCTAssertEqual(uniqueLessonIDs.count, 36)
        XCTAssertEqual(uniqueLessonNums, Set(1...36))

        for chapter in HorologyCurriculumChapter.allCases {
            XCTAssertEqual(InteractiveHorologyCurriculum.lessons(in: chapter).count, 6)
        }

        for lesson in lessons {
            XCTAssertFalse(lesson.englishTitle.isEmpty)
            XCTAssertFalse(lesson.faultSymptomSummary.isEmpty)
            XCTAssertFalse(lesson.acousticPhysicsBrief.isEmpty)
            XCTAssertFalse(lesson.repairActionDirective.isEmpty)
            XCTAssertGreaterThanOrEqual(lesson.verificationConstraints.count, 2)

            let audit = InteractiveHorologyCurriculum.verifyLessonSolvability(lesson)
            XCTAssertTrue(audit.hasValidBasePreset, "Lesson \(lesson.id) must reference an existing mechanism in CuratedHorologyCatalog.")
            XCTAssertTrue(
                audit.brokenStateFailsAsExpected,
                "Lesson \(lesson.id) initial broken state must fail quantitative repair verification."
            )
            XCTAssertTrue(
                audit.referenceStatePassesAllRules,
                "Lesson \(lesson.id) reference repair state must satisfy 100% of quantitative physics constraints."
            )
        }
    }

    func testSensoryDissonanceValleysAndFiveLimitTonnetzLattice() {
        let plateSpectrum = KirchhoffOrthotropicPlateSolver().solveEigenSpectrum(
            fundamentalHz: 261.63,
            youngsModulusNormalized: 0.72,
            aspectOrTension: 1.38,
            strikePoint: CGPoint(x: 0.29, y: 0.41),
            pickupPoint: CGPoint(x: 0.25, y: 0.65)
        )
        let (curve, valleys) = SensoryDissonanceAnalyzer.computeRoughnessCurveAndValleys(
            spectrum: plateSpectrum,
            maxRatio: 2.20,
            sampleCount: 161
        )
        XCTAssertEqual(curve.count, 161)
        XCTAssertFalse(valleys.isEmpty, "Sensory dissonance curve must detect prominent consonance valleys.")

        let scaleSteps = SensoryDissonanceAnalyzer.analyzeTemperamentAgainstModalSpectrum(
            temperament: .fiveLimitJust,
            rootMidi: 60,
            spectrum: plateSpectrum
        )
        XCTAssertEqual(scaleSteps.count, 7)

        let lattice = TonnetzLatticeBuilder.buildFiveLimitLattice(rootMidi: 60, fifthRadius: 2, thirdRadius: 1)
        XCTAssertEqual(lattice.nodes.count, 15)
        XCTAssertGreaterThan(lattice.edges.count, 20)
        let centerNode = lattice.nodes.first { $0.fifthAxisStep == 0 && $0.majorThirdAxisStep == 0 }
        XCTAssertEqual(centerNode?.rationalLabel, "1/1")
    }

    @MainActor
    func testRiffWaveLosslessDecodingSmfDisassemblerEyringAndHaptics() throws {
        // 1. 纯 Swift 无损解码 24-bit WAV 样本并交叉校验首尾跳变 < 1e-4 及 SMF 音符时间轴反汇编
        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        try CuratedHorologyCatalog.defaultFlagshipMechanism.applyToAudioBridge(bridge)
        let bounce = try SeamlessLoopExportService().bounceSeamlessLoop(
            using: bridge,
            barCount: 1,
            sampleRate: 48_000.0,
            bitDepth: .pcm24BitInt
        )
        let wavAudit = try RiffWaveAndSmfInspector.auditRiffWaveAudio(bounce.wavData, overviewBarCount: 32)
        XCTAssertEqual(wavAudit.decodedFrameCount, 120_000)
        XCTAssertEqual(wavAudit.bitsPerSample, 24)
        XCTAssertGreaterThan(wavAudit.peakAmplitude, 0.005)
        XCTAssertLessThan(wavAudit.seamBoundaryJumpLeft, 1.0e-4)
        XCTAssertLessThan(wavAudit.seamBoundaryJumpRight, 1.0e-4)

        let midiSpans = try RiffWaveAndSmfInspector.disassembleMidiNoteTimeline(bounce.midiData)
        XCTAssertEqual(midiSpans.count, bounce.midiVerification.totalNoteOnCount)
        XCTAssertFalse(midiSpans.isEmpty)

        // 2. 验证水琴窟信乐烧陶瓮亥姆霍兹公式与多频段 Eyring RT60 单调性
        let smallJar = RoomMaterialAbsorptionCatalog.designSuikinkutsuHelmholtzJar(
            volumeLiters: 28.0,
            apertureDiameterMm: 36.0,
            wallThicknessMm: 14.0
        )
        let largeJar = RoomMaterialAbsorptionCatalog.designSuikinkutsuHelmholtzJar(
            volumeLiters: 96.0,
            apertureDiameterMm: 36.0,
            wallThicknessMm: 14.0
        )
        XCTAssertGreaterThan(smallJar.helmholtzFundamentalHz, largeJar.helmholtzFundamentalHz)

        let shigarakiWall = RoomMaterialAbsorptionCatalog.nearestWallMaterial(forEngineBoxSize: 0.68)
        let octaveRt60 = RoomMaterialAbsorptionCatalog.computeSixOctaveEyringRT60(
            material: shigarakiWall,
            characteristicLengthMeters: 1.4
        )
        XCTAssertEqual(octaveRt60.count, 6)

        // 3. 验证 16 套复合律动数论图谱与 CoreHaptics 22ms 触觉节流器
        XCTAssertEqual(HorologyPolyrhythmAtlas.allArchetypes.count, 16)
        for entry in HorologyPolyrhythmAtlas.allArchetypes {
            XCTAssertNotNil(CuratedHorologyCatalog.mechanism(withID: entry.exemplarMechanismID))
            XCTAssertGreaterThan(entry.macroCycleLcmSubdivisions, 4)
            XCTAssertGreaterThan(entry.rhythmicIntervalEntropyBits(), 0.0)
        }

        let haptics = CoreHapticsTransientSynthesizer(allowHardwareEngine: false)
        var strike = PolyOutgoingStrikeEventC()
        strike.marbleProfile = 1
        strike.normalizedImpulse = 0.85
        haptics.triggerFromRealtimeStrike(strike, currentMalletHardness: 0.72, monotonicNowSeconds: 1.000)
        haptics.triggerFromRealtimeStrike(strike, currentMalletHardness: 0.72, monotonicNowSeconds: 1.008)
        XCTAssertEqual(haptics.dispatchedPulseCount, 1, "22ms coalescing budget must throttle burst impacts.")
        haptics.triggerFromRealtimeStrike(strike, currentMalletHardness: 0.72, monotonicNowSeconds: 1.030)
        XCTAssertEqual(haptics.dispatchedPulseCount, 2)
    }
}
