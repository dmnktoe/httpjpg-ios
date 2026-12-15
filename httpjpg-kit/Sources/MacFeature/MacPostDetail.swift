import StoryblokCore
import SwiftUI
import Tokens

/// One post: its pictures one under the other in the post's frame, then the track and the caption.
struct MacPostDetail: View {
    let post: FeedPost

    @Environment(MacAppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.pageTheme) private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s6) {
                ForEach(post.blok.images) { image in
                    frame(image)
                }
                if let music = post.blok.music {
                    track(music)
                }
                caption
            }
            .frame(maxWidth: Self.width, alignment: .leading)
            .padding(Spacing.s10)
            .frame(maxWidth: .infinity)
        }
        .pageSurface(theme)
        .navigationTitle(post.blok.dateLabel ?? "post")
        .toolbar {
            ToolbarItemGroup {
                ShareLink(item: pageURL)
                Button {
                    openURL(pageURL)
                } label: {
                    Label("Open on httpjpg.com", systemImage: "safari")
                }
                .help("Open this post on httpjpg.com")
            }
        }
    }

    /// `cover` fills the post's frame, `contain` shows the whole picture on the page colour: the device cropped it already.
    @ViewBuilder
    private func frame(_ image: PostImageBlok) -> some View {
        if image.videoURL != nil {
            Button {
                openURL(pageURL)
            } label: {
                ZStack {
                    theme.insetFill
                    Text("[ ▶ video ]")
                        .font(Typography.mono(Typography.Size.sm))
                }
                .aspectRatio(post.blok.aspectRatio, contentMode: .fit)
            }
            .buttonStyle(.plain)
            .help("Play on httpjpg.com")
        } else {
            theme.background
                .aspectRatio(post.blok.aspectRatio, contentMode: .fit)
                .overlay {
                    MacImage(
                        filename: image.filename,
                        targetWidth: Self.width,
                        contentMode: image.fit == .contain ? .fit : .fill
                    )
                }
                .clipped()
                .accessibilityLabel(image.accessibilityText ?? "picture")
        }
    }

    private func track(_ music: MusicPlayerBlok) -> some View {
        HStack(spacing: Spacing.s4) {
            MacImage(filename: music.artworkURL, targetWidth: Self.artwork)
                .frame(width: Self.artwork, height: Self.artwork)
                .clipShape(RoundedRectangle(cornerRadius: Radii.base))
            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text(Ascii.dividerMusic)
                    .font(Typography.mono(Typography.Size.xxs))
                    .opacity(Opacities.subtle)
                    .accessibilityHidden(true)
                Text(music.title ?? "untitled")
                    .font(Typography.sansBold(Typography.Size.base))
                if let artist = music.artist {
                    Text(artist)
                        .font(Typography.mono(Typography.Size.sm))
                        .opacity(Opacities.muted)
                }
                if let source = music.sourceURL.flatMap(URL.init(string:)) {
                    Link("listen \(ExternalArrow.glyph)", destination: source)
                        .font(Typography.mono(Typography.Size.sm))
                }
            }
        }
    }

    @ViewBuilder
    private var caption: some View {
        VStack(alignment: .leading, spacing: Spacing.s2) {
            if let text = post.blok.caption, !text.isEmpty {
                Text(text)
                    .font(Typography.sans(Typography.Size.base))
                    .lineSpacing(Typography.Size.base * 0.4)
                    .textSelection(.enabled)
            }
            if let date = post.blok.relativeDateLabel() ?? post.blok.dateLabel {
                Text(date)
                    .font(Typography.mono(Typography.Size.xs))
                    .opacity(Opacities.muted)
            }
        }
    }

    private var pageURL: URL {
        model.siteOrigin.appending(path: post.fullSlug)
    }

    static let width: CGFloat = 560
    static let artwork: CGFloat = 72
}
