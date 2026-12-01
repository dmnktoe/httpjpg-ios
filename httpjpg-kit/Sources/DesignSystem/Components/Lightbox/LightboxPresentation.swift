import SwiftUI

public extension View {
    func lightbox(_ controller: LightboxController) -> some View {
        modifier(LightboxPresentation(controller: controller))
    }
}

private struct LightboxPresentation: ViewModifier {
    let controller: LightboxController

    @Environment(\.chromeAccent) private var accent
    @Environment(\.chromeOnAccent) private var onAccent

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: isPresented) {
                Lightbox(controller: controller)
                    .chromeAccent(accent, onAccent: onAccent)
                    // Clear, so the page stays behind the image while it is dragged away.
                    .presentationBackground(.clear)
            }
            .preference(key: ImageViewerHeldKey.self, value: controller.isHeld)
    }

    private var isPresented: Binding<Bool> {
        Binding(
            get: { controller.isPresented },
            set: { isShown in
                if !isShown {
                    controller.presentationEnded()
                }
            }
        )
    }
}
