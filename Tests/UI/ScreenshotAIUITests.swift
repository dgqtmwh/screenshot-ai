import XCTest

/// UI 交互测试 — 截屏 AI 主界面
final class ScreenshotAIUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    // MARK: - 页面结构

    /// 导航标题存在
    func testNavigationTitleExists() {
        let nav = app.navigationBars["截屏 AI"]
        XCTAssertTrue(nav.exists, "导航标题应显示'截屏 AI'")
    }

    /// 使用说明卡片存在
    func testHowToUseCardExists() {
        let stepTitle = app.staticTexts["三步使用"]
        XCTAssertTrue(stepTitle.exists, "使用说明应存在")
    }

    /// 快速操作按钮存在
    func testQuickActionButtonsExist() {
        let photoBtn = app.buttons["从相册选"]
        let shortcutBtn = app.buttons["快捷指令"]
        XCTAssertTrue(photoBtn.exists, "相册按钮应存在")
        XCTAssertTrue(shortcutBtn.exists, "快捷指令按钮应存在")
    }

    /// 最近处理区域
    func testEmptyStateShown() {
        let emptyTitle = app.staticTexts["还没有处理过截图"]
        XCTAssertTrue(emptyTitle.exists, "空状态提示应显示")
    }

    // MARK: - 交互

    /// 点击从相册选应弹出照片选择器（无法完全验证，但应不崩溃）
    func testPhotoPickerButtonTappable() {
        let btn = app.buttons["从相册选"]
        XCTAssertTrue(btn.isHittable, "相册按钮应可点击")
    }

    /// 快捷指令按钮可点击
    func testShortcutButtonTappable() {
        let btn = app.buttons["快捷指令"]
        XCTAssertTrue(btn.isHittable, "快捷指令按钮应可点击")
    }

    /// 清空按钮初始状态下应禁用（无数据时）
    func testClearButtonDisabledWhenEmpty() {
        let btn = app.buttons["清空"]
        // 没有数据时清空按钮应不可用或隐藏
        if btn.exists {
            XCTAssertFalse(btn.isEnabled, "无数据时清空按钮应禁用")
        }
    }

    // MARK: - 功能验证

    /// 长按清空后回到空状态（如果有数据的话）
    func testClearFlow() {
        // 注：此测试依赖有数据的前提
        // 核心验证 UI 不崩溃
        app.buttons["清空"].tapIfExists()
    }
}

extension XCUIElement {
    func tapIfExists() {
        if exists && isHittable { tap() }
    }
}
