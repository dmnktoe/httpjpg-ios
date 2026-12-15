import StoryblokCore
import SwiftUI
import Tokens

/// A Storyblok picture asked for at the width it is drawn at, on this display's scale.
struct MacImage: View {
    let filename: String?
    let targetWidth: CGFloat
    var contentMode: ContentMode = .fill

    @Environment(\.pageTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        AsyncImage(url: url, transaction: Transaction(animation: Motion.mediaIn)) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                theme.insetFill
            }
        }
        .accessibilityHidden(true)
    }

    private var url: URL? {
        guard let filename, !filename.isEmpty else { return nil }
        return URL(string: ImageService.Preset.width(filename, targetWidth, scale: displayScale))
    }
}
