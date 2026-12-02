import CoreSpotlight
import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens
import WidgetFeature

public struct RootView: View {
    @State private var model: AppModel
    @State private var player = AudioPlayerModel()
    @State private var quickActionInbox = QuickActionInbox.shared

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.openURL) private var openURL

    @Namespace private var chrome

    public init(configuration: StoryblokConfiguration) {
        model = AppModel(configuration: configuration)
        NavigationBarStyle.install()
        ImageCache.install()
        Telemetry.start()
    }

    public var body: some View {
        @Bindable var model = model
        @Bindable var player = player
        return ViewportReader {
            SidebarContainer(
                isOpen: $model.isSidebarOpen,
                dragEnabled: model.isAtNavigationRoot
            ) {
                SidebarView()
            } content: {
                VerticalBarReader { edge, insets in
                    content
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .floatingBottomBar {
                            bottomBar(player, showsTabs: edge == nil, safeAreaBottom: insets.bottom)
                                .padding(.leading, edge == .leading ? insets.leading : 0)
                                .padding(.trailing, edge == .trailing ? insets.trailing : 0)
                        }
                        .overlay(alignment: edge == .leading ? .bottomLeading : .bottomTrailing) {
                            if let edge {
                                sideTabBar(column: edge == .leading ? insets.leading : insets.trailing, bottom: insets.bottom)
                            }
                        }
                        .background(theme.background)
                        .environment(\.bottomBarClearance, bottomBarClearance(showsTabs: edge == nil))
                }
            }
        }
        .sheet(isPresented: $player.isExpanded) {
            PlayerScreen(player: player)
        }
        .sheet(isPresented: $model.isStatusPresented) {
            StatusSheet()
        }
        .background {
            if let askSearch = model.askSearch {
                AskSearchHost(model: askSearch) { destination in
                    model.navigate(destination)
                }
            }
        }
        .pageTheme(theme)
        .pageSurface(theme)
        .environment(model)
        .environment(\.storyblokConfiguration, model.configuration)
        .environment(\.contentClient, model.client)
        .environment(\.faviconOrigin, model.configuration.siteOrigin)
        .environment(\.playAudioTrack) {
            Telemetry.signal("player.played")
            player.play($0)
        }
        .onOpenURL { url in
            guard !WidgetDeepLink.isExternal(url) else {
                openURL(url)
                return
            }
            model.open(url)
            if model.isStatusPresented {
                player.isExpanded = false
            }
            if let track = model.takePendingPlayback() {
                Telemetry.signal("player.played")
                player.play(track)
            }
        }
        .onContinueUserActivity(CSSearchableItemActionType) { activity in
            guard let slug = WorkSpotlightIndex.slug(from: activity) else { return }
            quickActionInbox.post(.work(slug: slug, title: slug))
        }
        .onChange(of: quickActionInbox.deliverySequence) { _, _ in
            openPendingQuickAction()
        }
        .task {
            openPendingQuickAction()
            await model.loadConfig()
        }
    }

    private func openPendingQuickAction() {
        guard let action = quickActionInbox.take() else { return }
        model.perform(action)
    }

    private func bottomBar(_ player: AudioPlayerModel, showsTabs: Bool, safeAreaBottom: CGFloat) -> some View {
        LiquidGlassContainer(spacing: Spacing.s2) {
            VStack(spacing: Spacing.s2) {
                MiniPlayerBar(player: player, glass: chrome)
                if showsTabs {
                    tabPillBar(axis: .horizontal)
                }
            }
            .padding(.bottom, showsTabs || player.track == nil ? 0 : Spacing.s2 + safeAreaBottom)
        }
        .animation(Motion.navigate, value: player.track)
    }

    // Centred in the system's column and as far off the bottom as off the sides, so the bar follows
    // the display's rounded corner instead of sitting in it.
    private func sideTabBar(column: CGFloat, bottom: CGFloat) -> some View {
        let margin = column >= PillMetrics.railWidth ? (column - PillMetrics.railWidth) / 2 : PageLayout.gutter
        return tabPillBar(axis: .vertical)
            .padding(.horizontal, margin)
            .padding(.bottom, max(margin, bottom))
    }

    private func tabPillBar(axis: Axis) -> some View {
        TabPillBar(
            selection: model.selectedTab,
            accentToken: model.chromeAccentToken,
            glass: chrome,
            axis: axis,
            onSelect: { model.select(tab: $0) }
        )
    }

    private var content: some View {
        TabSwitcher(
            tabs: AppModel.Tab.allCases,
            selection: model.selectedTab,
            mounted: model.visitedTabs
        ) { tab in
            switch tab {
            case .work:
                WorkIndexScreen()
            case .feed:
                FeedScreen()
            case .info:
                InfoScreen()
            }
        }
    }

    private var theme: PageTheme {
        systemScheme == .dark ? .dark : .light
    }

    private func bottomBarClearance(showsTabs: Bool) -> CGFloat {
        let tabs = showsTabs ? BottomBarClearance.tabBar : Spacing.s4
        return player.track == nil ? tabs : tabs + BottomBarClearance.miniPlayer
    }
}

private struct VerticalBarReader<Content: View>: View {
    @ViewBuilder let content: (HorizontalEdge?, EdgeInsets) -> Content

    @Environment(\.verticalBarEdge) private var edge
    @Environment(\.viewportSafeAreaInsets) private var insets

    var body: some View {
        content(edge, insets)
    }
}
