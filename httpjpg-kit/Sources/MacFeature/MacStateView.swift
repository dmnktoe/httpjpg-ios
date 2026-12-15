import SwiftUI
import Tokens

/// What a list shows instead of rows: loading, a failure with a retry, or nothing found.
struct MacStateView: View {
    enum Kind {
        case loading
        case failed(String)
        case empty(String)
    }

    let kind: Kind
    var retry: (() -> Void)?

    init(kind: Kind, retry: (() -> Void)? = nil) {
        self.kind = kind
        self.retry = retry
    }

    var body: some View {
        VStack(spacing: Spacing.s3) {
            switch kind {
            case .loading:
                ProgressView()
                    .controlSize(.small)
                Text(Ascii.tape)
                    .font(Typography.mono(Typography.Size.xxs))
                    .opacity(Opacities.tape)
                    .accessibilityHidden(true)
            case .failed(let message):
                Text(Ascii.error)
                    .font(Typography.mono(Typography.Size.xxs))
                    .accessibilityHidden(true)
                Text(message)
                    .font(Typography.mono(Typography.Size.xs))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                if let retry {
                    Button("Try again", action: retry)
                }
            case .empty(let message):
                Text(Ascii.empty)
                    .font(Typography.mono(Typography.Size.xxs))
                    .opacity(Opacities.subtle)
                    .accessibilityHidden(true)
                Text(message)
                    .font(Typography.mono(Typography.Size.xs))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(Spacing.s6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
