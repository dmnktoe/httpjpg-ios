import SwiftUI
import UIKit

// Takes a still of the window its anchor sits in. A view that must look as if it moved, but whose UIKit
// content may not (see `SidebarContainer`), moves this still instead.
@MainActor
final class WindowSnapshotSource {
    fileprivate weak var anchor: UIView?

    func snapshot() -> UIView? {
        anchor?.window?.snapshotView(afterScreenUpdates: false)
    }

    struct Anchor: UIViewRepresentable {
        let source: WindowSnapshotSource

        func makeUIView(context: Context) -> UIView {
            let view = UIView()
            view.isUserInteractionEnabled = false
            source.anchor = view
            return view
        }

        func updateUIView(_ view: UIView, context: Context) {
            source.anchor = view
        }
    }
}
