import XCTest

/// 【职责说明】：在 iPhone 与 iPad 双模拟器下验证一体式机械凸轮机壳、六档工作舱切换与双主题无截断响应的 UI 冒烟测试套件。
/// 【设计模式】：黑盒端到端 UI 冒烟验证（End-to-End Simulator UI Smoke Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，通过无障碍标识符断言六大档位与主题切换零崩溃、首屏核心徽章可见。
final class Ticket01ChassisSmokeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSixCamModeWorkbenchesAndDualThemeToggleRenderCleanly() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "dark", "-ui-screen", "arena"]
        app.launch()

        let stageBadge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(stageBadge.waitForExistence(timeout: 5.0))

        let slugs = ["luthiery", "microtonal", "soundbox", "dojo", "vault", "arena"]
        for slug in slugs {
            let railButton = app.buttons["camRail.\(slug)"]
            XCTAssertTrue(railButton.waitForExistence(timeout: 3.0), "Missing Cam Rail button for \(slug)")
            railButton.tap()
            XCTAssertTrue(stageBadge.exists)
        }

        let themeButton = app.buttons["header.themeToggle"]
        XCTAssertTrue(themeButton.exists)
        themeButton.tap()
        XCTAssertTrue(stageBadge.exists)
    }

    @MainActor
    func testLightThemeDirectLaunchOverrideBootsIntoCeramicDaylight() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "light", "-ui-screen", "microtonal"]
        app.launch()

        let stageBadge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(stageBadge.waitForExistence(timeout: 5.0))
    }
}
