import SwiftUI
import Tokens
import UIKit

struct LightboxStageView: UIViewRepresentable {
    let controller: LightboxController
    let reduceMotion: Bool

    func makeUIView(context: Context) -> LightboxStage {
        let stage = LightboxStage(items: controller.items, index: controller.index)
        stage.controller = controller
        stage.reduceMotion = reduceMotion
        controller.stage = stage
        return stage
    }

    func updateUIView(_ stage: LightboxStage, context: Context) {
        stage.reduceMotion = reduceMotion
    }
}

// UIKit owns every gesture here: SwiftUI cannot hand a drag between a pager, a zoomed picture and a dismissal.
final class LightboxStage: UIView, UIScrollViewDelegate {
    weak var controller: LightboxController?
    var reduceMotion = false

    private enum Phase {
        case opening
        case open
        case dragging
        case closing
    }

    private let items: [LightboxItem]
    private var index: Int
    private var phase = Phase.opening
    private var hasStartedOpening = false
    private var closesAfterOpening = false
    private var isRepositioning = false
    private var laidOutSize = CGSize.zero
    private var dragAnchor = CGPoint.zero

    private let backdrop = UIView()
    private let pager = UIScrollView()
    private let hero = UIImageView()
    private let dismissPan = UIPanGestureRecognizer()
    private let dismissPanDelegate = DismissPanDelegate()
    private var pages: [Int: LightboxPage] = [:]

