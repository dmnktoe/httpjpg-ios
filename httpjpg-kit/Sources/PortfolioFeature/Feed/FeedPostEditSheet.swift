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
    @State private var isConfirmingDelete = false
    @FocusState private var isCaptionFocused: Bool

    private static let captionLines = 6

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

    private var captionLength: Int {
        caption.utf16.count
    }

    private var isTooLong: Bool {
        captionLength > ComposerModel.maxCaptionLength
    }

    private var hasChanges: Bool {
        caption.trimmingCharacters(in: .whitespacesAndNewlines) != (post.blok.caption ?? "")
    }

    private var canSave: Bool {
        hasChanges && !isTooLong && !isSaving
    }

    // The glass orb below iOS 26 does not dim when disabled, so the accent is what says there is something to save.
    private var saveAccent: Color? {
        canSave ? Palette.primary.s500 : nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.s6) {
                    FeedPostEditPreview(post: post)
                    captionEditor
                    if let message {
                        failure(message)
                    }
                    deleteButton
                }
                .padding(.vertical, Spacing.s4)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("edit post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(theme.colorScheme, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: cancel) {
                        Image(systemName: "xmark")
                    }
                    .toolbarGlassButton(nil, fallback: .control(theme))
                    .disabled(isSaving)
                    .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        Throbber(size: .sm, label: "Saving")
                            .foregroundStyle(theme.foreground)
                    } else {
                        Button(action: save) {
                            Image(systemName: "checkmark")
                        }
                        .toolbarGlassButton(saveAccent, fallback: .control(theme, accent: saveAccent, onAccent: Palette.white))
                        .disabled(!canSave)
                        .accessibilityLabel("Save")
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
        .task { isCaptionFocused = true }
    }

    private var captionEditor: some View {
        VStack(alignment: .leading, spacing: Spacing.s2) {
            TextField("write a caption …", text: $caption, axis: .vertical)
                .lineLimit(Self.captionLines...)
                .font(Typography.sans(Typography.Size.md))
                .focused($isCaptionFocused)
                .padding(Spacing.s3)
                .overlay(Rectangle().stroke(isCaptionFocused ? theme.foreground : theme.border, lineWidth: 1))
                .animation(Motion.stateChange, value: isCaptionFocused)
                .disabled(isSaving)
                .opacity(isSaving ? Opacities.muted : 1)
                .accessibilityLabel("Caption")

            HStack {
                Spacer(minLength: 0)
                Text("\(captionLength) / \(ComposerModel.maxCaptionLength)")
                    .font(Typography.mono(Typography.Size.xs))
                    .monospacedDigit()
                    .foregroundStyle(isTooLong ? Palette.danger.s500 : theme.muted)
                    .accessibilityLabel("\(captionLength) of \(ComposerModel.maxCaptionLength) characters")
            }
        }
        .padding(.horizontal, PageLayout.gutter)
    }

    private func failure(_ message: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s2) {
            Image(systemName: "exclamationmark.triangle.fill")
            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text("could not save")
                    .font(Typography.mono(Typography.Size.xs, weight: .bold))
                Text(message)
                    .font(Typography.mono(Typography.Size.xs))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.danger.s500)
        .padding(Spacing.s3)
        .overlay(Rectangle().stroke(Palette.danger.s500, lineWidth: 1))
        .padding(.horizontal, PageLayout.gutter)
        .accessibilityElement(children: .combine)
    }

    private var deleteButton: some View {
        VStack(spacing: Spacing.s2) {
            Button(role: .destructive) {
                isConfirmingDelete = true
            } label: {
                Label("delete post", systemImage: "trash")
                    .font(Typography.mono(Typography.Size.xs))
                    .tracking(Typography.Tracking.widest(Typography.Size.xs))
            }
            .buttonStyle(.glassPill(PillTint(fill: nil, label: Palette.danger.s500, stroke: theme.chromeStroke)))
            .disabled(isSaving)

            MonoText(
                "its files go too, unless another page uses them",
                size: Typography.Size.xs,
                opacity: Opacities.dimmed
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.s6)
        .padding(.horizontal, PageLayout.gutter)
        .confirmationDialog("delete this post?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("delete", role: .destructive, action: onDelete)
            Button("cancel", role: .cancel) {}
        } message: {
            Text("its files go too, unless another page uses them")
        }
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
        isCaptionFocused = false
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
