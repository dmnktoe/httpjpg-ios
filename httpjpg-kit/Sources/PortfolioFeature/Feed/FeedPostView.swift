import DesignSystem
import StoryblokContent
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostView: View {
    let post: FeedPost

    @Environment(AppModel.self) private var app
    @Environment(\.pageTheme) private var theme
    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.displayScale) private var displayScale

    @State private var index = 0
    @State private var lightbox = LightboxController()

    private static let dotSize: CGFloat = 6

    private var images: [PostImageBlok] { post.blok.images }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s3) {
            if let author = app.config.authorName {
                FeedPostHeader(name: author, avatarURL: app.config.authorAvatarURL)
            }
            if !images.isEmpty {
                frame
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

    private var frame: some View {
        TabView(selection: $index) {
            ForEach(Array(images.enumerated()), id: \.element.id) { offset, image in
                slide(image, isShown: offset == index)
                    .tag(offset)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .aspectRatio(post.blok.aspectRatio, contentMode: .fit)
        .background(theme.background)
        .overlay(alignment: .topTrailing) {
            if images.count > 1 {
                counter
            }
        }
        .lightboxSource(id: currentImage.id, in: lightbox)
        .onTapGesture { openLightbox() }
        .lightbox(lightbox)
        .onChange(of: lightbox.index) { _, position in
            followLightbox(to: position)
        }
    }

    private var currentImage: PostImageBlok {
        images[min(index, images.count - 1)]
    }

    // Videos stay in the frame: the lightbox only pages through pictures.
    private var pictures: [PostImageBlok] {
        images.filter { $0.filename != nil }
    }

    private func openLightbox() {
        let pictures = self.pictures
        guard let position = pictures.firstIndex(where: { $0.id == currentImage.id }) else { return }
        lightbox.open(pictures.map { lightboxItem($0) }, at: position)
    }

    // The carousel turns along behind the lightbox, so closing lands on the picture last shown.
    private func followLightbox(to position: Int) {
        guard lightbox.isPresented,
              lightbox.items.indices.contains(position),
              let slide = images.firstIndex(where: { $0.id == lightbox.items[position].id })
        else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            index = slide
        }
    }

    private func lightboxItem(_ image: PostImageBlok) -> LightboxItem {
        LightboxItem(
            id: image.id,
            url: fullURL(image),
            placeholderURL: frameURL(image),
            aspectRatio: image.image?.mediaAspectRatio ?? ImageService.aspectRatio(of: image.filename),
            accessibilityText: image.accessibilityText,
            isAnimated: image.image?.isGIF ?? false,
            copyright: image.image?.copyrightText,
            copyrightSource: image.image?.sourceText,
            sourceContentMode: image.fit == .contain ? .fit : .fill
        )
    }

    @ViewBuilder
    private func slide(_ image: PostImageBlok, isShown: Bool) -> some View {
        if let videoURL = image.videoURL {
            LoopingVideoPlayer(
                url: videoURL,
                aspectRatio: post.blok.aspectRatio,
                isActive: isShown,
                fills: image.fit == .cover,
                background: theme.background
            )
        } else {
            RemoteImage(
                url: frameURL(image),
                aspectRatio: post.blok.aspectRatio,
                contentMode: image.fit == .contain ? .fit : .fill,
                accessibilityText: image.accessibilityText,
                animated: image.image?.isGIF ?? false
            )
        }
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

    private var counter: some View {
        Text("[ \(Self.pad(index + 1)) / \(Self.pad(images.count)) ]")
            .font(Typography.mono(Typography.Size.xs))
            .foregroundStyle(Palette.white)
            .padding(.horizontal, Spacing.s2)
            .padding(.vertical, Spacing.s1)
            .background(Palette.black.opacity(0.55))
            .padding(Spacing.s2)
            .accessibilityHidden(true)
    }

    private func frameURL(_ image: PostImageBlok) -> URL? {
        URL(string: ImageService.Preset.width(
            image.filename,
            viewportWidth,
            scale: displayScale,
            focus: image.image?.focus ?? ""
        ))
    }

    private func fullURL(_ image: PostImageBlok) -> URL? {
        URL(string: ImageService.processed(image.filename, crop: "2560x0"))
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
    }
}
