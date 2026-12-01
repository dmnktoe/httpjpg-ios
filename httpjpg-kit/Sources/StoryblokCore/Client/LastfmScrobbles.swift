import Foundation

public struct LastfmScrobbles: Decodable, Sendable {
    public struct Track: Decodable, Sendable {
        public let title: String
        public let artist: String
        public let url: String?
        public let image: Data?
        public let isNowPlaying: Bool
        public let isLoved: Bool
        public let scrobbledAt: Date?

        private enum CodingKeys: String, CodingKey {
            case title, artist, url, image, nowPlaying, loved, scrobbledAt
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            title = container.cmsString(forKey: .title) ?? ""
            artist = container.cmsString(forKey: .artist) ?? ""
            url = container.cmsString(forKey: .url)
            image = PixelImage.data(fromDataURI: container.cmsString(forKey: .image))
            isNowPlaying = container.cmsBool(forKey: .nowPlaying)
            isLoved = container.cmsBool(forKey: .loved)
            scrobbledAt = StoryblokDate.parse(container.cmsString(forKey: .scrobbledAt))
        }
    }

    public let tracks: [Track]
    public let total: Int?
    /// How often the latest track was played; ListenBrainz knows, Last.fm without Pro does not.
    public let playCount: Int?
    public let source: String?

    private enum CodingKeys: String, CodingKey {
        case tracks, total, playCount, source
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tracks = container.cmsArray(Track.self, forKey: .tracks).filter { !$0.title.isEmpty && !$0.artist.isEmpty }
        total = container.cmsInt(forKey: .total)
        playCount = container.cmsInt(forKey: .playCount)
        source = container.cmsString(forKey: .source)
    }

    public var latest: Track? { tracks.first }

    public var label: String { source == "listenbrainz" ? "listenbrainz" : "last.fm" }

    public var compactTotal: String? {
        guard let total, total >= 0 else { return nil }
        return CompactCount.format(total)
    }

    /// `×12 · 48.2K`: the latest track's plays, then every scrobble.
    public var counts: String? {
        let plays = playCount.flatMap { $0 > 0 ? "×\($0)" : nil }
        let parts = [plays, compactTotal].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
