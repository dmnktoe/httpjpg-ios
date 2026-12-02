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
        XCTAssertTrue(controller.isClosing, "the chrome stays hidden while the cover goes")

        controller.open([item("b")], at: 0)
        XCTAssertFalse(controller.isClosing)
    }

    func testATapWhileItsScreenIsStillMovingIsIgnored() {
        let screen = MovingScreen()
        let thumbnail = UIView()
        screen.view.addSubview(thumbnail)
        let controller = LightboxController()
        controller.register(thumbnail, for: "a")

        screen.transition = StillTransition()
        controller.open([item("a")], at: 0)
        XCTAssertFalse(controller.isPresented)

        screen.transition = nil
        controller.open([item("a")], at: 0)
        XCTAssertTrue(controller.isPresented)
    }

    private func item(_ id: String) -> LightboxItem {
        LightboxItem(id: id, url: URL(string: "https://a.storyblok.com/f/1/\(id).jpg"))
    }
}

private final class MovingScreen: UIViewController {
    var transition: UIViewControllerTransitionCoordinator?

    override var transitionCoordinator: UIViewControllerTransitionCoordinator? {
        transition
    }
}

@MainActor
private final class StillTransition: NSObject, UIViewControllerTransitionCoordinator {
    let isAnimated = true
    let presentationStyle = UIModalPresentationStyle.none
    let initiallyInteractive = false
    let isInterruptible = false
    let isInteractive = false
    let isCancelled = false
    let transitionDuration: TimeInterval = 0.35
    let percentComplete: CGFloat = 0.5
    let completionVelocity: CGFloat = 1
    let completionCurve = UIView.AnimationCurve.easeInOut
    let containerView = UIView()
    let targetTransform = CGAffineTransform.identity

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? { nil }

    func view(forKey key: UITransitionContextViewKey) -> UIView? { nil }

    func animate(
        alongsideTransition animation: ((UIViewControllerTransitionCoordinatorContext) -> Void)?,
        completion: ((UIViewControllerTransitionCoordinatorContext) -> Void)?
    ) -> Bool { false }

    func animateAlongsideTransition(
        in view: UIView?,
        animation: ((UIViewControllerTransitionCoordinatorContext) -> Void)?,
        completion: ((UIViewControllerTransitionCoordinatorContext) -> Void)?
    ) -> Bool { false }

    func notifyWhenInteractionEnds(_ handler: @escaping (UIViewControllerTransitionCoordinatorContext) -> Void) {}

    func notifyWhenInteractionChanges(_ handler: @escaping (UIViewControllerTransitionCoordinatorContext) -> Void) {}
}
