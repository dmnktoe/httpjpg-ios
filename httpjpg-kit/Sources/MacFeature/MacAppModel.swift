import Foundation
import Observation
import StoryblokCore

@MainActor
@Observable
final class MacAppModel {
    enum LoadState {
        case idle
        case loading
        case loaded(WorkCollection)
        case failed(String)
    }

    let client: ContentClient

    private(set) var state: LoadState = .idle
    private var isLoading = false
    private var loadedAt: Date?

    private(set) var posts: [FeedPost] = []
    private(set) var isFeedLoaded = false
    private(set) var feedError: String?
    private var nextFeedPage = 1
    private(set) var hasMorePosts = true
    private var isLoadingFeed = false

    var section: MacSection = .projects
    var selectedWorkID: WorkItem.ID?
    var selectedPostID: FeedPost.ID?
    var query = ""

    init(configuration: StoryblokConfiguration) {
        client = ContentClient(configuration: configuration)
    }

    var siteOrigin: URL { client.configuration.siteOrigin }

    var isLoaded: Bool {
        if case .loaded = state { return true }
        return false
    }

    func items(in section: MacSection) -> [WorkItem] {
        guard case .loaded(let collection) = state, let variant = section.variant else { return [] }
        return collection.listedItems(for: variant)
    }

    var items: [WorkItem] { items(in: section) }

    var filteredItems: [WorkItem] {
        Self.filter(items, by: query)
    }

    var groups: [WorkYearGroup] {
        WorkYearGroup.groups(from: filteredItems)
    }

    var selectedWork: WorkItem? {
        guard let selectedWorkID else { return nil }
        return items.first { $0.id == selectedWorkID }
    }

    var selectedPost: FeedPost? {
        guard let selectedPostID else { return nil }
        return posts.first { $0.id == selectedPostID }
    }

    /// The page the window shows, on the website: what ⌘⇧O opens and the share button hands on.
    var webURL: URL? {
        switch section {
        case .projects, .websites:
            guard let work = selectedWork else { return siteOrigin }
            return siteOrigin.appending(path: work.fullSlug)
        case .feed:
            guard let post = selectedPost else { return siteOrigin.appending(path: "feed") }
            return siteOrigin.appending(path: post.fullSlug)
        }
    }

    func load(force: Bool = false) async {
        guard !isLoading, force || !isLoaded else { return }
        isLoading = true
        defer { isLoading = false }

        let hadContent = isLoaded
        if !hadContent {
            state = .loading
        }

        do {
            state = .loaded(try await client.workIndex(refresh: force))
            loadedAt = Date()
        } catch {
            guard !hadContent else { return }
            state = Task.isCancelled ? .idle : .failed(error.localizedDescription)
        }
    }

    func loadFeed(force: Bool = false) async {
        if force {
            nextFeedPage = 1
            hasMorePosts = true
        }
        guard force || !isFeedLoaded else { return }
        await loadMorePosts(refresh: force)
    }

    func loadMorePosts(refresh: Bool = false) async {
        guard !isLoadingFeed, hasMorePosts else { return }
        isLoadingFeed = true
        defer { isLoadingFeed = false }

        do {
            let page = try await client.feedPosts(page: nextFeedPage, perPage: Self.feedPageSize, refresh: refresh)
            posts = nextFeedPage == 1 ? page : posts + page.filter { new in !posts.contains { $0.id == new.id } }
            // A short page is the last one: no need to ask for an empty one after it.
            hasMorePosts = page.count >= Self.feedPageSize
            nextFeedPage += 1
            feedError = nil
        } catch {
            if posts.isEmpty {
                feedError = error.localizedDescription
            }
        }
        isFeedLoaded = true
    }

    func reload() async {
        client.clearCache()
        await load(force: true)
        if isFeedLoaded {
            await loadFeed(force: true)
        }
    }

    func refreshIfStale(now: Date = Date()) async {
        guard let loadedAt, now.timeIntervalSince(loadedAt) >= ContentClient.cacheDuration else { return }
        await load(force: true)
    }

    func show(_ next: MacSection) {
        section = next
    }

    func shuffle() {
        if section == .feed {
            selectedPostID = posts.randomElement()?.id
        } else {
            selectedWorkID = items.randomElement()?.id
        }
    }

    /// Steps through the list the window shows, as the arrow keys would, from the menu bar.
    func step(by offset: Int) {
        if section == .feed {
            selectedPostID = Self.neighbour(of: selectedPostID, in: posts.map(\.id), by: offset)
        } else {
            let ids = groups.flatMap(\.items).map(\.id)
            selectedWorkID = Self.neighbour(of: selectedWorkID, in: ids, by: offset)
        }
    }

    static let feedPageSize = 24

    static func neighbour<ID: Equatable>(of current: ID?, in ids: [ID], by offset: Int) -> ID? {
        guard !ids.isEmpty else { return nil }
        guard let current, let index = ids.firstIndex(of: current) else {
            return offset >= 0 ? ids.first : ids.last
        }
        return ids[min(max(index + offset, 0), ids.count - 1)]
    }

    static func filter(_ items: [WorkItem], by query: String) -> [WorkItem] {
        let words = fold(query)
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
        guard !words.isEmpty else { return items }
        return items.filter { item in
            let haystack = fold(([item.title, item.summary] + item.tags + item.tagValues).joined(separator: " "))
            return words.allSatisfy { haystack.contains($0) }
        }
    }

    /// "cafe" finds "Café": case and accents never decide a match.
    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
