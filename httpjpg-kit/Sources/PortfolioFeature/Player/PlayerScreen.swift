import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

struct PlayerScreen: View {
    let player: AudioPlayerModel

    @Environment(\.pageTheme) private var theme

    @State private var playPauseTaps = 0
    @State private var isWide = false

    private static let playGlyphSize: CGFloat = 28

    private static let backdropBlur = Spacing.s16

    var body: some View {
        VStack(spacing: Spacing.s6) {
            MonoText("╱╱ #welovemusic ╱╱", size: Typography.Size.xs, tracking: Typography.Tracking.widest(Typography.Size.xs), opacity: Opacities.muted)
                .padding(.top, Spacing.s8)

            if let track = player.track {
                let layout = isWide
                    ? AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.s8))
                    : AnyLayout(VStackLayout(spacing: Spacing.s8))
                layout {
                    PlayerRecord(
                        artwork: player.artwork,
                        position: player.currentTime,
                        isPlaying: player.isPlaying,
                        glow: player.artworkColor?.fill
                    )
                    .padding(.horizontal, isWide ? 0 : Spacing.s8)
                    .frame(maxWidth: isWide ? .infinity : nil)
                    controls(track)
                        .frame(maxWidth: isWide ? .infinity : nil)
                }
                .padding(.horizontal, isWide ? PageLayout.gutter : 0)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { backdrop }
        .onGeometryChange(for: Bool.self, of: { $0.size.width > $0.size.height }) { isWide = $0 }
        .animation(Motion.mediaIn, value: player.artwork)
        .pageTheme(theme)
        .pageSurface(theme)
        .presentationDragIndicator(.visible)
    }

    // The cover itself, blown up and blurred behind everything: the sheet takes on the record's colours
    // the way the web widget glows in them.
    @ViewBuilder
    private var backdrop: some View {
        if let artwork = player.artwork {
            Image(uiImage: artwork)
                .resizable()
                .scaledToFill()
                .blur(radius: Self.backdropBlur)
                .opacity(Opacities.dimmed)
                .ignoresSafeArea()
                .transition(.opacity)
                .accessibilityHidden(true)
        }
    }

    private func controls(_ track: AudioTrack) -> some View {
        VStack(spacing: Spacing.s6) {
            VStack(spacing: Spacing.s2) {
                Headline(track.title, level: .three, alignment: .center)
                    .lineLimit(3)
                HStack(spacing: Spacing.s2) {
                    if let artist = track.artist {
                        MonoText(artist, size: Typography.Size.sm, opacity: Opacities.muted)
                    }
                    PlayingSparkles(isPlaying: player.isPlaying, size: Typography.Size.sm)
                }
            }
            .padding(.horizontal, PageLayout.gutter)

            PlayerScrubber(
                currentTime: player.currentTime,
                duration: player.duration,
                fill: player.artworkColor?.fill ?? theme.foreground
            ) { player.seek(to: $0) }
            .padding(.horizontal, PageLayout.gutter)

            transport

            AirPlayPicker(tint: theme.foreground)
                .frame(width: Spacing.s11, height: Spacing.s11)
                .accessibilityLabel("AirPlay")
        }
    }

    private var transport: some View {
        HStack(spacing: Spacing.s6) {
            skipButton(by: -15, label: "↺15", accessibility: "Back 15 seconds")
            Button {
                playPauseTaps += 1
                player.togglePlayPause()
            } label: {
                Text(player.isPlaying ? "▮▮" : "▸")
                    .font(Typography.mono(Self.playGlyphSize, weight: .bold))
                    .contentTransition(.opacity)
                    .animation(Motion.pressed, value: player.isPlaying)
            }
            .buttonStyle(
                .glassOrb(
                    .control(theme, accent: player.artworkColor?.fill, onAccent: player.artworkColor?.onFill),
                    diameter: Spacing.s20
                )
            )
            .sensoryFeedback(.impact(weight: .light), trigger: playPauseTaps)
            .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
            skipButton(by: 15, label: "15↻", accessibility: "Forward 15 seconds")
        }
    }

    private func skipButton(by seconds: TimeInterval, label: String, accessibility: String) -> some View {
        Button {
            player.seek(to: max(player.currentTime + seconds, 0))
        } label: {
            Text(label)
                .font(Typography.mono(Typography.Size.sm, weight: .semibold))
        }
        .buttonStyle(.glassOrb(.control(theme), diameter: Spacing.s14))
        .accessibilityLabel(accessibility)
    }
}
