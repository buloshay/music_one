import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：验证高阶立体声场（HOA）、正交离散小波无损重构、MIDI 2.0 UMP/MPE/MTS、语音清晰度 STI、耳蜗 DPOAE 及三维镜像声源法与 C++17 桥接精度。
/// 【设计模式】：数值精度与可逆性验证测试套件（Numerical Precision & Round-Trip Test Suite）。
/// 【设计原则】：所有断言基于闭式解析解、正交重构误差容限（< 1e-9）及国际电工/声学标准界限。
final class AdvancedDspAndCBridgeMetrologyTests: XCTestCase {
    /// 验证 3rd-Order Ambisonics ACN/SN3D 编码、偏航旋转正交性与 Max-rE Gerzon 定位矢量精度。
    func testHigherOrderAmbisonicsEncodingRotationAndGerzonAudit() {
        let dir = SphericalAcousticDirection(azimuthDegrees: 42.0, elevationDegrees: 15.0)
        let hoa3 = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.encodeSN3D(
            direction: dir,
            order: .thirdOrder
        )
        XCTAssertEqual(hoa3.count, 16)
        XCTAssertEqual(hoa3[0], 1.0, accuracy: 1e-12)

        // 旋转 360 度须精确回到原始球谐向量
        let fullTurn = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.rotateSoundFieldYaw(
            field: hoa3,
            yawDegrees: 360.0
        )
        for i in 0..<16 {
            XCTAssertEqual(fullTurn[i], hoa3[i], accuracy: 1e-9)
        }

        let speakers = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.generateUniformSphericalSpeakerLayout(count: 24)
        let audit1 = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.auditGerzonLocalization(
            targetDirection: dir,
            speakerDirections: speakers,
            order: .firstOrder,
            mode: .maxRE
        )
        let audit3 = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.auditGerzonLocalization(
            targetDirection: dir,
            speakerDirections: speakers,
            order: .thirdOrder,
            mode: .maxRE
        )
        XCTAssertGreaterThan(audit3.energyVectorMagnitude, audit1.energyVectorMagnitude)
        XCTAssertLessThan(audit3.energyAngularErrorDegrees, 5.0)
    }

    /// 验证 Haar / Daubechies-4 / Daubechies-6 正交小波分解与逆变换无损重构以及 CQT 色度折叠。
    func testDiscreteWaveletPerfectReconstructionAndConstantQChromagram() {
        let sampleCount = 256
        let signal: [Double] = (0..<sampleCount).map { i in
            let t = Double(i) / 48_000.0
            return 0.7 * sin(2.0 * Double.pi * 440.0 * t) + 0.3 * cos(2.0 * Double.pi * 1320.0 * t)
        }

        for family in DiscreteWaveletFamily.allCases {
            let (approx, detail) = WaveletHaarDaubechiesAndConstantQTransformEngine.forwardDwtSingleLevel(
                signal: signal,
                family: family
            )
            let reconstructed = WaveletHaarDaubechiesAndConstantQTransformEngine.inverseDwtSingleLevel(
                approximation: approx,
                detail: detail,
                family: family
            )
            XCTAssertEqual(reconstructed.count, sampleCount)
            for i in 0..<sampleCount {
                XCTAssertEqual(reconstructed[i], signal[i], accuracy: 1e-9)
            }
        }

        let longTone: [Double] = (0..<4096).map { i in
            sin(2.0 * Double.pi * 440.0 * Double(i) / 48_000.0)
        }
        let cqtBins = WaveletHaarDaubechiesAndConstantQTransformEngine.computeConstantQTransform(
            frame: longTone,
            sampleRateHz: 48_000.0,
            minFrequencyHz: 110.0,
            octaves: 3,
            binsPerOctave: 12
        )
        let chroma = WaveletHaarDaubechiesAndConstantQTransformEngine.foldConstantQToChromagram(cqtBins)
        XCTAssertEqual(chroma.count, 12)
        // A = pitch class 9 应为主峰 1.0
        XCTAssertEqual(chroma[9], 1.0, accuracy: 1e-6)
    }

    /// 验证 MIDI 2.0 64-bit UMP 单音弯音、MPE 轮转/声部窃取分配与 MTS 21-bit 微调双向编解码精度。
    func testMidi2UmpMpeAllocatorAndMtsRoundTrip() {
        let bendPacket = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.encodePerNotePitchBend(
            group: 2,
            channel: 5,
            noteNumber: 69,
            normalizedBend: 0.375
        )
        XCTAssertEqual(bendPacket.messageType, 0x4)
        XCTAssertEqual(bendPacket.group, 2)
        XCTAssertEqual(bendPacket.channel, 5)
        let decodedBend = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.decodePerNotePitchBend(bendPacket)
        XCTAssertEqual(decodedBend, 0.375, accuracy: 1e-6)

        let zone = MpeZoneConfiguration(isLowerZone: true, memberChannelCount: 2)
        var state = MpeAllocatorState(configuration: zone)
        let r1 = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.allocateMpeChannel(in: state, for: 60)
        state = r1.nextState
        let r2 = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.allocateMpeChannel(in: state, for: 64)
        state = r2.nextState
        let r3 = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.allocateMpeChannel(in: state, for: 67)
        XCTAssertFalse(r1.stoleVoice)
        XCTAssertFalse(r2.stoleVoice)
        XCTAssertTrue(r3.stoleVoice)
        XCTAssertEqual(r3.assignedChannel, r1.assignedChannel)

        let targetHz = 432.125
        let mtsWord = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.encodeMtsFrequency(targetHz)
        let decodedHz = Midi2UmpPerNoteControllersAndMpeMicrotuningEngine.decodeMtsFrequency(mtsWord)
        XCTAssertEqual(decodedHz, targetHz, accuracy: 0.005)
    }

