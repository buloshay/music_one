import CoreGraphics
import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：Ticket 05 物理模态制琴工坊（Piece 2）、二维克拉尼驻波节线提取、节线敲击 `> 35 dB` 瀑布柱抑制与多步 Undo/Redo、赫兹琴槌加载-卸载滞回环及 24 种制琴材料/故障诊断抽屉验收测试套件。
/// 【设计模式】：公共接缝可证伪验收测试套件（Public Seam Falsifiable Verification Suite）。
/// 【设计原则】：严格逐条对应 Ticket 05 四项验收标准，直接通过 `ModalLuthieryFacade`、`ChladniNodalFieldSolver` 与底层 C++17 音频桥断言物理声学不变量。
final class Ticket05ModalLuthieryAndChladniTests: XCTestCase {

    // MARK: - Criterion 1: Chladni Zero-Amplitude Contours Across FreeBar / Plate / Membrane

    @MainActor
    func testChladniPrecomputedContoursRefreshAcrossResonatorBodiesAndUndoRedo() throws {
        let config = PolyBoxLaunchConfig(arguments: ["-ui-screen", "luthiery", "-ui-theme", "dark"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.modalLuthieryFacade

        XCTAssertEqual(coordinator.activeWorkbench, .modalLuthiery)
        XCTAssertEqual(facade.activeBodyDescriptor, .kirchhoffOrthotropicPlate)
        XCTAssertFalse(facade.chladniSnapshot.nodalSegments.isEmpty)

        // 依次切换至 Free Bar (0) 与 Circular Membrane (2)，验证预计算节线立即刷新且全部归一化于 [0, 1]^2
        for targetBody in [ResonatorBodyDescriptor.eulerBernoulliFreeBar, ResonatorBodyDescriptor.besselCircularMembrane] {
            try facade.selectResonatorBody(targetBody)
            XCTAssertEqual(facade.activeBodyDescriptor, targetBody)
            XCTAssertFalse(
                facade.chladniSnapshot.nodalSegments.isEmpty,
                "\(targetBody.fullTitle) focused on M\(facade.focusedPartialIndex + 1) must produce non-empty Chladni nodal contours."
            )
            for seg in facade.chladniSnapshot.nodalSegments {
                XCTAssertTrue(seg.startX >= 0.0 && seg.startX <= 1.0 && seg.endY >= 0.0 && seg.endY <= 1.0)
            }
        }

        // 验证多步 Undo 精确回退谐振体边值结构
        coordinator.performUndo()
        XCTAssertEqual(facade.activeBodyDescriptor, .eulerBernoulliFreeBar)
        coordinator.performUndo()
        XCTAssertEqual(facade.activeBodyDescriptor, .kirchhoffOrthotropicPlate)
    }

    // MARK: - Criterion 2: Drag/Snap Strike Onto Chladni Nodal Line Drops Partial > 35 dB + Engine Sync + Undo/Redo

    @MainActor
    func testSnappingStrikeToChladniNodalLineDropsWaterfallPartialOver35dBWithFullUndoRedo() throws {
        let config = PolyBoxLaunchConfig(arguments: ["-ui-testing"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.modalLuthieryFacade
        let bridge = container.audioBridge

        // 在三大谐振体（FreeBar、OrthotropicPlate、CircularMembrane）上逐一验证：
        // 1) 偏心腹点敲击时 M2 (index = 1) 空间耦合活跃；
        // 2) 将敲击准星吸附压在克拉尼节线上时，瀑布谱 M2 泛音柱实时下跌超过 35 dB 且 C++ 音频核同步更新坐标；
        // 3) Undo 一键恢复腹点饱满振幅，Redo 重新压回节线消隐！
        for body in ResonatorBodyDescriptor.allCases {
            try facade.selectResonatorBody(body)
            facade.selectFocusedPartial(1)

            let antinodePt = CGPoint(x: 0.29, y: 0.37)
            try facade.updateStrikeAndPickupNodes(strike: antinodePt, pickup: CGPoint(x: 0.27, y: 0.69))
            let antinodeHeight = facade.waterfallSlices[1].normalizedBarHeight
            let antinodeSuppression = facade.waterfallSlices[1].nodalSuppressionDecibels
            XCTAssertLessThan(antinodeSuppression, 12.0)

            // 一键吸附至当前 M2 克拉尼节线
            try facade.snapStrikeToNearestFocusedNodalLine()
            let nodalSlice = facade.waterfallSlices[1]

            XCTAssertGreaterThan(
                nodalSlice.nodalSuppressionDecibels,
                35.0,
                "\(body.fullTitle) M2 waterfall column must drop by > 35 dB when Strike crosshair lands on its Chladni nodal line (measured \(nodalSlice.nodalSuppressionDecibels) dB)."
            )
            XCTAssertTrue(nodalSlice.isDeeplySuppressedByNode)
            XCTAssertLessThan(nodalSlice.normalizedBarHeight, antinodeHeight * 0.45)

            // 验证底层 C++17 PolyAudioBridge 参数镜像已同步至节线敲击坐标并可正常渲染试听脉冲
            XCTAssertEqual(bridge.readParameter(.strikePositionX), Double(facade.strikePoint.x), accuracy: 1.0e-4)
            XCTAssertEqual(bridge.readParameter(.strikePositionY), Double(facade.strikePoint.y), accuracy: 1.0e-4)
            facade.triggerAuditionStrike()
            let rms = bridge.stepOfflineRender(frames: 512)
            XCTAssertTrue(rms.rmsLeft.isFinite && rms.rmsRight.isFinite)

            // Undo 回退至腹点，验证 > 35 dB 节点消隐解除
            coordinator.performUndo()
            XCTAssertLessThan(facade.waterfallSlices[1].nodalSuppressionDecibels, 12.0)

            // Redo 重新吸附回节线，验证再次恢复 > 35 dB 深度消隐
            coordinator.performRedo()
            XCTAssertGreaterThan(facade.waterfallSlices[1].nodalSuppressionDecibels, 35.0)
        }
    }

    // MARK: - Criterion 3: Hertzian Mallet Hysteresis Loop Area, Contact Microseconds & 24 Materials

    @MainActor
    func testMalletHardnessAndVelocityModulateHysteresisLoopAnd24Materials() throws {
        let config = PolyBoxLaunchConfig(arguments: ["-ui-testing"])
        let container = PolyBoxDependencyContainer(launchConfig: config)
        let coordinator = container.sessionCoordinator
        let facade = container.modalLuthieryFacade

        // 1. 软毛毡槌（hardness = 0.12）对比高刚度淬火槌（hardness = 0.88）：
        //    软毛毡接触微秒时长更长、粘弹性滞回损耗面积占比更高；硬槌接触更短、频谱质心更高
        coordinator.setParameterLive(.malletHardness, rawValue: 0.12)
        facade.setAuditionImpactVelocity(0.45)
        let softReport = facade.hertzianReport
        let softPlot = facade.hysteresisPlot

        coordinator.setParameterLive(.malletHardness, rawValue: 0.88)
        facade.setAuditionImpactVelocity(0.92)
        let hardReport = facade.hertzianReport
        let hardPlot = facade.hysteresisPlot

        XCTAssertGreaterThan(softReport.contactDurationMicroseconds, hardReport.contactDurationMicroseconds)
        XCTAssertGreaterThan(softReport.hysteresisEnergyLossPercent, hardReport.hysteresisEnergyLossPercent)
        XCTAssertGreaterThan(hardReport.spectralCentroidHz, softReport.spectralCentroidHz)
        XCTAssertGreaterThan(hardReport.peakForceNewtons, softReport.peakForceNewtons)
        XCTAssertGreaterThanOrEqual(softPlot.enclosedLoopPolygon.count, 10)
        XCTAssertGreaterThanOrEqual(hardPlot.loadingCurveNormalized.count, 3)
        XCTAssertGreaterThanOrEqual(hardPlot.unloadingCurveNormalized.count, 3)

        // 2. 验证 24 种制琴材料切换可撤销，以及故障诊断修复抽屉（L01 ~ L12）加载故障态与一键参考修复闭环
        XCTAssertEqual(MaterialMechanicsCatalog.allMaterials.count, 24)
        let handpanSteel = MaterialMechanicsCatalog.allMaterials[21]
        try facade.applyAcousticMaterial(handpanSteel)
        XCTAssertEqual(facade.activeMaterial.id, handpanSteel.id)
        XCTAssertEqual(coordinator.value(for: .youngsModulusNormalized), handpanSteel.normalizedEngineStiffness, accuracy: 1.0e-4)

        coordinator.performUndo()
        facade.recomputeAllPrecomputedSnapshots()
        XCTAssertNotEqual(facade.activeMaterial.id, handpanSteel.id)

        // 载入 L01 故障诊断课程，初态必未修复，执行 applyReferenceSolutionForActiveLesson 后 100% 绿灯达标
        let lesson01 = try XCTUnwrap(facade.luthieryFaultLessons.first)
        facade.activateFaultDiagnosisLesson(lesson01)
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, false)

        try facade.applyReferenceSolutionForActiveLesson()
        XCTAssertEqual(facade.activeLessonEvaluation?.isFullyRepaired, true)
    }
}
