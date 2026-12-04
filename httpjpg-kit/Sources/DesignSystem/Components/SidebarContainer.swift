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

    private static var edgeWidth: CGFloat { Spacing.s5 }

    private static var flickVelocity: CGFloat { 300 }

    private static var panelCorner: CGFloat { Spacing.s8 }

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
            main
            scrim
            panel

            openEdge
                .allowsHitTesting(dragEnabled && !isOpen)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
        .environment(\.mediaHeld, ambientHeld)
        .animation(motion, value: isOpen)
    }

    // The page never moves: UIKit works its safe area out from where it stands, and on the iPhone Duo,
    // whose bars sit on the screen's side, a page pushed aside dropped by a step once it came back.
    private var main: some View {
        content
            .accessibilityHidden(isOpen)
            .environment(\.marqueeHeld, ambientHeld)
            .ignoresSafeArea()
    }

    private var scrim: some View {
        Palette.black
            .opacity(Self.scrimOpacity * Double(progress))
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture { close() }
            .simultaneousGesture(drawerDrag)
            .allowsHitTesting(isOpen)
            .accessibilityHidden(true)
    }

    private var panel: some View {
        sidebar
            .scrollDisabled(drag.isArmed)
            .frame(width: width)
            .frame(maxHeight: .infinity, alignment: .top)
            .background {
                panelShape
                    .fill(theme.drawerBackground)
                    .overlay { panelShape.stroke(theme.border, lineWidth: 1) }
                    .shadow(color: panelShadow, radius: Spacing.s6 * progress)
                    .ignoresSafeArea()
            }
            .offset(x: offset - width)
            // Closed, the panel's hairline would still show along the screen's edge.
            .opacity(progress > 0 ? 1 : 0)
            .accessibilityHidden(!isOpen)
            .accessibilityAddTraits(isOpen ? .isModal : [])
            .accessibilityAction(.escape) { close() }
            .simultaneousGesture(drawerDrag)
    }

    private var panelShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            bottomTrailingRadius: Self.panelCorner,
            topTrailingRadius: Self.panelCorner,
            style: .continuous
        )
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

    // How far the panel shows. It stops at its own width: pulled further it would come off the edge.
    private var offset: CGFloat {
        min(max(base + drag.translation, 0), width)
    }

    private var progress: CGFloat {
        width > 0 ? min(offset / width, 1) : 0
    }

    private var panelShadow: Color {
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
