import Foundation

public struct SpotifyStatus: Decodable, Sendable {
    public struct Track: Decodable, Sendable {
        public let title: String
        public let artist: String
        public let url: String?
        public let image: Data?
        public let isPlaying: Bool

        private enum CodingKeys: String, CodingKey {
            case title, artist, url, image, isPlaying
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            title = container.cmsString(forKey: .title) ?? ""
            artist = container.cmsString(forKey: .artist) ?? ""
            url = container.cmsString(forKey: .url)
            image = PixelImage.data(fromDataURI: container.cmsString(forKey: .image))
            isPlaying = container.cmsBool(forKey: .isPlaying)
        }

        public var detail: String {
            isPlaying ? "\(artist) ▶" : "\(artist) · paused"
        }
    }

    public let track: Track?

    private enum CodingKeys: String, CodingKey {
        case track
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        track = container.cmsValue(Track.self, forKey: .track)
            .flatMap { $0.title.isEmpty || $0.artist.isEmpty ? nil : $0 }
    }
}
