import StoryblokCore
import SwiftUI
import Tokens

/// The feed's posts, newest first; the list asks for the next page as its end comes into view.
struct MacFeedList: View {
    @Environment(MacAppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        return List(selection: $model.selectedPostID) {
            ForEach(model.posts) { post in
                MacPostRow(post: post)
                    .tag(post.id)
                    .onAppear {
                        guard post.id == model.posts.last?.id else { return }
                        Task { await model.loadMorePosts() }
                    }
            }
        }
        .overlay { overlay }
        .navigationTitle(MacSection.feed.title)
        .toolbar {
            ToolbarItem {
                Button {
                    model.shuffle()
                } label: {
                    Label("Shuffle", systemImage: "shuffle")
                }
                .help("Open a random post")
                .disabled(model.posts.isEmpty)
            }
        }
    }

    @ViewBuilder
    private var overlay: some View {
        if !model.isFeedLoaded {
            MacStateView(kind: .loading)
        } else if let error = model.feedError {
            MacStateView(kind: .failed(error)) {
                Task { await model.loadFeed(force: true) }
            }
        } else if model.posts.isEmpty {
            MacStateView(kind: .empty("no posts yet"))
        }
    }
}
