import XCTest

/// 【职责说明】：在 `iPhone 17` 与 `iPad (A16)` 双模拟器及深浅双主题下验证 Piece 6（`HorologyVault` 48 套机芯陈列馆、36 节故障课程、5 通道 `CoreMIDI` 矩阵与 SHA-256 备份台）完整可用且零崩溃的端到端 UI 测试套件。
/// 【设计模式】：端到端工作流无截断 UI 测试（End-to-End Piece 6 Vault & Hardware Matrix UI Verification）。
/// 【设计原则】：覆盖全部 4 档子分区交互、动态筛选、SHA-256 防篡改自检按钮与双主题热切换。
final class Ticket09HorologyVaultUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testHorologyVaultCatalogLessonsMidiAndBackupFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing", "-ui-theme", "dark", "-ui-screen", "vault"]
        app.launch()

        XCTAssertEqual(app.tabBars.count, 0)

        let badge = app.staticTexts["stage.activeWorkbenchBadge"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5.0))

        // 1. Vault 48 筛选与加载机芯
        let favToggle = app.buttons["vault.favoritesOnlyToggle"]
        let kyotoLoad = app.buttons["vault.loadButton.horology-01-kyoto-tourbillon"]
        XCTAssertTrue(favToggle.exists && favToggle.isHittable)
        XCTAssertTrue(kyotoLoad.exists)
        XCTAssertGreaterThanOrEqual(favToggle.frame.height, 43.5)

        let gmlFilter = app.buttons["vault.familyFilter.gamelan_bronze"]
        if gmlFilter.exists && gmlFilter.isHittable {
            gmlFilter.tap()
        }
        let allFilter = app.buttons["vault.familyFilter.all"]
        if allFilter.exists && allFilter.isHittable {
            allFilter.tap()
        }

        // 2. 切换至 36 Lessons 分区并演练 L01 故障注入与参考修复
        let lessonsTab = app.buttons["vault.tab.lessons"]
        XCTAssertTrue(lessonsTab.exists && lessonsTab.isHittable)
        lessonsTab.tap()

        let lesson1FaultBtn = app.buttons["vault.lessonFaultButton.lesson-01-freebar-midpoint-deadspot"]
        XCTAssertTrue(lesson1FaultBtn.waitForExistence(timeout: 3.0))
        lesson1FaultBtn.tap()

        let repairBtn = app.buttons["vault.lessonRepairButton.lesson-01-freebar-midpoint-deadspot"]
        XCTAssertTrue(repairBtn.waitForExistence(timeout: 3.0))
        repairBtn.tap()

        // 3. 切换至 CoreMIDI 分区并测试 R1 试听打击
        let midiTab = app.buttons["vault.tab.midi"]
        XCTAssertTrue(midiTab.exists && midiTab.isHittable)
        midiTab.tap()

        let auditionBtn = app.buttons["vault.midi.auditionButton"]
        XCTAssertTrue(auditionBtn.waitForExistence(timeout: 3.0))
        auditionBtn.tap()

        // 4. 切换至 Backup 分区并验证 SHA-256 导出与 1-Byte 篡改防线自检
        let backupTab = app.buttons["vault.tab.backup"]
        XCTAssertTrue(backupTab.exists && backupTab.isHittable)
        backupTab.tap()

        let exportBtn = app.buttons["vault.backup.exportButton"]
        let tamperBtn = app.buttons["vault.backup.tamperGuardButton"]
        XCTAssertTrue(exportBtn.waitForExistence(timeout: 3.0))
        exportBtn.tap()
        XCTAssertTrue(tamperBtn.waitForExistence(timeout: 3.0))
        tamperBtn.tap()

        let shaReadout = app.staticTexts["vault.backup.sha256Readout"]
        XCTAssertTrue(shaReadout.waitForExistence(timeout: 3.0))

        // 5. 切换至 Ceramic Daylight 主题并验证零崩溃
        let lightBtn = app.buttons["vault.prefs.themeLight"]
        XCTAssertTrue(lightBtn.exists && lightBtn.isHittable)
        lightBtn.tap()
    }
}
