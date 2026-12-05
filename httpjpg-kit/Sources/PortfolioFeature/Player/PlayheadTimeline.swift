import SwiftUI

// The playhead on the display's clock: the player publishes twice a second, and this carries on from
// the last value every frame in between, so what follows it moves smoothly instead of in steps. No
// animation transaction is involved: one keyed on the playhead also carried whatever moved around it in
// the same frame, and the tab bar's accessory shook its contents out of itself while it morphed.
struct PlayheadTimeline<Content: View>: View {
    let position: TimeInterval
    let isPlaying: Bool
    @ViewBuilder let content: (TimeInterval) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var anchor = PlayheadAnchor(position: 0, date: .distantPast)

    // Past this the clock stops running ahead of a stalled stream.
    private static var longestGlide: TimeInterval { 1 }

    var body: some View {
        TimelineView(.animation(paused: !isPlaying || reduceMotion)) { context in
            content(reduceMotion ? position : played(at: context.date, playing: isPlaying))
        }
        .onChange(of: position, initial: true) { _, newPosition in
            anchor = PlayheadAnchor(position: newPosition, date: .now)
        }
        // Pausing freezes the playhead where it stands instead of springing back to the last tick.
        .onChange(of: isPlaying) { wasPlaying, _ in
            let now = Date.now
            anchor = PlayheadAnchor(position: played(at: now, playing: wasPlaying), date: now)
        }
    }

    private func played(at date: Date, playing: Bool) -> TimeInterval {
        guard playing else { return anchor.position }
        let glide = min(max(date.timeIntervalSince(anchor.date), 0), Self.longestGlide)
        return anchor.position + glide
    }
}

private struct PlayheadAnchor {
    let position: TimeInterval
    let date: Date
}
