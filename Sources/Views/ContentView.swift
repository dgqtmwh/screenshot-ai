import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ScreenshotViewModel()
    @State private var showPhotoPicker = false
    @State private var selectedConfig = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 使用说明
                    howToUseCard
                    
                    // 快速操作
                    quickActions
                    
                    // 最近处理
                    if !viewModel.items.isEmpty {
                        recentSection
                    } else {
                        emptyState
                    }
                }
                .padding()
            }
            .background(Color(.systemGray6).ignoresSafeArea())
            .navigationTitle("截屏 AI")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("清空") { viewModel.clearAll() }
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // MARK: - 使用说明
    
    private var howToUseCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.accentColor)
                Text("三步使用")
                    .font(.headline)
            }
            
            HStack(spacing: 0) {
                stepView(number: "1", icon: "camera.viewfinder", text: "截屏")
                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
                stepView(number: "2", icon: "square.and.arrow.up", text: "分享 → 截屏 AI")
                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
                stepView(number: "3", icon: "doc.text.magnifyingglass", text: "AI 自动处理")
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    private func stepView(number: String, icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 36, height: 36)
                Text(number)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
            }
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
            Text(text)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 快速操作
    
    private var quickActions: some View {
        HStack(spacing: 12) {
            Button {
                showPhotoPicker = true
            } label: {
                quickActionButton(
                    icon: "photo.on.rectangle",
                    title: "从相册选",
                    subtitle: "处理已有截图"
                )
            }
            
            Button {
                selectedConfig = true
            } label: {
                quickActionButton(
                    icon: "switch.2",
                    title: "快捷指令",
                    subtitle: "设置快捷入口"
                )
            }
        }
    }
    
    private func quickActionButton(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            Text(title)
                .font(.subheadline.weight(.medium))
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    // MARK: - 最近处理
    
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近处理")
                .font(.headline)
            
            LazyVStack(spacing: 10) {
                ForEach(viewModel.items) { item in
                    ScreenshotCard(item: item)
                }
            }
        }
    }
    
    // MARK: - 空状态
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 48))
                .foregroundColor(.secondary.opacity(0.5))
            Text("还没有处理过截图")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("截屏后点击左下角缩略图\n选择「截屏 AI」即可自动处理")
                .font(.subheadline)
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
}

// MARK: - 截图卡片

struct ScreenshotCard: View {
    let item: ScreenshotItem
    @State private var showDetail = false
    
    var body: some View {
        Button {
            showDetail = true
        } label: {
            HStack(spacing: 12) {
                // 缩略图
                if let data = item.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray5))
                        .frame(width: 60, height: 60)
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundColor(.secondary)
                        }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                    
                    if let summary = item.aiSummary {
                        Text(summary)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2)
                        .foregroundColor(Color(.tertiaryLabel))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Color(.tertiaryLabel))
            }
            .padding(12)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            ScreenshotDetailView(item: item)
        }
    }
}

// MARK: - 详情页

struct ScreenshotDetailView: View {
    let item: ScreenshotItem
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 原图
                    if let data = item.imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    // AI 结果
                    if let text = item.recognizedText {
                        AIResultSection(label: "📝 识别文字", content: text)
                    }
                    
                    if let summary = item.aiSummary {
                        AIResultSection(label: "🤖 AI 摘要", content: summary)
                    }
                    
                    if let keyInfo = item.keyInfo {
                        AIResultSection(label: "🔑 关键信息", content: keyInfo)
                    }
                    
                    // 复制按钮
                    HStack(spacing: 12) {
                        Button {
                            let all = [item.recognizedText, item.aiSummary, item.keyInfo]
                                .compactMap { $0 }
                                .joined(separator: "\n\n")
                            UIPasteboard.general.string = all
                            copied = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                copied = false
                            }
                        } label: {
                            Label(copied ? "已复制" : "复制全部", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGray6))
            .navigationTitle("详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

struct AIResultSection: View {
    let label: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline.weight(.semibold))
            
            Text(content)
                .font(.body)
                .lineSpacing(4)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

// MARK: - ViewModel

@MainActor
class ScreenshotViewModel: ObservableObject {
    @Published var items: [ScreenshotItem] = []
    
    init() {
        refresh()
    }
    
    func refresh() {
        items = StorageService.shared.fetchAll()
    }
    
    func clearAll() {
        for item in items {
            StorageService.shared.delete(item)
        }
        refresh()
    }
}

#Preview {
    ContentView()
}
