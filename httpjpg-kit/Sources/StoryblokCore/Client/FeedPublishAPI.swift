import CoreGraphics
import Foundation

public actor FeedPublishAPI {
    // Storyblok stores videos only with a credit card, so a video goes up as a PUT into the site's bucket instead of a form POST.
    public struct SignedUpload: Decodable, Equatable, Sendable {
        public let id: Int?
        public let uploadURL: URL
        public let fields: [String: String]
        public let method: String?
        public let headers: [String: String]
        public let url: URL?

        public init(
            id: Int?,
            uploadURL: URL,
            fields: [String: String] = [:],
            method: String? = nil,
            headers: [String: String] = [:],
            url: URL? = nil
        ) {
            self.id = id
            self.uploadURL = uploadURL
            self.fields = fields
            self.method = method
            self.headers = headers
            self.url = url
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decodeIfPresent(Int.self, forKey: .id)
            uploadURL = try container.decode(URL.self, forKey: .uploadURL)
            fields = try container.decodeIfPresent([String: String].self, forKey: .fields) ?? [:]
            method = try container.decodeIfPresent(String.self, forKey: .method)
            headers = try container.decodeIfPresent([String: String].self, forKey: .headers) ?? [:]
            url = try container.decodeIfPresent(URL.self, forKey: .url)
        }

        public var isBucketUpload: Bool {
            method?.uppercased() == "PUT"
        }

        private enum CodingKeys: String, CodingKey {
            case id
            case uploadURL = "uploadUrl"
            case fields, method, headers, url
        }
    }

    public struct PublishedPost: Decodable, Equatable, Sendable {
        public let id: Int
        public let slug: String
        public let url: String
    }

    private let origin: URL
    private let token: String
    private let session: URLSession

    public init(origin: URL, token: String, session: URLSession = .shared) {
        self.origin = origin
        self.token = token
        self.session = session
    }

    public func checkSession() async throws {
        let data = try await send(request(path: "/api/feed/session", method: "GET", body: nil))
        guard Self.confirmsSession(data) else { throw FeedPublishError.notConfigured }
    }

    static func confirmsSession(_ data: Data) -> Bool {
        (try? JSONDecoder().decode(SessionBody.self, from: data))?.ok == true
    }

    private struct SessionBody: Decodable {
        let ok: Bool
    }

    public func signUpload(filename: String, pixelSize: CGSize?) async throws -> SignedUpload {
        var body: [String: Any] = ["filename": filename]
        if let pixelSize, pixelSize.width >= 1, pixelSize.height >= 1 {
            body["width"] = Int(pixelSize.width.rounded())
            body["height"] = Int(pixelSize.height.rounded())
        }
        let data = try await send(
            request(
                path: "/api/feed/assets",
                method: "POST",
                body: try JSONSerialization.data(withJSONObject: body)
            )
        )
        return try decode(SignedUpload.self, from: data)
    }

    public func upload(_ file: Data, filename: String, contentType: String, to signed: SignedUpload) async throws {
        var request = URLRequest(url: signed.uploadURL)
        request.timeoutInterval = 120
        let body: Data
        if signed.isBucketUpload {
            request.httpMethod = "PUT"
            request.setValue(signed.headers["Content-Type"] ?? contentType, forHTTPHeaderField: "Content-Type")
            for (name, value) in signed.headers where name != "Content-Type" {
                request.setValue(value, forHTTPHeaderField: name)
            }
            body = file
        } else {
            let boundary = "httpjpg-\(UUID().uuidString)"
            request.httpMethod = "POST"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            body = Self.multipartBody(
                fields: signed.fields,
                file: file,
                filename: filename,
                contentType: contentType,
                boundary: boundary
            )
        }

        let response: URLResponse
        do {
            (_, response) = try await session.upload(for: request, from: body)
        } catch {
            throw FeedPublishError.transport(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else {
            throw FeedPublishError.transport("missing response")
        }
        guard (200 ..< 300).contains(http.statusCode) else {
            throw FeedPublishError.http(status: http.statusCode)
        }
    }

    public func publish(_ post: FeedPublishRequest) async throws -> PublishedPost {
        let data = try await send(
            request(path: "/api/feed/posts", method: "POST", body: try JSONEncoder().encode(post))
        )
        return try decode(PublishedPost.self, from: data)
    }

    public func update(slug: String, _ edit: FeedEditRequest) async throws -> PublishedPost {
        let data = try await send(
            request(path: Self.postPath(slug), method: "PATCH", body: try JSONEncoder().encode(edit))
        )
        return try decode(PublishedPost.self, from: data)
    }

    public func delete(slug: String) async throws {
        _ = try await send(request(path: Self.postPath(slug), method: "DELETE", body: nil))
    }

    static func postPath(_ slug: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert("-")
        let segment = slug.addingPercentEncoding(withAllowedCharacters: allowed) ?? slug
        return "/api/feed/posts/\(segment)"
    }

    static func multipartBody(
        fields: [String: String],
        file: Data,
        filename: String,
        contentType: String,
        boundary: String
    ) -> Data {
        var body = Data()
        for name in fields.keys.sorted() {
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
            body.append(Data("\(fields[name] ?? "")\r\n".utf8))
        }
        let safeName = filename.replacingOccurrences(of: "\"", with: "")
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(
            Data("Content-Disposition: form-data; name=\"file\"; filename=\"\(safeName)\"\r\n".utf8)
        )
        body.append(Data("Content-Type: \(contentType)\r\n\r\n".utf8))
        body.append(file)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        return body
    }

    static func error(status: Int, body: Data) -> FeedPublishError {
        let refusal = try? JSONDecoder().decode(ErrorBody.self, from: body)
        let message = refusal?.message.flatMap { $0.isEmpty ? nil : $0 }
        switch refusal?.error.flatMap(SiteErrorCode.init(rawValue:)) {
        case .unauthorized, .forbidden:
            return .unauthorized
        case .notConfigured:
            return .notConfigured
        case .upstreamUnauthorized:
            return .upstreamUnauthorized
        default:
            if let message { return .rejected(message) }
            return .http(status: status)
        }
    }

    private struct ErrorBody: Decodable {
        let error: String?
        let message: String?
    }

    private func request(path: String, method: String, body: Data?) throws -> URLRequest {
        guard let url = URL(string: path, relativeTo: origin)?.absoluteURL else {
            throw FeedPublishError.badURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }

    private func send(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw FeedPublishError.transport(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else {
            throw FeedPublishError.transport("missing response")
        }
        guard (200 ..< 300).contains(http.statusCode) else {
            throw Self.error(status: http.statusCode, body: data)
        }
        return data
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw FeedPublishError.transport("Could not read the site's answer.")
        }
    }
}
