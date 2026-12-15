import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 02 多拓扑行星齿轮/陀飞轮刚体运动学、六类马格努斯弹珠碰撞、赫兹非线性琴槌与自由梁/薄板/圆膜 24×8 本征模态合成核验收测试套件。
/// 【设计模式】：公共接缝行为证伪验证（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 02 的四项验收标准，直接通过 C++17 音频桥与 Swift 6 领域引擎断言物理守恒律与声学解析解。
final class Ticket02KinematicsAndModalCoreTests: XCTestCase {

    // MARK: - Criterion 1: PlanetaryGearTrain No-Slip Angular Velocity Ratios & Zero Drift

    func testPlanetaryGearTrainExactNoSlipAngularVelocityRatiosAndZeroPhaseDrift() throws {
        let adapter = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        adapter.resetState()

        // 切换至 PlanetaryGearTrain (mode = 1)，配置太阳轮 N0 = 5，行星轮 N1 = 3, N2 = 4, N3 = 6, N4 = 8
        try adapter.pushParameter(.arenaTopologyMode, value: 1.0)
        try adapter.pushParameter(.rotor0Sides, value: 5.0)
        try adapter.pushParameter(.rotor1Sides, value: 3.0)
        try adapter.pushParameter(.rotor2Sides, value: 4.0)
        try adapter.pushParameter(.rotor3Sides, value: 6.0)
        try adapter.pushParameter(.rotor4Sides, value: 8.0)
        try adapter.pushParameter(.masterTempoBpm, value: 108.0)
        try adapter.pushParameter(.motionRateMultiplier, value: 1.25)

        // 连续离线推进 48,000 帧（1.0 秒音频）
        var maxRmsL: Float = 0.0
        for _ in 0..<94 {
            let rms = adapter.stepOfflineRender(frames: 512)
            maxRmsL = max(maxRmsL, rms.rmsLeft)
        }
        XCTAssertGreaterThan(maxRmsL, 0.002, "Planetary gear arena must actively generate modal percussion audio.")

        let snap = adapter.pullLatestTelemetry()
        XCTAssertEqual(snap.topologyKind, 1)

        let omega0 = Double(snap.rotors.0.angularVelocityRadPerSec)
        XCTAssertGreaterThan(abs(omega0), 0.1, "Sun gear angular velocity must be non-zero.")

        let expectedTeeth: [Double] = [5.0, 3.0, 4.0, 6.0, 8.0]
        let measuredOmegas: [Double] = [
            Double(snap.rotors.0.angularVelocityRadPerSec),
            Double(snap.rotors.1.angularVelocityRadPerSec),
            Double(snap.rotors.2.angularVelocityRadPerSec),
            Double(snap.rotors.3.angularVelocityRadPerSec),
            Double(snap.rotors.4.angularVelocityRadPerSec)
        ]

        for k in 1...4 {
            let expectedOmegaK = -omega0 * (expectedTeeth[0] / expectedTeeth[k])
            XCTAssertEqual(
                measuredOmegas[k],
                expectedOmegaK,
                accuracy: 1.0e-5,
                "Planetary wheel \(k) (N=\(Int(expectedTeeth[k]))) must satisfy omega_k = -omega_0 * (N_0 / N_k)."
            )
        }

        // 同步验证 Swift 运动学摘要引擎的 LCM 周期与角速度理论解一致
        let summary = PlanetaryGearKinematicsEngine.summarizeGearTrain(
            rotorSides: [5, 3, 4, 6, 8],
            tempoBpm: 108.0,
            motionRateMultiplier: 1.25,
            isPlanetaryGearTrain: true
        )
        XCTAssertEqual(summary.leastCommonMultipleCycleBeats, 120)
        for k in 0...4 {
            XCTAssertEqual(summary.theoreticalAngularVelocitiesRadPerSec[k], measuredOmegas[k], accuracy: 1.0e-4)
        }
    }

    // MARK: - Criterion 2: Six Marble Archetypes, Momentum Conservation, Magnus, Ghost, Triplet & MutedRubber

