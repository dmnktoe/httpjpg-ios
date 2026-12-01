import SwiftUI

public struct LightboxItem: Identifiable, Equatable {
    public let id: String
    public let url: URL?
    // The rendition already on screen: shown at once, and what the opening flight carries.
    public let placeholderURL: URL?
    public let aspectRatio: CGFloat?
    public let accessibilityText: String?
    public let isAnimated: Bool
    public let copyright: String?
    public let copyrightSource: String?
    public let sourceContentMode: ContentMode

    public init(
        id: String,
        url: URL?,
        placeholderURL: URL? = nil,
        aspectRatio: CGFloat? = nil,
        accessibilityText: String? = nil,
        isAnimated: Bool = false,
        copyright: String? = nil,
        copyrightSource: String? = nil,
        sourceContentMode: ContentMode = .fill
    ) {
        self.id = id
        self.url = url
        self.placeholderURL = placeholderURL
        self.aspectRatio = aspectRatio.flatMap { $0 > 0 ? $0 : nil }
        self.accessibilityText = accessibilityText.flatMap { $0.isEmpty ? nil : $0 }
        self.isAnimated = isAnimated
        self.copyright = copyright.flatMap { $0.isEmpty ? nil : $0 }
        self.copyrightSource = copyrightSource.flatMap { $0.isEmpty ? nil : $0 }
        self.sourceContentMode = sourceContentMode
    }
}
