import Foundation

/// App Group 配置 — 主 App 与 Share Extension 共享数据
enum AppGroup {
    static let identifier = "group.com.screenshotai.app"
    
    static var containerURL: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)!
    }
    
    static var storePath: URL {
        containerURL.appendingPathComponent("data.store")
    }
    
    static func saveSharedContent(_ content: ScreenshotContent) {
        var items = loadSharedContents()
        items.append(content)
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults(suiteName: identifier)?.set(data, forKey: "shared_contents")
        }
    }
    
    static func loadSharedContents() -> [ScreenshotContent] {
        guard let data = UserDefaults(suiteName: identifier)?.data(forKey: "shared_contents"),
              let items = try? JSONDecoder().decode([ScreenshotContent].self, from: data)
        else { return [] }
        return items
    }
    
    static func clearSharedContents() {
        UserDefaults(suiteName: identifier)?.removeObject(forKey: "shared_contents")
    }
}

/// Share Extension → 主App 的中间传输结构
struct ScreenshotContent: Codable {
    let id: UUID
    let title: String
    let url: String?
    let text: String?
    let imageData: Data?
    let sourceType: String
    let sharedAt: Date
    
    init(title: String, url: String? = nil, text: String? = nil, imageData: Data? = nil, sourceType: String = "截图") {
        self.id = UUID()
        self.title = title
        self.url = url
        self.text = text
        self.imageData = imageData
        self.sourceType = sourceType
        self.sharedAt = Date()
    }
}
