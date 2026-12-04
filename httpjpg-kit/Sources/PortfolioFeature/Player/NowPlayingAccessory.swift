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
                            isPlaying: player.isPlaying,
                            progress: progress,
                            glow: glow
                        )
                        titles(track)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(accessibilityTitle(track))
                .accessibilityHint("Opens the full player")

                if !isInline {
                    PlayingSparkles(isPlaying: player.isPlaying)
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

    private var glow: Color {
        player.artworkColor?.fill ?? theme.foreground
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
    let isPlaying: Bool
    let progress: Double
    let glow: Color

    @Environment(\.pageTheme) private var theme

    // One size in both placements: the system morphs the accessory between them, and a record that
    // resized inside the morph sprang out of it.
    private let diameter = Spacing.s6

    // At this size a whole cover turning was a smudge: the record stays black with one groove, and the
    // cover shrinks to the label it would be.
    private static let labelRatio: CGFloat = 0.5

    private static let grooveInsets: [CGFloat] = [0.12]

    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.foreground.opacity(Opacities.tape), lineWidth: PillMetrics.hairline * 2)
            // A half-second step moves the ring by a degree or so: it needs no animation of its own.
            Circle()
                .trim(from: 0, to: progress)
                .stroke(glow, style: StrokeStyle(lineWidth: PillMetrics.hairline * 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Vinyl(
                artwork: artwork,
                position: position,
                isPlaying: isPlaying,
                side: diameter,
                labelRatio: Self.labelRatio,
                grooveInsets: Self.grooveInsets
            )
            .padding(Spacing.s1)
        }
        .frame(width: diameter + Spacing.s1 * 2, height: diameter + Spacing.s1 * 2)
        .accessibilityHidden(true)
    }
}
