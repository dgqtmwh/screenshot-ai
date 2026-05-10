import UIKit
import UniformTypeIdentifiers

/// Share Extension — 接收截图/图片并用 AI 处理
class ShareViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        handleSharedContent()
    }
    
    private func handleSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let attachments = extensionItem.attachments else {
            complete()
            return
        }
        
        // 优先处理图片（截屏）
        if attachments.contains(where: { $0.hasItemConformingToTypeIdentifier(UTType.image.identifier) }) {
            loadImage(from: attachments)
            return
        }
        
        // 也可以处理文本
        if attachments.contains(where: { $0.hasItemConformingToTypeIdentifier(UTType.text.identifier) }) {
            loadText(from: attachments)
            return
        }
        
        // 也可以处理 URL
        if attachments.contains(where: { $0.hasItemConformingToTypeIdentifier(UTType.url.identifier) }) {
            loadURL(from: attachments)
            return
        }
        
        complete()
    }
    
    private func loadImage(from attachments: [NSItemProvider]) {
        guard let provider = attachments.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.image.identifier)
        }) else {
            complete()
            return
        }
        
        provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { [weak self] (item, error) in
            let imageData: Data?
            if let url = item as? URL {
                imageData = try? Data(contentsOf: url)
            } else if let image = item as? UIImage {
                imageData = image.jpegData(compressionQuality: 0.8)
            } else {
                imageData = nil
            }
            
            let content = ScreenshotContent(
                title: "截图 \(Date().formatted(date: .omitted, time: .shortened))",
                imageData: imageData,
                sourceType: "截图"
            )
            AppGroup.saveSharedContent(content)
            self?.complete()
        }
    }
    
    private func loadText(from attachments: [NSItemProvider]) {
        guard let provider = attachments.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.text.identifier)
        }) else {
            complete()
            return
        }
        
        provider.loadItem(forTypeIdentifier: UTType.text.identifier, options: nil) { [weak self] (item, _) in
            let text = item as? String ?? ""
            let content = ScreenshotContent(
                title: String(text.prefix(100)),
                text: text,
                sourceType: "文本"
            )
            AppGroup.saveSharedContent(content)
            self?.complete()
        }
    }
    
    private func loadURL(from attachments: [NSItemProvider]) {
        guard let provider = attachments.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.url.identifier)
        }) else {
            complete()
            return
        }
        
        provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] (item, _) in
            guard let url = item as? URL else {
                self?.complete()
                return
            }
            let content = ScreenshotContent(
                title: url.absoluteString,
                url: url.absoluteString,
                sourceType: "链接"
            )
            AppGroup.saveSharedContent(content)
            self?.complete()
        }
    }
    
    private func complete() {
        DispatchQueue.main.async {
            self.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}
