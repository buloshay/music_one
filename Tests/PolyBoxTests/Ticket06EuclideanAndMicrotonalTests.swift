import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 06（Piece 3：`EuclideanMicrotonal` 欧几里得异形多边形锻造盘、5-Limit/7-Limit 纯律 `Tonnetz` 交互晶格、11 种 OCP 世界微音律多态策略与 Sethares 拍频粗糙度凹槽寻优台）验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 06 四项验收标准，直接通过 `EuclideanCavityForgeEngine`、`SensoryDissonanceAnalyzer`、`TonnetzLatticeBuilder`、`TemperamentStrategyRegistry` 与 `MicrotonalForgeFacade` 做端到端数学与声学验证。
final class Ticket06EuclideanAndMicrotonalTests: XCTestCase {

    // MARK: - Criterion 1: Euclidean Forge k in [2, 12], n in [3, 16], Non-Self-Intersecting, Unit Normal < 1e-6 & Rotor 0..4 Injection

    @MainActor
    func testEuclideanCavityForgeExhaustiveSimpleTopologyUnitNormalsAndFiveRotorUndoableInjection() throws {
        // 1. 验证退化输入 k < 2 或 n < 3 显式抛出 PolyBoxError.degeneratePolygonGeometry
        XCTAssertThrowsError(try EuclideanCavityForgeEngine.forgeCavityBlueprint(pulses: 1, steps: 8))
        XCTAssertThrowsError(try EuclideanCavityForgeEngine.forgeCavityBlueprint(pulses: 2, steps: 2))

        // 2. 全空间穷举 k in [2, 12], n in [3, 16] (k <= n) 与三档星形凹陷度 [0.0, 0.21, 0.42]，
        //    断言每一组均生成闭合、逆时针正面积、零自交多边形，且所有外法线单位长度误差严格 < 1e-6
        for n in 3...16 {
            for k in 2...min(12, n) {
                for star in [0.0, 0.21, 0.42] {
                    let bp = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
                        pulses: k,
                        steps: n,
                        phaseRotationSteps: (k + n) % n,
                        starIndentation: star
                    )
                    let audit = EuclideanCavityForgeEngine.auditBlueprintGeometry(bp)

                    XCTAssertTrue(
                        audit.isSimpleNonSelfIntersecting,
                        "E(\(k), \(n)) @ star=\(star) must produce a simple closed non-self-intersecting polygon."
                    )
                    XCTAssertTrue(audit.isCounterClockwisePositiveArea)
                    XCTAssertGreaterThan(bp.enclosedArea, 0.08)
                    XCTAssertLessThan(audit.closureResidual, 1.0e-9)
                    XCTAssertLessThan(
                        audit.maxUnitNormalNormError,
                        1.0e-6,
                        "E(\(k), \(n)) unit outward normal norm error (\(audit.maxUnitNormalNormError)) must be < 1e-6."
                    )
                }
            }
        }

