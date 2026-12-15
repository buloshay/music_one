import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 04 自适应机械凸轮机壳、120Hz Metal SDF Uniform 对齐与多拓扑过渡、四大舞台手势全链路 Undo/Redo、`CoreMotion` 0.8s 桌面磁涡旋平滑切换与 `CoreHaptics` 72 齿棘轮脉冲验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 04 的四项验收标准，直接通过 `PolyBoxDependencyContainer`、`KineticArenaFacade`、`CoreMotionTiltDriver` 与 `ArenaUniformPacker` 执行确定性断言。
final class Ticket04KineticArenaAndChassisTests: XCTestCase {

    // MARK: - Criterion 1: Cold-Start #01 Kyoto Tourbillon, 16-Byte Metal Uniform Alignment & Topology Transition

    @MainActor
    func testColdStartKyotoTourbillonMetalUniformAlignmentAndPlanetaryTopologyTransition() throws {
        let config = PolyBoxLaunchConfig(arguments: ["-ui-screen", "arena", "-ui-theme", "dark"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.kineticArenaFacade

        XCTAssertEqual(coordinator.activeWorkbench, .kineticArena)
        XCTAssertEqual(coordinator.themeMode, .smokedObsidian)
        XCTAssertEqual(coordinator.activePresetID, "horology-01-kyoto-tourbillon")

        // 1. 验证 GPU SIMD4 Uniform 结构体严格满足 16 字节对齐（杜绝 Metal buffer(0) 内存偏移错位）
        XCTAssertEqual(MemoryLayout<ArenaRotorShaderUniformSwift>.stride % 16, 0)
        XCTAssertEqual(MemoryLayout<ArenaMarbleShaderUniformSwift>.stride % 16, 0)
        XCTAssertEqual(MemoryLayout<ArenaFrameUniformsSwift>.stride % 16, 0)

        // 推进 64 帧并拉取首屏遥测快照，验证 #01 Kyoto Tourbillon (3:4:5) 几何与弹珠在 < 0.3s 内立即可渲染
        _ = container.audioBridge.stepOfflineRender(frames: 512)
        facade.pollRealtimeFrameTick(dtSeconds: 1.0 / 120.0)
        let tourbillonSnap = facade.latestTelemetry
        XCTAssertEqual(tourbillonSnap.topologyKind, 0)
        XCTAssertEqual(tourbillonSnap.rotors.0.numSides, 3)
        XCTAssertEqual(tourbillonSnap.rotors.1.numSides, 4)
        XCTAssertEqual(tourbillonSnap.rotors.2.numSides, 5)
        XCTAssertGreaterThanOrEqual(tourbillonSnap.activeMarbleCount, 3)

        // 验证深浅双主题下的荧光权重：Smoked Obsidian 发光权重为 1.0，Ceramic Daylight 收敛为 0.0
        let darkUniforms = ArenaUniformPacker.packUniforms(
            telemetry: tourbillonSnap,
            themeFactory: SmokedObsidianThemeFactory(),
            slingshotPreview: nil,
            viewportSize: CGSize(width: 393, height: 393),
            timeSeconds: 0.15
        )
        let lightUniforms = ArenaUniformPacker.packUniforms(
            telemetry: tourbillonSnap,
            themeFactory: CeramicDaylightThemeFactory(),
            slingshotPreview: nil,
            viewportSize: CGSize(width: 820, height: 1180),
            timeSeconds: 0.15
        )
        XCTAssertEqual(darkUniforms.viewportAndTime.z, 1.0, accuracy: 1.0e-5)
        XCTAssertEqual(lightUniforms.viewportAndTime.z, 0.0, accuracy: 1.0e-5)

        // 2. 一键切换至 Planetary Gear Train (mode = 1)，验证自动激活 5 轮行星从动齿轮、插值平滑且支持一键 Undo 回退同心陀飞轮
        try facade.selectTopologyMode(1)
        XCTAssertEqual(facade.topologyModeIndex, 1)
        XCTAssertEqual(facade.topologyTransitionBlend, 0.0, accuracy: 1.0e-5)

        _ = container.audioBridge.stepOfflineRender(frames: 512)
        for _ in 0..<30 {
            facade.pollRealtimeFrameTick(dtSeconds: 1.0 / 120.0)
        }
        XCTAssertGreaterThan(facade.topologyTransitionBlend, 0.90)
        XCTAssertEqual(facade.latestTelemetry.topologyKind, 1)
        XCTAssertGreaterThanOrEqual(facade.latestTelemetry.rotors.3.numSides, 6)
        XCTAssertGreaterThanOrEqual(facade.latestTelemetry.rotors.4.numSides, 8)

        coordinator.performUndo()
        _ = container.audioBridge.stepOfflineRender(frames: 256)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.topologyModeIndex, 0)
        XCTAssertEqual(facade.latestTelemetry.topologyKind, 0)
    }

    // MARK: - Criterion 2: Four Direct Stage Gestures + Full Undo/Redo + 72-Tooth Haptics & Phase Lock

    @MainActor
    func testFourStageGesturesLaunchRemoveEdgeCycleAndRimScrubWithFullUndoRedo() throws {
        let config = PolyBoxLaunchConfig(arguments: ["-ui-testing"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.kineticArenaFacade
        let bridge = container.audioBridge

        // 先清空初始弹珠，从 0 颗弹珠干净基线逐一验证 6 类弹珠划动投射、Undo 抽离、Redo 恢复与双击移除
        try bridge.pushClearMarbles(rotorIndex: 255)
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 0)

        // 1. 手势一：划动弹弓投射（遍历验证 6 类 MarbleArchetypeDescriptor 及曲线挥击马格努斯自旋）
        facade.selectedMarbleArchetype = .tungstenCore
        facade.updateSlingshotPreview(
            anchorArenaPoint: CGPoint(x: 0.02, y: 0.03),
            currentArenaPoint: CGPoint(x: 0.28, y: -0.20),
            midArenaPoint: CGPoint(x: 0.18, y: 0.08)
        )
        XCTAssertNotNil(facade.activeSlingshotPreview)
        XCTAssertNotEqual(facade.activeSlingshotPreview?.inducedSpinRadPerSec ?? 0.0, 0.0)

        try facade.commitSlingshotRelease(
            anchorArenaPoint: CGPoint(x: 0.02, y: 0.03),
            releaseArenaPoint: CGPoint(x: 0.28, y: -0.20),
            midArenaPoint: CGPoint(x: 0.18, y: 0.08)
        )
        XCTAssertNil(facade.activeSlingshotPreview)
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 1)
        XCTAssertEqual(facade.latestTelemetry.marbles.0.massProfile, UInt8(MarbleArchetypeDescriptor.tungstenCore.rawValue))

        // 验证投珠 Undo 精确抽离刚投入的弹珠，Redo 精确重投恢复
        coordinator.performUndo()
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 0, "Undo after marble launch must remove the newly spawned marble.")

        coordinator.performRedo()
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 1, "Redo must re-spawn the marble with its captured spin and velocity.")

