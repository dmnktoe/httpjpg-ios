import StoryblokCore
import SwiftUI
import Tokens

struct MacWorkRow: View {
    let item: WorkItem
    let number: Int

    @Environment(\.pageTheme) private var theme

    var body: some View {
        HStack(spacing: Spacing.s3) {
            MacImage(filename: item.imageFilenames.first, targetWidth: Self.thumb)
                .frame(width: Self.thumb, height: Self.thumb)
                .clipShape(RoundedRectangle(cornerRadius: Radii.base))
                .overlay {
                    RoundedRectangle(cornerRadius: Radii.base)
                        .strokeBorder(theme.border.opacity(Opacities.subtle), lineWidth: 0.5)
                }

            VStack(alignment: .leading, spacing: Spacing.s1) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s2) {
                    Text(String(format: "%02d", number))
                        .font(Typography.mono(Typography.Size.xxs))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Text(item.title)
                        .font(Typography.sansBold(Typography.Size.md, relativeTo: .body))
                        .lineLimit(2)
                }
                if let date = item.date {
                    Text(WorkCardDate.stamp(of: date))
                        .font(Typography.mono(Typography.Size.xxs))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            if item.isExternal {
                Text(ExternalArrow.glyph)
                    .font(Typography.mono(Typography.Size.xs))
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("external")
            }
        }
        .padding(.vertical, Spacing.s1)
        .accessibilityElement(children: .combine)
    }

    static let thumb: CGFloat = 44
}
