import SwiftUI
import UIKit

// Shows a still taken by `WindowSnapshotSource`, sized to wherever SwiftUI places it.
struct WindowSnapshotView: UIViewRepresentable {
    let snapshot: UIView

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        container.clipsToBounds = true
        attach(to: container)
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        guard snapshot.superview !== container else { return }
        container.subviews.forEach { $0.removeFromSuperview() }
        attach(to: container)
    }

    private func attach(to container: UIView) {
        snapshot.frame = container.bounds
        snapshot.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(snapshot)
    }
}
