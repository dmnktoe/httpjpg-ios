import SwiftUI

/// What the app's player holds, for a blok that offers a track: the blok that offers the playing one
/// shows pause, and a tap pauses it instead of starting it over.
public struct AudioPlayback: Equatable, Sendable {
    public var trackID: String?
    public var isPlaying: Bool

    public init(trackID: String?, isPlaying: Bool) {
        self.trackID = trackID
        self.isPlaying = isPlaying
    }

    public static let idle = AudioPlayback(trackID: nil, isPlaying: false)

    public func holds(_ track: AudioTrack) -> Bool {
        trackID == track.id
    }
}

private struct AudioPlaybackKey: EnvironmentKey {
    static let defaultValue = AudioPlayback.idle
}

private struct ToggleAudioPlaybackKey: EnvironmentKey {
    static let defaultValue: @MainActor () -> Void = {}
}

public extension EnvironmentValues {
    var audioPlayback: AudioPlayback {
        get { self[AudioPlaybackKey.self] }
        set { self[AudioPlaybackKey.self] = newValue }
    }

    var toggleAudioPlayback: @MainActor () -> Void {
        get { self[ToggleAudioPlaybackKey.self] }
        set { self[ToggleAudioPlaybackKey.self] = newValue }
    }
}
