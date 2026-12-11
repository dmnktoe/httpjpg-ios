import Foundation

public enum FeedPublishError: LocalizedError, Equatable {
    case unauthorized
    case notConfigured
    case upstreamUnauthorized
    case rejected(String)
    case http(status: Int)
    case transport(String)
    case badURL

    public var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "The site did not accept this token."
        case .notConfigured:
            return "Publishing is not set up on the site yet."
        case .upstreamUnauthorized:
            return "Storyblok refused the site's management token. Replace it on the deployment, then try again."
        case .rejected(let message):
            return message
        case .http(let status):
            return "The site answered with HTTP \(status)."
        case .transport(let detail):
            return detail
        case .badURL:
            return "Could not build the request."
        }
    }
}