    init(items: [LightboxItem], index: Int) {
        self.items = items
        self.index = LightboxPaging.clamp(index, count: items.count)
        super.init(frame: .zero)
        clipsToBounds = true
        backgroundColor = .clear

        backdrop.backgroundColor = UIColor(Palette.black)
        backdrop.alpha = 0
        addSubview(backdrop)

        pager.isPagingEnabled = true
        pager.alwaysBounceHorizontal = items.count > 1
        pager.alwaysBounceVertical = false
        pager.showsHorizontalScrollIndicator = false
        pager.showsVerticalScrollIndicator = false
        pager.contentInsetAdjustmentBehavior = .never
        pager.backgroundColor = .clear
        pager.alpha = 0
        // Only paged while open: a page turned mid-flight would leave the flying image nowhere to land.
        pager.isScrollEnabled = false
        pager.delegate = self
        addSubview(pager)

        hero.contentMode = .scaleAspectFill
        hero.clipsToBounds = true
        hero.isHidden = true
        addSubview(hero)

        dismissPan.addTarget(self, action: #selector(handleDismissPan(_:)))
        dismissPan.maximumNumberOfTouches = 1
        dismissPanDelegate.shouldBegin = { [weak self] pan in
            self?.dismissShouldBegin(pan) ?? false
        }
        dismissPan.delegate = dismissPanDelegate
        addGestureRecognizer(dismissPan)
        pager.panGestureRecognizer.require(toFail: dismissPan)

        isAccessibilityElement = true
        accessibilityTraits = items.count > 1 ? [.image, .adjustable] : .image
        updateAccessibility()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        backdrop.frame = bounds
        guard bounds.width > 0, bounds.height > 0, bounds.size != laidOutSize else { return }
        laidOutSize = bounds.size

        isRepositioning = true
        pager.frame = CGRect(x: -Self.pageGap / 2, y: 0, width: pageWidth, height: bounds.height)
        pager.contentSize = CGSize(width: pageWidth * CGFloat(items.count), height: bounds.height)
        pager.contentOffset = CGPoint(x: pageWidth * CGFloat(index), y: 0)
        isRepositioning = false

        loadPages()
        for (position, page) in pages {
            place(page, at: position)
        }

        if !hasStartedOpening {
            hasStartedOpening = true
            // Nothing is drawn yet and the thumbnail still shows through, so a turn later costs nothing.
            DispatchQueue.main.async { [weak self] in
                self?.beginOpening()
            }
        }
    }

    func close(velocity: CGPoint = .zero) {
        switch phase {
        case .opening:
            closesAfterOpening = true
            return
        case .closing:
            return
        case .open, .dragging:
            break
        }
        phase = .closing
        pager.isScrollEnabled = false
        controller?.stageWillClose()

        guard let page = pages[index] else {
            controller?.finishClose()
            return
        }
        if !reduceMotion, let image = page.displayedImage, let target = sourceRect(for: index) {
            flyBack(page, image: image, to: target, velocity: velocity)
        } else {
            fadeOut(page, velocity: velocity)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !isRepositioning, pageWidth > 0, !items.isEmpty else { return }
        let position = LightboxPaging.clamp(
            Int((scrollView.contentOffset.x / pageWidth).rounded()),
            count: items.count
        )
        guard position != index else { return }
        index = position
        loadPages()
        updateAccessibility()
        controller?.select(position)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        for (position, page) in pages where position != index {
            page.resetZoom()
        }
        announcePage()
    }

    private var pageWidth: CGFloat {
        bounds.width + Self.pageGap
    }

    private func loadPages() {
        guard !items.isEmpty else { return }
        let wanted = Set([index] + LightboxPaging.neighbours(of: index, count: items.count))
        for (position, page) in pages where !wanted.contains(position) {
            page.removeFromSuperview()
            pages[position] = nil
        }
        for position in wanted where pages[position] == nil {
            let page = LightboxPage(item: items[position])
            page.onSingleTap = { [weak self] in
                self?.toggleChrome()
            }
            page.panGestureRecognizer.require(toFail: dismissPan)
            place(page, at: position)
            pager.addSubview(page)
            pages[position] = page
        }
    }

    // Bounds and center rather than frame: a page being dragged carries a transform.
    private func place(_ page: LightboxPage, at position: Int) {
        page.bounds = CGRect(origin: .zero, size: bounds.size)
        page.center = CGPoint(x: CGFloat(position) * pageWidth + pageWidth / 2, y: bounds.height / 2)
    }

    private func toggleChrome() {
        guard phase == .open else { return }
        controller?.isChromeVisible.toggle()
    }

    private func dismissShouldBegin(_ pan: UIPanGestureRecognizer) -> Bool {
        guard phase == .open,
              let page = pages[index],
              !page.isZoomed,
              abs(pager.contentOffset.x - pageWidth * CGFloat(index)) < 1
        else { return false }
        let velocity = pan.velocity(in: self)
        return abs(velocity.y) > abs(velocity.x)
    }

    @objc private func handleDismissPan(_ pan: UIPanGestureRecognizer) {
        guard let page = pages[index] else { return }
        let translation = pan.translation(in: self)
        switch pan.state {
        case .began:
            phase = .dragging
            let location = pan.location(in: self)
            dragAnchor = CGPoint(
                x: location.x - translation.x - bounds.midX,
                y: location.y - translation.y - bounds.midY
            )
            controller?.isDragging = true
            follow(translation, page: page)
        case .changed:
            follow(translation, page: page)
        case .ended:
            let velocity = pan.velocity(in: self)
            if LightboxDismissal.shouldDismiss(translation: translation.y, velocity: velocity.y, height: bounds.height) {
                close(velocity: velocity)
            } else {
                springBack(page)
            }
        case .cancelled, .failed:
            springBack(page)
        default:
            break
        }
    }

    private func follow(_ translation: CGPoint, page: LightboxPage) {
        let progress = LightboxDismissal.progress(translation: translation.y, height: bounds.height)
        page.transform = LightboxDismissal.transform(
            translation: translation,
            anchor: dragAnchor,
            scale: LightboxDismissal.scale(progress: progress)
        )
        backdrop.alpha = LightboxDismissal.backdropOpacity(progress: progress)
    }

    private func springBack(_ page: LightboxPage) {
        guard phase == .dragging else { return }
        controller?.isDragging = false
        UIView.animate(
            withDuration: Self.springBackDuration,
            delay: 0,
            usingSpringWithDamping: Self.springBackDamping,
            initialSpringVelocity: 0,
            options: [.allowUserInteraction, .beginFromCurrentState],
            animations: {
                page.transform = .identity
                self.backdrop.alpha = 1
            },
            completion: { _ in
                if self.phase == .dragging {
                    self.phase = .open
                }
            }
        )
    }

    private func beginOpening() {
        guard let page = pages[index] else {
            backdrop.alpha = 1
            pager.alpha = 1
            didOpen()
            return
        }
        page.layoutIfNeeded()
        if !reduceMotion, let image = page.displayedImage, let start = sourceRect(for: index) {
            flyIn(page, image: image, from: start)
        } else {
            fadeIn(page)
        }
    }

    private func flyIn(_ page: LightboxPage, image: UIImage, from start: CGRect) {
        let end = page.imageFrame(in: self)
        hero.image = image
        hero.frame = start
        hero.isHidden = false
        page.isHidden = true
        pager.alpha = 1
        controller?.hideSource()
        UIView.animate(
            withDuration: Self.flightDuration,
            delay: 0,
            usingSpringWithDamping: Self.openingDamping,
            initialSpringVelocity: 0,
            options: [],
            animations: {
                self.hero.frame = end
                self.backdrop.alpha = 1
            },
            completion: { _ in
                page.isHidden = false
                self.hero.isHidden = true
                self.didOpen()
            }
        )
    }

    private func fadeIn(_ page: LightboxPage) {
        if !reduceMotion {
            page.transform = CGAffineTransform(scaleX: Self.fadeScale, y: Self.fadeScale)
        }
        UIView.animate(
            withDuration: Self.fadeDuration,
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                page.transform = .identity
                self.pager.alpha = 1
                self.backdrop.alpha = 1
            },
            completion: { _ in
                self.controller?.hideSource()
                self.didOpen()
            }
        )
    }

    private func didOpen() {
        phase = .open
        pager.isScrollEnabled = true
        if closesAfterOpening {
            close()
        }
    }

    private func flyBack(_ page: LightboxPage, image: UIImage, to target: CGRect, velocity: CGPoint) {
        let start = page.imageFrame(in: self)
        hero.image = image
        hero.frame = start
        hero.isHidden = false
        page.isHidden = true
        UIView.animate(
            withDuration: Self.flightDuration,
            delay: 0,
            usingSpringWithDamping: Self.closingDamping,
            initialSpringVelocity: LightboxDismissal.springVelocity(
                velocity,
                from: CGPoint(x: start.midX, y: start.midY),
                to: CGPoint(x: target.midX, y: target.midY)
            ),
            options: [],
            animations: {
                self.hero.frame = target
                self.backdrop.alpha = 0
            },
            completion: { _ in
                self.controller?.finishClose()
            }
        )
    }

    private func fadeOut(_ page: LightboxPage, velocity: CGPoint) {
        controller?.revealSource()
        let drift = reduceMotion
            ? CGAffineTransform.identity
            : CGAffineTransform(
                translationX: velocity.x * LightboxDismissal.driftTime,
                y: velocity.y * LightboxDismissal.driftTime
            )
        UIView.animate(
            withDuration: Self.fadeDuration,
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                page.transform = page.transform.concatenating(drift)
                page.alpha = 0
                self.backdrop.alpha = 0
            },
            completion: { _ in
                self.controller?.finishClose()
            }
        )
    }

