import Foundation
import SwiftData

/// 核心数据模型 — 一张被 AI 处理的截图
@Model
final class ScreenshotItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var sourceType: String
    var createdAt: Date
    
    // 截图数据
    var imageData: Data?
    
    // AI 处理结果
    var recognizedText: String?
    var aiSummary: String?
    var keyInfo: String?
    
    init(
        title: String,
        imageData: Data? = nil,
        recognizedText: String? = nil,
        aiSummary: String? = nil,
        keyInfo: String? = nil,
        sourceType: String = "截图"
    ) {
        self.id = UUID()
        self.title = title
        self.imageData = imageData
        self.recognizedText = recognizedText
        self.aiSummary = aiSummary
        self.keyInfo = keyInfo
        self.sourceType = sourceType
        self.createdAt = Date()
    }
}
