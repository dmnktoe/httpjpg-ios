import DesignSystem
import StoryblokContent
import StoryblokCore
import SwiftUI
import Tokens

struct FeedFoldView: View {
    let model: FeedModel
    let fold: CGRect
    @Binding var selection: String?

    @Environment(AppModel.self) private var app
    @Environment(\.pageTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    @State private var slide = 0

    private static let gridSpacing: CGFloat = 2

    private static let swipeDistance = Spacing.s6

    private var posts: [FeedPost] { model.posts }

    private var position: Int {
        posts.firstIndex { $0.id == selection } ?? 0
    }

    private var post: FeedPost {
        posts[min(position, posts.count - 1)]
    }

    var body: some View {
        GeometryReader { proxy in
            if fold.width > fold.height {
                laptop(size: proxy.size)
            } else {
                book(size: proxy.size)
            }
        }
        .onChange(of: selection) { slide = 0 }
        .task { Telemetry.signal("feed.fold.shown") }
    }

    // Folded like a laptop the upper half stands up: it shows the post like a picture frame, and the
    // half lying flat becomes the deck that drives it.
    private func laptop(size: CGSize) -> some View {
        VStack(spacing: 0) {
            stage(width: size.width, height: fold.minY)
                .frame(height: fold.minY)
            Color.clear
                .frame(height: fold.height)
            deck
                .frame(maxHeight: .infinity)
        }
    }

    // Folded like a book the halves face each other: the posts on one page, the chosen post on the other.
    private func book(size: CGSize) -> some View {
        let pageWidth = size.width - fold.maxX
        return HStack(spacing: 0) {
            grid
                .frame(width: fold.minX)
            Color.clear
                .frame(width: fold.width)
            ScrollView {
                FeedPostView(post: post)
                    .id(post.id)
                    .padding(.top, Spacing.s4)
                    .padding(.bottom, Spacing.s4)
            }
            .hiddenScrollEdges(.top)
            .frame(width: pageWidth)
            .environment(\.viewportWidth, pageWidth)
        }
    }

    private func stage(width: CGFloat, height: CGFloat) -> some View {
        let mediaWidth = min(width, height * post.blok.aspectRatio)
        return Group {
            if post.blok.images.isEmpty {
                artwork(side: min(width, height))
            } else {
                FeedPostFrame(post: post, index: $slide)
                    .frame(width: mediaWidth)
                    .environment(\.viewportWidth, mediaWidth)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .id(post.id)
        .transition(.opacity)
    }

    @ViewBuilder
    private func artwork(side: CGFloat) -> some View {
        if let artwork = post.blok.music?.artworkURL, !artwork.isEmpty {
            RemoteImage(
                url: URL(string: ImageService.Preset.square(artwork, points: side, scale: displayScale)),
                aspectRatio: 1,
                contentMode: .fill
            )
            .frame(width: side, height: side)
            .clipped()
        } else {
            theme.foreground
                .frame(width: side, height: side)
                .overlay {
                    Text("♪ ♫ ♪")
                        .font(Typography.mono(Typography.Size.xl))
                        .foregroundStyle(theme.background)
                }
                .accessibilityHidden(true)
        }
    }

    private var deck: some View {
        VStack(alignment: .leading, spacing: Spacing.s3) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.s3) {
                    if let author = app.config.authorName {
                        FeedPostHeader(name: author, avatarURL: app.config.authorAvatarURL)
                    }
                    if let caption = post.blok.caption, !caption.isEmpty {
                        Text(caption)
                            .font(Typography.sans(Typography.Size.md))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, PageLayout.gutter)
                    }
                    if let date = post.blok.relativeDateLabel() ?? post.blok.dateLabel {
                        MonoText(date, size: Typography.Size.xs, opacity: Opacities.muted)
                            .padding(.horizontal, PageLayout.gutter)
                    }
                    if let music = post.blok.music {
                        SbMusicPlayerView(blok: music)
                    }
                }
                .padding(.top, Spacing.s4)
                .id(post.id)
            }
            .scrollBounceBehavior(.basedOnSize)
            navigator
        }
        .padding(.bottom, Spacing.s4)
        .contentShape(Rectangle())
        .simultaneousGesture(swipe)
        .animation(Motion.stateChange, value: post.id)
    }

    private var navigator: some View {
        HStack(spacing: Spacing.s3) {
            Button(action: previous) {
                Label("Previous post", systemImage: "chevron.left")
            }
            .disabled(position == 0)
            Spacer(minLength: 0)
            Text("[ \(Self.pad(position + 1)) / \(Self.pad(posts.count))\(model.hasMore ? "+" : "") ]")
                .font(Typography.mono(Typography.Size.xs))
                .tracking(Typography.Tracking.widest(Typography.Size.xs))
                .foregroundStyle(theme.foreground)
                .accessibilityLabel("Post \(position + 1) of \(posts.count)")
            Spacer(minLength: 0)
            Button(action: next) {
                Label("Next post", systemImage: "chevron.right")
            }
            .disabled(position == posts.count - 1 && !model.hasMore)
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.glassOrb(.control(theme), diameter: PillMetrics.compactOrbDiameter))
        .padding(.horizontal, PageLayout.gutter)
    }

    // The grid page opens with the feed's own header, as the list does when the device lies flat.
    private var grid: some View {
        ScrollView {
            VStack(spacing: Spacing.s6) {
                FeedProfileHeader(
                    name: app.config.authorName,
                    avatarURL: app.config.authorAvatarURL,
                    postCount: model.postCountLabel,
                    ticker: FeedModel.tickerLines(from: posts)
                )
                .environment(\.viewportWidth, fold.minX)
                postGrid
            }
            .padding(.top, Spacing.s4)
            .padding(.bottom, Spacing.s4)
        }
        .hiddenScrollEdges(.top)
    }

    private var postGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: Self.gridSpacing), count: 2),
            spacing: Self.gridSpacing
        ) {
            ForEach(posts) { item in
                Button {
                    selection = item.id
                } label: {
                    FeedGridCell(post: item, columns: 2)
                        .overlay {
                            if item.id == post.id {
                                Rectangle().strokeBorder(theme.foreground, lineWidth: Spacing.s1)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item.id == post.id ? .isSelected : [])
            }
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: Self.swipeDistance)
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                if value.translation.width < 0 { next() } else { previous() }
            }
    }

    private func previous() {
        guard position > 0 else { return }
        select(position - 1)
    }

    private func next() {
        if position + 1 < posts.count {
            select(position + 1)
        } else if model.hasMore {
            let next = position + 1
            Task {
                await model.loadMore()
                if next < model.posts.count { select(next) }
            }
        }
    }

    private func select(_ index: Int) {
        withAnimation(Motion.stateChange) {
            selection = model.posts[index].id
        }
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
    }
}