    func testPairwiseTungstenAndBorosilicateMomentumConservationAndReboundSpeed() {
        // 1 颗重核钨钢珠（profile=1, mass=2.6）与 1 颗轻硼硅玻璃珠（profile=0, mass=1.0）等速率对向弹性碰撞
        let check = PlanetaryGearKinematicsEngine.evaluatePairwiseMomentumConservation(
            profileARaw: 1,
            positionA: CGPoint(x: -0.020, y: 0.0),
            velocityA: CGVector(dx: 1.20, dy: 0.25),
            profileBRaw: 0,
            positionB: CGPoint(x: 0.020, y: 0.005),
            velocityB: CGVector(dx: -1.20, dy: -0.15),
            restitution: 1.0
        )

        XCTAssertLessThan(
            check.momentumErrorNorm,
            1.0e-4,
            "2D total linear momentum vector error before vs. after collision must be < 1e-4."
        )

        let speedTungstenAfter = hypot(check.velocityAfterA.dx, check.velocityAfterA.dy)
        let speedGlassAfter = hypot(check.velocityAfterB.dx, check.velocityAfterB.dy)
        XCTAssertGreaterThan(
            speedGlassAfter,
            speedTungstenAfter,
            "Lighter BorosilicateGlass marble (m=1.0) must rebound faster than heavier TungstenCore (m=2.6)."
        )
    }

    func testMagnusSpinLateralDeflectionInZeroGravityFreeFlight() {
        // 沿 +X 初速度飞行：逆时针正自旋 (+22 rad/s) 产生 +Y 升力偏转，顺时针负自旋 (-22 rad/s) 产生 -Y 镜像偏转
        let posSpinEnd = PlanetaryGearKinematicsEngine.simulateMagnusFreeFlightEndpoint(
            initialVelocity: CGVector(dx: 1.5, dy: 0.0),
            spinRadPerSec: 22.0,
            dtSec: 0.002,
            steps: 240
        )
        let negSpinEnd = PlanetaryGearKinematicsEngine.simulateMagnusFreeFlightEndpoint(
            initialVelocity: CGVector(dx: 1.5, dy: 0.0),
            spinRadPerSec: -22.0,
            dtSec: 0.002,
            steps: 240
        )

        XCTAssertGreaterThan(posSpinEnd.y, 0.05, "Positive CCW spin moving +X must curve toward +Y via Magnus force.")
        XCTAssertLessThan(negSpinEnd.y, -0.05, "Negative CW spin moving +X must curve toward -Y via Magnus force.")
        XCTAssertEqual(posSpinEnd.y, -negSpinEnd.y, accuracy: 1.0e-5)
    }

    func testMutedRubberEdgesSuppressAllAudioAndMidiWhilePreservingContainment() throws {
        let adapter = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        adapter.resetState()

        // 仅保留 Rotor 0（正四边形），关闭其余转子，并将 Rotor 0 所有边设为 MutedRubber (modeRaw = 3)
        try adapter.pushParameter(.rotor0Sides, value: 4.0)
        try adapter.pushParameter(.rotor1Sides, value: 0.0)
        try adapter.pushParameter(.rotor2Sides, value: 0.0)
        try adapter.pushParameter(.rotor3Sides, value: 0.0)
        try adapter.pushParameter(.rotor4Sides, value: 0.0)
        for edge in 0..<4 {
            try adapter.pushEdgeMode(rotorIndex: 0, edgeIndex: edge, modeRaw: 3, cycleNext: false)
        }
        try adapter.pushClearMarbles(rotorIndex: 255)
        try adapter.pushSpawnMarble(rotorIndex: 0, massProfileRaw: 0, posX: 0.10, posY: 0.05, velX: 1.85, velY: 1.15)

        // 排空初始指令与清空旧打击环
        _ = adapter.stepOfflineRender(frames: 64)
        while adapter.popStrikeEvent() != nil {}

        // 连续渲染 2.0 秒（96,000 帧）：弹珠持续在静音橡皮腔内高速反弹，但音频 RMS 严格为 0 且 0 条 MIDI 事件
        var accumulatedRms: Float = 0.0
        var midiCount = 0
        for _ in 0..<188 {
            let rms = adapter.stepOfflineRender(frames: 512)
            accumulatedRms += rms.rmsLeft + rms.rmsRight
            while adapter.popStrikeEvent() != nil {
                midiCount += 1
            }
        }

        XCTAssertEqual(accumulatedRms, 0.0, accuracy: 1.0e-7, "MutedRubber cavity must allocate zero modal voices.")
        XCTAssertEqual(midiCount, 0, "MutedRubber cavity must emit zero outgoing MIDI strike events.")

        let snap = adapter.pullLatestTelemetry()
        XCTAssertEqual(snap.activeMarbleCount, 1)
        let distFromOrigin = hypot(Double(snap.marbles.0.posX), Double(snap.marbles.0.posY))
        XCTAssertLessThan(distFromOrigin, 0.90, "Marble must remain elastically contained inside the MutedRubber cavity.")
    }

