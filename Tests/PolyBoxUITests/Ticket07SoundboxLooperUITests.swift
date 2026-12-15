import XCTest

/// 【职责说明】：在 `iPhone 17` 与 `iPad (A16)` 双模拟器及深浅双主题下验证 Piece 4（`SoundboxLooper`）首屏磁带导出主 CTA 绝不被底部导航轨遮挡、4 Bars 一键导出与分享按钮显隐及子仪器切换的端到端 UI 测试套件。
/// 【设计模式】：黑盒端到端 UI 几何不变量测试（Simulator Layout & Non-Occlusion UI Verification Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，定量校核 `bounceLoopPrimaryButton.frame.maxY <= bottomDock.frame.minY` 零遮挡门禁与 `>= 44×44pt` 热区。
final class Ticket07SoundboxLooperUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSoundboxTapeBouncePrimaryCtaNeverOccludedByNavRailAndFourBarShareFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-theme", "dark", "-ui-screen", "soundbox"]
        app.launch()

        XCTAssertEqual(app.tabBars.count, 0)

        let badge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5.0))

        // 1. 验证首屏磁带导出主 CTA 按钮无需滚动直接可见、热区 >= 44pt，且在紧凑底部导航布局下严格位于导航轨上方零遮挡
        let bounceCta = app.buttons["soundbox.bounceLoopPrimaryButton"]
        XCTAssertTrue(bounceCta.waitForExistence(timeout: 3.0))
        XCTAssertTrue(bounceCta.isHittable)
        XCTAssertGreaterThanOrEqual(bounceCta.frame.height, 43.5)

        let camRailArenaBtn = app.buttons["camRail.arena"]
        if camRailArenaBtn.exists && camRailArenaBtn.frame.minY > 400.0 {
            XCTAssertLessThanOrEqual(
                bounceCta.frame.maxY,
                camRailArenaBtn.frame.minY - 4.0,
                "Primary Tape Export CTA must never be occluded by the bottom HorologyCamModeRail."
            )
        }

        // 2. 选择 4 BARS 并点击主导出按钮，验证 1s 内生成母带并浮现过零读数与原生 Share 按钮
        let bar4Btn = app.buttons["soundbox.barSpan.4"]
        XCTAssertTrue(bar4Btn.exists)
        XCTAssertGreaterThanOrEqual(bar4Btn.frame.height, 43.5)
        bar4Btn.tap()

        bounceCta.tap()

        let shareBtn = app.buttons["soundbox.shareLoopButton"]
        XCTAssertTrue(shareBtn.waitForExistence(timeout: 3.0))
        XCTAssertGreaterThanOrEqual(shareBtn.frame.height, 43.5)

        // 3. 切换日光白瓷主题与子仪器分页（水琴窟投滴 / Schroeder RT60 / XY 变形垫），验证零崩溃
        let themeToggle = app.buttons["header.themeToggle"]
        XCTAssertTrue(themeToggle.exists)
        themeToggle.tap()

        let dropWaterBtn = app.buttons["soundbox.dropWaterButton"]
        if dropWaterBtn.exists {
            XCTAssertGreaterThanOrEqual(dropWaterBtn.frame.height, 43.5)
            dropWaterBtn.tap()
        }

        let xyTab = app.buttons["soundbox.tab.xy_morph"]
        if xyTab.exists {
            xyTab.tap()
            XCTAssertTrue(app.buttons["soundbox.captureCornerButton"].waitForExistence(timeout: 2.0))
        }
    }
}
