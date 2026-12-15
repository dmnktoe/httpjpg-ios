import Foundation
import Observation
import StoryblokCore

@MainActor
@Observable
final class FooterWidgetsModel {
    private let api: SiteAPI

    let flags: WidgetFlags

    private(set) var discord: DiscordPresence?
    private(set) var film: LetterboxdFilm?
    private(set) var record: DiscogsRelease?
    private(set) var listens: ListenbrainzListens?
    private(set) var spotify: SpotifyStatus?
    private(set) var steam: SteamStatus?
    private(set) var youtube: YoutubeStatus?
    private(set) var github: GithubStatus?
    private(set) var timeline: XTimeline?
    private(set) var trophy: PsnTrophy?
    private(set) var schalke: SchalkeStatus?

    private(set) var isLoaded = false

    init(origin: URL, flags: WidgetFlags) {
        self.api = SiteAPI(origin: origin)
        self.flags = flags
    }

    func load() async {
        async let presence = loadDiscord()
        async let latestFilm = loadFilm()
        async let latestRecord = loadRecord()
        async let latestTimeline = loadTimeline()
        async let latestTrophy = loadTrophy()
        async let latestSchalke = loadSchalke()
        async let latestListens = loadListens()
        async let latestSpotify = loadSpotify()
        async let latestSteam = loadSteam()
        async let latestYoutube = loadYoutube()
        async let latestGithub = loadGithub()
        let (loadedPresence, loadedFilm, loadedRecord, loadedTimeline, loadedTrophy) =
            await (presence, latestFilm, latestRecord, latestTimeline, latestTrophy)
        let (loadedSchalke, loadedSpotify) = await (latestSchalke, latestSpotify)
        let (loadedListens, loadedSteam, loadedYoutube, loadedGithub) =
            await (latestListens, latestSteam, latestYoutube, latestGithub)

        discord = loadedPresence
        film = loadedFilm
        record = loadedRecord
        listens = loadedListens
        spotify = loadedSpotify
        steam = loadedSteam
        youtube = loadedYoutube
        github = loadedGithub
        timeline = loadedTimeline
        trophy = loadedTrophy
        schalke = loadedSchalke
        isLoaded = true
    }

    private func loadDiscord() async -> DiscordPresence? {
        guard flags.isDiscordEnabled else { return nil }
        return await api.discordPresence()
    }

    private func loadFilm() async -> LetterboxdFilm? {
        guard flags.isLetterboxdEnabled else { return nil }
        return await api.latestFilm()
    }

    private func loadRecord() async -> DiscogsRelease? {
        guard flags.isDiscogsEnabled else { return nil }
        return await api.latestRecord()
    }

    private func loadListens() async -> ListenbrainzListens? {
        guard flags.isListenbrainzEnabled else { return nil }
        return await api.listenbrainzListens()
    }

    private func loadSpotify() async -> SpotifyStatus? {
        guard flags.isSpotifyStatusEnabled else { return nil }
        return await api.spotifyStatus()
    }

    private func loadSteam() async -> SteamStatus? {
        guard flags.isSteamEnabled else { return nil }
        return await api.steamStatus()
    }

    private func loadYoutube() async -> YoutubeStatus? {
        guard flags.isYoutubeEnabled else { return nil }
        return await api.youtubeStatus()
    }

    private func loadGithub() async -> GithubStatus? {
        guard flags.isGithubEnabled else { return nil }
        return await api.githubStatus()
    }

    private func loadTimeline() async -> XTimeline? {
        guard flags.isXEnabled else { return nil }
        return await api.xTimeline()
    }

    private func loadTrophy() async -> PsnTrophy? {
        guard flags.isPsnTrophyEnabled else { return nil }
        return await api.latestTrophy()
    }

    private func loadSchalke() async -> SchalkeStatus? {
        guard flags.isSchalkeEnabled else { return nil }
        return await api.schalkeStatus()
    }
}
