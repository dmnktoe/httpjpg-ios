import CoreGraphics
import Tokens

public enum PillMetrics {
    public static let labelHeight: CGFloat = Spacing.s4

    public static let horizontalPadding: CGFloat = Spacing.s4

    public static let verticalPadding: CGFloat = Spacing.s3

    public static let compactHorizontalPadding: CGFloat = Spacing.s3

    public static let compactVerticalPadding: CGFloat = Spacing.s2

    public static let orbDiameter: CGFloat = Spacing.s10

    public static let compactOrbDiameter: CGFloat = Spacing.s9

    public static let hairline: CGFloat = 1

    public static let pressedScale: CGFloat = 0.96

    public static let labelScaleFloor: CGFloat = 0.7

    // Glass-to-selection inset, taken out of the segment padding so the bar stays as tall as a lone pill.
    public static let tabInset: CGFloat = Spacing.s1

    public static let scrubStretch: CGFloat = 1.04

    // A standing bar's segments are capsules as wide as the bar inside its inset, so the selection's
    // round ends sit concentric in the bar's.
    public static let railSegmentWidth: CGFloat = Spacing.s14

    public static let railSegmentHeight: CGFloat = Spacing.s16

    public static let railWidth: CGFloat = railSegmentWidth + tabInset * 2

    public static let tapSlop: CGFloat = Spacing.s2
}
