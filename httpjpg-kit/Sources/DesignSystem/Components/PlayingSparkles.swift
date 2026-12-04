import SwiftUI
import Tokens

/// The web's now-playing sparkles, ⋆ ˚ ✮, each on its own beat. They show only while something plays.
public struct PlayingSparkles: View {
    private let isPlaying: Bool
    private let size: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(isPlaying: Bool, size: CGFloat = Typography.Size.md) {
        self.isPlaying = isPlaying
        self.size = size
    }

    public var body: some View {
        TimelineView(.animation(paused: !isPlaying || reduceMotion)) { context in
            let time = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            let first = Self.beat(time, period: 0.6, delay: 0)
            let second = Self.beat(time, period: 0.8, delay: 0.1)
            let third = Self.beat(time, period: 0.7, delay: 0.2)
            // The web widget's keyframes, one for one: sparkle-1 grows and tilts, sparkle-2 hops,
            // sparkle-3 swells as it fades.
            HStack(spacing: PillMetrics.hairline) {
                Text("⋆")
                    .scaleEffect(1 + 0.3 * first)
                    .rotationEffect(.degrees(10 * first))
                Text("˚")
                    .offset(y: -3 * second)
                    .rotationEffect(.degrees(-15 * second))
                Text("✮")
                    .scaleEffect(1 + 0.4 * third)
                    .opacity(1 - 0.4 * third)
            }
            .font(.system(size: size))
        }
        .opacity(isPlaying ? 1 : 0)
        .animation(Motion.stateChange, value: isPlaying)
        .accessibilityHidden(true)
    }

    // 0 → 1 → 0 once per period, eased at both ends like the CSS ease-in-out.
    private static func beat(_ time: TimeInterval, period: TimeInterval, delay: TimeInterval) -> Double {
        (1 - cos(2 * .pi * (time - delay) / period)) / 2
    }
}
