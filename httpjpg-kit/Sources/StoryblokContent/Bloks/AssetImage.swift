import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

public struct AssetImage: View {
    private let asset: StoryblokAsset
    private let fallbackAlt: String
    private let aspectRatioOverride: CGFloat?
    private let contentMode: ContentMode
    private let copyrightPosition: CopyrightLabel.Position
    private let blurOnLoad: Bool
    private let opensLightbox: Bool
    private let overlayPattern: String
    private let overlayInset: CGFloat

    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.displayScale) private var displayScale
    @Environment(\.lightboxController) private var gallery

    @State private var standalone = LightboxController()

    public init(
        asset: StoryblokAsset,
        fallbackAlt: String = "",
        aspectRatio: CGFloat? = nil,
        contentMode: ContentMode = .fill,
        copyrightPosition: String? = nil,
        blurOnLoad: Bool = true,
        opensLightbox: Bool = true,
        overlayPattern: String = "none",
        overlayInset: CGFloat = 0
    ) {
        self.asset = asset
        self.fallbackAlt = fallbackAlt
        self.aspectRatioOverride = aspectRatio
        self.contentMode = contentMode
        self.copyrightPosition = CopyrightLabel.Position(cmsValue: copyrightPosition)
        self.blurOnLoad = blurOnLoad
        self.opensLightbox = opensLightbox
        self.overlayPattern = overlayPattern
        self.overlayInset = overlayInset
    }

    public var body: some View {
        Group {
            if asset.hasCredit, copyrightPosition == .below {
                VStack(alignment: .leading, spacing: Spacing.s1) {
                    framedImage
                        .lightboxSource(id: lightboxItem.id, in: lightbox)
                    CopyrightLabel(asset.copyrightText, source: asset.sourceText, position: .below)
                }
            } else {
                framedImage
                    .overlay(alignment: overlayAlignment) {
                        if asset.hasCredit {
                            CopyrightLabel(asset.copyrightText, source: asset.sourceText, position: copyrightPosition)
                                .padding(copyrightPosition == .overlay ? 0 : Spacing.s2)
                        }
                    }
                    .lightboxSource(id: lightboxItem.id, in: lightbox)
            }
        }
        .modifier(LightboxTapModifier(
            item: lightboxItem,
            lightbox: lightbox,
            presentsItself: gallery == nil
        ))
    }

    private var lightbox: LightboxController? {
        guard opensLightbox else { return nil }
        return gallery ?? standalone
    }

    private var lightboxItem: LightboxItem {
        LightboxItem(
            id: asset.filename ?? "",
            url: zoomURL,
            placeholderURL: displayURL,
            aspectRatio: asset.mediaAspectRatio ?? ImageService.aspectRatio(of: asset.filename),
            accessibilityText: asset.accessibilityText(fallback: fallbackAlt),
            isAnimated: asset.isGIF,
            copyright: asset.copyrightText,
            copyrightSource: asset.sourceText,
            sourceContentMode: contentMode
        )
    }

    private var framedImage: some View {
        image
            .overlay {
                if overlayPattern != "none" {
                    ImageOverlay(
                        pattern: overlayPattern,
                        seed: asset.filename ?? "",
                        inset: overlayInset
                    )
                }
            }
    }

    private var image: some View {
        RemoteImage(
            url: displayURL,
            placeholderURL: blurOnLoad && !asset.isGIF
                ? URL(string: ImageService.Preset.blur(asset.filename, focus: asset.focus ?? ""))
                : nil,
            aspectRatio: aspectRatioOverride ?? ImageService.aspectRatio(of: asset.filename),
            contentMode: contentMode,
            accessibilityText: asset.accessibilityText(fallback: fallbackAlt),
            animated: asset.isGIF
        )
    }

    private var displayURL: URL? {
        URL(string: ImageService.Preset.width(
            asset.filename,
            PageLayout.cardWidth(viewport: viewportWidth),
            scale: displayScale,
            focus: asset.focus ?? ""
        ))
    }

    private var zoomURL: URL? {
        URL(string: ImageService.Preset.width(
            asset.filename,
            viewportWidth * 2,
            scale: displayScale,
            focus: ""
        ))
    }

    private var overlayAlignment: Alignment {
        copyrightPosition == .overlay ? .bottom : .bottomTrailing
    }
}

private struct LightboxTapModifier: ViewModifier {
    let item: LightboxItem
    let lightbox: LightboxController?
    let presentsItself: Bool

    func body(content: Content) -> some View {
        if let lightbox, presentsItself {
            content
                .onTapGesture { lightbox.open(item) }
                .lightbox(lightbox)
        } else if let lightbox {
            content
                .onTapGesture { lightbox.open(item) }
                .preference(key: LightboxItemsKey.self, value: [item])
        } else {
            content
        }
    }
}
