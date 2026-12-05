import SwiftUI
import Tokens

public struct SidebarContainer<Sidebar: View, Content: View>: View {
    private let maxWidth: CGFloat
    private let dragEnabled: Bool
    private let sidebar: Sidebar
    private let content: Content

    @Binding private var isOpen: Bool

    private struct DragState {
        var translation: CGFloat = 0

        var origin: CGFloat = 0

        var isArmed = false
    }

    @GestureState(resetTransaction: Transaction(animation: Motion.drawer))
    private var drag = DragState()

    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageTheme) private var theme

    private static var parallax: CGFloat { Spacing.s10 }

    private static var edgeWidth: CGFloat { Spacing.s5 }

    private static var flickVelocity: CGFloat { 300 }

    private static var pageCorner: CGFloat { Spacing.s12 }

    private static var scrimOpacity: Double { 0.28 }

    public init(
        isOpen: Binding<Bool>,
        maxWidth: CGFloat = 320,
        dragEnabled: Bool = true,
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder content: () -> Content
    ) {
        _isOpen = isOpen
        self.maxWidth = maxWidth
        self.dragEnabled = dragEnabled
        self.sidebar = sidebar()
        self.content = content()
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            sidebarPane
            main
            pageCatcher

            openEdge
                .allowsHitTesting(dragEnabled && !isOpen)
        }
        .background(theme.drawerBackground.ignoresSafeArea())
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
        .environment(\.mediaHeld, ambientHeld)
        .animation(motion, value: isOpen)
    }

    private var sidebarPane: some View {
        sidebar
            .scrollDisabled(drag.isArmed)
            .frame(width: width)
            .frame(maxHeight: .infinity, alignment: .top)
            .offset(x: (progress - 1) * Self.parallax)
            .opacity(min(Double(progress) * 3, 1))
            .accessibilityHidden(!isOpen)
            .accessibilityAddTraits(isOpen ? .isModal : [])
            .accessibilityAction(.escape) { close() }
            .simultaneousGesture(drawerDrag)
    }

    // The page is pushed aside only where it is drawn. Moved through layout, UIKit worked the tab view's
    // safe area out again from where it stood, and on the iPhone Duo, whose bars sit on the side, the page
    // dropped a step once it came back. Nor is its scrolling switched off while the menu is open: the
    // catcher above it takes the touches, and a scroll view switched back on re-settled under its title.
    private var main: some View {
        let shift = offset
        return content
            .overlay {
                Palette.black
                    .opacity(Self.scrimOpacity * Double(progress))
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
            .clipShape(RoundedRectangle(cornerRadius: Self.pageCorner, style: .continuous))
            .shadow(color: pageShadow, radius: Spacing.s3 * progress)
            .visualEffect { page, _ in page.offset(x: shift) }
            .accessibilityHidden(isOpen)
            .environment(\.marqueeHeld, ambientHeld)
            .ignoresSafeArea()
    }

    // Stands where the pushed page is drawn and takes its taps and drags while the menu is open.
    private var pageCatcher: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { close() }
            .simultaneousGesture(drawerDrag)
            .offset(x: offset)
            .allowsHitTesting(isOpen)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private var ambientHeld: Bool {
        isOpen || drag.isArmed
    }

    private var openEdge: some View {
        Color.clear
            .frame(width: Self.edgeWidth)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(drawerDrag)
            .ignoresSafeArea()
    }

    private var drawerDrag: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($drag) { value, state, _ in
                guard state.isArmed || tracks(value) else { return }
                if !state.isArmed {
                    state.isArmed = true
                    state.origin = value.translation.width
                }
                state.translation = value.translation.width - state.origin
            }
            .onEnded { value in
                guard drag.isArmed || tracks(value) else { return }
                withAnimation(motion) {
                    isOpen = shouldOpen(after: value)
                }
            }
    }

    private var width: CGFloat {
        min(maxWidth, viewportWidth * 0.82)
    }

    private var base: CGFloat {
        isOpen ? width : 0
    }

    // How far the page is pushed. It stops at the menu's width: pulled further it would open a gap.
    private var offset: CGFloat {
        min(max(base + drag.translation, 0), width)
    }

    private var progress: CGFloat {
        width > 0 ? min(offset / width, 1) : 0
    }

    private var pageShadow: Color {
        Palette.black.opacity(Opacities.dimmed * Double(progress))
    }

    private var motion: Animation? {
        reduceMotion ? nil : Motion.drawer
    }

    private func shouldOpen(after value: DragGesture.Value) -> Bool {
        let velocity = value.velocity.width
        guard abs(velocity) < Self.flickVelocity else { return velocity > 0 }
        return base + value.translation.width - drag.origin > width / 2
    }

    private func tracks(_ value: DragGesture.Value) -> Bool {
        guard abs(value.translation.width) > abs(value.translation.height) else { return false }
        return isOpen || value.startLocation.x <= Self.edgeWidth
    }

    private func close() {
        withAnimation(motion) { isOpen = false }
    }
}
