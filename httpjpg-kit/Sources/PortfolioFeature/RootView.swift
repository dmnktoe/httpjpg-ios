import CoreSpotlight
import DesignSystem
import StoryblokCore
import SwiftUI
import Tokens
import UIKit
import WidgetFeature

public struct RootView: View {
    @State private var model: AppModel
    @State private var player = AudioPlayerModel()
    @State private var quickActionInbox = QuickActionInbox.shared

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.openURL) private var openURL

    @Namespace private var playerZoom

    // Follows whether a track is loaded, but inside an animation: the player sets the track plainly, and
    // the accessory then snapped into the tab bar.
    @State private var showsNowPlaying = false

    @State private var isIndexDocked = false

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
            if isIndexDocked {
                dockedIndex
            } else {
                SidebarContainer(
                    isOpen: $model.isSidebarOpen,
                    dragEnabled: model.isAtNavigationRoot
                ) {
                    SidebarView()
                } content: {
                    tabs
                }
            }
        }
        .onGeometryChange(for: Bool.self, of: { Self.docksIndex(width: $0.size.width) }) { docked in
            isIndexDocked = docked
            model.isIndexDocked = docked
            if docked { model.isSidebarOpen = false }
        }
        .background { keyboardShortcuts }
        .sheet(isPresented: $player.isExpanded) {
            PlayerScreen(player: player)
                .zoomsFromNowPlaying(in: playerZoom)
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
        .environment(\.audioPlayback, AudioPlayback(trackID: player.track?.id, isPlaying: player.isPlaying))
        .environment(\.toggleAudioPlayback) {
            player.togglePlayPause()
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

    private var tabs: some View {
        TabView(selection: tabSelection) {
            ForEach(AppModel.Tab.allCases) { tab in
                screen(for: tab)
                    .background(theme.background)
                    // The tab bar wears the open project's accent; the screens keep the default tint.
                    .tint(nil as Color?)
                    .floatingMiniPlayer(player)
                    .tabItem {
                        Label {
                            Text(tab.word)
                                .accessibilityLabel(tab.accessibilityLabel)
                        } icon: {
                            Image(uiImage: Self.icon(tab, isSelected: tab == model.selectedTab))
                        }
                    }
                    .tag(tab)
            }
        }
        .tint(accent)
        .minimizesTabBarOnScroll()
        .nowPlayingAccessory(player, isEnabled: showsNowPlaying, zoom: playerZoom)
        .onChange(of: player.track != nil, initial: true) { _, hasTrack in
            withAnimation(Motion.navigate) { showsNowPlaying = hasTrack }
        }
    }

    // A wide iPad keeps the index standing beside the page, like the web's work nav from `lg` up. The
    // page gets its own viewport, so its grids count their columns from what is left. Phones, the iPhone
    // Duo among them, keep the menu that slides in: on the Duo a page that does not fill the screen
    // loses the bars the system stands on its side.
    private var dockedIndex: some View {
        HStack(spacing: 0) {
            if !model.isDockedIndexHidden {
                SidebarView()
                    .frame(width: Self.dockedIndexWidth)
                    .background(theme.drawerBackground.ignoresSafeArea())
                    .transition(.move(edge: .leading))
                Rectangle()
                    .fill(theme.border)
                    .frame(width: 1)
                    .ignoresSafeArea()
            }
            ViewportReader {
                tabs
            }
        }
        .animation(Motion.drawer, value: model.isDockedIndexHidden)
    }

    private static let dockedIndexWidth: CGFloat = 320

    private static let dockedIndexMinimumWidth: CGFloat = 1000

    private static func docksIndex(width: CGFloat) -> Bool {
        UIDevice.current.userInterfaceIdiom == .pad && width >= dockedIndexMinimumWidth
    }

    // With a hardware keyboard: ⌘1–3 for the tabs, ⌘K for search as on the web, ⌃⌘S for the index. The
    // buttons only carry the shortcuts; holding ⌘ lists them under these titles.
    private var keyboardShortcuts: some View {
        Group {
            ForEach(Array(AppModel.Tab.allCases.enumerated()), id: \.element) { index, tab in
                Button(tab.accessibilityLabel) { model.select(tab: tab) }
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
            }
            Button("Search") { model.openAskSearch() }
                .keyboardShortcut("k", modifiers: .command)
            Button(model.isIndexVisible ? "Hide Index" : "Show Index") { model.toggleSidebar() }
                .keyboardShortcut("s", modifiers: [.command, .control])
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }

    // A tap on the selected tab writes the same value again: that is the re-tap that pops to the root
    // or scrolls to the top.
    private var tabSelection: Binding<AppModel.Tab> {
        Binding(
            get: { model.selectedTab },
            set: { model.select(tab: $0) }
        )
    }

    @ViewBuilder
    private func screen(for tab: AppModel.Tab) -> some View {
        switch tab {
        case .work:
            WorkIndexScreen()
        case .feed:
            FeedScreen()
        case .info:
            InfoScreen()
        }
    }

    // The selected tab closes its glyph in brackets, like the web's ASCII chrome: ◉ becomes [◉].
    // Spaces hold the same mono width, so the icon does not jump.
    private static let icons: [AppModel.Tab: (idle: UIImage, selected: UIImage)] = Dictionary(
        uniqueKeysWithValues: AppModel.Tab.allCases.map { tab in
            (
                tab,
                (
                    idle: AsciiIcon.image(" \(tab.glyph) ", pointSize: Typography.Size.xl),
                    selected: AsciiIcon.image("[\(tab.glyph)]", pointSize: Typography.Size.xl)
                )
            )
        }
    )

    private static func icon(_ tab: AppModel.Tab, isSelected: Bool) -> UIImage {
        guard let icon = icons[tab] else { return UIImage() }
        return isSelected ? icon.selected : icon.idle
    }

    private var accent: Color {
        Palette.named(model.chromeAccentToken) ?? Palette.primary.s500
    }

    private var theme: PageTheme {
        systemScheme == .dark ? .dark : .light
    }
}

private extension View {
    @ViewBuilder
    func minimizesTabBarOnScroll() -> some View {
        if #available(iOS 26.0, *) {
            tabBarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
    }

    @ViewBuilder
    func nowPlayingAccessory(_ player: AudioPlayerModel, isEnabled: Bool, zoom: Namespace.ID) -> some View {
        if #available(iOS 26.1, *) {
            tabViewBottomAccessory(isEnabled: isEnabled) {
                NowPlayingAccessory(player: player, zoom: zoom)
            }
        } else {
            self
        }
    }

    // Before iOS 26.1 there is no accessory to hold the player: it floats above the tab bar on every screen.
    @ViewBuilder
    func floatingMiniPlayer(_ player: AudioPlayerModel) -> some View {
        if #available(iOS 26.1, *) {
            self
        } else {
            floatingBottomBar {
                MiniPlayerBar(player: player)
                    .padding(.bottom, Spacing.s2)
                    .animation(Motion.navigate, value: player.track)
            }
        }
    }

    @ViewBuilder
    func zoomsFromNowPlaying(in namespace: Namespace.ID) -> some View {
        if #available(iOS 26.1, *) {
            navigationTransition(.zoom(sourceID: NowPlayingAccessory.zoomID, in: namespace))
        } else {
            self
        }
    }
}
