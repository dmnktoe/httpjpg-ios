import DesignSystem
import Observation
import StoryblokCore
import SwiftUI
import WidgetFeature
import WidgetKit

@MainActor
@Observable
public final class AppModel {
    public enum Tab: String, CaseIterable, Identifiable, Sendable {
        case work
        case feed
        case info

        public var id: String { rawValue }

        public var glyph: String {
            switch self {
            case .work: return "ꗃ"
            case .feed: return "◉"
            case .info: return "ツ"
            }
        }

        public var word: String {
            switch self {
            case .work: return "աօʀӄ"
            case .feed: return "ƒєє∂"
            case .info: return "ᶤⓝƒ𝓸"
            }
        }

        public var accessibilityLabel: String {
            switch self {
            case .work: return "Work"
            case .feed: return "Feed"
            case .info: return "Info"
            }
        }
    }

    public let client: ContentClient
    public var selectedTab: Tab = .work

    public var workPath: [WorkRoute] = []

    private(set) var workRouteToken = 0

    public var infoPath: [PageRoute] = []

    public var feedPath: [FeedRoute] = []

    // On a wide iPad the index stands beside the page instead of sliding in (`RootView`): the menu button
    // then folds that column away and back, and navigating leaves it where it is.
    public var isIndexDocked = false

    public var isDockedIndexHidden = false

    public var isSidebarOpen = false {
        didSet {
            guard isSidebarOpen, !oldValue else { return }
            Task { Telemetry.signal("sidebar.opened") }
        }
    }
    public private(set) var config: SiteConfig = .fallback

    public private(set) var hasLoadedConfig = false

    // False only until the first config arrives on a device that has never cached
    // one; the masthead shows a skeleton then instead of the one-line fallback name.
    private(set) var hasSiteConfig = false

    private(set) var pendingPlayback: AudioTrack?

    public var isStatusPresented = false

    let workIndex: WorkIndexModel
    let feed: FeedModel
    let feedSession: FeedSession
    let info: InfoModel
    private(set) var footerWidgets: FooterWidgetsModel?
    private(set) var askSearch: AskSearchModel?
    private var pendingSearch: PendingSearch?

    private struct PendingSearch {
        let query: String?
    }

    public init(configuration: StoryblokConfiguration) {
        let client = ContentClient(configuration: configuration)
        self.client = client
        self.workIndex = WorkIndexModel(client: client)
        self.feed = FeedModel(client: client)
        self.feedSession = FeedSession(origin: configuration.siteOrigin)
        self.info = InfoModel(client: client)
        let cached = client.cachedSiteConfig()
        self.config = cached ?? .fallback
        self.hasSiteConfig = cached != nil
    }

    public var configuration: StoryblokConfiguration { client.configuration }

    public var siteName: String {
        config.displayName
    }

    public var defaultPageTitle: String {
        config.defaultPageTitle
    }

    public func loadConfig() async {
        guard !hasLoadedConfig else { return }
        config = await client.siteConfig()
        hasLoadedConfig = true
        hasSiteConfig = true
        syncAskSearch()
        flushPendingSearch()
    }

    func loadFooterWidgets() async {
        guard hasLoadedConfig, footerWidgets == nil else { return }
        let widgets = FooterWidgetsModel(origin: configuration.siteOrigin, flags: config.widgets)
        footerWidgets = widgets
        await widgets.load()
    }

    func refreshFooterWidgets() async {
        if let footerWidgets {
            await footerWidgets.load()
        } else {
            await loadFooterWidgets()
        }
    }

    func resetCacheAndReload() async {
        client.clearCache()
        ImageCache.clear()
        await VideoCache.shared.clear()

        config = await client.siteConfig(refresh: true)
        hasLoadedConfig = true
        hasSiteConfig = true
        syncAskSearch()
        flushPendingSearch()

        let widgets = FooterWidgetsModel(origin: configuration.siteOrigin, flags: config.widgets)
        footerWidgets = widgets

        await workIndex.load(force: true)
        await feed.load(force: true)
        await info.load(force: true)
        await widgets.load()

        WidgetCenter.shared.reloadAllTimelines()
    }

