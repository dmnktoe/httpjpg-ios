import SwiftUI
import Tokens
import UIKit
import XCTest

@testable import DesignSystem

final class ArtworkColorTests: XCTestCase {
    func testTheVibrantAreaWinsOverALargerGreyOne() throws {
        let cover = image(size: 40) { context in
            UIColor(white: 0.5, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 40))
            UIColor(red: 0.9, green: 0.1, blue: 0.2, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 14, height: 40))
        }

        let color = try XCTUnwrap(ArtworkColor.vibrant(in: cover))

        let red = (color.hex >> 16) & 0xFF
        let green = (color.hex >> 8) & 0xFF
        XCTAssertGreaterThan(red, 0xB0)
        XCTAssertLessThan(green, 0x40)
    }

    func testAGreyCoverHasNoColourToGlowIn() {
        let cover = image(size: 40) { context in
            UIColor(white: 0.4, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 40))
        }

        XCTAssertNil(ArtworkColor.vibrant(in: cover))
    }

    func testAPaleColourTakesDarkGlyphs() {
        let color = ArtworkColor(hex: 0xFDE047)

        XCTAssertEqual(color.onFill, Palette.black)
    }

    func testADeepColourTakesLightGlyphs() {
        let color = ArtworkColor(hex: 0x1E3A8A)

        XCTAssertEqual(color.onFill, Palette.white)
    }

    private func image(size: CGFloat, draw: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format).image(actions: draw)
    }
}
