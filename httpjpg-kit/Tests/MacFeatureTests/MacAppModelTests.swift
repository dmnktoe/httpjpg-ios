import StoryblokCore
import XCTest

@testable import MacFeature

@MainActor
final class MacAppModelTests: XCTestCase {
    private func model() -> MacAppModel {
        MacAppModel(configuration: StoryblokConfiguration(accessToken: "mock", source: .mock))
    }

    func testLoadingFillsBothWorkLists() async {
        let model = model()
        await model.load()

        XCTAssertTrue(model.isLoaded)
        XCTAssertEqual(model.items(in: .projects).count, 4)
        XCTAssertEqual(model.items(in: .websites).count, 1)
        XCTAssertTrue(model.items(in: .feed).isEmpty)
    }

    func testTheSearchNarrowsTheList() async {
        let model = model()
        await model.load()
        let title = try! XCTUnwrap(model.items.first?.title)

        model.query = "  \(title)  "

        XCTAssertTrue(model.filteredItems.contains { $0.title == title })
        XCTAssertLessThanOrEqual(model.filteredItems.count, model.items.count)

        model.query = "zzz-no-such-work"
        XCTAssertTrue(model.filteredItems.isEmpty)
        XCTAssertTrue(model.groups.isEmpty)
    }

    func testTheSearchIgnoresCaseAndAccents() {
        let item = WorkItem(
            id: "1", slug: "cafe", fullSlug: "work/cafe", title: "Café Noir",
            thumbnailURL: nil, imageFilenames: [], isDraft: false, isExternal: false,
            externalURL: nil, date: nil
        )

        XCTAssertEqual(MacAppModel.filter([item], by: "CAFE noir").count, 1)
        XCTAssertTrue(MacAppModel.filter([item], by: "cafe blanc").isEmpty)
    }

    func testStepping() async {
        let model = model()
        await model.load()
        let ids = model.groups.flatMap(\.items).map(\.id)

        model.step(by: 1)
        XCTAssertEqual(model.selectedWorkID, ids.first)

        model.step(by: 1)
        XCTAssertEqual(model.selectedWorkID, ids.dropFirst().first)

        model.step(by: -5)
        XCTAssertEqual(model.selectedWorkID, ids.first)
    }

    func testNeighbourStartsAtTheEndItIsHeadingFor() {
        XCTAssertEqual(MacAppModel.neighbour(of: nil, in: [1, 2, 3], by: 1), 1)
        XCTAssertEqual(MacAppModel.neighbour(of: nil, in: [1, 2, 3], by: -1), 3)
        XCTAssertEqual(MacAppModel.neighbour(of: 3, in: [1, 2, 3], by: 1), 3)
        XCTAssertNil(MacAppModel.neighbour(of: nil, in: [Int](), by: 1))
    }

    func testTheWebURLFollowsTheSelection() async {
        let model = model()
        await model.load()

        XCTAssertEqual(model.webURL, model.siteOrigin)

        let work = try! XCTUnwrap(model.items.first)
        model.selectedWorkID = work.id
        XCTAssertEqual(model.webURL, model.siteOrigin.appending(path: work.fullSlug))

        model.show(.feed)
        XCTAssertEqual(model.webURL, model.siteOrigin.appending(path: "feed"))
    }

    func testTheFeedLoadsOnceAndStopsAtTheLastPage() async {
        let model = model()
        await model.loadFeed()

        XCTAssertTrue(model.isFeedLoaded)
        XCTAssertEqual(model.posts.count, 4)

        await model.loadMorePosts()
        XCTAssertEqual(model.posts.count, 4)
        XCTAssertFalse(model.hasMorePosts)
    }

    func testShufflePicksFromTheShownList() async {
        let model = model()
        await model.load()

        model.shuffle()

        XCTAssertTrue(model.items.contains { $0.id == model.selectedWorkID })
    }
}
