import Foundation
import SwiftData

/// 数据存储服务 — 基于 SwiftData
@MainActor
final class StorageService {
    static let shared = StorageService()
    
    private var container: ModelContainer?
    private var context: ModelContext?
    
    var isReady: Bool { container != nil }
    
    func setup() {
        let schema = Schema([ScreenshotItem.self])
        let config = ModelConfiguration(
            "Main",
            schema: schema,
            url: AppGroup.storePath,
            allowsSave: true,
            cloudKitDatabase: .none
        )
        container = try? ModelContainer(for: schema, configurations: config)
        context = container?.mainContext
    }
    
    // MARK: - CRUD
    
    func save(_ item: ScreenshotItem) {
        context?.insert(item)
        try? context?.save()
    }
    
    func delete(_ item: ScreenshotItem) {
        context?.delete(item)
        try? context?.save()
    }
    
    func update() {
        try? context?.save()
    }
    
    func fetchAll() -> [ScreenshotItem] {
        let descriptor = FetchDescriptor<ScreenshotItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? context?.fetch(descriptor)) ?? []
    }
    
    func fetchRecent(limit: Int = 20) -> [ScreenshotItem] {
        var descriptor = FetchDescriptor<ScreenshotItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return (try? context?.fetch(descriptor)) ?? []
    }
    
    /// 导入 Share Extension 传来的内容
    func importSharedContent() -> Int {
        let items = AppGroup.loadSharedContents()
        guard !items.isEmpty else { return 0 }
        
        for shared in items {
            let item = ScreenshotItem(
                title: shared.title,
                imageData: shared.imageData,
                sourceType: shared.sourceType
            )
            save(item)
        }
        
        AppGroup.clearSharedContents()
        return items.count
    }
    
    var itemCount: Int {
        let descriptor = FetchDescriptor<ScreenshotItem>()
        return (try? context?.fetchCount(descriptor)) ?? 0
    }
}
