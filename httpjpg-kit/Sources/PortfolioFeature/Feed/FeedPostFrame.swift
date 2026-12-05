import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostFrame: View {
    let post: FeedPost
    @Binding var index: Int

    @Environment(\.pageTheme) private var theme
    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.displayScale) private var displayScale

    @State private var lightbox = LightboxController()

    private var images: [PostImageBlok] { post.blok.images }

    var body: some View {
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

    private var pictures: [PostImageBlok] {
        images.filter { $0.filename != nil }
    }

    private func openLightbox() {
        let pictures = self.pictures
        guard let position = pictures.firstIndex(where: { $0.id == currentImage.id }) else { return }
        lightbox.open(pictures.map { lightboxItem($0) }, at: position)
    }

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
