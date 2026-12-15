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

    public func open(_ item: LightboxItem) {
        if let opening = LightboxPaging.gallery(gallery, opening: item.id) {
            open(opening.items, at: opening.index)
        } else {
            open([item], at: 0)
        }
    }

    public func open(_ items: [LightboxItem], at index: Int) {
        guard !items.isEmpty, !isPresented else { return }
        let index = LightboxPaging.clamp(index, count: items.count)
        guard !isInTransition(items[index].id) else { return }
        settleTask?.cancel()
        self.items = items
        self.index = index
        isClosing = false
        isDragging = false
        isChromeVisible = true
        isSourceHidden = false
        Self.withoutAnimation { isPresented = true }
    }

    public func close() {
        guard isPresented, !isClosing else { return }
        if let stage {
            stage.close()
        } else {
            stageWillClose()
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

    // A tap while the thumbnail's screen is pushed or popped lands on the screen zooming in or out, so opening is ignored until the transition ends.
    private func isInTransition(_ id: String) -> Bool {
        var responder: UIResponder? = sources[id]?.view
        while let current = responder {
            if let controller = current as? UIViewController {
                return controller.transitionCoordinator != nil
            }
            responder = current.next
        }
        return false
    }

    private func endPresentation() {
        guard isPresented else { return }
        Self.withoutAnimation {
            isPresented = false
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
