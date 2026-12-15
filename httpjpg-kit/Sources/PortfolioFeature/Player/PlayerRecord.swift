import DesignSystem
import SwiftUI
import Tokens
import UIKit

struct PlayerRecord: View {
    let artwork: UIImage?
    let position: TimeInterval
    let isPlaying: Bool
    let glow: Color?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageTheme) private var theme

    private static let playingReveal: CGFloat = 0.32

    private static let restingReveal: CGFloat = 0.08

    var body: some View {
        Color.clear
            .aspectRatio(1 + Self.playingReveal, contentMode: .fit)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    let side = proxy.size.height
                    ZStack(alignment: .leading) {
                        record(side: side)
                            .offset(x: side * (isPlaying ? Self.playingReveal : Self.restingReveal))
                            .animation(reduceMotion ? nil : Motion.glide, value: isPlaying)
                        sleeve(side: side)
                    }
                    .frame(width: proxy.size.width, height: side, alignment: .leading)
                }
            }
            .accessibilityHidden(true)
    }

    private func sleeve(side: CGFloat) -> some View {
        cover
            .frame(width: side, height: side)
            .clipped()
            .overlay(Rectangle().strokeBorder(theme.border, lineWidth: PillMetrics.hairline))
            .shadow(color: (glow ?? Palette.black).opacity(Opacities.subtle), radius: Spacing.s8)
    }

    private func record(side: CGFloat) -> some View {
        Vinyl(artwork: artwork, position: position, isPlaying: isPlaying, side: side)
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
                    Text(Ascii.dividerMusic)
                        .font(Typography.mono(Typography.Size.sm))
                        .lineLimit(1)
                        .minimumScaleFactor(PillMetrics.labelScaleFloor)
                        .foregroundStyle(theme.background)
                        .padding(Spacing.s1)
                }
        }
    }
}
