import CoreGraphics
import XCTest

@testable import DesignSystem

final class LightboxGeometryTests: XCTestCase {
    private let screen = CGSize(width: 400, height: 800)

    func testALandscapePictureFitsTheWidth() {
        XCTAssertEqual(LightboxGeometry.fittedSize(aspectRatio: 2, in: screen), CGSize(width: 400, height: 200))
    }

    func testAPortraitPictureTallerThanTheScreenFitsTheHeight() {
        XCTAssertEqual(LightboxGeometry.fittedSize(aspectRatio: 0.25, in: screen), CGSize(width: 200, height: 800))
    }

    func testAFittedRectIsCentred() {
        let rect = LightboxGeometry.fittedRect(aspectRatio: 1, in: CGRect(x: 10, y: 20, width: 200, height: 100))

        XCTAssertEqual(rect, CGRect(x: 60, y: 20, width: 100, height: 100))
    }

    func testAFilledThumbnailLandsOnItsWholeFrame() {
        let frame = CGRect(x: 16, y: 300, width: 360, height: 240)

        XCTAssertEqual(LightboxGeometry.sourceImageRect(frame, aspectRatio: 0.5, fills: true), frame)
        XCTAssertEqual(
            LightboxGeometry.sourceImageRect(frame, aspectRatio: 0.5, fills: false),
            CGRect(x: 136, y: 300, width: 120, height: 240),
            "a fitted thumbnail letterboxes, so the flight lands on the picture inside it"
        )
    }

    func testDoubleTapFillsTheScreenButZoomsAtLeastTwice() {
        let landscape = LightboxGeometry.fittedSize(aspectRatio: 2, in: screen)
        let square = LightboxGeometry.fittedSize(aspectRatio: 0.6, in: screen)

        XCTAssertEqual(LightboxGeometry.doubleTapZoom(fitted: landscape, in: screen, maximum: 4), 4)
        XCTAssertEqual(LightboxGeometry.doubleTapZoom(fitted: square, in: screen, maximum: 4), 2, accuracy: 0.001)
        XCTAssertEqual(LightboxGeometry.doubleTapZoom(fitted: landscape, in: screen, maximum: 3), 3)
    }

    func testAnOffscreenThumbnailIsNotAFlightTarget() {
        let bounds = CGRect(origin: .zero, size: screen)

        XCTAssertTrue(LightboxGeometry.isVisible(CGRect(x: 0, y: -100, width: 400, height: 200), in: bounds))
        XCTAssertFalse(LightboxGeometry.isVisible(CGRect(x: 0, y: 900, width: 400, height: 200), in: bounds))
        XCTAssertFalse(LightboxGeometry.isVisible(.zero, in: bounds))
    }
}
