import SnapshotTesting
import StoryblokCore
import SwiftUI
import Tokens
import UIKit
import XCTest

@testable import PortfolioFeature

@MainActor
final class FeedPostEditSheetSnapshotTests: XCTestCase {
    private static let image: Snapshotting<UIViewController, UIImage> = .image(
        perceptualPrecision: 0.98,
        traits: UITraitCollection(displayScale: 2)
    )

    private static let phone = CGSize(width: 393, height: 852)

    private static let date = "2025-06-01 07:30"

    func testAPhotoPostShowsItsSlidesInTheirFrameAboveTheCaption() throws {
        let post = try Self.post([
            "caption": "harbour at dawn ⋆ three frames from the ferry",
            "date": Self.date,
            "format": "4/5",
            "images": [
                Self.slide("i1", fit: "cover"),
                Self.slide("i2", fit: "contain"),
                Self.slide("i3", fit: "cover"),
            ],
        ])

        assertSnapshot(of: host(form(post, theme: .light)), as: Self.image, named: "edit-sheet-photos")
    }

    func testATrackPostShowsItsTileOnADarkPage() throws {
        let post = try Self.post([
            "date": Self.date,
            "music": [[
                "_uid": "m1",
                "component": "music_player",
                "source": "mp3",
                "src": "https://example.com/night-bus.mp3",
                "title": "night bus",
                "artist": "httpjpg",
            ]],
        ])

        assertSnapshot(of: host(form(post, theme: .dark)), as: Self.image, named: "edit-sheet-track")
    }

    // The form, not the whole sheet: from iOS 27 a NavigationStack in a UIHostingController
    // renders nothing into the layer a snapshot reads, not even its background.
    private func form(_ post: FeedPost, theme: PageTheme) -> some View {
        FeedPostEditForm(
            post: post,
            caption: .constant(post.blok.caption ?? ""),
            isSaving: false,
            message: nil,
            onDelete: {}
        )
        .pageSurface(theme)
        .pageTheme(theme)
    }

    private func host<Content: View>(_ root: Content) -> UIViewController {
        let controller = UIHostingController(rootView: root)
        controller.view.bounds = CGRect(origin: .zero, size: Self.phone)
        controller.view.backgroundColor = .clear
        return controller
    }

    private static func slide(_ id: String, fit: String) -> [String: Any] {
        [
            "_uid": id,
            "component": "post_image",
            "fit": fit,
            "image": ["filename": "https://a.storyblok.com/f/1/1080x1350/abcdef/\(id).jpg"],
        ]
    }

    private static func post(_ fields: [String: Any]) throws -> FeedPost {
        var json = fields
        json["_uid"] = "p1"
        json["component"] = "post"
        let blok = try JSONDecoder().decode(PostBlok.self, from: JSONSerialization.data(withJSONObject: json))
        return FeedPost(id: "p1", slug: "p1", fullSlug: "feed/p1", blok: blok)
    }
}
