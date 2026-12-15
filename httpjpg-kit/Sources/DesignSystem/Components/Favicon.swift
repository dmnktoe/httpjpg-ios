import SwiftUI
import Tokens

private struct FaviconOriginKey: EnvironmentKey {
    static let defaultValue: URL? = nil
}

public extension EnvironmentValues {
    var faviconOrigin: URL? {
        get { self[FaviconOriginKey.self] }
        set { self[FaviconOriginKey.self] = newValue }
    }
}

public struct Favicon: View {
    private static let side: CGFloat = 14

    private let url: URL?

    @Environment(\.faviconOrigin) private var origin
    @Environment(\.displayScale) private var displayScale

    public init(for url: URL?) {
        self.url = url
    }

    public var body: some View {
        if let proxyURL {
            AsyncImage(url: proxyURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .interpolation(.none)
                } else if phase.error == nil {
                    spinner
                } else {
                    Color.clear
                }
            }
            .frame(width: Self.side, height: Self.side)
            .accessibilityHidden(true)
        }
    }

    private var spinner: some View {
        AsciiSpinner()
            .font(Typography.mono(Typography.Size.xs))
            .opacity(Opacities.subtle)
    }

    private static let unreserved = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )

    private var proxyURL: URL? {
        guard let origin, let url, let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              var components = URLComponents(url: origin, resolvingAgainstBaseURL: false),
              let target = url.absoluteString.addingPercentEncoding(
                  withAllowedCharacters: Self.unreserved
              )
        else { return nil }

        components.path = "/api/favicon"
        components.percentEncodedQueryItems = [
            URLQueryItem(name: "url", value: target),
            URLQueryItem(name: "sz", value: String(pixelSide)),
        ]
        return components.url
    }

    private var pixelSide: Int {
        Int((Self.side * max(displayScale, 1)).rounded(.up))
    }
}
