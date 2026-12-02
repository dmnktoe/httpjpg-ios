import CoreGraphics
import XCTest

@testable import DesignSystem

final class LightboxDismissalTests: XCTestCase {
    private let height: CGFloat = 800

    func testASlowPullPastTheThresholdCloses() {
        XCTAssertTrue(LightboxDismissal.shouldDismiss(translation: 120, velocity: 0, height: height))
        XCTAssertTrue(LightboxDismissal.shouldDismiss(translation: -120, velocity: 0, height: height), "up closes too")
    }

    func testAShortPullSpringsBack() {
        XCTAssertFalse(LightboxDismissal.shouldDismiss(translation: 40, velocity: 0, height: height))
        XCTAssertFalse(LightboxDismissal.shouldDismiss(translation: 0, velocity: 0, height: height))
    }

    func testAFlickClosesBeforeTheThreshold() {
        XCTAssertTrue(LightboxDismissal.shouldDismiss(translation: 20, velocity: 900, height: height))
        XCTAssertTrue(LightboxDismissal.shouldDismiss(translation: -20, velocity: -900, height: height))
    }

    func testFlickingBackKeepsTheImage() {
        XCTAssertFalse(LightboxDismissal.shouldDismiss(translation: 200, velocity: -1800, height: height))
        XCTAssertFalse(LightboxDismissal.shouldDismiss(translation: 150, velocity: -800, height: height))
    }

    func testProgressScaleAndBackdropFollowTheDistance() {
        XCTAssertEqual(LightboxDismissal.progress(translation: 0, height: height), 0)
        XCTAssertEqual(LightboxDismissal.progress(translation: -180, height: height), 0.5, accuracy: 0.001)
        XCTAssertEqual(LightboxDismissal.progress(translation: 2000, height: height), 1)

        XCTAssertEqual(LightboxDismissal.scale(progress: 0), 1)
        XCTAssertEqual(LightboxDismissal.scale(progress: 1), LightboxDismissal.minimumScale, accuracy: 0.001)
        XCTAssertEqual(LightboxDismissal.backdropOpacity(progress: 0.25), 0.75, accuracy: 0.001)
        XCTAssertEqual(LightboxDismissal.backdropOpacity(progress: 3), 0)
    }

    func testTheTouchedPointStaysUnderTheFinger() {
        let anchor = CGPoint(x: -60, y: 120)
        let translation = CGPoint(x: 15, y: 200)

        let transform = LightboxDismissal.transform(translation: translation, anchor: anchor, scale: 0.8)
        let moved = anchor.applying(transform)

        XCTAssertEqual(moved.x, anchor.x + translation.x, accuracy: 0.001)
        XCTAssertEqual(moved.y, anchor.y + translation.y, accuracy: 0.001)
        XCTAssertEqual(transform.a, 0.8, accuracy: 0.001)
    }

    func testTheSpringOnlyCarriesVelocityTowardsTheThumbnail() {
        let start = CGPoint(x: 0, y: 0)
        let end = CGPoint(x: 0, y: 400)

        XCTAssertEqual(LightboxDismissal.springVelocity(CGPoint(x: 0, y: 800), from: start, to: end), 2, accuracy: 0.001)
        XCTAssertEqual(LightboxDismissal.springVelocity(CGPoint(x: 0, y: -800), from: start, to: end), 0)
        XCTAssertEqual(
            LightboxDismissal.springVelocity(CGPoint(x: 0, y: 99_999), from: start, to: end),
            LightboxDismissal.maximumSpringVelocity
        )
        XCTAssertEqual(LightboxDismissal.springVelocity(CGPoint(x: 0, y: 800), from: start, to: start), 0)
    }
}
