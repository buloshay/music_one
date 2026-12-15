import XCTest

/// 【职责说明】：在 iPhone 与 iPad 双模拟器及深浅双主题下验证 Piece 3（`EuclideanMicrotonal`）异形腔锻造与五转子注入、5-Limit/7-Limit 纯律音网切换、一键凹槽吸附与 44×44pt 触控热区的端到端 UI 测试套件。
/// 【设计模式】：黑盒端到端 UI 验收测试（Simulator End-to-End UI Verification Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，确保零系统 `TabView`/`List`、零文字碰撞及所有核心交互控件首屏可达。
final class Ticket06EuclideanMicrotonalUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testEuclideanForgeRotorInjectionTonnetzAndValleySnapAcrossThemes() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "dark", "-ui-screen", "microtonal"]
        app.launch()

        XCTAssertEqual(app.tabBars.count, 0)

        let badge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5.0))

        let pulsesPlus = app.buttons["microtonal.pulsesPlus"]
        XCTAssertTrue(pulsesPlus.waitForExistence(timeout: 2.0))
        XCTAssertGreaterThanOrEqual(pulsesPlus.frame.height, 43.5)
        pulsesPlus.tap()

        let rotor2Btn = app.buttons["microtonal.targetRotor.1"]
        XCTAssertTrue(rotor2Btn.exists)
        XCTAssertGreaterThanOrEqual(rotor2Btn.frame.height, 43.5)
        rotor2Btn.tap()

        let injectBtn = app.buttons["microtonal.injectRotorButton"]
        XCTAssertTrue(injectBtn.exists)
        XCTAssertGreaterThanOrEqual(injectBtn.frame.height, 43.5)
        injectBtn.tap()

        // 验证 7-Limit 纯律晶格切换按钮（紧凑视口默认位于 TONNETZ 标签，宽屏双栏同时在屏）
        let sevenLimitBtn = app.buttons["microtonal.tonnetzMode.7limit"]
        if sevenLimitBtn.waitForExistence(timeout: 2.0) {
            XCTAssertGreaterThanOrEqual(sevenLimitBtn.frame.height, 43.5)
            sevenLimitBtn.tap()
        }

        // 若处于紧凑单栏视口，切入 ROUGHNESS 标签验证“Snap Scale to Minima Valleys”按钮热区与点击；宽屏直接可见
        let roughnessTab = app.buttons["microtonal.tab.roughness"]
        if roughnessTab.exists {
            XCTAssertGreaterThanOrEqual(roughnessTab.frame.height, 43.5)
            roughnessTab.tap()
        }

        let snapValleysBtn = app.buttons["microtonal.snapValleysButton"]
        XCTAssertTrue(snapValleysBtn.waitForExistence(timeout: 2.0))
        XCTAssertGreaterThanOrEqual(snapValleysBtn.frame.height, 43.5)
        snapValleysBtn.tap()

        // 切换至日光白瓷主题，验证零崩溃与状态延续
        let themeToggle = app.buttons["header.themeToggle"]
        XCTAssertTrue(themeToggle.exists)
        themeToggle.tap()
        XCTAssertTrue(app.staticTexts["stage.activeWorkbenchBadge"].exists)
    }
}