    /// 验证 IEC 60268-16 语音清晰度 STI、耳蜗 Greenwood 映射、DPOAE 及三维镜像声源与 Schroeder RT60 回归。
    func testSpeechStiCochlearMaskingAndRoomImageSourceEdc() {
        let dryRoom = SpeechIntelligibilityStiRastiAndArticulationIndexEngine.evaluateRoomSpeechIntelligibility(
            rt60ByOctaveSeconds: Array(repeating: 0.35, count: 7),
            snrByOctaveDb: Array(repeating: 25.0, count: 7)
        )
        let cathedral = SpeechIntelligibilityStiRastiAndArticulationIndexEngine.evaluateRoomSpeechIntelligibility(
            rt60ByOctaveSeconds: Array(repeating: 4.2, count: 7),
            snrByOctaveDb: Array(repeating: 10.0, count: 7)
        )
        XCTAssertGreaterThan(dryRoom.fullStiScore, 0.75)
        XCTAssertEqual(dryRoom.rating, .excellent)
        XCTAssertLessThan(cathedral.fullStiScore, dryRoom.fullStiScore)

        let place1k = CochlearOtoacousticEmissionsAndCriticalBandMaskingEngine.mapFrequencyToCochlearPlace(frequencyHz: 1000.0)
        let place8k = CochlearOtoacousticEmissionsAndCriticalBandMaskingEngine.mapFrequencyToCochlearPlace(frequencyHz: 8000.0)
        XCTAssertGreaterThan(place8k.distanceFromApexMm, place1k.distanceFromApexMm)

        let dpoae = CochlearOtoacousticEmissionsAndCriticalBandMaskingEngine.evaluateDistortionProductOtoacousticEmission(
            primaryF1Hz: 2000.0,
            primaryF2Hz: 2440.0
        )
        XCTAssertEqual(dpoae.cubicDifferenceToneHz, 1560.0, accuracy: 1e-6)
        XCTAssertTrue(dpoae.isInOptimalCoherenceWindow)

        let room = RectangularRoomAcousticBoundary(
            lengthX: 8.0,
            widthY: 6.0,
            heightZ: 3.2,
            wallAbsorptionCoefficients: [0.18, 0.18, 0.22, 0.22, 0.35, 0.25]
        )
        let taps = RoomAcousticRayTracingImageSourceMethodAndSchroederEdcEngine.traceImageSources(
            room: room,
            sourcePosition: (2.0, 2.5, 1.5),
            listenerPosition: (5.5, 3.2, 1.2),
            maxReflectionOrder: 2
        )
        XCTAssertFalse(taps.isEmpty)
        XCTAssertEqual(taps[0].reflectionOrder, 0)

        // 构造纯指数衰减脉冲响应（目标 RT60 = 1.0 s）验证 Schroeder T20/T30 回归精度
        let fs = 16_000.0
        let decayRate = 6.907755278982137 / 1.0 // ln(1000) / RT60
        let syntheticIr: [Double] = (0..<24_000).map { i in
            let t = Double(i) / fs
            return exp(-decayRate * t) * cos(2.0 * Double.pi * 440.0 * t)
        }
        let isoAudit = RoomAcousticRayTracingImageSourceMethodAndSchroederEdcEngine.analyzeImpulseResponseIso3382(
            impulseResponse: syntheticIr,
            sampleRateHz: fs
        )
        XCTAssertEqual(isoAudit.t20ReverberationSeconds, 1.0, accuracy: 0.08)
        XCTAssertEqual(isoAudit.t30ReverberationSeconds, 1.0, accuracy: 0.08)
    }

    /// 验证传声器近讲效应与声压梯度极性响应在全指向与 8 字形之间的物理差异。
    func testMicrophoneDirectivityAndProximityEffect() {
        let omniNear = MicrophoneCapsuleDirectivityPolarAndProximityEffectEngine.evaluateDirectivityAndProximity(
            pattern: .omnidirectional,
            incidenceAngleDegrees: 90.0,
            frequencyHz: 80.0,
            sourceDistanceMeters: 0.06
        )
        let fig8Near = MicrophoneCapsuleDirectivityPolarAndProximityEffectEngine.evaluateDirectivityAndProximity(
            pattern: .figureEight,
            incidenceAngleDegrees: 0.0,
            frequencyHz: 80.0,
            sourceDistanceMeters: 0.06
        )
        XCTAssertEqual(omniNear.proximityLowFrequencyBoostDb, 0.0, accuracy: 1e-6)
        XCTAssertGreaterThan(fig8Near.proximityLowFrequencyBoostDb, 10.0)
        XCTAssertEqual(omniNear.distanceFactor, 1.0, accuracy: 1e-6)
    }
}
