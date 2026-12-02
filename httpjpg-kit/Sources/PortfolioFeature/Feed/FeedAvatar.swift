import DesignSystem
import SwiftUI
import Tokens

struct FeedAvatar: View {
    let name: String
    let url: URL?
    var size: CGFloat = 28
    var ring = false

    @Environment(\.pageTheme) private var theme

    private static let ringWidth: CGFloat = 1
    private static let ringGap: CGFloat = 3

    var body: some View {
        face
            .frame(width: size, height: size)
            .clipShape(Circle())
            .padding(ring ? Self.ringWidth + Self.ringGap : 0)
            .overlay {
                if ring {
                    Circle()
                        .strokeBorder(theme.foreground, lineWidth: Self.ringWidth)
                }
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var face: some View {
        if let url {
            RemoteImage(url: url, aspectRatio: 1, contentMode: .fill)
        } else {
            theme.foreground
                .overlay {
                    Text(String(name.prefix(1)).uppercased())
                        .font(Typography.mono(size * 0.4))
                        .foregroundStyle(theme.background)
                }
        }
    }
}
