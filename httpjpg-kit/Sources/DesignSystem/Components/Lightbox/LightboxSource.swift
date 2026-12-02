import SwiftUI
import UIKit

public extension View {
    func lightboxSource(id: String, in controller: LightboxController?) -> some View {
        modifier(LightboxSource(id: id, controller: controller))
    }
}

private struct LightboxSource: ViewModifier {
    let id: String
    let controller: LightboxController?

    func body(content: Content) -> some View {
        if let controller {
            content
                .opacity(controller.hiddenItemID == id ? 0 : 1)
                .background(LightboxSourceAnchor(id: id, controller: controller))
        } else {
            content
        }
    }
}

private struct LightboxSourceAnchor: UIViewRepresentable {
    let id: String
    let controller: LightboxController

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        view.isAccessibilityElement = false
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        controller.register(view, for: id)
    }
}
