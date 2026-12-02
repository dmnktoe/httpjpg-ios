import SwiftUI

public extension View {
    func lightboxGallery() -> some View {
        modifier(LightboxGallery())
    }
}

private struct LightboxGallery: ViewModifier {
    @State private var controller = LightboxController()
    @State private var items: [LightboxItem] = []

    func body(content: Content) -> some View {
        content
            .environment(\.lightboxController, controller)
            .onPreferenceChange(LightboxItemsKey.self) { items = $0 }
            .onChange(of: items, initial: true) { _, gallery in
                controller.gallery = gallery
            }
            .transformPreference(LightboxItemsKey.self) { $0 = [] }
            .lightbox(controller)
    }
}
