import XCTest

@testable import DesignSystem

final class LightboxPagingTests: XCTestCase {

    func testAnOutOfRangeIndexIsClamped() {
        XCTAssertEqual(LightboxPaging.clamp(-3, count: 5), 0)
        XCTAssertEqual(LightboxPaging.clamp(2, count: 5), 2)
        XCTAssertEqual(LightboxPaging.clamp(9, count: 5), 4)
        XCTAssertEqual(LightboxPaging.clamp(4, count: 0), 0)
    }

    func testStepsWrapAroundBothEnds() {
        XCTAssertEqual(LightboxPaging.step(4, by: 1, count: 5), 0)
        XCTAssertEqual(LightboxPaging.step(0, by: -1, count: 5), 4)
        XCTAssertEqual(LightboxPaging.step(2, by: 1, count: 5), 3)
        XCTAssertEqual(LightboxPaging.step(0, by: -6, count: 5), 4)
        XCTAssertEqual(LightboxPaging.step(0, by: 1, count: 1), 0)
    }

    func testNeighboursWrapSoTheFirstImageWarmsTheLast() {
        XCTAssertEqual(LightboxPaging.neighbours(of: 0, count: 5), [1, 4])
        XCTAssertEqual(LightboxPaging.neighbours(of: 2, count: 5), [3, 1])
        XCTAssertEqual(LightboxPaging.neighbours(of: 0, count: 2), [1], "both steps land on the same picture")
        XCTAssertEqual(LightboxPaging.neighbours(of: 0, count: 1), [])
    }

    func testAGalleryOpensAtTheFirstCopyOfARepeatedImage() throws {
        let items = ["a", "b", "a", "c"].map { item($0) }

        let opening = try XCTUnwrap(LightboxPaging.gallery(items, opening: "c"))

        XCTAssertEqual(opening.items.map(\.id), ["a", "b", "c"])
        XCTAssertEqual(opening.index, 2)
        XCTAssertEqual(LightboxPaging.gallery(items, opening: "a")?.index, 0)
        XCTAssertNil(LightboxPaging.gallery(items, opening: "missing"))
    }

    func testTheCounterIsPaddedLikeTheWeb() {
        XCTAssertEqual(LightboxPaging.counterLabel(position: 2, count: 5), "[ 02 / 05 ]")
        XCTAssertEqual(LightboxPaging.counterLabel(position: 12, count: 14), "[ 12 / 14 ]")
        XCTAssertEqual(LightboxPaging.counterLabel(position: 1, count: 1), "[ 01 ]")
        XCTAssertEqual(LightboxPaging.accessibilityCounter(position: 2, count: 5), "Image 2 of 5")
    }

    private func item(_ id: String) -> LightboxItem {
        LightboxItem(id: id, url: URL(string: "https://a.storyblok.com/f/1/\(id).jpg"))
    }
}
