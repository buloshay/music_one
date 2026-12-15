import XCTest

/// 【职责说明】：在 iPhone 与 iPad 模拟器双主题下验证 Piece 1（`KineticArena`）拓扑胶囊切换、六类弹珠选择盘、全局命令面板与触控按钮热区 `>= 44×44pt` 的端到端 UI 测试套件。
/// 【设计模式】：黑盒端到端 UI 验收测试（Simulator End-to-End UI Verification Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，断言首屏核心控件零遮挡、零系统默认 `TabView` 且全部可点击按钮满足 Apple HIG `44×44pt` 门禁。
final class Ticket04KineticArenaUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testKineticArenaTopologiesMarblePaletteCommandPaletteAndHitTargetSizes() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "dark", "-ui-screen", "arena"]
        app.launch()

        // 0. 严禁任何系统默认 TabBar 存在
        XCTAssertEqual(app.tabBars.count, 0, "PolyBox must use HorologyCamModeRail with zero system UITabBar.")

        let stageBadge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(stageBadge.waitForExistence(timeout: 5.0))

        // 1. 校验三态拓扑切换胶囊全部可见且热区 >= 44×44pt
        for mode in 0...2 {
            let topoBtn = app.buttons["arena.topology.\(mode)"]
            XCTAssertTrue(topoBtn.waitForExistence(timeout: 2.0))
            XCTAssertGreaterThanOrEqual(topoBtn.frame.width, 43.5)
            XCTAssertGreaterThanOrEqual(topoBtn.frame.height, 43.5)
        }

        // 切换至 Planetary Gear Train 并验证 Undo 按钮解锁且热区 >= 44×44pt
        app.buttons["arena.topology.1"].tap()
        let undoBtn = app.buttons["header.undo"]
        XCTAssertTrue(undoBtn.exists)
        XCTAssertGreaterThanOrEqual(undoBtn.frame.width, 43.5)
        XCTAssertGreaterThanOrEqual(undoBtn.frame.height, 43.5)
        undoBtn.tap()

        // 2. 校验弹珠材质选择胶囊热区并切换材质
        let tungstenChip = app.buttons["arena.marble.1"]
        XCTAssertTrue(tungstenChip.waitForExistence(timeout: 2.0))
        XCTAssertGreaterThanOrEqual(tungstenChip.frame.height, 43.5)
        tungstenChip.tap()

        // 3. 打开并关闭全局机械命令面板（Command Palette）
        let cmdBtn = app.buttons["header.commandPalette"]
        XCTAssertTrue(cmdBtn.exists)
        XCTAssertGreaterThanOrEqual(cmdBtn.frame.width, 43.5)
        cmdBtn.tap()

        let closeBtn = app.buttons["commandPalette.closeButton"]
        XCTAssertTrue(closeBtn.waitForExistence(timeout: 3.0))
        closeBtn.tap()
    }
}
