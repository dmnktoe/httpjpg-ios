import DesignSystem
import SwiftUI
import Tokens

struct WorkListSkeleton: View {
    let columns: Int

    let spacing: CGFloat

    @Environment(\.viewportWidth) private var viewportWidth

    var body: some View {
        Group {
            if columns > 1 {
                HStack(alignment: .top, spacing: spacing) {
                    ForEach(0..<columns, id: \.self) { _ in
                        card
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: Spacing.s8) {
                    card
                    BrutalDivider(variant: .ascii)
                    card
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading work")
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.s2) {
            SkeletonBlock(height: mediaHeight)
            SkeletonBlock(width: 260, height: Typography.Size.xl * 2)
            SkeletonBlock(width: 120, height: Typography.Size.sm)
            SkeletonBlock(width: 180, height: Typography.Size.sm)
                .padding(.top, Spacing.s1)
        }
    }

    private var mediaHeight: CGFloat {
        PageLayout.columnWidth(viewport: viewportWidth, columns: columns, spacing: spacing)
            / PageLayout.mediaAspectRatio
    }
}
