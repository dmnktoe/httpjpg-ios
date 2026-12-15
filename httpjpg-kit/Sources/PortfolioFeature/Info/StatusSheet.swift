import DesignSystem
import SwiftUI
import Tokens

struct StatusSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.pageTheme) private var theme

    @State private var isSettled = false
    @State private var contentHeight: CGFloat?

    private static let beamLinger: Duration = .seconds(3)

    // A detent's height is measured inside the sheet's safe area, so the content's own height fits it
    // exactly and nothing scrolls. Only where the screen is shorter (iPhone Duo, landscape) does the
    // system cap the sheet, and the readout scrolls there.
    var body: some View {
        ScrollView {
            content
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { height in
                    if height > 0 { contentHeight = height.rounded(.up) }
                }
        }
        .scrollBounceBehavior(.basedOnSize)
        .pageTheme(theme)
        .pageSurface(theme)
        .presentationDetents([detent])
        .presentationDragIndicator(.visible)
        .task(id: app.hasLoadedConfig) {
            isSettled = false
            await app.refreshFooterWidgets()
            try? await Task.sleep(for: Self.beamLinger)
            guard !Task.isCancelled else { return }
            isSettled = true
        }
    }

    private var detent: PresentationDetent {
        guard let contentHeight else { return .medium }
        return .height(contentHeight)
    }

    private var content: some View {
        VStack(spacing: Spacing.s6) {
            VStack(spacing: Spacing.s2) {
                MonoText(Ascii.dividerStars, size: Typography.Size.sm, opacity: Opacities.muted)

                ScrambleText("status", alignment: .center) { text in
                    Headline(text, level: .three, alignment: .center)
                }
            }
            .padding(.top, Spacing.s8)

            readout

            MonoText(Ascii.tape, size: Typography.Size.xxs, opacity: Opacities.tape)
                .lineLimit(1)
                .padding(.bottom, Spacing.s6)
        }
        .frame(maxWidth: .infinity)
    }

    private var readout: some View {
        Group {
            if let widgets = app.footerWidgets {
                FooterWidgets(model: widgets)
            } else {
                MonoText("loading …", size: Typography.Size.xs, opacity: Opacities.subtle)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, Spacing.s4)
        .overlay {
            Rectangle().strokeBorder(theme.border, lineWidth: 1)
        }
        .beamOutline(.rainbow, cornerRadius: Radii.none, isActive: isBeaming)
        .padding(.horizontal, Spacing.s3)
    }

    private var isBeaming: Bool {
        !isSettled || app.footerWidgets?.isLoaded != true
    }
}
