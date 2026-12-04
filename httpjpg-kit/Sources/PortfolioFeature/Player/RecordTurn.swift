import SwiftUI

// Turns its content like a record at 33⅓ rpm, on the display's clock, carried on from the last
// playhead the player published. No animation transaction is involved: one keyed on the playhead also
// carried whatever moved around the record in the same frame, and the tab bar's accessory shook the
// record out of itself while it morphed.
struct RecordTurn<Content: View>: View {
    let position: TimeInterval
    let isPlaying: Bool
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var anchor = TurnAnchor(position: 0, date: .distantPast)

    private static var degreesPerSecond: Double { 200 }

    // The player publishes twice a second; past this the clock stops running ahead of a stalled stream.
    private static var longestGlide: TimeInterval { 1 }

    var body: some View {
        TimelineView(.animation(paused: !isPlaying || reduceMotion)) { context in
            content
                .rotationEffect(.degrees(reduceMotion ? 0 : played(at: context.date, playing: isPlaying) * Self.degreesPerSecond))
        }
        .geometryGroup()
        .onChange(of: position, initial: true) { _, newPosition in
            anchor = TurnAnchor(position: newPosition, date: .now)
        }
        // Pausing freezes the record where it stands instead of springing back to the last tick.
        .onChange(of: isPlaying) { wasPlaying, _ in
            let now = Date.now
            anchor = TurnAnchor(position: played(at: now, playing: wasPlaying), date: now)
        }
    }

    private func played(at date: Date, playing: Bool) -> TimeInterval {
        guard playing else { return anchor.position }
        let glide = min(max(date.timeIntervalSince(anchor.date), 0), Self.longestGlide)
        return anchor.position + glide
    }
}

private struct TurnAnchor {
    let position: TimeInterval
    let date: Date
}
