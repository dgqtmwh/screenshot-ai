import SwiftUI

@main
struct ScreenshotAIApp: App {
    @State private var isReady = false
    
    var body: some Scene {
        WindowGroup {
            if isReady {
                ContentView()
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 64))
                        .foregroundColor(.accentColor)
                    Text("截屏 AI")
                        .font(.largeTitle.weight(.bold))
                    ProgressView()
                    Text("准备就绪...")
                        .foregroundColor(.secondary)
                }
                .onAppear { setupApp() }
            }
        }
    }
    
    private func setupApp() {
        StorageService.shared.setup()
        _ = StorageService.shared.importSharedContent()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isReady = true
        }
    }
}
