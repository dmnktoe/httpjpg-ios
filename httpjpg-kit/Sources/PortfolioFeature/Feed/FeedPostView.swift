import DesignSystem
import StoryblokContent
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostView: View {
    let post: FeedPost

    @Environment(AppModel.self) private var app
    @Environment(\.pageTheme) private var theme

    @State private var index = 0

    private static let dotSize: CGFloat = 6

    private var images: [PostImageBlok] { post.blok.images }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s3) {
            if let author = app.config.authorName {
                FeedPostHeader(name: author, avatarURL: app.config.authorAvatarURL)
            }
            if !images.isEmpty {
                FeedPostFrame(post: post, index: $index)
            }
            if images.count > 1 {
                dots
            }
            if let music = post.blok.music {
                SbMusicPlayerView(blok: music)
            }
            FeedPostActions()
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
        }
        .accessibilityElement(children: .contain)
    }

    private var dots: some View {
        HStack(spacing: Spacing.s1) {
            ForEach(images.indices, id: \.self) { offset in
                Circle()
                    .fill(theme.foreground.opacity(offset == index ? 1 : 0.25))
                    .frame(width: Self.dotSize, height: Self.dotSize)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.stateChange, value: index)
        .accessibilityHidden(true)
    }
}
