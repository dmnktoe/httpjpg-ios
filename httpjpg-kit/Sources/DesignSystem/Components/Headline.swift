import CoreText
import SwiftUI
import Tokens

public struct Headline: View {
    public enum Level: Int, Sendable, CaseIterable {
        case one = 1
        case two = 2
        case three = 3
        case four = 4

        public static func clamping(_ raw: Int) -> Level {
            Level(rawValue: min(max(raw, 1), 4)) ?? .two
        }

        var clamp: (min: CGFloat, slope: CGFloat, intercept: CGFloat, max: CGFloat) {
            switch self {
            case .one: return (36, 0.05, 16, 60)
            case .two: return (30, 0.04, 16, 48)
            case .three: return (24, 0.03, 8, 36)
            case .four: return (20, 0.02, 4, 24)
            }
        }

        var trackingRatio: CGFloat {
            switch self {
            case .one, .two: return -0.05
            case .three, .four: return -0.025
            }
        }
    }

    private let text: String
    private let level: Level
    private let alignment: TextAlign
    private let lineSpacingRatio: CGFloat

    private let color: Color?

    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.pageTheme) private var theme

    public init(
        _ text: String,
        level: Level = .one,
        alignment: TextAlign = .left,
        lineSpacing: CGFloat = -0.25,
        color: Color? = nil
    ) {
        self.text = text
        self.level = level
        self.alignment = alignment
        self.lineSpacingRatio = lineSpacing
        self.color = color
    }

    public var body: some View {
        let size = resolvedSize
        Group {
            if alignment == .justify {
                AlignedText(
                    text,
                    align: alignment,
                    font: Typography.uiHeadline(size),
                    color: resolvedColor(for: theme)
                )
            } else {
                Text(text)
                    .font(Typography.headline(size))
                    .tracking(size * level.trackingRatio)
                    .modifier(HeadlineLeading(size: size, ratio: lineSpacingRatio))
                    .multilineTextAlignment(alignment.multiline)
                    .foregroundStyle(color.map(AnyShapeStyle.init) ?? AnyShapeStyle(.foreground))
            }
        }
        .frame(maxWidth: .infinity, alignment: alignment.frame)
        .accessibilityAddTraits(.isHeader)
    }

    func resolvedColor(for theme: PageTheme) -> Color {
        color ?? theme.foreground
    }

    private var resolvedSize: CGFloat {
        let spec = level.clamp
        return Typography.clamp(
            min: spec.min,
            slope: spec.slope,
            intercept: spec.intercept,
            max: spec.max,
            width: viewportWidth
        )
    }
}

// SwiftUI drops negative lineSpacing, so tight leading needs iOS 26's lineHeight,
// whose multiple is of the point size, not the font's natural line height.
private struct HeadlineLeading: ViewModifier {
    let size: CGFloat
    let ratio: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // This tight, the last baseline sits on the frame's bottom edge and the descenders hang below it,
            // into whatever follows.
            content
                .lineHeight(.multiple(factor: naturalLineHeight + ratio))
                .padding(.bottom, ratio < 0 ? descenderDepth : 0)
        } else {
            content.lineSpacing(size * ratio)
        }
    }

    private var naturalLineHeight: CGFloat {
        let font = Typography.uiHeadline(size)
        return font.lineHeight / font.pointSize
    }

    private var descenderDepth: CGFloat {
        let font = Typography.uiHeadline(size) as CTFont
        var characters = Array("gjpqy".utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        guard CTFontGetGlyphsForCharacters(font, &characters, &glyphs, characters.count) else {
            return -CTFontGetDescent(font)
        }
        let ink = CTFontGetBoundingRectsForGlyphs(font, .default, glyphs, nil, glyphs.count)
        return max(0, -ink.minY)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.s6) {
        Headline("dominik toe", level: .one)
        Headline("selected work", level: .two)
        Headline("about", level: .three)
        Headline("subsection", level: .four)
    }
    .padding(PageLayout.gutter)
    .pageSurface(.light)
}
