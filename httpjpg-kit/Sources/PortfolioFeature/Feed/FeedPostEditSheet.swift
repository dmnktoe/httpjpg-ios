import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostEditSheet: View {
    let post: FeedPost
    let api: FeedPublishAPI
    let onSaved: (String) -> Void
    let onTokenRefused: () -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.pageTheme) private var theme

    @State private var caption: String
    @State private var isSaving = false
    @State private var message: String?
    @State private var isConfirmingDiscard = false

    init(
        post: FeedPost,
        api: FeedPublishAPI,
        onSaved: @escaping (String) -> Void,
        onTokenRefused: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.post = post
        self.api = api
        self.onSaved = onSaved
        self.onTokenRefused = onTokenRefused
        self.onDelete = onDelete
        _caption = State(initialValue: post.blok.caption ?? "")
    }

    private var isTooLong: Bool {
        caption.utf16.count > ComposerModel.maxCaptionLength
    }

    private var hasChanges: Bool {
        caption.trimmingCharacters(in: .whitespacesAndNewlines) != (post.blok.caption ?? "")
    }

    private var canSave: Bool {
        hasChanges && !isTooLong && !isSaving
    }

    private var saveAccent: Color? {
        canSave ? Palette.primary.s500 : nil
    }

    var body: some View {
        NavigationStack {
            FeedPostEditForm(
                post: post,
                caption: $caption,
                isSaving: isSaving,
                message: message,
                onDelete: onDelete
            )
            .navigationTitle("edit post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(theme.colorScheme, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: cancel) {
                        Label("Cancel", systemImage: "xmark")
                    }
                    .toolbarGlassButton(nil, fallback: .control(theme))
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        Throbber(size: .sm, label: "Saving")
                            .foregroundStyle(theme.foreground)
                    } else {
                        Button(action: save) {
                            Label("Save", systemImage: "checkmark")
                        }
                        .toolbarGlassButton(saveAccent, fallback: .control(theme, accent: saveAccent, onAccent: Palette.white))
                        .disabled(!canSave)
                        .accessibilityHint(isTooLong ? "The caption is too long" : "")
                    }
                }
            }
            .confirmationDialog("discard your changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                Button("discard", role: .destructive) { dismiss() }
                Button("keep editing", role: .cancel) {}
            }
        }
        .pageSurface(theme)
        .presentationDetents([.large])
        .interactiveDismissDisabled(isSaving || hasChanges)
        .sensoryFeedback(.error, trigger: message) { _, next in next != nil }
    }

    private func cancel() {
        if hasChanges {
            isConfirmingDiscard = true
        } else {
            dismiss()
        }
    }

    private func save() {
        guard canSave else { return }
        isSaving = true
        message = nil
        Task {
            do {
                _ = try await api.update(slug: post.slug, FeedEditRequest(caption: caption))
                onSaved(caption)
                dismiss()
            } catch FeedPublishError.unauthorized {
                onTokenRefused()
                dismiss()
            } catch {
                message = error.localizedDescription
            }
            isSaving = false
        }
    }
}
