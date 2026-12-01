import SwiftUI
import Tokens

struct LightboxChrome: View {
    let position: Int
    let count: Int
    let copyright: String?
    let copyrightSource: String?
    let onClose: () -> Void

    @Environment(\.chromeAccent) private var accent
    @Environment(\.chromeOnAccent) private var onAccent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.s3) {
                counter
                Spacer(minLength: 0)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.glassOrb(
                    .overMedia(accent: accent, onAccent: onAccent),
                    diameter: PillMetrics.compactOrbDiameter
                ))
                .accessibilityLabel("Close image viewer")
            }
            .padding(.horizontal, PageLayout.gutter)
            .padding(.top, Spacing.s2)

            Spacer(minLength: 0)

            if copyright != nil || copyrightSource != nil {
                credit
            }
        }
    }

    private var counter: some View {
        Text(LightboxPaging.counterLabel(position: position, count: count))
            .font(Typography.mono(Typography.Size.xs))
            .tracking(Typography.Tracking.widest(Typography.Size.xs))
            .foregroundStyle(Palette.white)
            .padding(.horizontal, Spacing.s2)
            .padding(.vertical, Spacing.s1)
            .background(Palette.black.opacity(Opacities.subtle))
            .allowsHitTesting(false)
            .accessibilityLabel(LightboxPaging.accessibilityCounter(position: position, count: count))
    }

    // The web's `below` credit: the rotated inline ones fight a picture shown whole.
    private var credit: some View {
        CopyrightLabel(copyright, source: copyrightSource, position: .below)
            .foregroundStyle(Palette.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, PageLayout.gutter)
            .padding(.top, Spacing.s8)
            .padding(.bottom, Spacing.s2)
            .background {
                LinearGradient(
                    colors: [Palette.black.opacity(0), Palette.black.opacity(Opacities.subtle)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea(edges: .bottom)
            }
            .allowsHitTesting(false)
    }
}
