import DesignSystem
import SwiftUI
import Tokens
import UIKit

// The cover as a sleeve, and the record behind it: it slides out while the track plays and turns at
// 33⅓ rpm with the playhead, so a pause stops it and a seek spins it.
struct PlayerRecord: View {
    let artwork: UIImage?
    let position: TimeInterval
    let isPlaying: Bool
    let glow: Color?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageTheme) private var theme

    private static let degreesPerSecond = 200.0

    private static let tick = 0.5

    // How far the record shows past the sleeve's edge, as a share of the sleeve: a sliver at rest.
    private static let playingReveal: CGFloat = 0.32

    private static let restingReveal: CGFloat = 0.08

    private static let labelRatio: CGFloat = 0.36

    private static let spindleRatio: CGFloat = 0.035

    private static let grooveInsets: [CGFloat] = [0.04, 0.09, 0.14, 0.19, 0.24]

    // Off-palette on purpose: a record is black in either theme, its grooves and sheen a faint white.
    private static let grooveOpacity = 0.1

    private static let sheenOpacity = 0.16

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
        ZStack {
            Circle()
                .fill(Palette.black)
            ForEach(Self.grooveInsets, id: \.self) { inset in
                Circle()
                    .strokeBorder(Palette.white.opacity(Self.grooveOpacity), lineWidth: PillMetrics.hairline)
                    .padding(side * inset)
            }
            cover
                .frame(width: side * Self.labelRatio, height: side * Self.labelRatio)
                .clipShape(Circle())
            Circle()
                .fill(theme.background)
                .frame(width: side * Self.spindleRatio, height: side * Self.spindleRatio)
        }
        .frame(width: side, height: side)
        .animation(reduceMotion ? nil : .linear(duration: Self.tick)) { record in
            record.rotationEffect(.degrees(reduceMotion ? 0 : position * Self.degreesPerSecond))
        }
        // The light stays where it is while the record turns under it.
        .overlay {
            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            .clear,
                            Palette.white.opacity(Self.sheenOpacity),
                            .clear,
                            .clear,
                            Palette.white.opacity(Self.sheenOpacity),
                            .clear,
                        ],
                        center: .center
                    )
                )
                .blendMode(.screen)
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
