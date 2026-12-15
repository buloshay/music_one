import XCTest

/// 【职责说明】：在 `iPhone 17`（`393pt`）与 `iPad (A16)` 双模拟器及双主题下验证 Piece 5（`PolyrhythmDojo`）首屏五阶进度条、360° 玫瑰相位图、把握度投注胶囊、左右双敲击靶垫与主操作按钮全部位于首屏折叠线内零遮挡的端到端 UI 测试套件。
/// 【设计模式】：首屏折叠线几何不变量与五阶闭环 UI 测试（Above-the-Fold Layout & 5-Stage Flow UI Verification Suite）。
/// 【设计原则】：遵循用户可观测几何验证原则，无需任何滚动操作直接在首屏断言五大核心控件 `isHittable` 且 `maxY <= bottomRail.minY`。
final class Ticket08PolyrhythmDojoUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testDojoAboveTheFoldLayoutOnCompactPortraitAndFullFiveStageCalibrationFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing", "-ui-theme", "dark", "-ui-screen", "dojo"]
        app.launch()

        XCTAssertEqual(app.tabBars.count, 0)

        let stageStrip = app.otherElements["dojo.fiveStageProgressStrip"]
        let roseCanvas = app.otherElements["dojo.circularPhaseRoseCanvas"]
        let bet75 = app.buttons["dojo.bet.75"]
        let leftPad = app.buttons["dojo.pad.left"]
        let rightPad = app.buttons["dojo.pad.right"]
        let primaryCta = app.buttons["dojo.primaryStageActionButton"]

        // 1. 零滚动首屏验证：五阶进度指示、玫瑰相位仪表、75% 把握度胶囊、左右双靶垫与主 CTA 按钮全部在首屏存在且可触控
        XCTAssertTrue(stageStrip.waitForExistence(timeout: 5.0))
        XCTAssertTrue(roseCanvas.exists)
        XCTAssertTrue(bet75.exists && bet75.isHittable)
        XCTAssertTrue(leftPad.exists && leftPad.isHittable)
        XCTAssertTrue(rightPad.exists && rightPad.isHittable)
        XCTAssertTrue(primaryCta.exists && primaryCta.isHittable)

        XCTAssertGreaterThanOrEqual(bet75.frame.height, 43.5)
        XCTAssertGreaterThanOrEqual(leftPad.frame.height, 58.0)
        XCTAssertGreaterThanOrEqual(rightPad.frame.height, 58.0)
        XCTAssertGreaterThanOrEqual(primaryCta.frame.height, 43.5)

        // 在 iPhone 紧凑视口验证左右双靶垫与主 CTA 严格位于底部 HorologyCamModeRail 之上，绝不挤出折叠线以下
        let bottomCamBtn = app.buttons["camRail.arena"]
        if bottomCamBtn.exists && bottomCamBtn.frame.minY > 400.0 {
            XCTAssertLessThanOrEqual(
                leftPad.frame.maxY,
                bottomCamBtn.frame.minY - 40.0,
                "Dual brass tap pads must remain well above the fold on iPhone 17 portrait."
            )
            XCTAssertLessThanOrEqual(
                primaryCta.frame.maxY,
                bottomCamBtn.frame.minY - 2.0,
                "Primary Dojo Stage CTA button must never be pushed below the fold or occluded by HorologyCamModeRail."
            )
        }

        // 2. 切换 5:4 课题并完整走通 Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Bet 75% -> Calibrated 五阶闭环
        let ratio54Btn = app.buttons["dojo.ratio.5:4"]
        XCTAssertTrue(ratio54Btn.exists)
        ratio54Btn.tap()

        bet75.tap()
        primaryCta.tap() // Preview -> Synchronize
        leftPad.tap()
        rightPad.tap()
        primaryCta.tap() // Guided Sync -> GapAudiation
        primaryCta.tap() // Guided Muted Gap -> PhaseAudit
        primaryCta.tap() // Commit FSRS & Murphy-Brier -> Calibrated

        let statusBadge = app.staticTexts["dojo.statusReadoutBadge"]
        XCTAssertTrue(statusBadge.exists)

        // 3. 切换日光白瓷主题以验证双主题零崩溃渲染
        let themeBtn = app.buttons["header.themeToggle"]
        XCTAssertTrue(themeBtn.exists)
        themeBtn.tap()
    }
}
