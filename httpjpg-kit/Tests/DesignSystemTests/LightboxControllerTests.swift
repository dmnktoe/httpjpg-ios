import UIKit
import XCTest

@testable import DesignSystem

@MainActor
final class LightboxControllerTests: XCTestCase {

    func testOpeningInsideAGalleryPagesThroughItInPageOrder() {
        let controller = LightboxController()
        controller.gallery = ["a", "b", "c"].map { item($0) }

        controller.open(item("b"))

        XCTAssertTrue(controller.isPresented)
        XCTAssertEqual(controller.items.map(\.id), ["a", "b", "c"])
        XCTAssertEqual(controller.index, 1)
    }

    func testAnImageOutsideTheGalleryOpensOnItsOwn() {
        let controller = LightboxController()
        controller.gallery = ["a", "b"].map { item($0) }

        controller.open(item("z"))

        XCTAssertEqual(controller.items.map(\.id), ["z"])
        XCTAssertEqual(controller.index, 0)
    }

    func testTheThumbnailHidesOnlyOnceTheFlightBegins() {
        let controller = LightboxController()
        controller.open(["a", "b"].map { item($0) }, at: 7)

        XCTAssertEqual(controller.index, 1, "out-of-range indices are clamped")
        XCTAssertNil(controller.hiddenItemID)

        controller.hideSource()
        XCTAssertEqual(controller.hiddenItemID, "b")

        controller.select(0)
        XCTAssertEqual(controller.hiddenItemID, "a", "paging hides the thumbnail the image would land on")
    }

    func testClosingWithoutAStageEndsThePresentation() async {
        let controller = LightboxController()
        controller.open([item("a")], at: 0)
        controller.hideSource()

        controller.close()
        XCTAssertNil(controller.hiddenItemID, "the thumbnail is back before the cover goes")

        let ended = expectation(description: "presentation ended")
        DispatchQueue.main.async { ended.fulfill() }
        await fulfillment(of: [ended], timeout: 1)

        XCTAssertFalse(controller.isPresented)
        XCTAssertTrue(controller.isHeld, "the page stays held while the cover settles")
    }

    func testATapWhileItsScreenIsStillBeingPushedIsIgnored() async throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let navigation = UINavigationController(rootViewController: UIViewController())
        window.rootViewController = navigation
        window.isHidden = false
        let screen = UIViewController()
        let thumbnail = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        screen.view.addSubview(thumbnail)
        let controller = LightboxController()
        controller.register(thumbnail, for: "a")

        navigation.pushViewController(screen, animated: true)
        let push = try XCTUnwrap(navigation.transitionCoordinator)

        controller.open([item("a")], at: 0)
        XCTAssertFalse(controller.isPresented)

        let pushed = expectation(description: "pushed")
        push.animate(alongsideTransition: nil) { _ in pushed.fulfill() }
        await fulfillment(of: [pushed], timeout: 2)

        controller.open([item("a")], at: 0)
        XCTAssertTrue(controller.isPresented)
        window.isHidden = true
    }

    private func item(_ id: String) -> LightboxItem {
        LightboxItem(id: id, url: URL(string: "https://a.storyblok.com/f/1/\(id).jpg"))
    }
}
