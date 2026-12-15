import SwiftUI
import Tokens

struct MacEmptyDetail: View {
    let message: String

    @Environment(\.pageTheme) private var theme

    var body: some View {
        VStack(spacing: Spacing.s4) {
            Text(Ascii.sparkles)
                .font(Typography.mono(Typography.Size.base))
                .opacity(Opacities.subtle)
                .accessibilityHidden(true)
            Text(message)
                .font(Typography.mono(Typography.Size.sm))
                .foregroundStyle(theme.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .pageSurface(theme)
    }
}
