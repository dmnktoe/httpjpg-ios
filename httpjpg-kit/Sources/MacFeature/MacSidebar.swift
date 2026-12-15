import StoryblokCore
import SwiftUI
import Tokens

struct MacSidebar: View {
    @Environment(MacAppModel.self) private var model

    var body: some View {
        List(selection: selection) {
            Section {
                ForEach(MacSection.allCases) { section in
                    row(section)
                        .tag(section)
                }
            } header: {
                Text("httpjpg")
                    .font(Typography.headline(Typography.Size.xl, relativeTo: .headline))
                    .tracking(Typography.Tracking.tight(Typography.Size.xl))
                    .foregroundStyle(.primary)
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            Text(Ascii.tape)
                .font(Typography.mono(Typography.Size.xxs))
                .opacity(Opacities.tape)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .padding(.bottom, Spacing.s3)
                .accessibilityHidden(true)
        }
    }

    private var selection: Binding<MacSection?> {
        Binding {
            model.section
        } set: { next in
            guard let next else { return }
            model.show(next)
        }
    }

    private func row(_ section: MacSection) -> some View {
        Label {
            Text(section.title)
        } icon: {
            Text(section.glyph)
                .font(Typography.mono(Typography.Size.md))
                .frame(width: Spacing.s5)
        }
        .badge(count(of: section))
        .accessibilityLabel(section.title)
    }

    private func count(of section: MacSection) -> Int {
        section == .feed ? 0 : model.items(in: section).count
    }
}
