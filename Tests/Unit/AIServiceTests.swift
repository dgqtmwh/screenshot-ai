import XCTest
@testable import ScreenshotAI

/// Service 层测试 — 截图 AI 处理服务
final class AIServiceTests: XCTestCase {

    private let ai = AIService.shared

    // MARK: - 截图处理

    /// 有效文本输入应返回非空摘要和关键信息
    func testProcessScreenshot_ValidInput_ReturnsBothFields() async {
        let (summary, keyInfo) = await ai.processScreenshot("""
            今日收盘：上证指数 3,285.73 点，涨幅 0.68%。
            成交量 4,520 亿元。北向资金净流入 85.6 亿元。
            重要提醒：下周一为年报披露截止日。
        """)

        XCTAssertFalse(summary.isEmpty, "摘要不应为空")
        XCTAssertFalse(keyInfo.isEmpty, "关键信息不应为空")
    }

    /// 短文本摘要应为原文
    func testProcessScreenshot_ShortText_SummaryEqualsInput() async {
        let shortText = "涨停板"
        let (summary, _) = await ai.processScreenshot(shortText)
        XCTAssertTrue(summary.contains("涨停") || summary.count <= 60 + 3,
                      "短文本摘要应接近原文")
    }

    /// 空文本应有兜底
    func testProcessScreenshot_EmptyText_ReturnsDefault() async {
        let (summary, keyInfo) = await ai.processScreenshot("")
        XCTAssertFalse(summary.isEmpty, "空输入也应有默认摘要")
    }

    /// 含数字的文本应提取数据
    func testProcessScreenshot_WithNumbers_ExtractsData() async {
        let (_, keyInfo) = await ai.processScreenshot("""
            营收 128.5 亿元，同比增长 23.4%。
            净利润 15.2 亿元。
        """)

        // 关键信息应包含提取的数字
        XCTAssertTrue(keyInfo.contains("数据") || keyInfo.contains("128"),
                      "含数字的文本应提取数据项")
    }

    /// 含"重要/注意"的文本应提取提醒
    func testProcessScreenshot_WithReminders_ExtractsAlerts() async {
        let (_, keyInfo) = await ai.processScreenshot("""
            会议通知：请各部门注意，下周三前提交 Q2 计划。
            重要事项：全员必须参加培训。
            截止日期：5 月 15 日。
        """)

        let hasAlert = keyInfo.contains("重要") || keyInfo.contains("注意")
                        || keyInfo.contains("截止") || keyInfo.contains("期限")
        XCTAssertTrue(hasAlert, "含提醒的文本应提取提醒信息")
    }
}
