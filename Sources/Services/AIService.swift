import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

/// AI 服务 — 截图 OCR + AI 分析
actor AIService {
    static let shared = AIService()
    
    /// 处理截图：OCR 识别 → AI 摘要 → 提取关键信息
    func processScreenshot(_ text: String) async -> (summary: String, keyInfo: String) {
        if #available(iOS 26, *), canImport(FoundationModels) {
            return await foundationModelsProcess(text)
        } else {
            return fallbackProcess(text)
        }
    }
    
    // MARK: - Foundation Models (iOS 26+)
    
    @available(iOS 26, *)
    private func foundationModelsProcess(_ text: String) async -> (summary: String, keyInfo: String) {
        #if canImport(FoundationModels)
        do {
            let model = FMGenerativeModel(
                configuration: .init(model: .appleFoundation)
            )
            
            // 摘要
            let summaryPrompt = """
            请为以下截图内容生成一段简洁的中文摘要（50字以内），
            概括核心信息：
            
            \(text)
            """
            let summaryResult = try await model.generateContent(summaryPrompt)
            let summary = summaryResult.text
            
            // 关键信息
            let keyInfoPrompt = """
            从以下截图内容中提取关键信息（如：时间、地点、人物、数据、待办事项等），
            用简洁的中文列出：
            
            \(text)
            """
            let keyInfoResult = try await model.generateContent(keyInfoPrompt)
            let keyInfo = keyInfoResult.text
            
            return (summary, keyInfo)
        } catch {
            return fallbackProcess(text)
        }
        #else
        return fallbackProcess(text)
        #endif
    }
    
    // MARK: - 降级方案
    
    private func fallbackProcess(_ text: String) -> (summary: String, keyInfo: String) {
        let cleaned = text
            .replacingOccurrences(of: "\\n", with: " ")
            .trimmingCharacters(in: .whitespaces)
        
        // 简洁摘要
        let summary: String
        if cleaned.count <= 60 {
            summary = cleaned
        } else {
            summary = String(cleaned.prefix(60)) + "..."
        }
        
        // 提取关键信息：找数字、日期、特殊格式
        var infoParts: [String] = []
        
        // 查找数字（金额、百分比、数量等）
        let numberPattern = try? NSRegularExpression(pattern: "[0-9]+(?:\\.[0-9]+)?%?")
        let range = NSRange(cleaned.startIndex..., in: cleaned)
        if let matches = numberPattern?.matches(in: cleaned, range: range) {
            let numbers = matches.prefix(3).map {
                String(cleaned[Range($0.range, in: cleaned)!])
            }
            if !numbers.isEmpty {
                infoParts.append("数据: " + numbers.joined(separator: ", "))
            }
        }
        
        // 找包含"重要|关键|注意|提醒"的句子
        let sentences = cleaned.components(separatedBy: "。")
        for sentence in sentences {
            let trimmed = sentence.trimmingCharacters(in: .whitespaces)
            if trimmed.contains("重要") || trimmed.contains("关键") || 
               trimmed.contains("注意") || trimmed.contains("提醒") ||
               trimmed.contains("截止") || trimmed.contains("期限") {
                infoParts.append(String(trimmed.prefix(50)))
                if infoParts.count >= 3 { break }
            }
        }
        
        let keyInfo = infoParts.isEmpty ? "未提取到结构化关键信息" : infoParts.joined(separator: "\n")
        
        return (summary, keyInfo)
    }
}
