import DesignSystem
import SwiftUI
import Tokens
import UIKit

// A black record with the cover as its label, turning with the playhead. The grooves are circles and
// look the same at every angle, so it is the label and the sheen above it that make the turn read; the
// sheen stays put, like light on a real record.
struct Vinyl: View {
    let artwork: UIImage?
    let position: TimeInterval
    let isPlaying: Bool
    let side: CGFloat

    var labelRatio: CGFloat = 0.36

    var grooveInsets: [CGFloat] = [0.04, 0.09, 0.14, 0.19, 0.24]

    private static let spindleRatio: CGFloat = 0.06

    // Off-palette on purpose: a record is black in either theme, its grooves and sheen a faint white.
    private static let grooveOpacity = 0.14

    private static let sheenOpacity = 0.22

    var body: some View {
        RecordTurn(position: position, isPlaying: isPlaying) {
            ZStack {
                Circle()
                    .fill(Palette.black)
                ForEach(grooveInsets, id: \.self) { inset in
                    Circle()
                        .strokeBorder(Palette.white.opacity(Self.grooveOpacity), lineWidth: PillMetrics.hairline)
                        .padding(side * inset)
                }
                label
                    .frame(width: side * labelRatio, height: side * labelRatio)
                    .clipShape(Circle())
                Circle()
                    .fill(Palette.black)
                    .frame(width: side * Self.spindleRatio, height: side * Self.spindleRatio)
            }
            .frame(width: side, height: side)
        }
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
                .allowsHitTesting(false)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var label: some View {
        if let artwork {
            Image(uiImage: artwork)
                .resizable()
                .scaledToFill()
        } else {
            // A track without a cover is a white label, like a promo pressing: a clean disc instead of a
            // placeholder smeared round by the turn.
            Palette.white
        }
    }
}
