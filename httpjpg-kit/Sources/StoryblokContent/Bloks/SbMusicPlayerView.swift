import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens

public struct SbMusicPlayerView: View {
    private let blok: MusicPlayerBlok

    @Environment(\.playAudioTrack) private var playAudioTrack
    @Environment(\.audioPlayback) private var playback
    @Environment(\.toggleAudioPlayback) private var togglePlayback
    @Environment(\.openURL) private var openURL
    @Environment(\.pageTheme) private var theme

    public init(blok: MusicPlayerBlok) {
        self.blok = blok
    }

    public var body: some View {
        if blok.sourceURL != nil {
            VStack(spacing: Spacing.s3) {
                MonoText(blok.decoration, size: Typography.Size.xs, opacity: Opacities.muted)
                if let headerText = blok.headerText {
                    MonoText(headerText, size: Typography.Size.sm)
                }

                if let track = blok.track {
                    trackRow(track)
                } else if let url = blok.externalURL {
                    handoff(url)
                }

                if let footerText = blok.footerText {
                    MonoText(footerText, size: Typography.Size.sm)
                }
                MonoText(blok.decoration, size: Typography.Size.xs, opacity: Opacities.muted)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.s4)
            .overlay(Rectangle().stroke(theme.border, lineWidth: 1))
            .blokSpacing(blok.spacing)
        }
    }

    private func trackRow(_ track: AudioTrack) -> some View {
        let isCurrent = playback.holds(track)
        let isPlaying = isCurrent && playback.isPlaying
        return HStack(spacing: Spacing.s3) {
            if blok.showsArtwork, let artworkURL = track.artworkURL {
                RemoteImage(url: artworkURL, aspectRatio: 1)
                    .frame(width: 48, height: 48)
                    .overlay(Rectangle().stroke(theme.border, lineWidth: 1))
            }
            if blok.showsInfo {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: Spacing.s1) {
                        Text(track.title)
                            .font(Typography.sansBold(Typography.Size.sm))
                            .lineLimit(1)
                        PlayingSparkles(isPlaying: isPlaying, size: Typography.Size.xs)
                    }
                    if let artist = track.artist {
                        MonoText(artist, size: Typography.Size.xs, opacity: Opacities.muted)
                    }
                }
            }
            Spacer(minLength: Spacing.s2)
            Button {
                if isCurrent {
                    togglePlayback()
                } else {
                    playAudioTrack(track)
                }
            } label: {
                Text(isPlaying ? "▮▮" : "▸")
                    .font(Typography.mono(Typography.Size.lg, weight: .bold))
                    .contentTransition(.opacity)
                    .animation(Motion.pressed, value: isPlaying)
            }
            .buttonStyle(.glassOrb(isPlaying ? .selected(theme) : .control(theme)))
            .accessibilityLabel(isPlaying ? "Pause \(track.title)" : "Play \(track.title)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func handoff(_ url: URL) -> some View {
        Button {
            openURL(url)
        } label: {
            MonoText("▸ listen on \(url.host ?? blok.source)", size: Typography.Size.sm)
                .padding(.vertical, Spacing.s2)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