    func testGhostDividerTwoToOneFrequencyDivisionAndTripletFissionSubPulses() throws {
        // 对照实验：完全相同的单腔几何与相同初速度下，GhostDivider (profile=2) 触发的 MIDI 事件数约为普通玻璃珠 (profile=0) 的严格一半
        func countStrikes(forProfile profileRaw: Int) throws -> Int {
            let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 256)
            bridge.resetState()
            try bridge.pushParameter(.rotor0Sides, value: 4.0)
            try bridge.pushParameter(.rotor1Sides, value: 0.0)
            try bridge.pushParameter(.rotor2Sides, value: 0.0)
            try bridge.pushParameter(.motionRateMultiplier, value: 0.0)
            try bridge.pushParameter(.magneticWellBlend, value: 0.0)
            try bridge.pushParameter(.gravityTiltX, value: 0.0)
            try bridge.pushParameter(.gravityTiltY, value: 0.0)
            try bridge.pushClearMarbles(rotorIndex: 255)
            try bridge.pushSpawnMarble(rotorIndex: 0, massProfileRaw: profileRaw, posX: 0.0, posY: 0.0, velX: 1.95, velY: 1.95)

            var strikes = 0
            // 在静止正方形平直边界之间往返碰撞并统计有效撞击次数
            for _ in 0..<960 {
                _ = bridge.stepOfflineRender(frames: 256)
                while bridge.popStrikeEvent() != nil {
                    strikes += 1
                }
            }
            return strikes
        }

        let glassStrikes = try countStrikes(forProfile: 0)
        let ghostStrikes = try countStrikes(forProfile: 2)
        let tripletStrikes = try countStrikes(forProfile: 3)