        // 3. 验证通过 MicrotonalForgeFacade 一键注入主舞台全部 5 个转子（Rotor 0..4）、实时 C++17 几何生效及 Undo/Redo 回退
        let config = PolyBoxLaunchConfig(arguments: ["-ui-testing", "-ui-screen", "microtonal"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.microtonalForgeFacade
        let bridge = container.audioBridge

        for (idx, slot) in RotorInjectionSlot.allCases.enumerated() {
            let pulses = 2 + (idx * 2) // 依次覆盖 k = 2, 4, 6, 8, 10
            let steps = min(16, pulses + 3 + idx)
            facade.updateForgeParameters(pulses: pulses, steps: steps, starIndentation: 0.20)
            try facade.injectForgedCavityIntoRotor(slot)
            XCTAssertNotNil(facade.injectedRotorSpecs[slot])
        }

        // 驱动离线音频帧排空 SPSC 队列，断言底层 C++17 五大转子均已标记为 isEuclideanCustom == 1 且渲染 100% 有限音频
        let rms = bridge.stepOfflineRender(frames: 512)
        XCTAssertTrue(rms.rmsLeft.isFinite && rms.rmsRight.isFinite)
        let snap = bridge.pullLatestTelemetry()
        XCTAssertEqual(snap.rotors.0.isEuclideanCustom, 1)
        XCTAssertEqual(snap.rotors.1.isEuclideanCustom, 1)
        XCTAssertEqual(snap.rotors.2.isEuclideanCustom, 1)
        XCTAssertEqual(snap.rotors.3.isEuclideanCustom, 1)
        XCTAssertEqual(snap.rotors.4.isEuclideanCustom, 1)

        // Undo 回退 Rotor 4 (R5)，断言恢复默认非异形状态，Redo 重新恢复注入
        coordinator.performUndo()
        XCTAssertNil(facade.injectedRotorSpecs[.rotor4])
        _ = bridge.stepOfflineRender(frames: 128)
        XCTAssertEqual(bridge.pullLatestTelemetry().rotors.4.isEuclideanCustom, 0)

        coordinator.performRedo()
        XCTAssertNotNil(facade.injectedRotorSpecs[.rotor4])
        _ = bridge.stepOfflineRender(frames: 128)
        XCTAssertEqual(bridge.pullLatestTelemetry().rotors.4.isEuclideanCustom, 1)
    }

    // MARK: - Criterion 2: Ideal Harmonic Valleys (5/4, 4/3, 3/2, 2/1), Stretched Bronze Shift & Snap Scale to Minima Valleys

    @MainActor
    func testSetharesRoughnessIdealHarmonicValleysStretchedBronzeShiftAndValleyScaleSnap() throws {
        // 1. 理想整数倍谐波列：断言局部极小值精确命中 1.250 (5/4), 1.333 (4/3), 1.500 (3/2) 与 2.000 (2/1)
        let harmonicSpec = ModalEigenSpectrum.idealHarmonicSeries(fundamentalHz: 261.6256, partialCount: 8)
        let (_, harmonicValleys) = SensoryDissonanceAnalyzer.computeRoughnessCurveAndValleys(
            spectrum: harmonicSpec,
            maxRatio: 2.25,
            sampleCount: 191
        )
        let detectedRatios = harmonicValleys.map(\.frequencyRatio)

        let requiredJustTargets: [(Double, String)] = [
            (1.2500, "5/4 Just Major Third"),
            (4.0 / 3.0, "4/3 Pure Fourth"),
            (1.5000, "3/2 Pure Fifth"),
            (2.0000, "2/1 Pure Octave")
        ]
        for (target, name) in requiredJustTargets {
            let bestMatch = detectedRatios.min(by: { abs($0 - target) < abs($1 - target) }) ?? 0.0
            XCTAssertEqual(
                bestMatch,
                target,
                accuracy: 1.5e-3,
                "Ideal harmonic spectrum must hit exact local roughness minimum at \(name) (\(target)), got \(bestMatch)."
            )
        }

        // 2. 切换至拉伸非谐青铜/甘美兰板材模态谱 (stretchExponent = 0.048, 伪八度 = 2^1.048 ≈ 2.0676)：
        //    断言极小值凹槽自动向拉伸倍频右侧偏移，且拉伸伪八度处的粗糙度显著低于传统 2.000 纯八度！
        let bronzeSpec = ModalEigenSpectrum.stretchedGamelanBronzePlate(
            fundamentalHz: 261.6256,
            stretchExponent: 0.048,
            partialCount: 8
        )
        let (_, bronzeValleys) = SensoryDissonanceAnalyzer.computeRoughnessCurveAndValleys(
            spectrum: bronzeSpec,
            maxRatio: 2.30,
            sampleCount: 191
        )
        let bronzePseudoOctave = bronzeValleys
            .map(\.frequencyRatio)
            .min(by: { abs($0 - 2.068) < abs($1 - 2.068) }) ?? 0.0
        XCTAssertGreaterThan(
            bronzePseudoOctave,
            2.035,
            "Stretched bronze spectrum pseudo-octave valley (\(bronzePseudoOctave)) must shift higher than harmonic 2.000."
        )

        let roughnessAtHarmonicOctave = SensoryDissonanceAnalyzer.evaluateDyadRoughness(
            spectrum: bronzeSpec,
            intervalRatio: 2.000
        )
        let roughnessAtStretchedValley = SensoryDissonanceAnalyzer.evaluateDyadRoughness(
            spectrum: bronzeSpec,
            intervalRatio: bronzePseudoOctave
        )
        XCTAssertLessThan(
            roughnessAtStretchedValley,
            roughnessAtHarmonicOctave * 0.65,
            "Stretched pseudo-octave valley must eliminate acoustic beating compared to unstretched 2:1 on bronze plates."
        )

        // 3. 验证门面层一键“Snap Scale to Minima Valleys”生成更低拍频定制音阶、输出合法 Scala (.scl) 调律表且支持 Undo/Redo
        let container = PolyBoxDependencyContainer(launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]))
        let coordinator = container.sessionCoordinator
        let facade = container.microtonalForgeFacade