    private func sourceRect(for position: Int) -> CGRect? {
        guard items.indices.contains(position), let frame = controller?.sourceFrame(for: position) else { return nil }
        let local = convert(frame, from: nil)
        guard LightboxGeometry.isVisible(local, in: bounds) else { return nil }
        let item = items[position]
        let aspect = pages[position]?.imageAspectRatio ?? item.aspectRatio ?? local.width / local.height
        return LightboxGeometry.sourceImageRect(local, aspectRatio: aspect, fills: item.sourceContentMode == .fill)
    }

    override func accessibilityIncrement() {
        step(by: 1)
    }

    override func accessibilityDecrement() {
        step(by: -1)
    }

    override func accessibilityScroll(_ direction: UIAccessibilityScrollDirection) -> Bool {
        switch direction {
        case .left, .next:
            step(by: 1)
        case .right, .previous:
            step(by: -1)
        default:
            return false
        }
        return true
    }

    override func accessibilityPerformEscape() -> Bool {
        close()
        return true
    }

    private func step(by offset: Int) {
        guard items.count > 1, phase == .open else { return }
        let target = LightboxPaging.step(index, by: offset, count: items.count)
        pager.setContentOffset(CGPoint(x: pageWidth * CGFloat(target), y: 0), animated: false)
        announcePage()
    }

    private func updateAccessibility() {
        guard items.indices.contains(index) else { return }
        accessibilityLabel = items[index].accessibilityText ?? "Image"
        accessibilityValue = items.count > 1
            ? LightboxPaging.accessibilityCounter(position: index + 1, count: items.count)
            : nil
    }

    private func announcePage() {
        guard items.count > 1 else { return }
        UIAccessibility.post(notification: .pageScrolled, argument: accessibilityValue)
    }

    private static let pageGap: CGFloat = Spacing.s5
    private static let flightDuration: TimeInterval = 0.45
    private static let openingDamping: CGFloat = 0.88
    private static let closingDamping: CGFloat = 0.92
    private static let springBackDuration: TimeInterval = 0.4
    private static let springBackDamping: CGFloat = 0.8
    private static let fadeDuration: TimeInterval = 0.22
    private static let fadeScale: CGFloat = 0.98
}

private final class DismissPanDelegate: NSObject, UIGestureRecognizerDelegate {
    var shouldBegin: ((UIPanGestureRecognizer) -> Bool)?

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
        return shouldBegin?(pan) ?? false
    }
}
