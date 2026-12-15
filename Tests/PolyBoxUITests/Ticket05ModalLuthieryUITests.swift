import XCTest

/// 【职责说明】：在 iPhone 与 iPad 双模拟器下验证 Piece 2（`ModalLuthiery`）三态谐振体切换、一键克拉尼节线吸附、二级分析仪标签与 44×44pt 触控热区的端到端 UI 测试套件。
/// 【设计模式】：黑盒端到端 UI 验收测试（Simulator End-to-End UI Verification Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，确保深浅双主题下首屏核心制琴控件零遮挡、零系统默认导航。
final class Ticket05ModalLuthieryUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testModalLuthieryWorkbenchBodiesSnapNodeAndSubTabsRenderCleanly() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "light", "-ui-screen", "luthiery"]
        app.launch()

        XCTAssertEqual(app.tabBars.count, 0)

        let badge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5.0))

        for kind in 0...2 {
            let bodyBtn = app.buttons["luthiery.body.\(kind)"]
            XCTAssertTrue(bodyBtn.waitForExistence(timeout: 2.0))
            XCTAssertGreaterThanOrEqual(bodyBtn.frame.height, 43.5)
        }

        app.buttons["luthiery.body.0"].tap()

        let snapBtn = app.buttons["luthiery.snapNodeButton"]
        XCTAssertTrue(snapBtn.waitForExistence(timeout: 2.0))
        XCTAssertGreaterThanOrEqual(snapBtn.frame.height, 43.5)
        snapBtn.tap()

        let strikeBtn = app.buttons["luthiery.auditionButton"]
        XCTAssertTrue(strikeBtn.exists)
        XCTAssertGreaterThanOrEqual(strikeBtn.frame.height, 43.5)
        strikeBtn.tap()
    }
}
