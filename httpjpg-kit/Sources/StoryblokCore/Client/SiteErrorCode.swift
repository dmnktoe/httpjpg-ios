import Foundation

enum SiteErrorCode: String, Equatable {
    case unauthorized
    case forbidden
    case notFound = "not_found"
    case rateLimited = "rate_limited"
    case notConfigured = "not_configured"
    case upstreamUnavailable = "upstream_unavailable"
    case upstreamUnauthorized = "upstream_unauthorized"
    case upstreamRateLimited = "upstream_rate_limited"
    case invalidJson = "invalid_json"
    case invalidBody = "invalid_body"
    case uploadNotAllowed = "upload_not_allowed"
}
