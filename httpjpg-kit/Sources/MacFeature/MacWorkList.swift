import StoryblokCore
import SwiftUI
import Tokens

/// The works of one nav list, newest year first, as the website's work nav lists them.
struct MacWorkList: View {
    @Environment(MacAppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        return List(selection: $model.selectedWorkID) {
            ForEach(model.groups) { group in
                Section {
                    ForEach(group.items) { item in
                        MacWorkRow(item: item, number: number(of: item))
                            .tag(item.id)
                    }
                } header: {
                    Text(group.year)
                        .font(Typography.mono(Typography.Size.xs))
                        .accessibilityLabel(group.accessibilityLabel)
                }
            }
        }
        .overlay { overlay }
        .searchable(text: $model.query, prompt: "Search \(model.section.title.lowercased())")
        .navigationTitle(model.section.title)
        .toolbar {
            ToolbarItem {
                Button {
                    model.shuffle()
                } label: {
                    Label("Shuffle", systemImage: "shuffle")
                }
                .help("Open a random work")
                .disabled(model.items.isEmpty)
            }
        }
    }

    @ViewBuilder
    private var overlay: some View {
        switch model.state {
        case .idle, .loading:
            MacStateView(kind: .loading)
        case .failed(let message):
            MacStateView(kind: .failed(message)) {
                Task { await model.load(force: true) }
            }
        case .loaded:
            if model.filteredItems.isEmpty {
                MacStateView(kind: .empty(model.query.isEmpty ? "nothing here yet" : "no match for “\(model.query)”"))
            }
        }
    }

    /// Numbered like the iPhone's index (`01`), counted over the whole list, not the year.
    private func number(of item: WorkItem) -> Int {
        (model.items.firstIndex { $0.id == item.id } ?? 0) + 1
    }
}
