import SnapshotTesting
import SwiftUI
import Tokens
import UIKit
import XCTest

@testable import DesignSystem

@MainActor
final class DesignSystemSnapshotTests: XCTestCase {
    private static let image: Snapshotting<UIViewController, UIImage> = .image(
        perceptualPrecision: 0.98,
        traits: UITraitCollection(displayScale: 2)
    )

    func testTagChipIdleAndSelected() {
        let idle = chip(selected: false)
        let selected = chip(selected: true)

        assertSnapshot(of: host(idle, size: CGSize(width: 320, height: 80)), as: Self.image, named: "tag-chip-idle")
        assertSnapshot(of: host(selected, size: CGSize(width: 320, height: 80)), as: Self.image, named: "tag-chip-selected")
    }

    func testAWrappedHeadlineKeepsItsInkInsideItsFrame() {
        let view = VStack(alignment: .leading, spacing: 0) {
            Text("+++ on air again +++")
                .font(.system(size: 12, design: .monospaced))
            Headline("outlet label + outlet radio — te3shay mix", level: .one)
                .background(Palette.primary.s500.opacity(0.25))
            Text("In spring 2023 we ran a temporary showroom.")
                .font(.system(size: 14))
        }
        .padding(Spacing.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PageTheme.light.background)
        .environment(\.pageTheme, .light)
        .environment(\.viewportWidth, 320)

        assertSnapshot(
            of: host(view, size: CGSize(width: 320, height: 360)),
            as: Self.image,
            named: "headline-wrapped"
        )
    }

    func testHeadlineLevels() {
        let view = VStack(alignment: .leading, spacing: Spacing.s3) {
            Headline("httpjpg", level: .one)
            Headline("work index", level: .three)
            Headline("mono aside", level: .four)
        }
        .padding(Spacing.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PageTheme.light.background)
        .environment(\.pageTheme, .light)
        .environment(\.viewportWidth, 320)

        assertSnapshot(
            of: host(view, size: CGSize(width: 320, height: 220)),
            as: Self.image,
            named: "headline-stack"
        )
    }

    func testBrutalButtonVariants() {
        let view = VStack(spacing: Spacing.s3) {
            Button("primary") {}
                .buttonStyle(.brutal(variant: .primary, size: .md))
            Button("secondary") {}
                .buttonStyle(.brutal(variant: .secondary, size: .md))
            Button("accent") {}
                .buttonStyle(.brutal(variant: .accent, size: .sm))
        }
        .padding(Spacing.s4)
        .frame(maxWidth: .infinity)
        .background(PageTheme.light.background)
        .environment(\.pageTheme, .light)

        assertSnapshot(
            of: host(view, size: CGSize(width: 320, height: 220)),
            as: Self.image,
            named: "brutal-buttons"
        )
    }

    func testAsciiTapeAndSkeleton() {
        let view = VStack(alignment: .leading, spacing: Spacing.s4) {
            AsciiTape()
            AsciiArt(Ascii.dividerDots, label: "divider", size: Typography.Size.xs)
            BrutalDivider(variant: .dotted)
        }
        .padding(Spacing.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PageTheme.light.background)
        .environment(\.pageTheme, .light)

        assertSnapshot(
            of: host(view, size: CGSize(width: 320, height: 100)),
            as: Self.image,
            named: "ascii-furniture"
        )
    }

    func testLightboxChrome() {
        let gallery = lightboxChrome(position: 2, count: 5, copyright: "Jane Doe", source: "Studio Archive")
        let single = lightboxChrome(position: 1, count: 1, copyright: nil, source: nil)

        assertSnapshot(
            of: host(gallery, size: CGSize(width: 390, height: 520)),
            as: Self.image,
            named: "lightbox-chrome-gallery"
        )
        assertSnapshot(
            of: host(single, size: CGSize(width: 390, height: 520)),
            as: Self.image,
            named: "lightbox-chrome-single"
        )
    }

    private func lightboxChrome(position: Int, count: Int, copyright: String?, source: String?) -> some View {
        ZStack {
            Palette.black
            Palette.neutral.s500
                .aspectRatio(3.0 / 2.0, contentMode: .fit)
            LightboxChrome(
                position: position,
                count: count,
                copyright: copyright,
                copyrightSource: source,
                onClose: {}
            )
        }
    }

    func testThrobberHoldsAFrameInTheForegroundColour() {
        let view = VStack(spacing: 0) {
            throbbers(.light)
            throbbers(.dark)
        }

        assertSnapshot(
            of: host(view, size: CGSize(width: 320, height: 128)),
            as: Self.image,
            named: "throbber-frames"
        )
    }

    private func throbbers(_ theme: PageTheme) -> some View {
        HStack(spacing: Spacing.s4) {
            Throbber(size: .md, label: nil, pinnedFrame: Throbber.stillFrame)
            Throbber(size: .md, label: nil, pinnedFrame: 10)
                .foregroundStyle(Palette.primary.s500)
            Throbber(size: .sm, label: nil, pinnedFrame: Throbber.stillFrame)
            Throbber(size: .sm, label: nil, pinnedFrame: 4)
        }
        .padding(Spacing.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(theme.foreground)
        .background(theme.background)
        .environment(\.pageTheme, theme)
    }

    private func chip(selected: Bool) -> some View {
        TagChip("design", isSelected: selected, count: 4)
            .padding(Spacing.s4)
            .background(PageTheme.light.background)
            .environment(\.pageTheme, .light)
    }

    private func host<Content: View>(_ root: Content, size: CGSize) -> UIViewController {
        let controller = UIHostingController(rootView: root)
        controller.view.bounds = CGRect(origin: .zero, size: size)
        controller.view.backgroundColor = .clear
        return controller
    }
}
