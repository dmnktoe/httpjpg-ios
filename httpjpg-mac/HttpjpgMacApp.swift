import MacFeature
import StoryblokCore
import SwiftUI

@main
struct HttpjpgMacApp: App {
    private let configuration: Result<StoryblokConfiguration, Error>

    init() {
        URLCache.shared = URLCache(memoryCapacity: 64 << 20, diskCapacity: 512 << 20)
        configuration = Result { try StoryblokConfiguration.fromBundle() }
    }

    var body: some Scene {
        WindowGroup {
            switch configuration {
            case .success(let configuration):
                MacRootView(configuration: configuration)
                    .frame(minWidth: 820, minHeight: 520)
            case .failure(let error):
                ConfigurationErrorView(message: error.localizedDescription)
            }
        }
        .defaultSize(width: 1240, height: 800)
        .windowToolbarStyle(.unified)
        .commands {
            SidebarCommands()
            MacCommands()
        }
    }
}

private struct ConfigurationErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Text("httpjpg")
                .font(.system(size: 48, weight: .black))
            Text(message)
                .font(.system(size: 13, design: .monospaced))
                .multilineTextAlignment(.center)
        }
        .padding(48)
        .frame(minWidth: 480, minHeight: 320)
    }
}
