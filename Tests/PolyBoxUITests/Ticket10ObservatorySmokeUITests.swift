import XCTest

/// 【职责说明】：端到端验证科学天文台（`ScientificObservatoryRootView`）的入口热区尺寸、全屏展开、跨实验翼切换与安全返回主舞台的冒烟测试套件。
/// 【设计模式】：黑盒端到端 UI 冒烟测试（Simulator End-to-End Smoke Test Suite）。
/// 【设计原则】：遵循用户可观测行为验证原则，确保零系统 `UITabBar`、入口按钮满足 `>= 44×44pt` Apple HIG 触控门禁且多翼切换与关闭回流稳定。
final class Ticket10ObservatorySmokeUITests: XCTestCase {

    /// 配置失败即停策略以精确定位首处交互回归
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// 验证从主舞台点击入口进入科学天文台、依次切换 4 个代表性实验翼并关闭回到主舞台的完整闭环
    @MainActor
    func testScientificObservatoryLaunchWingsAndDismissal() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing", "-ui-theme", "dark", "-ui-screen", "arena"]
        app.launch()

        // 1. 严禁任何系统默认 TabBar 存在
        XCTAssertEqual(app.tabBars.count, 0, "PolyBox must use HorologyCamModeRail with zero system UITabBar.")

        // 2. 校验科学天文台入口按钮存在且触控热区 >= 44×44pt，随后点击进入
        let observatoryButton = app.buttons["header.scientificObservatory"]
        XCTAssertTrue(observatoryButton.waitForExistence(timeout: 5.0))
        XCTAssertGreaterThanOrEqual(observatoryButton.frame.width, 43.5)
        XCTAssertGreaterThanOrEqual(observatoryButton.frame.height, 43.5)
        observatoryButton.tap()

        // 3. 等待天文台关闭按钮出现，确认全屏面板展开
        let closeButton = app.buttons["observatory.closeButton"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5.0))

        // 4. 依次切换至少 4 个代表性实验翼（0、6、14、15）
        let wingIndices = [0, 6, 14, 15]
        for wingIndex in wingIndices {
            let wingButton = app.buttons["observatory.wing.\(wingIndex)"]
            XCTAssertTrue(wingButton.waitForExistence(timeout: 3.0), "Expected observatory.wing.\(wingIndex) to exist.")
            wingButton.tap()
        }

        // 5. 关闭科学天文台并断言主舞台工作舱标识恢复可见
        XCTAssertTrue(closeButton.waitForExistence(timeout: 3.0))
        closeButton.tap()

        let stageBadge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(stageBadge.waitForExistence(timeout: 5.0))
    }
}