        try facade.applyTemperament(.equal12TET)
        facade.setSpectrumSource(.stretchedBronzePlate)
        XCTAssertFalse(facade.isScaleSnappedToValleys)

        try facade.snapScaleToMinimaValleys()
        XCTAssertTrue(facade.isScaleSnappedToValleys)
        XCTAssertLessThan(
            facade.scaleOptimizationReport.meanRoughnessAfter,
            facade.scaleOptimizationReport.meanRoughnessBefore,
            "Snapping 12-TET to stretched bronze minima valleys must strictly reduce mean dyad roughness."
        )
        XCTAssertGreaterThan(facade.scaleOptimizationReport.overallRoughnessDropPercent, 8.0)
        XCTAssertTrue(facade.scaleOptimizationReport.scalaTuningFileText.contains("polybox_valley_snapped.scl"))

        coordinator.performUndo()
        XCTAssertFalse(facade.isScaleSnappedToValleys)
        coordinator.performRedo()
        XCTAssertTrue(facade.isScaleSnappedToValleys)
    }

    // MARK: - Criterion 3: Tonnetz Node & Chord Triangle Tap Audition, 3:2 / 5:4 / 7:4 Edge Highlighting & Zero Label Clipping

    @MainActor
    func testTonnetzFiveAndSevenLimitNodeAndTriangleChordAuditionWithEdgeHighlights() throws {
        let container = PolyBoxDependencyContainer(launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]))
        let facade = container.microtonalForgeFacade
        let bridge = container.audioBridge

        // 1. 校验 5-Limit 与 7-Limit 全部晶格节点均严格处于 [0.10, 0.90] x [0.12, 0.88] 防裁切内缩安全区
        for mode in TonnetzLimitMode.allCases {
            facade.setTonnetzLimitMode(mode)
            let topo = facade.tonnetzTopology
            XCTAssertFalse(topo.nodes.isEmpty)
            XCTAssertFalse(topo.triangles.isEmpty)

            for node in topo.nodes {
                XCTAssertGreaterThanOrEqual(node.normalizedPosition.x, 0.10)
                XCTAssertLessThanOrEqual(node.normalizedPosition.x, 0.90)
                XCTAssertGreaterThanOrEqual(node.normalizedPosition.y, 0.12)
                XCTAssertLessThanOrEqual(node.normalizedPosition.y, 0.88)
            }
        }

        // 2. 在 5-Limit 模式下点按中心纯律大三和弦三角形 (4:5:6)，验证 3 条纯五度/大三度/小三度边同步高亮并发出 1 : 1.25 : 1.50 纯律三和弦
        facade.setTonnetzLimitMode(.fiveLimitEuler)
        let majorTri = try XCTUnwrap(facade.tonnetzTopology.triangles.first(where: { $0.id == "tri_maj_0_0" }))
        facade.handleTonnetzTap(at: majorTri.centroidPosition)

        XCTAssertEqual(facade.tonnetzSelection.activeTriangleID, "tri_maj_0_0")
        XCTAssertEqual(facade.tonnetzSelection.highlightedEdgeIDs.count, 3)
        XCTAssertTrue(facade.tonnetzSelection.highlightedIntervalsReadout.contains("Fifth 3:2"))
        XCTAssertTrue(facade.tonnetzSelection.highlightedIntervalsReadout.contains("MajorThird 5:4"))
        XCTAssertEqual(facade.tonnetzSelection.auditionFrequenciesHz.count, 3)

        let f0 = facade.tonnetzSelection.auditionFrequenciesHz[0]
        XCTAssertEqual(facade.tonnetzSelection.auditionFrequenciesHz[1] / f0, 1.25, accuracy: 1.0e-5)
        XCTAssertEqual(facade.tonnetzSelection.auditionFrequenciesHz[2] / f0, 1.50, accuracy: 1.0e-5)

        // 3. 在 7-Limit Septimal 模式下点按自然七度节点 (7/4) 与自然七和弦三角形 (4:5:6:7)，验证 HarmonicSeventh 7:4 连接边高亮与模态发声
        facade.setTonnetzLimitMode(.sevenLimitSeptimal)
        let sepNode = try XCTUnwrap(facade.tonnetzTopology.nodes.first(where: { $0.rationalLabel == "7/4" }))
        facade.handleTonnetzTap(at: sepNode.normalizedPosition)

        XCTAssertNil(facade.tonnetzSelection.activeTriangleID)
        XCTAssertTrue(facade.tonnetzSelection.highlightedNodeIDs.contains(sepNode.id))
        XCTAssertTrue(facade.tonnetzSelection.highlightedIntervalsReadout.contains("HarmonicSeventh 7:4"))

        let sepTri = try XCTUnwrap(facade.tonnetzTopology.triangles.first(where: { $0.id == "tri_sep7_0" }))
        facade.selectTonnetzChordTriangle(withID: sepTri.id, triggerAudio: true)
        XCTAssertEqual(facade.tonnetzSelection.auditionFrequenciesHz.count, 4)
        let rootHz = facade.tonnetzSelection.auditionFrequenciesHz[0]
        XCTAssertEqual(facade.tonnetzSelection.auditionFrequenciesHz[3] / rootHz, 1.75, accuracy: 1.0e-5)

        let rms = bridge.stepOfflineRender(frames: 512)
        XCTAssertGreaterThan(rms.rmsLeft + rms.rmsRight, 0.001, "Pure-ratio Tonnetz modal chord audition must synthesize audible stereo sound.")
    }

    // MARK: - Criterion 4: 11 Polymorphic OCP TemperamentTuningStrategy Registry & Fault Repair Drills

    @MainActor
    func testElevenPolymorphicTemperamentStrategiesMatchNativeCoreAndFaultDrillsSolve() throws {
        let registry = TemperamentStrategyRegistry.shared
        XCTAssertEqual(registry.count, 11)
        XCTAssertEqual(registry.allRegisteredStrategies.count, 11)

        // 验证 11 种微音律均由各自独立的具名多态策略类型实现，且与底层 C++17 PolyQuantizeScaleDegreeC 在跨周期正负音级上精确同构
        var distinctStrategyTypeNames = Set<String>()
        for descriptor in MicrotonalTemperamentDescriptor.allCases {
            let strategy = registry.strategy(for: descriptor)
            distinctStrategyTypeNames.insert(String(describing: type(of: strategy)))
            XCTAssertEqual(strategy.descriptor, descriptor)
            XCTAssertFalse(strategy.historicalOriginSummary.isEmpty)
            XCTAssertEqual(strategy.stepRatioLabels.count, strategy.degreesPerPeriod)

            for deg in -4...11 {
                let swiftPitch = strategy.quantizePitch(degreeIndex: deg, periodShift: 0, rootMidi: 60, referenceA4Hz: 440.0)
                let cppPitch = PolyQuantizeScaleDegreeC(UInt8(descriptor.rawValue), Int32(deg), 0, 60.0, 440.0)
                XCTAssertEqual(
                    swiftPitch.frequencyHz,
                    Double(cppPitch.frequencyHz),
                    accuracy: 0.08,
                    "Polymorphic strategy \(descriptor.fullTitle) @ deg=\(deg) must match C++17 HarmonicScaleTable."
                )
            }
        }
        XCTAssertEqual(distinctStrategyTypeNames.count, 11, "All 11 temperaments must use distinct concrete OCP Strategy types.")

        // 验证 Piece 3 故障诊断抽屉（Chapter III L13..L18 + Chapter VI L31..L36）初态必未达标、一键参考修复后 100% 通过
        let container = PolyBoxDependencyContainer(launchConfig: PolyBoxLaunchConfig(arguments: ["-ui-testing"]))
        let facade = container.microtonalForgeFacade
        XCTAssertEqual(facade.microtonalAndEuclideanLessons.count, 12)

        let wolfLesson = try XCTUnwrap(facade.microtonalAndEuclideanLessons.first)
        facade.activateFaultLesson(wolfLesson)
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, false)

        try facade.applyReferenceSolutionForActiveLesson()
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, true)
    }
}
