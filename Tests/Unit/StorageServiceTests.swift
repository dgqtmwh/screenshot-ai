import XCTest
@testable import ScreenshotAI

/// Service 层测试 — 数据存储服务
final class StorageServiceTests: XCTestCase {

    private var storage: StorageService!

    override func setUp() {
        storage = StorageService.shared
        // 清空所有测试数据
        for item in storage.fetchAll() {
            storage.delete(item)
        }
    }

    override func tearDown() {
        for item in storage.fetchAll() {
            storage.delete(item)
        }
    }

    // MARK: - CRUD

    /// 保存后 fetchAll 应返回保存的项目
    func testSaveAndFetch() {
        let item = ScreenshotItem(title: "测试截图", sourceType: "截图")
        storage.save(item)

        let all = storage.fetchAll()
        XCTAssertTrue(all.contains(where: { $0.id == item.id }), "保存后应能查到")
    }

    /// 删除后不应再出现
    func testDeleteRemovesItem() {
        let item = ScreenshotItem(title: "待删除", sourceType: "截图")
        storage.save(item)
        storage.delete(item)

        let all = storage.fetchAll()
        XCTAssertFalse(all.contains(where: { $0.id == item.id }), "删除后不应存在")
    }

    /// fetchAll 按创建时间倒序
    func testFetchAllOrderedByDateDesc() {
        let item1 = ScreenshotItem(title: "最早", sourceType: "截图")
        let item2 = ScreenshotItem(title: "最晚", sourceType: "截图")
        storage.save(item1)
        storage.save(item2)

        let all = storage.fetchAll()
        if let idx1 = all.firstIndex(where: { $0.id == item1.id }),
           let idx2 = all.firstIndex(where: { $0.id == item2.id }) {
            XCTAssertLessThan(idx2, idx1, "后添加的应排在前面")
        }
    }

    /// 保存多个时 count 正确
    func testMultipleSavesCount() {
        for i in 0..<5 {
            storage.save(ScreenshotItem(title: "Item \(i)", sourceType: "截图"))
        }
        XCTAssertGreaterThanOrEqual(storage.itemCount, 5)
    }

    // MARK: - 导入

    /// importSharedContent 为空时应返回 0
    func testImportSharedContent_Empty_ReturnsZero() {
        AppGroup.clearSharedContents()
        let count = storage.importSharedContent()
        XCTAssertEqual(count, 0, "无共享内容时应返回 0")
    }

    // MARK: - Model 创建

    /// ScreenshotItem 初始化应设置默认值
    func testScreenshotItemDefaults() {
        let item = ScreenshotItem(title: "测试", sourceType: "截图")
        XCTAssertNotNil(item.id, "id 应自动生成")
        XCTAssertNil(item.imageData, "imageData 默认为 nil")
        XCTAssertNil(item.recognizedText, "recognizedText 默认为 nil")
        XCTAssertNil(item.aiSummary, "aiSummary 默认为 nil")
        XCTAssertNil(item.keyInfo, "keyInfo 默认为 nil")
    }
}