        // 2. 手势二：双击拾取移除活跃弹珠，并验证 Undo 备忘录原轨复活
        let livePos = CGPoint(
            x: Double(facade.latestTelemetry.marbles.0.posX),
            y: Double(facade.latestTelemetry.marbles.0.posY)
        )
        let removed = try facade.removeMarbleNearArenaPoint(livePos, hitRadius: 0.18)
        XCTAssertTrue(removed)
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 0)

        coordinator.performUndo()
        _ = bridge.stepOfflineRender(frames: 128)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(facade.latestTelemetry.activeMarbleCount, 1, "Undoing double-tap removal must restore the removed marble.")

        // 3. 手势三：单击多边形腔壁循环切换五态 EdgeAcousticMode（Base -> +8va -> +5th -> MutedRubber -> Transpose -> Base）
        let vertsR0 = ArenaHitTestGeometry.computeWorldVertices(for: facade.latestTelemetry.rotors.0)
        XCTAssertEqual(vertsR0.count, 3)
        let edge0Midpoint = CGPoint(
            x: (vertsR0[0].x + vertsR0[1].x) * 0.5,
            y: (vertsR0[0].y + vertsR0[1].y) * 0.5
        )

        let expectedCycle: [EdgeAcousticModeDescriptor] = [
            .harmonicOctave,
            .harmonicFifth,
            .mutedRubber,
            .rootTransposeTrigger,
            .resonantBase
        ]
        for expectedMode in expectedCycle {
            let cycled = try facade.cycleNearestEdgeAtArenaPoint(edge0Midpoint, tolerance: 0.14)
            XCTAssertEqual(cycled, expectedMode)
            _ = bridge.stepOfflineRender(frames: 64)
            facade.pollRealtimeFrameTick()
            let engineMode = ArenaHitTestGeometry.readEdgeMode(of: facade.latestTelemetry.rotors.0, edgeIndex: 0)
            XCTAssertEqual(engineMode, expectedMode.rawValue)
        }

        // Undo 一次应从 resonantBase 精确回退至 rootTransposeTrigger
        coordinator.performUndo()
        _ = bridge.stepOfflineRender(frames: 64)
        facade.pollRealtimeFrameTick()
        XCTAssertEqual(
            ArenaHitTestGeometry.readEdgeMode(of: facade.latestTelemetry.rotors.0, edgeIndex: 0),
            EdgeAcousticModeDescriptor.rootTransposeTrigger.rawValue
        )

        // 4. 手势四：外圈 72 齿切向搓盘触发 CoreHaptics 棘爪脉冲并在松手后按锁相模式回归原 BPM (96.0 BPM)
        let baselineDetents = facade.totalRimRatchetDetentsFired
        let baselineHaptics = facade.hapticsSynthesizer.dispatchedPulseCount
        let baselineTempo = coordinator.value(for: .masterTempoBpm)
        XCTAssertEqual(baselineTempo, 96.0, accuracy: 0.01)

        facade.rimPhaseLockMode = .elasticTempoReturn
        let startRimPt = CGPoint(x: 0.96, y: 0.0)
        XCTAssertTrue(ArenaHitTestGeometry.isPointInOuterRimScrubZone(startRimPt))
        facade.beginOuterRimScrub(at: startRimPt)

        var prevPt = startRimPt
        for step in 1...12 {
            let theta = Double(step) * (Double.pi / 24.0) // 累计划过 90 度（跨越 18 枚棘齿）
            let currPt = CGPoint(x: 0.96 * Foundation.cos(theta), y: 0.96 * Foundation.sin(theta))
            try facade.stepOuterRimScrub(from: prevPt, to: currPt, dtSeconds: 1.0 / 60.0)
            prevPt = currPt
        }
        facade.endOuterRimScrub()

        XCTAssertGreaterThan(facade.totalRimRatchetDetentsFired, baselineDetents + 8)
        XCTAssertGreaterThan(facade.hapticsSynthesizer.dispatchedPulseCount, baselineHaptics)
        XCTAssertEqual(
            coordinator.value(for: .masterTempoBpm),
            96.0,
            accuracy: 0.01,
            "Elastic phase-lock mode must return strictly to 96.0 BPM on scrub release."
        )
    }

    // MARK: - Criterion 3: CoreMotion Hand-Held Gravity vs. 0.8s Flat-Desk Smooth Transition to MagneticVortexWell

    @MainActor
    func testCoreMotionHandHeldTiltAndPointEightSecondFlatDeskSmoothVortexTransition() {
        let bridge = NativePolyAudioBridgeAdapter(sampleRate: 48_000.0, maxFramesPerSlice: 512)
        let driver = CoreMotionTiltDriver(audioBridge: bridge, allowHardwareSensors: false)
        driver.calibrateDeskVortexAnchor(presetWellBlend: 0.84, presetTiltY: 0.30)

        let dt = 1.0 / 60.0

        // 1. 注入手持倾斜加速度（ax = +0.42g, ay = -0.55g, az = -0.72g），持续 1.0 秒进入手持真实重力模式
        var handSnap = driver.telemetry
        for _ in 0..<60 {
            handSnap = driver.ingestAccelerationSample(ax: 0.42, ay: -0.55, az: -0.72, deltaSeconds: dt)
        }
        XCTAssertEqual(handSnap.operatingMode, .handHeldGravity)
        XCTAssertLessThan(handSnap.flatDeskTransitionFactor, 0.05)
        XCTAssertLessThan(handSnap.effectiveMagneticWellBlend, 0.30)
        XCTAssertGreaterThan(handSnap.effectiveGravityX, 0.35)
        XCTAssertGreaterThan(handSnap.effectiveGravityY, 0.45)

        // 2. 将设备平放桌面（ax = 0.01g, ay = -0.01g, az = -0.98g < -0.92g），逐帧监测 0.0s -> 1.6s 过渡曲线：
        //    - 前 0.75s 内尚未跨过 0.80s 驻留门禁，仍在手持端；
        //    - 满 0.80s 后平滑切入 MagneticVortexWell，且相邻帧间无任何阶跃突变（|deltaWell| < 0.08）！
        var prevWell = handSnap.effectiveMagneticWellBlend
        var maxSingleFrameWellStep = 0.0
        var snapAt070s = handSnap
        var snapAt160s = handSnap

        for frame in 1...96 {
            let current = driver.ingestAccelerationSample(ax: 0.01, ay: -0.01, az: -0.98, deltaSeconds: dt)
            let stepJump = abs(current.effectiveMagneticWellBlend - prevWell)
            maxSingleFrameWellStep = max(maxSingleFrameWellStep, stepJump)
            prevWell = current.effectiveMagneticWellBlend

            if frame == 42 { // 0.70 秒（未满 0.8s）
                snapAt070s = current
            }
            if frame == 96 { // 1.60 秒（满 0.8s 后已完成平滑切入）
                snapAt160s = current
            }
        }

        XCTAssertLessThan(snapAt070s.flatDeskDwellSeconds, 0.80)
        XCTAssertLessThan(snapAt070s.flatDeskTransitionFactor, 0.10, "Must not activate vortex lock before 0.8s flat dwell.")

        XCTAssertGreaterThanOrEqual(snapAt160s.flatDeskDwellSeconds, 0.80)
        XCTAssertEqual(snapAt160s.operatingMode, .flatDeskMagneticVortex)
        XCTAssertGreaterThan(snapAt160s.effectiveMagneticWellBlend, 0.78)
        XCTAssertLessThan(
            maxSingleFrameWellStep,
            0.08,
            "Transition from hand-held gravity to MagneticVortexWell must be continuous with zero step jump."
        )
    }

    // MARK: - Criterion 4: Command Palette 60-Action Index, Hit-Target Ergonomics & Viewport Geometry

    func testCommandPaletteSearchIndexAndMinimumHitTargetInvariants() {
        XCTAssertGreaterThanOrEqual(PolyLayoutTokens.minimumHitTargetDimension, 44.0)

        let allCommands = HorologyCommandPaletteIndexer.allItems
        // 6 工作舱 + 3 拓扑 + 2 主题 + 1 轨道重载 + 48 出厂机芯 = 60 条完整指令
        XCTAssertEqual(allCommands.count, 60)

        let bohlenMatches = HorologyCommandPaletteIndexer.filterItems(query: "Bohlen-Pierce")
        XCTAssertGreaterThanOrEqual(bohlenMatches.count, 2)

        let planetaryMatches = HorologyCommandPaletteIndexer.filterItems(query: "Planetary")
        XCTAssertFalse(planetaryMatches.isEmpty)

        // 验证 iPhone 17 (393pt) 与 iPad (A16) 横竖屏归一化竞技场中心坐标映射零偏移
        for size in [CGSize(width: 393, height: 393), CGSize(width: 820, height: 1180), CGSize(width: 1180, height: 820)] {
            let centerPt = ArenaHitTestGeometry.viewPointToNormalizedArena(
                location: CGPoint(x: size.width * 0.5, y: size.height * 0.5),
                viewportSize: size
            )
            XCTAssertEqual(centerPt.x, 0.0, accuracy: 1.0e-6)
            XCTAssertEqual(centerPt.y, 0.0, accuracy: 1.0e-6)
        }
    }
}
