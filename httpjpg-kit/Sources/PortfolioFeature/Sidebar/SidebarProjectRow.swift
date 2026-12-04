import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

// A line of the index: its number, the title, and an arrow for work that lives elsewhere. The open
// project trades its number for a pointer in the link colour.
struct SidebarProjectRow: View {
    let item: WorkItem
    let number: Int

    var isCurrent = false

    @Environment(\.pageTheme) private var theme

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s3) {
            Text(isCurrent ? "▸" : Self.pad(number))
                .font(Typography.mono(Typography.Size.xs, weight: isCurrent ? .bold : .regular))
                .foregroundStyle(isCurrent ? theme.link : theme.foreground.opacity(Opacities.subtle))
                .frame(width: Spacing.s6, alignment: .leading)
                .contentTransition(.opacity)

            Text(item.title)
                .font(isCurrent ? Typography.sansBold(Typography.Size.base) : Typography.sans(Typography.Size.base))
                .foregroundStyle(theme.foreground)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)

            if item.isExternal {
                MonoText(ExternalArrow.glyph, size: Typography.Size.sm, opacity: Opacities.subtle)
            }
        }
        .padding(.vertical, Spacing.s3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .animation(Motion.stateChange, value: isCurrent)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
    }
}
