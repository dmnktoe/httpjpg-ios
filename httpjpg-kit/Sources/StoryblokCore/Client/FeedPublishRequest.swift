import Foundation

public struct FeedPublishRequest: Encodable, Equatable, Sendable {
    /// A picture or video: a Storyblok upload by its `assetId`, or a video in the site's bucket by its `url`.
    public struct Image: Encodable, Equatable, Sendable {
        public var assetId: Int?
        public var url: URL?
        public var fit: PostImageBlok.Fit
        public var alt: String?

        public init(assetId: Int, fit: PostImageBlok.Fit, alt: String? = nil) {
            self.assetId = assetId
            self.fit = fit
            self.alt = alt
        }

        public init(url: URL, fit: PostImageBlok.Fit, alt: String? = nil) {
            self.url = url
            self.fit = fit
            self.alt = alt
        }

        /// How the post names a finished upload, or nil when the answer named neither.
        public init?(upload: FeedPublishAPI.SignedUpload, fit: PostImageBlok.Fit, alt: String? = nil) {
            if upload.isBucketUpload, let url = upload.url {
                self.init(url: url, fit: fit, alt: alt)
            } else if let id = upload.id {
                self.init(assetId: id, fit: fit, alt: alt)
            } else {
                return nil
            }
        }

        private enum CodingKeys: String, CodingKey {
            case assetId, url, fit, alt
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encodeIfPresent(assetId, forKey: .assetId)
            try container.encodeIfPresent(url?.absoluteString, forKey: .url)
            try container.encode(fit.rawValue, forKey: .fit)
            try container.encodeIfPresent(alt, forKey: .alt)
        }
    }

    public struct Music: Encodable, Equatable, Sendable {
        public enum Source: String, Encodable, Sendable, CaseIterable {
            case mp3, spotify, soundcloud
        }

        public var source: Source
        public var src: String?
        public var assetId: Int?
        public var title: String?
        public var artist: String?
        public var artworkAssetId: Int?

        public init(
            source: Source,
            src: String? = nil,
            assetId: Int? = nil,
            title: String? = nil,
            artist: String? = nil,
            artworkAssetId: Int? = nil
        ) {
            self.source = source
            self.src = src
            self.assetId = assetId
            self.title = title
            self.artist = artist
            self.artworkAssetId = artworkAssetId
        }
    }

    public var caption: String
    public var format: PostBlok.Format
    public var images: [Image]
    public var music: Music?
    public var clientId: String
    public var date: Date

    public init(
        caption: String,
        format: PostBlok.Format,
        images: [Image],
        music: Music? = nil,
        clientId: String,
        date: Date
    ) {
        self.caption = caption
        self.format = format
        self.images = images
        self.music = music
        self.clientId = clientId
        self.date = date
    }

    private enum CodingKeys: String, CodingKey {
        case caption, format, images, music, clientId, date
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(caption, forKey: .caption)
        try container.encode(format.rawValue, forKey: .format)
        try container.encode(images, forKey: .images)
        try container.encodeIfPresent(music, forKey: .music)
        try container.encode(clientId, forKey: .clientId)
        try container.encode(Self.timestamp(date), forKey: .date)
    }

    static func timestamp(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
}
