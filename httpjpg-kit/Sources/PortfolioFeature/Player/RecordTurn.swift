import SwiftUI

// Turns its content like a record at 33⅓ rpm with the playhead, so a pause stops it and a seek spins it.
struct RecordTurn<Content: View>: View {
    let position: TimeInterval
    let isPlaying: Bool
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static var degreesPerSecond: Double { 200 }

    var body: some View {
        PlayheadTimeline(position: position, isPlaying: isPlaying) { played in
            content
                .rotationEffect(.degrees(reduceMotion ? 0 : played * Self.degreesPerSecond))
        }
        .geometryGroup()
    }
}
