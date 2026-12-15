import Foundation
import StoryblokCore
import SwiftUI
import Tokens

/// The Mac reader's window: the lists in a sidebar, the chosen one in the middle, the work or post on the right.
public struct MacRootView: View {
    @State private var model: MacAppModel

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    public init(configuration: StoryblokConfiguration) {
        _model = State(initialValue: MacAppModel(configuration: configuration))
    }

    public var body: some View {
        NavigationSplitView {
            MacSidebar()
                .navigationSplitViewColumnWidth(min: 180, ideal: 210, max: 280)
        } content: {
            content
                .navigationSplitViewColumnWidth(min: 260, ideal: 320, max: 440)
        } detail: {
            detail
        }
        .task {
            await model.load()
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(ContentClient.cacheDuration))
                guard !Task.isCancelled else { return }
                await model.refreshIfStale()
            }
        }
        .task(id: model.section) {
            guard model.section == .feed else { return }
            await model.loadFeed()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await model.refreshIfStale() }
        }
        .onChange(of: model.section) { _, _ in
            model.query = ""
        }
        .environment(model)
        .environment(\.pageTheme, colorScheme == .dark ? .dark : .light)
        .focusedSceneValue(\.macModel, model)
    }

    @ViewBuilder
    private var content: some View {
        switch model.section {
        case .projects, .websites:
            MacWorkList()
        case .feed:
            MacFeedList()
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch model.section {
        case .projects, .websites:
            if let item = model.selectedWork {
                MacWorkDetail(item: item)
                    .id(item.id)
            } else {
                MacEmptyDetail(message: "pick a work")
            }
        case .feed:
            if let post = model.selectedPost {
                MacPostDetail(post: post)
                    .id(post.id)
            } else {
                MacEmptyDetail(message: "pick a post")
            }
        }
    }
}
