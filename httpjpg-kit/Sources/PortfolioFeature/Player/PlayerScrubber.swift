import DesignSystem
import SwiftUI
import Tokens
import UIKit

// The tape the web draws its dividers with, as a scrubber: a drag shows where it lands and seeks once,
// on release, so the stream is not asked for every cell on the way.
struct PlayerScrubber: View {
    let currentTime: TimeInterval
    let duration: TimeInterval
    let fill: Color
    let onSeek: (TimeInterval) -> Void

    @Environment(\.pageTheme) private var theme

    @State private var dragFraction: Double?

    private static let filledCell = "▰"

    private static let emptyCell = "▱"

    private static let cellSize = Typography.Size.md

    private static let adjustStep: TimeInterval = 15

    private var fraction: Double {
        if let dragFraction { return dragFraction }
        guard duration > 0 else { return 0 }
        return min(max(currentTime / duration, 0), 1)
    }

    private var shownTime: TimeInterval {
        dragFraction.map { $0 * duration } ?? currentTime
    }

    var body: some View {
        VStack(spacing: Spacing.s1) {
            GeometryReader { proxy in
                tape(width: proxy.size.width)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .contentShape(Rectangle())
                    .gesture(drag(width: proxy.size.width))
            }
            .frame(height: Spacing.s6)

            HStack {
                MonoText(Self.timestamp(shownTime), size: Typography.Size.xxs, opacity: Opacities.muted)
                Spacer(minLength: 0)
                MonoText("-" + Self.timestamp(max(duration - shownTime, 0)), size: Typography.Size.xxs, opacity: Opacities.muted)
            }
        }
        .sensoryFeedback(.selection, trigger: dragFraction == nil)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Position")
        .accessibilityValue("\(Self.timestamp(currentTime)) of \(Self.timestamp(duration))")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onSeek(currentTime + Self.adjustStep)
            case .decrement: onSeek(max(currentTime - Self.adjustStep, 0))
            @unknown default: break
            }
        }
    }

    // The cells are measured in the font the text draws with: ▰ comes from a fallback font, wider than
    // the mono digits around it.
    private func tape(width: CGFloat) -> some View {
        let cell = (Self.filledCell as NSString)
            .size(withAttributes: [.font: Typography.uiMono(Self.cellSize)])
            .width
        let count = max(Int(width / max(cell, 1)), 1)
        let filled = min(Int((fraction * Double(count)).rounded(.down)), count)
        return (
            Text(String(repeating: Self.filledCell, count: filled))
                .foregroundStyle(fill)
            + Text(String(repeating: Self.emptyCell, count: count - filled))
                .foregroundStyle(theme.foreground.opacity(Opacities.dimmed))
        )
        .font(Typography.mono(Self.cellSize))
        .lineLimit(1)
        .fixedSize()
    }

    private func drag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard width > 0 else { return }
                dragFraction = min(max(value.location.x / width, 0), 1)
            }
            .onEnded { _ in
                if let dragFraction, duration > 0 {
                    onSeek(dragFraction * duration)
                }
                dragFraction = nil
            }
    }

    private static func timestamp(_ value: TimeInterval) -> String {
        guard value.isFinite, value > 0 else { return "0:00" }
        let total = Int(value.rounded(.down))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
