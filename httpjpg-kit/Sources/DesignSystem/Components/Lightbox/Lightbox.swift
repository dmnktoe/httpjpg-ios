import SwiftUI
import Tokens

struct Lightbox: View {
    let controller: LightboxController

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        ZStack {
            LightboxStageView(controller: controller, reduceMotion: reduceMotion)
                .ignoresSafeArea()

            LightboxChrome(
                position: controller.index + 1,
                count: controller.items.count,
                copyright: controller.currentItem?.copyright,
                copyrightSource: controller.currentItem?.copyrightSource,
                onClose: { controller.close() }
            )
            .opacity(showsChrome ? 1 : 0)
            .allowsHitTesting(showsChrome)
            .animation(Motion.stateChange, value: showsChrome)
        }
        .statusBarHidden()
        .persistentSystemOverlays(showsChrome ? .automatic : .hidden)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { controller.close() }
        .onAppear { hasAppeared = true }
    }

    private var showsChrome: Bool {
        hasAppeared && controller.isChromeVisible && !controller.isDragging && !controller.isClosing
    }
}
