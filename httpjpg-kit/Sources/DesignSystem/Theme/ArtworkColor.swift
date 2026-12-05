import SwiftUI
import Tokens
import UIKit

/// The most vibrant colour of a cover, as the web's now-playing widget glows in: an average would turn
/// most covers grey.
public struct ArtworkColor: Equatable, Sendable {
    public let fill: Color
    public let onFill: Color

    public let hex: UInt32

    public init(hex: UInt32) {
        self.hex = hex
        fill = Color(hex: hex)
        let prefersLight = Palette.prefersLightForeground(String(format: "#%06X", hex)) ?? true
        onFill = prefersLight ? Palette.white : Palette.black
    }

    /// Nil for a cover without a colour worth glowing in: greys, near-black, near-white.
    public static func vibrant(in image: UIImage) -> ArtworkColor? {
        guard let pixels = samples(of: image) else { return nil }

        var buckets = [Bucket](repeating: Bucket(), count: hueBuckets)
        for pixel in pixels {
            let (red, green, blue) = pixel
            let brightest = max(red, green, blue)
            let darkest = min(red, green, blue)
            let chroma = brightest - darkest
            guard brightest > minimumBrightness, chroma > 0 else { continue }
            let saturation = chroma / brightest
            guard saturation > minimumSaturation else { continue }

            let weight = saturation * brightest
            let index = min(Int(hue(red: red, green: green, blue: blue, brightest: brightest, chroma: chroma) * Double(hueBuckets)), hueBuckets - 1)
            buckets[index].add(red: red, green: green, blue: blue, weight: weight)
        }

        guard let best = buckets.max(by: { $0.weight < $1.weight }), best.weight > 0 else { return nil }
        return ArtworkColor(hex: best.hex)
    }

    // A cover shrunk this far keeps its colour areas and loses the noise of its detail.
    private static let sampleSide = 24

    private static let hueBuckets = 12

    private static let minimumBrightness = 0.2

    private static let minimumSaturation = 0.3

    private static func samples(of image: UIImage) -> [(Double, Double, Double)]? {
        let side = sampleSide
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else { return false }
            // UIKit's draw honours the image's orientation and any backing that is not a CGImage.
            UIGraphicsPushContext(context)
            context.translateBy(x: 0, y: CGFloat(side))
            context.scaleBy(x: 1, y: -1)
            image.draw(in: CGRect(x: 0, y: 0, width: side, height: side))
            UIGraphicsPopContext()
            return true
        }
        guard drawn else { return nil }
        return stride(from: 0, to: bytes.count, by: 4).map { offset in
            (Double(bytes[offset]) / 255, Double(bytes[offset + 1]) / 255, Double(bytes[offset + 2]) / 255)
        }
    }

    private static func hue(red: Double, green: Double, blue: Double, brightest: Double, chroma: Double) -> Double {
        let sector: Double
        if brightest == red {
            sector = ((green - blue) / chroma).truncatingRemainder(dividingBy: 6)
        } else if brightest == green {
            sector = (blue - red) / chroma + 2
        } else {
            sector = (red - green) / chroma + 4
        }
        let turn = sector / 6
        return turn < 0 ? turn + 1 : turn
    }
}

private struct Bucket {
    var red = 0.0
    var green = 0.0
    var blue = 0.0
    var weight = 0.0

    mutating func add(red: Double, green: Double, blue: Double, weight: Double) {
        self.red += red * weight
        self.green += green * weight
        self.blue += blue * weight
        self.weight += weight
    }

    var hex: UInt32 {
        func channel(_ value: Double) -> UInt32 {
            UInt32(min(max((value / weight * 255).rounded(), 0), 255))
        }
        return channel(red) << 16 | channel(green) << 8 | channel(blue)
    }
}
