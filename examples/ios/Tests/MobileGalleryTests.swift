import XCTest

final class MobileGalleryTests: XCTestCase {
    private let app = XCUIApplication(bundleIdentifier: "dev.scoop.mobilegallery")

    private func find(_ text: String) -> XCUIElement {
        let predicate = NSPredicate(format: "label BEGINSWITH %@ OR identifier == %@", text, text)
        let element = app.descendants(matching: .any).matching(predicate).firstMatch
        XCTAssertTrue(element.waitForExistence(timeout: 6), app.debugDescription)
        return element
    }

    private func capture(_ name: String) {
        let snapshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        snapshot.name = name
        snapshot.lifetime = .keepAlways
        add(snapshot)
    }

    func testDateSheet() {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        find("日期与时间").tap()
        find("调整预约时间").tap()
        _ = find("保存")
        capture("Date")
        find("取消").tap()
        _ = find("调整预约时间")
    }

    func testNavigation() {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launch()
        find("自适应布局").tap()
        _ = find("竖屏")
        capture("Layout")
        find("打开收件箱").tap()
        find("所有录音").tap()
        find("春日街景").tap()
        _ = find("录音详情")
        capture("Detail")
        XCUIDevice.shared.orientation = .landscapeLeft
        _ = find("周五例会")
        _ = find("录音详情")
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        capture("Landscape")
        XCUIDevice.shared.orientation = .portrait
        _ = find("录音详情")
        find("返回").tap()
        _ = find("周五例会")
        find("返回").tap()
        _ = find("个人收藏")
        find("返回").tap()
        _ = find("当前窗口")
        find("返回").tap()
        find("手势与菜单").tap()
        find("添加录音").tap()
        _ = find("导入一条示例")
        capture("Sheet")
    }
}
