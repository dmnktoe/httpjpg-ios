import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

struct FeedPostEditForm: View {
    let post: FeedPost
    @Binding var caption: String
    let isSaving: Bool
    let message: String?
    let onDelete: () -> Void

    @Environment(\.pageTheme) private var theme

    @State private var isConfirmingDelete = false
    @FocusState private var isCaptionFocused: Bool

    private static let captionLines = 6

    private var captionLength: Int {
        caption.utf16.count
    }

    private var isTooLong: Bool {
        captionLength > ComposerModel.maxCaptionLength
    }

    var body: some View {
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
        .onChange(of: isSaving) { _, saving in
            if saving { isCaptionFocused = false }
        }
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
}
