import SwiftUI
import UIKit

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