    public func open(_ url: URL) {
        switch WidgetDeepLink.destination(from: url) {
        case .work(let slug):
            show(WorkRoute(slug: slug, title: slug))
        case .workIndex:
            select(tab: .work)
            workPath.removeAll()
            isSidebarOpen = false
        case .page(let slug):
            show(PageRoute(slug: slug, title: slug))
        case .feed:
            showFeed()
        case .info:
            select(tab: .info)
            infoPath.removeAll()
            isSidebarOpen = false
        case .status:
            askSearch?.close()
            isSidebarOpen = false
            isStatusPresented = true
        case .search(let query):
            openAskSearch(prefill: query)
        case .play(let track):
            pendingPlayback = track
            showFeed()
        case nil:
            return
        }
    }

    func takePendingPlayback() -> AudioTrack? {
        defer { pendingPlayback = nil }
        return pendingPlayback
    }

    func perform(_ action: QuickAction) {
        Telemetry.signal("quickaction.opened", parameters: ["kind": action.kind.rawValue])
        switch action {
        case .search(let query):
            openAskSearch(prefill: query)
        case .work, .shuffle:
            guard let route = action.route else { return }
            show(route)
        }
    }

    func openAskSearch(prefill: String? = nil) {
        guard hasLoadedConfig else {
            pendingSearch = PendingSearch(query: prefill)
            return
        }
        syncAskSearch()
        guard let askSearch else { return }
        isSidebarOpen = false
        askSearch.open(prefill: prefill)
    }

    func navigate(_ destination: SearchDestination) {
        switch destination {
        case .work(let slug, let title):
            show(WorkRoute(slug: slug, title: title))
        case .page(let slug, let title):
            show(PageRoute(slug: slug, title: title))
        case .workIndex:
            select(tab: .work)
            workPath.removeAll()
            isSidebarOpen = false
        case .external:
            break
        }
    }

    private func syncAskSearch() {
        guard config.widgets.isAskEnabled else {
            askSearch?.close()
            askSearch = nil
            return
        }
        if askSearch == nil {
            askSearch = AskSearchModel(origin: configuration.siteOrigin)
        }
    }

    private func flushPendingSearch() {
        guard let pending = pendingSearch else { return }
        pendingSearch = nil
        openAskSearch(prefill: pending.query)
    }

    private func show(_ route: WorkRoute) {
        selectedTab = .work
        workPath = [route]
        workRouteToken &+= 1
        isSidebarOpen = false
    }

    private func show(_ route: PageRoute) {
        selectedTab = .info
        infoPath = [route]
        isSidebarOpen = false
    }

    private func showFeed() {
        selectedTab = .feed
        feedPath.removeAll()
        isSidebarOpen = false
    }

    func open(work item: WorkItem) {
        show(WorkRoute(item: item))
    }

    func toggleSidebar() {
        if isIndexDocked {
            isDockedIndexHidden.toggle()
        } else {
            isSidebarOpen.toggle()
        }
    }

    var isIndexVisible: Bool {
        isIndexDocked ? !isDockedIndexHidden : isSidebarOpen
    }

    var isAtNavigationRoot: Bool {
        switch selectedTab {
        case .work: return workPath.isEmpty
        case .feed: return feedPath.isEmpty
        case .info: return infoPath.isEmpty
        }
    }

    // The tab bar sits outside the navigation stacks, so it never sees the
    // chromeAccent a work detail sets; it repeats that screen's lookup instead.
    var chromeAccentToken: String? {
        guard selectedTab == .work, let route = workPath.last else { return nil }
        return workIndex.allWork.first { $0.slug == route.slug }?.accentColor ?? route.accentColor
    }

    private(set) var scrollToTopTicks: [Tab: Int] = [:]

    func scrollToTopTick(for tab: Tab) -> Int {
        scrollToTopTicks[tab] ?? 0
    }

    public func select(tab: Tab) {
        guard tab == selectedTab else {
            selectedTab = tab
            return
        }
        switch tab {
        case .work:
            if workPath.isEmpty {
                scrollToTopTicks[.work, default: 0] += 1
            } else {
                workPath.removeAll()
            }
        case .feed:
            if feedPath.isEmpty {
                scrollToTopTicks[.feed, default: 0] += 1
            } else {
                feedPath.removeAll()
            }
        case .info:
            if infoPath.isEmpty {
                scrollToTopTicks[.info, default: 0] += 1
            } else {
                infoPath.removeAll()
            }
        }
    }
}
