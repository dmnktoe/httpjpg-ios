import SwiftUI
import Tokens
import UIKit

/// Battlelog's loading bars, as on the web: a white sprite drawn as a template, so it takes the foreground style.
public struct Throbber: View {
    public enum Size: Sendable {
        case sm
        case md

        var side: CGFloat {
            switch self {
            case .sm: return Spacing.s4
            case .md: return Spacing.s8
            }
        }
    }

    static let frameCount = 30
    static let period: TimeInterval = 0.8
    // The web holds the mask at 75.86 % of the strip, which is frame 22.
    static let stillFrame = 22

    private let size: Size
    private let label: String?
    private let pinnedFrame: Int?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale

    /// Pass `label: nil` beside a visible label, which already says what is loading.
    public init(size: Size = .md, label: String? = "Loading") {
        self.init(size: size, label: label, pinnedFrame: nil)
    }

    init(size: Size, label: String?, pinnedFrame: Int?) {
        self.size = size
        self.label = label
        self.pinnedFrame = pinnedFrame
    }

    public var body: some View {
        sprite
            .frame(width: size.side, height: size.side)
            .accessibilityElement()
            .accessibilityLabel(label ?? "")
            .accessibilityHidden(label == nil)
    }

    @ViewBuilder
    private var sprite: some View {
        if let frame = pinnedFrame ?? (reduceMotion ? Self.stillFrame : nil) {
            image(frame)
        } else {
            TimelineView(.animation(minimumInterval: Self.period / Double(Self.frameCount))) { context in
                image(Self.frame(at: context.date))
            }
        }
    }

    @ViewBuilder
    private func image(_ index: Int) -> some View {
        if Self.frames.indices.contains(index) {
            Image(uiImage: Self.frames[index])
                .renderingMode(.template)
                .interpolation(interpolation)
                .resizable()
        } else {
            Color.clear
        }
    }

    // Nearest-neighbour keeps the hard pixel edges when the sprite is enlarged, but drops whole rows of bars when it shrinks.
    private var interpolation: Image.Interpolation {
        size.side * displayScale >= Self.frameSide ? .none : .high
    }

    static func frame(at date: Date) -> Int {
        let phase = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period) / period
        return min(max(Int(phase * Double(frameCount)), 0), frameCount - 1)
    }

    static let frames: [UIImage] = {
        guard let url = Bundle.module.url(forResource: "battlelog", withExtension: "png", subdirectory: "Loader"),
              let strip = UIImage(contentsOfFile: url.path)?.cgImage
        else { return [] }
        let side = strip.width / frameCount
        let size = CGSize(width: side, height: strip.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        // A cropped CGImage still points into the strip, and Core Animation's renderInContext faults on it (SIGBUS),
        // so each frame gets a bitmap of its own.
        return (0 ..< frameCount).compactMap { index in
            strip.cropping(to: CGRect(x: index * side, y: 0, width: side, height: strip.height)).map { cropped in
                renderer.image { _ in UIImage(cgImage: cropped).draw(in: CGRect(origin: .zero, size: size)) }
            }
        }
    }()

    private static var frameSide: CGFloat {
        frames.first.map { CGFloat($0.cgImage?.width ?? 0) } ?? 0
    }
}
