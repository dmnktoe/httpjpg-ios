// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "httpjpg-kit",
    platforms: [.iOS(.v17), .macOS(.v14), .watchOS(.v10), .tvOS(.v17)],
    products: [
        .library(name: "Tokens", targets: ["Tokens"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "StoryblokCore", targets: ["StoryblokCore"]),
        .library(name: "StoryblokContent", targets: ["StoryblokContent"]),
        .library(name: "PortfolioFeature", targets: ["PortfolioFeature"]),
        .library(name: "WidgetFeature", targets: ["WidgetFeature"]),
        .library(name: "WatchFeature", targets: ["WatchFeature"]),
        .library(name: "TVFeature", targets: ["TVFeature"]),
        .library(name: "TopShelfFeature", targets: ["TopShelfFeature"]),
        .library(name: "MacFeature", targets: ["MacFeature"]),
    ],
    dependencies: [
        .package(url: "https://github.com/storyblok/storyblok-swift.git", .upToNextMinor(from: "2.0.0")),
        .package(url: "https://github.com/cbpowell/MarqueeLabel.git", .upToNextMajor(from: "4.5.3")),
        .package(url: "https://github.com/exyte/SVGView.git", .upToNextMajor(from: "1.0.6")),
        .package(url: "https://github.com/TelemetryDeck/SwiftSDK.git", .upToNextMajor(from: "2.14.2")),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing.git", .upToNextMajor(from: "1.19.7")),
        // Upstream has published no tag yet, so this pins the 1.0.0 commit.
        .package(url: "https://github.com/ismnoiet/border-beam-ios.git", revision: "aa20499b346c37352ac5b443c8734592c17d708d"),
    ],
    targets: [
        .target(
            name: "Tokens",
            resources: [.copy("Resources/Fonts")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "DesignSystem",
            dependencies: [
                "Tokens",

                .product(name: "MarqueeLabel", package: "MarqueeLabel", condition: .when(platforms: [.iOS])),
                .product(name: "SVGView", package: "SVGView", condition: .when(platforms: [.iOS])),
                .product(name: "BorderBeam", package: "border-beam-ios", condition: .when(platforms: [.iOS])),
            ],
            resources: [.copy("Resources/Loader")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "StoryblokCore",
            dependencies: [
                "Tokens",

                .product(name: "StoryblokClient", package: "storyblok-swift"),
            ],
            resources: [.copy("Resources/Fixtures")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "StoryblokContent",
            dependencies: [
                "DesignSystem",
                "StoryblokCore",
                "Tokens",

                .product(name: "StoryblokClient", package: "storyblok-swift"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "PortfolioFeature",
            dependencies: [
                "DesignSystem",
                "StoryblokContent",
                "StoryblokCore",
                "Tokens",
                "WidgetFeature",
                .product(name: "TelemetryDeck", package: "SwiftSDK"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),

        .target(
            name: "WidgetFeature",
            dependencies: ["DesignSystem", "StoryblokCore", "Tokens"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "WatchFeature",
            dependencies: ["Tokens", "StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "TVFeature",
            dependencies: ["Tokens", "StoryblokCore", "TopShelfFeature"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "TopShelfFeature",
            dependencies: ["StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "MacFeature",
            dependencies: ["Tokens", "StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: [
                "DesignSystem",
                "Tokens",
                .product(name: "SVGView", package: "SVGView"),
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "PortfolioFeatureTests",
            dependencies: [
                "PortfolioFeature",
                "StoryblokCore",
                "Tokens",
                "WidgetFeature",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "WidgetFeatureTests",
            dependencies: ["WidgetFeature", "StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "WatchFeatureTests",
            dependencies: ["WatchFeature", "StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "TVFeatureTests",
            dependencies: ["TVFeature", "StoryblokCore", "TopShelfFeature"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "MacFeatureTests",
            dependencies: ["MacFeature", "StoryblokCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "TopShelfFeatureTests",
            dependencies: ["TopShelfFeature"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "StoryblokCoreTests",
            dependencies: ["StoryblokCore", "Tokens"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
