import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens
import UIKit

// Above the tab bar while it stands it has room for the whole deck; beside the minimised bar it keeps
// only the record, the title and play / pause.
@available(iOS 26.1, *)
struct NowPlayingAccessory: View {
    let player: AudioPlayerModel

    let accent: Color

    let zoom: Namespace.ID

    static let zoomID = "now-playing"

    @Environment(\.tabViewBottomAccessoryPlacement) private var placement
    @Environment(\.pageTheme) private var theme

    @State private var playPauseTaps = 0

    private var isInline: Bool {
        placement == .inline
    }

    var body: some View {
        if let track = player.track {
            HStack(spacing: isInline ? Spacing.s2 : Spacing.s3) {
                Button {
                    player.isExpanded = true
                } label: {
                    HStack(spacing: isInline ? Spacing.s2 : Spacing.s3) {
                        NowPlayingDisc(
                            artwork: player.artwork,
                            position: player.currentTime,
                            progress: progress,
                            accent: accent
                        )
                        titles(track)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(accessibilityTitle(track))
                .accessibilityHint("Opens the full player")

                if !isInline {
                    NowPlayingEqualizer(isPlaying: player.isPlaying, color: accent)
                }
                playPause
                if !isInline {
                    stop
                }
            }
            .padding(.horizontal, isInline ? Spacing.s2 : Spacing.s3)
            .foregroundStyle(theme.foreground)
            .matchedTransitionSource(id: Self.zoomID, in: zoom)
        }
    }

    private func titles(_ track: AudioTrack) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Marquee(
                "\(track.title)  \(Ascii.dividerMusic)  ",
                font: Typography.uiMono(Typography.Size.xs, weight: .bold),
                speed: .rate(20),
                color: theme.foreground
            )
            if !isInline {
                Text(subtitle(track))
                    .font(Typography.mono(Typography.Size.xxs))
                    .monospacedDigit()
                    .lineLimit(1)
                    .opacity(Opacities.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var playPause: some View {
        Button {
            playPauseTaps += 1
            player.togglePlayPause()
        } label: {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: Typography.Size.lg, weight: .bold))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Spacing.s8, height: Spacing.s8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: playPauseTaps)
        .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
    }

    private var stop: some View {
        Button {
            player.stop()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: Typography.Size.sm, weight: .semibold))
                .opacity(Opacities.muted)
                .frame(width: Spacing.s7, height: Spacing.s8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Stop playback")
    }

    private var progress: Double {
        guard player.duration > 0 else { return 0 }
        return min(max(player.currentTime / player.duration, 0), 1)
    }

    private func subtitle(_ track: AudioTrack) -> String {
        let time = "\(Self.timestamp(player.currentTime)) / \(Self.timestamp(player.duration))"
        guard let artist = track.artist, !artist.isEmpty else { return time }
        return "\(artist) · \(time)"
    }

    private func accessibilityTitle(_ track: AudioTrack) -> String {
        guard let artist = track.artist, !artist.isEmpty else { return "Now playing: \(track.title)" }
        return "Now playing: \(track.title), \(artist)"
    }

    private static func timestamp(_ value: TimeInterval) -> String {
        guard value.isFinite, value > 0 else { return "0:00" }
        let total = Int(value.rounded(.down))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

private struct NowPlayingDisc: View {
    let artwork: UIImage?
    let position: TimeInterval
    let progress: Double
    let accent: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageTheme) private var theme

    // 33⅓ rpm, turned by the playhead rather than a clock: a pause stops the record and a seek spins it.
    private static let degreesPerSecond = 200.0

    // The player publishes its time twice a second; a linear step of the same length keeps the turn smooth.
    private static let tick = 0.5

    private static let spindleRatio: CGFloat = 0.22

    private static let grooveRatio: CGFloat = 0.62

    // One size in both placements: the system morphs the accessory between them, and a record that
    // resized inside the morph sprang out of it.
    private let diameter = Spacing.s6

    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.foreground.opacity(Opacities.tape), lineWidth: PillMetrics.hairline * 2)
            // A half-second step moves the ring by a degree or so: it needs no animation of its own.
            Circle()
                .trim(from: 0, to: progress)
                .stroke(accent, style: StrokeStyle(lineWidth: PillMetrics.hairline * 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
            record
                .padding(Spacing.s1)
        }
        .frame(width: diameter + Spacing.s1 * 2, height: diameter + Spacing.s1 * 2)
        .accessibilityHidden(true)
    }

    private var record: some View {
        cover
            .frame(width: diameter, height: diameter)
            .clipShape(Circle())
            .overlay {
                Circle()
                    .strokeBorder(theme.background.opacity(Opacities.dimmed), lineWidth: PillMetrics.hairline)
                    .frame(width: diameter * Self.grooveRatio, height: diameter * Self.grooveRatio)
            }
            .overlay {
                Circle()
                    .fill(theme.background)
                    .frame(width: diameter * Self.spindleRatio, height: diameter * Self.spindleRatio)
            }
            // Scoped to the turn alone: an animation keyed on the playhead also caught the accessory's
            // own moves between its placements and dragged the record out of it.
            .animation(reduceMotion ? nil : .linear(duration: Self.tick)) { record in
                record.rotationEffect(.degrees(reduceMotion ? 0 : position * Self.degreesPerSecond))
            }
    }

    @ViewBuilder
    private var cover: some View {
        if let artwork {
            Image(uiImage: artwork)
                .resizable()
                .scaledToFill()
        } else {
            theme.foreground
                .overlay {
                    Text("♫")
                        .font(Typography.mono(Typography.Size.xs))
                        .foregroundStyle(theme.background)
                        .offset(y: -diameter / 4)
                }
        }
    }
}

private struct NowPlayingEqualizer: View {
    let isPlaying: Bool
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let levels = Array("▁▂▃▄▅▆▇")

    private static let frame: TimeInterval = 0.16

    var body: some View {
        TimelineView(.animation(minimumInterval: Self.frame, paused: !isPlaying || reduceMotion)) { context in
            Text(bars(at: context.date))
                .font(Typography.mono(Typography.Size.sm))
                .foregroundStyle(color)
                .opacity(isPlaying ? 1 : Opacities.dimmed)
        }
        .accessibilityHidden(true)
    }

    private func bars(at date: Date) -> String {
        guard isPlaying else { return "▁▁▁" }
        guard !reduceMotion else { return "▃▅▂" }
        let step = Int(date.timeIntervalSinceReferenceDate / Self.frame)
        let bars = (0..<3).map { bar in
            Self.levels[(step * (bar + 3) + bar * 5) % Self.levels.count]
        }
        return String(bars)
    }
}
