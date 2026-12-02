import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostEditPreview: View {
    let post: FeedPost

    @Environment(\.pageTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private static let tileHeight: CGFloat = Spacing.s32

    private var images: [PostImageBlok] { post.blok.images }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s4) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.s2) {
                    ForEach(Array(images.enumerated()), id: \.element.id) { offset, image in
                        tile(image, offset: offset)
                    }
                    if let music = post.blok.music {
                        track(music)
                    }
                }
                .padding(.horizontal, PageLayout.gutter)
                .padding(.vertical, 1)
            }

            facts
                .padding(.horizontal, PageLayout.gutter)
        }
    }

    private var tileWidth: CGFloat {
        Self.tileHeight * post.blok.aspectRatio
    }

    private func tile(_ image: PostImageBlok, offset: Int) -> some View {
        tileFrame(width: tileWidth) {
            media(image)
        }
        .overlay(alignment: .topLeading) {
            badge(offset == 0 ? "cover" : String(offset + 1))
        }
        .overlay(alignment: .topTrailing) {
            if image.videoURL != nil {
                Image(systemName: "play.fill")
                    .font(Typography.mono(Typography.Size.xs))
                    .foregroundStyle(Palette.white)
                    .shadow(color: Palette.black.opacity(0.4), radius: 2)
                    .padding(Spacing.s1)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            image.accessibilityText ?? (image.videoURL == nil ? "Photo \(offset + 1)" : "Video \(offset + 1)")
        )
    }

    @ViewBuilder
    private func media(_ image: PostImageBlok) -> some View {
        if let videoURL = image.videoURL {
            LoopingVideoPlayer(
                url: videoURL,
                aspectRatio: post.blok.aspectRatio,
                fills: image.fit == .cover,
                background: theme.background
            )
        } else {
            RemoteImage(
                url: URL(string: ImageService.Preset.width(
                    image.filename,
                    tileWidth,
                    scale: displayScale,
                    focus: image.image?.focus ?? ""
                )),
                aspectRatio: post.blok.aspectRatio,
                contentMode: image.fit == .contain ? .fit : .fill,
                animated: image.image?.isGIF ?? false
            )
        }
    }

    private func track(_ music: MusicPlayerBlok) -> some View {
        tileFrame(width: Self.tileHeight) {
            if let artwork = music.artworkURL, !artwork.isEmpty {
                RemoteImage(
                    url: URL(string: ImageService.Preset.square(artwork, points: Self.tileHeight, scale: displayScale)),
                    aspectRatio: 1,
                    contentMode: .fill
                )
            } else {
                theme.foreground
                    .overlay {
                        Text("♪ ♫ ♪")
                            .font(Typography.mono(Typography.Size.sm))
                            .foregroundStyle(theme.background)
                    }
            }
        }
        .overlay(alignment: .bottomLeading) {
            VStack(alignment: .leading, spacing: 0) {
                Text("♪ \(music.title ?? "untitled")")
                if let artist = music.artist, !artist.isEmpty {
                    Text(artist)
                        .opacity(Opacities.muted)
                }
            }
            .lineLimit(1)
            .font(Typography.mono(Typography.Size.xxs))
            .foregroundStyle(Palette.white)
            .padding(.horizontal, Spacing.s1)
            .padding(.vertical, Spacing.s1 / 2)
            .background(Palette.black.opacity(0.55))
            .padding(Spacing.s1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.trackLabel(music))
    }

    private func tileFrame<Content: View>(width: CGFloat, @ViewBuilder content: () -> Content) -> some View {
        let inner = content()
        return Color.clear
            .frame(width: width, height: Self.tileHeight)
            .overlay { inner }
            .background(theme.background)
            .clipped()
            .overlay(Rectangle().stroke(theme.border, lineWidth: 1))
    }

    private func badge(_ text: String) -> some View {
        Text(text)
            .font(Typography.mono(Typography.Size.xxs))
            .foregroundStyle(Palette.white)
            .padding(.horizontal, Spacing.s1)
            .background(Palette.black.opacity(0.55))
    }

    private var facts: some View {
        HStack(spacing: 0) {
            if images.isEmpty {
                stat("♪", label: "track")
            } else {
                stat(String(images.count), label: images.count == 1 ? "slide" : "slides")
                stat(Self.label(for: post.blok.format), label: "frame")
            }
            stat(post.blok.relativeDateLabel() ?? post.blok.dateLabel ?? "—", label: "posted")
        }
        .padding(.vertical, Spacing.s2)
        .liquidGlass(in: RoundedRectangle(cornerRadius: Radii.xl, style: .continuous))
        .foregroundStyle(theme.foreground)
    }

    private func stat(_ value: String, label: String) -> some View {
        VStack(spacing: Spacing.s1) {
            Text(value)
                .font(Typography.mono(Typography.Size.base, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(PillMetrics.labelScaleFloor)
            Text(label)
                .font(Typography.mono(Typography.Size.xs))
                .foregroundStyle(theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private static func trackLabel(_ music: MusicPlayerBlok) -> String {
        let title = music.title ?? "untitled"
        guard let artist = music.artist, !artist.isEmpty else { return "Track, \(title)" }
        return "Track, \(title) by \(artist)"
    }

    private static func label(for format: PostBlok.Format) -> String {
        switch format {
        case .square: return "1:1"
        case .portrait: return "4:5"
        case .original: return "original"
        }
    }
}
