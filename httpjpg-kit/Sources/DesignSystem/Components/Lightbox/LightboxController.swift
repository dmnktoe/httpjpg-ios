import Observation
import SwiftUI
import UIKit

@MainActor
@Observable
public final class LightboxController {
    public private(set) var items: [LightboxItem] = []
    public private(set) var index = 0
    public private(set) var isPresented = false
    private(set) var isClosing = false
    private(set) var isSettling = false
    private(set) var isSourceHidden = false
    var isChromeVisible = true
    var isDragging = false

    @ObservationIgnored var gallery: [LightboxItem] = []
    @ObservationIgnored weak var stage: LightboxStage?
    @ObservationIgnored private var sources: [String: SourceAnchor] = [:]
    @ObservationIgnored private var settleTask: Task<Void, Never>?

    public init() {}

    public var currentItem: LightboxItem? {
        items.indices.contains(index) ? items[index] : nil
    }

    var isHeld: Bool { isPresented || isSettling }

    var hiddenItemID: String? { isSourceHidden ? currentItem?.id : nil }

    /// Opens at `item` inside the gallery collected by `lightboxGallery()`, or on its own without one.
    public func open(_ item: LightboxItem) {
        if let opening = LightboxPaging.gallery(gallery, opening: item.id) {
            open(opening.items, at: opening.index)
        } else {
            open([item], at: 0)
        }
    }

    public func open(_ items: [LightboxItem], at index: Int) {
        guard !items.isEmpty, !isPresented else { return }
        settleTask?.cancel()
        self.items = items
        self.index = LightboxPaging.clamp(index, count: items.count)
        isClosing = false
        isDragging = false
        isChromeVisible = true
        isSourceHidden = false
        // The stage flies the image out of its thumbnail itself; a sliding cover would fight it.
        Self.withoutAnimation { isPresented = true }
    }

    public func close() {
        guard isPresented, !isClosing else { return }
        if let stage {
            stage.close()
        } else {
            finishClose()
        }
    }

    func select(_ index: Int) {
        guard items.indices.contains(index), index != self.index else { return }
        self.index = index
    }

    func hideSource() {
        isSourceHidden = true
    }

    func revealSource() {
        isSourceHidden = false
    }

    func stageWillClose() {
        isClosing = true
        isDragging = false
    }

    func finishClose() {
        isSourceHidden = false
        // The thumbnail comes back under the landed image first, so removing the cover cannot flash a gap.
        DispatchQueue.main.async { [weak self] in
            self?.endPresentation()
        }
    }

    func presentationEnded() {
        guard isPresented else { return }
        isSourceHidden = false
        endPresentation()
    }

    func register(_ view: UIView, for id: String) {
        sources[id] = SourceAnchor(view: view)
    }

    func sourceFrame(for index: Int) -> CGRect? {
        guard items.indices.contains(index),
              let view = sources[items[index].id]?.view,
              view.window != nil
        else { return nil }
        return view.convert(view.bounds, to: nil)
    }

    private func endPresentation() {
        guard isPresented else { return }
        Self.withoutAnimation {
            isPresented = false
            isClosing = false
            isDragging = false
        }
        isSettling = true
        settleTask?.cancel()
        settleTask = Task { [weak self] in
            try? await Task.sleep(for: Self.settleDelay)
            guard !Task.isCancelled else { return }
            self?.isSettling = false
        }
    }

    // Toolbar taps right after a cover goes away land on a page that is still dismissing it.
    private static let settleDelay: Duration = .milliseconds(400)

    private static func withoutAnimation(_ body: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, body)
    }
}

private struct SourceAnchor {
    weak var view: UIView?
}