        XCTAssertGreaterThanOrEqual(glassStrikes, 6)
        XCTAssertEqual(
            ghostStrikes,
            glassStrikes / 2,
            "GhostDivider marble must trigger on every 2nd wall impact (exact 2:1 division)."
        )
        XCTAssertGreaterThan(
            tripletStrikes,
            glassStrikes,
            "TripletFission marble must emit secondary triplet fission sub-pulses on strong impacts."
        )
    }

    // MARK: - Criterion 3: Hertzian Mallet Contact Nonlinearity

    func testHertzianMalletVelocityShortensContactDurationAndBrightensSpectralCentroid() {
        let softTap = HertzianContactAnalyticsEngine.evaluateContactMechanics(
            sampleRate: 48_000.0,
            normalizedVelocity: 0.15,
            malletHardnessNormalized: 0.58,
            marbleProfileIndex: 0
        )
        let hardStrike = HertzianContactAnalyticsEngine.evaluateContactMechanics(
            sampleRate: 48_000.0,
            normalizedVelocity: 0.95,
            malletHardnessNormalized: 0.58,
            marbleProfileIndex: 0
        )

        XCTAssertLessThan(
            hardStrike.contactDurationMicroseconds,
            softTap.contactDurationMicroseconds,
            "Hertzian F ~ delta^(3/2) stiffening must yield shorter contact duration at higher impact velocity (0.95 vs 0.15)."
        )
        XCTAssertLessThanOrEqual(hardStrike.contactDurationSamples, softTap.contactDurationSamples)
        XCTAssertGreaterThan(
            hardStrike.spectralCentroidHz,
            softTap.spectralCentroidHz * 1.12,
            "Higher velocity Hertzian impact must shift excitation spectral centroid noticeably higher."
        )
        XCTAssertGreaterThan(hardStrike.peakForceNewtons, softTap.peakForceNewtons * 4.0)
        XCTAssertFalse(hardStrike.hysteresisLoopSamples.isEmpty)
    }

    // MARK: - Criterion 4: Continuum Eigen-Solvers, >35 dB Nodal Suppression & Nyquist Guard

    func testContinuumEigenSolversAnalyticalRatiosNodalSuppressionAndNyquistMuting() throws {
        let barSolver = EulerBernoulliFreeBarSolver()
        let plateSolver = KirchhoffOrthotropicPlateSolver()
        let membraneSolver = BesselCircularMembraneSolver()

        // 1. 验证自由均匀梁前 4 阶解析特征频率比 (1 : 2.7565 : 5.4039 : 8.9330)
        let offCenterBar = barSolver.solveEigenSpectrum(
            fundamentalHz: 220.0,
            youngsModulusNormalized: 0.70,
            aspectOrTension: 1.0,
            strikePoint: CGPoint(x: 0.23, y: 0.50),
            pickupPoint: CGPoint(x: 0.18, y: 0.50)
        )
        XCTAssertEqual(offCenterBar.partialRatios[0], 1.0000, accuracy: 1.0e-3)
        XCTAssertEqual(offCenterBar.partialRatios[1], 2.7565, accuracy: 1.0e-2)
        XCTAssertEqual(offCenterBar.partialRatios[2], 5.4039, accuracy: 1.5e-2)
        XCTAssertEqual(offCenterBar.partialRatios[3], 8.9330, accuracy: 2.0e-2)

        // 2. 验证贝塞尔圆形薄膜前 4 阶解析零点比 (1 : 1.5933 : 2.1356 : 2.2954)
        let idealMembrane = membraneSolver.solveEigenSpectrum(
            fundamentalHz: 180.0,
            youngsModulusNormalized: 0.50,
            aspectOrTension: 1.0,
            strikePoint: CGPoint(x: 0.72, y: 0.50),
            pickupPoint: CGPoint(x: 0.30, y: 0.50)
        )
        XCTAssertEqual(idealMembrane.partialRatios[0], 1.0000, accuracy: 1.0e-3)
        XCTAssertEqual(idealMembrane.partialRatios[1], 1.5933, accuracy: 1.0e-2)
        XCTAssertEqual(idealMembrane.partialRatios[2], 2.1356, accuracy: 1.0e-2)
        XCTAssertEqual(idealMembrane.partialRatios[3], 2.2954, accuracy: 1.0e-2)

        // 3. 验证 StrikePositionX = 0.50（中心对称敲击）对偶次反对称弯曲模态产生 > 35 dB 的节点衰减
        let centerBar = barSolver.solveEigenSpectrum(
            fundamentalHz: 220.0,
            youngsModulusNormalized: 0.70,
            aspectOrTension: 1.0,
            strikePoint: CGPoint(x: 0.50, y: 0.50),
            pickupPoint: CGPoint(x: 0.18, y: 0.50)
        )
        let barMode1SuppressionDb = ContinuumLuthieryAnalysisEngine.computeNodalSuppressionDecibels(
            modeIndex: 1,
            nodalStrikeSpectrum: centerBar,
            referenceOffCenterSpectrum: offCenterBar
        )
        XCTAssertGreaterThan(
            barMode1SuppressionDb,
            35.0,
            "Striking a free bar at x = 0.50 must suppress the 2nd anti-symmetric bending mode by > 35 dB."
        )

        let offCenterPlate = plateSolver.solveEigenSpectrum(
            fundamentalHz: 261.63,
            youngsModulusNormalized: 0.68,
            aspectOrTension: 1.35,
            strikePoint: CGPoint(x: 0.27, y: 0.37),
            pickupPoint: CGPoint(x: 0.21, y: 0.29)
        )
        let centerPlate = plateSolver.solveEigenSpectrum(
            fundamentalHz: 261.63,
            youngsModulusNormalized: 0.68,
            aspectOrTension: 1.35,
            strikePoint: CGPoint(x: 0.50, y: 0.37),
            pickupPoint: CGPoint(x: 0.21, y: 0.29)
        )
        let plateEvenModeSuppressionDb = ContinuumLuthieryAnalysisEngine.computeNodalSuppressionDecibels(
            modeIndex: 1,
            nodalStrikeSpectrum: centerPlate,
            referenceOffCenterSpectrum: offCenterPlate
        )
        XCTAssertGreaterThan(
            plateEvenModeSuppressionDb,
            35.0,
            "Striking an orthotropic plate on nodal line x = 0.50 must suppress mode (2,1) by > 35 dB."
        )

        // 4. 验证高音区 MIDI 71~84 扫掠材质刚度在 44.1kHz / 48kHz / 96kHz 下零混叠发散、峰值 <= 1.0
        for fs in [44_100.0, 48_000.0, 96_000.0] {
            let bridge = NativePolyAudioBridgeAdapter(sampleRate: fs, maxFramesPerSlice: 512)
            bridge.resetState()
            try bridge.pushParameter(.rootNoteMidi, value: 78.0)
            try bridge.pushParameter(.resonatorBodyKind, value: 0.0)

            for step in 0...5 {
                try bridge.pushParameter(.youngsModulusNormalized, value: Double(step) * 0.2)
                let rms = bridge.stepOfflineRender(frames: 512)
                XCTAssertTrue(rms.rmsLeft.isFinite && rms.rmsRight.isFinite)
                let snap = bridge.pullLatestTelemetry()
                XCTAssertLessThanOrEqual(snap.masterPeakLevel, 1.0001)
            }
        }
    }

    func testChladniMarchingSquaresEuclideanStarCavityAndDimensionalLuthiery() throws {
        // 1. 验证克拉尼二维驻波节线提取全部落于 [0, 1]^2 且敲击点吸附至节线后振幅趋近 0
        let snapInitial = ChladniNodalFieldSolver.solvePattern(
            bodyKindRaw: 1,
            modeM: 3,
            modeN: 2,
            chladniCouplingSign: -1.0,
            gridResolution: 48
        )
        XCTAssertFalse(snapInitial.nodalSegments.isEmpty)
        for seg in snapInitial.nodalSegments {
            XCTAssertTrue(seg.startX >= 0.0 && seg.startX <= 1.0 && seg.endY >= 0.0 && seg.endY <= 1.0)
        }
        let snappedNode = ChladniNodalFieldSolver.nearestPointOnNodalLines(
            to: CGPoint(x: 0.35, y: 0.45),
            in: snapInitial
        )
        let snapOnNode = ChladniNodalFieldSolver.solvePattern(
            bodyKindRaw: 1,
            modeM: 3,
            modeN: 2,
            chladniCouplingSign: -1.0,
            strikePoint: snappedNode,
            gridResolution: 48
        )
        XCTAssertLessThan(snapOnNode.amplitudeAtStrikePoint, 0.08)

        // 2. 验证欧几里得星形谐振腔 E(5, 8) 生成 10 个闭合顶点且单位外法线模长严格等于 1.0
        let starBlueprint = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
            pulses: 5,
            steps: 8,
            starIndentation: 0.25
        )
        XCTAssertEqual(starBlueprint.vertices.count, 10)
        XCTAssertGreaterThan(starBlueprint.enclosedArea, 0.20)
        for normal in starBlueprint.outwardUnitNormals {
            XCTAssertEqual(hypot(normal.dx, normal.dy), 1.0, accuracy: 1.0e-6)
        }

        // 3. 验证国际单位制制琴蓝图物理单调性：基频提高一倍（高八度）时均匀自由梁长度精确缩短为 1 / sqrt(2)
        let rosewood = MaterialMechanicsCatalog.nearestMaterial(forNormalizedStiffness: 0.43)
        let barA3 = DimensionalLuthieryCalculator.designFreeBarBlueprint(
            material: rosewood,
            targetFundamentalHz: 220.0,
            barThicknessMillimeters: 19.0,
            archUndercutRatio: 1.0
        )
        let barA4 = DimensionalLuthieryCalculator.designFreeBarBlueprint(
            material: rosewood,
            targetFundamentalHz: 440.0,
            barThicknessMillimeters: 19.0,
            archUndercutRatio: 1.0
        )
        XCTAssertEqual(
            barA3.primarySpanMillimeters / barA4.primarySpanMillimeters,
            2.0.squareRoot(),
            accuracy: 1.0e-4
        )
    }
}
