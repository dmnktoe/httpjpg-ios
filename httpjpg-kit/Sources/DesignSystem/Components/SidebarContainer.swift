import SwiftUI
import Tokens
import UIKit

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

    // The page is pushed aside as a still of itself; the live page never moves. On the iPhone Duo the
    // system stands the bars on the screen's side only for a page that fills it: a page moved, even only
    // where it was drawn, came back with its bars on top like an ordinary iPhone, or dropped a step when
    // they went back to the side.
    @State private var snapshotSource = WindowSnapshotSource()
    @State private var snapshot: UIView?
    @State private var snapshotOpacity = 1.0

    // Follows `isOpen` inside the drawer's animation, so the still can go once the page is back.
    @State private var isPresented = false

    @Environment(\.viewportWidth) private var viewportWidth
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageTheme) private var theme

    private static var parallax: CGFloat { Spacing.s10 }

    private static var edgeWidth: CGFloat { Spacing.s5 }

    private static var flickVelocity: CGFloat { 300 }

    private static var pageCorner: CGFloat { Spacing.s12 }

    private static var scrimOpacity: Double { 0.28 }

    private static var dragSettle: Duration { .milliseconds(450) }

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
            livePage
            if let snapshot {
                pushedPage(snapshot)
            }
            pageCatcher

            openEdge
                .allowsHitTesting(dragEnabled && !isOpen)
        }
        .background(theme.drawerBackground.ignoresSafeArea())
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
        .environment(\.mediaHeld, ambientHeld)
        .onChange(of: isOpen) { _, open in present(open) }
        .onChange(of: drag.isArmed) { _, armed in
            if armed {
                capture()
            } else if !isOpen {
                releaseAfterDrag()
            }
        }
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

    // Only hidden while its still stands in for it, never moved, clipped or switched off.
    private var livePage: some View {
        content
            .background(WindowSnapshotSource.Anchor(source: snapshotSource))
            .opacity(snapshot == nil ? 1 : 1 - snapshotOpacity)
            .accessibilityHidden(isOpen)
            .environment(\.marqueeHeld, ambientHeld)
            .ignoresSafeArea()
    }

    private func pushedPage(_ snapshot: UIView) -> some View {
        WindowSnapshotView(snapshot: snapshot)
            .overlay {
                Palette.black
                    .opacity(Self.scrimOpacity * Double(progress))
            }
            .clipShape(RoundedRectangle(cornerRadius: Self.pageCorner, style: .continuous))
            .shadow(color: pageShadow, radius: Spacing.s3 * progress)
            .offset(x: offset)
            .opacity(snapshotOpacity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
        isPresented ? width : 0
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

    private func present(_ open: Bool) {
        if open {
            capture()
            snapshotOpacity = 1
        }
        withAnimation(motion) {
            isPresented = open
        } completion: {
            guard !isPresented, !drag.isArmed else { return }
            release()
        }
    }

    // Taken from the frame on screen, before the menu shows: the page as it stands, closed.
    private func capture() {
        guard snapshot == nil, let still = snapshotSource.snapshot() else { return }
        snapshotOpacity = 1
        snapshot = still
    }

    // Back in place, the still fades into the live page: the same picture, or the page a tap in the
    // menu opened meanwhile.
    private func release() {
        withAnimation(Motion.stateChange) {
            snapshotOpacity = 0
        } completion: {
            guard !isPresented, !drag.isArmed else { return }
            snapshot = nil
            snapshotOpacity = 1
        }
    }

    // A drag that let go short of opening springs back on the gesture's own reset, which reports no end.
    private func releaseAfterDrag() {
        Task {
            try? await Task.sleep(for: Self.dragSettle)
            guard !isOpen, !isPresented, !drag.isArmed else { return }
            release()
        }
    }
}
