import UIKit
import XCTest

@testable import DesignSystem

final class ThrobberTests: XCTestCase {
    func testTheSpriteSlicesIntoThirtySquareFrames() {
        XCTAssertEqual(Throbber.frames.count, Throbber.frameCount)
        XCTAssertEqual(Throbber.frames.first?.size, CGSize(width: 64, height: 64))
    }

    func testAPeriodWalksEveryFrameOnceAndStartsOver() {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        let step = Throbber.period / Double(Throbber.frameCount)

        let frames = (0 ..< Throbber.frameCount).map {
            Throbber.frame(at: start.addingTimeInterval(step * (Double($0) + 0.5)))
        }

        XCTAssertEqual(frames, Array(0 ..< Throbber.frameCount))
        XCTAssertEqual(Throbber.frame(at: start.addingTimeInterval(Throbber.period * 3)), 0)
    }
}
