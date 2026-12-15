import SwiftUI

/// The reader's menu bar: a View menu for the three lists, a Go menu to step through them.
public struct MacCommands: Commands {
    @FocusedValue(\.macModel) private var model

    @Environment(\.openURL) private var openURL

    public init() {}

    public var body: some Commands {
        CommandGroup(after: .toolbar) {
            Divider()
            ForEach(MacSection.allCases) { section in
                Button(section.title) {
                    model?.show(section)
                }
                .keyboardShortcut(KeyEquivalent(section.shortcut), modifiers: .command)
            }
            Divider()
            Button("Reload") {
                guard let model else { return }
                Task { await model.reload() }
            }
            .keyboardShortcut("r", modifiers: .command)
        }

        CommandMenu("Go") {
            Group {
                Button("Previous") { model?.step(by: -1) }
                    .keyboardShortcut("[", modifiers: .command)
                Button("Next") { model?.step(by: 1) }
                    .keyboardShortcut("]", modifiers: .command)
                Button("Shuffle") { model?.shuffle() }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            .disabled(model == nil)
            Divider()
            Button("Open on httpjpg.com") {
                guard let url = model?.webURL else { return }
                openURL(url)
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])
            .disabled(model?.webURL == nil)
        }
    }
}
