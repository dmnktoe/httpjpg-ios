# Coding Agent Guidelines

> Guide for AI coding agents working in `httpjpg-xcode`. Mirror existing conventions; don't invent new patterns without a strong reason.

## What this is

The native SwiftUI readers for the httpjpg.com portfolio: iPhone, iPad, Mac, Watch and TV. Content comes from the
same Storyblok space the website reads. The website lives in a separate repo,
[`dmnktoe/httpjpg`](https://github.com/dmnktoe/httpjpg) — a pnpm/Turbo monorepo.

## Stack

- **Xcode 27** (iOS 27.1 SDK or later: iPhone Duo only goes full screen and puts bars on the
  side for apps built with it), Swift tools 6.2, `swiftLanguageMode(.v5)`, iOS 17 / watchOS 10 /
  tvOS 17 / macOS 14 deployment
- **SwiftPM local package** `httpjpg-kit` — every line of real code
- **XcodeGen** — `project.yml` is the source of truth for target structure; the
  `.xcodeproj` is checked in, regenerate with `xcodegen generate`
- **xcconfig** build settings in `Config/`; secrets in the git-ignored
  `Config/Secrets.xcconfig`
- Dependencies: `storyblok-swift` (the `Story` envelope only), `MarqueeLabel`,
  `TelemetryDeck`, `SVGView` (badge artwork — ImageIO cannot decode SVG)

## Layering

| Target | Mirrors, on the web |
| --- | --- |
| `Tokens` | `@httpjpg/tokens` — palette, type scale, motion, page theme, ascii motifs |
| `DesignSystem` | `@httpjpg/ui` — the SwiftUI components, UIKit-backed, iOS only |
| `StoryblokCore` | `storyblok-utils` + `-api` — client, decoded payloads, fixtures |
| `StoryblokContent` | `storyblok-richtext` + `-ui` — the `Sb…` blok renderers |
| `WidgetFeature` | home-screen widgets and lock-screen accessories; linked by app *and* extension |
| `PortfolioFeature` | `apps/portfolio` |
| `WatchFeature` | the watchOS app's screens |
| `TopShelfFeature` | the Apple TV Top Shelf carousel; linked by TV app *and* extension |
| `TVFeature` | the tvOS app's screens |
| `MacFeature` | the Mac reader's window and menu bar |

Dependency direction is one-way: `Tokens` is the leaf, `DesignSystem` and
`StoryblokCore` may depend on it, `StoryblokContent` on both, the feature layer
on everything below it. `DesignSystem` must never import `StoryblokContent` —
when a blok view needs something from the feature layer, it goes through an
environment key seam (see `\.playAudioTrack`, `\.contentClient`).

No umbrella re-exports: a file imports the modules it actually names, so
`import Tokens` sits beside `import DesignSystem` wherever a view reaches for
both, and a file that only wants the palette imports `Tokens` alone. Reading
the import block should tell you which layers a file touches.

**Platforms.** The package builds for iOS, macOS, watchOS and tvOS, but only `Tokens`
and `StoryblokCore` are shared: the watch adds `WatchFeature`, the TV adds
`TVFeature` and `TopShelfFeature`, the Mac `MacFeature`, and none links `DesignSystem`, which is
why `MarqueeLabel` and `SVGView` are `.when(platforms: [.iOS])`. Anything landing in the two shared
targets has to compile on all four — the Mac has no UIKit, so `Tokens` reaches for
`UIFont` / `UIFontMetrics` only behind `#if canImport(UIKit)`. `WatchFeature`, `TVFeature`
and `MacFeature` are written in portable SwiftUI so the package tests type-check them on the iOS simulator
too; the few tvOS-only calls (`.card`, `focusSection()`, the remote's move and
play/pause commands, `TVServices`) sit behind `#if os(tvOS)` /
`#if canImport(TVServices)`.

## Conventions

- Swift API Design Guidelines: `lowerCamelCase` static members, no
  `SCREAMING_SNAKE_CASE`, no Hungarian prefixes.
- **One exported type per file**, named after the file.
- **`Sb`-prefixed blok renderers** map 1:1 onto CMS component names:
  `work_list` → `SbWorkListView`. The prefix marks it as CMS-driven and keeps
  it from colliding with the `DesignSystem` primitive it wraps.
- Props/params named after their component (`WorkCardModel`, `SbImageProps`-ish
  shapes as plain `blok:` parameters).
- Use design tokens (`Spacing.s4`, `Palette.neutral.s400`, `Typography.mono`),
  never raw numbers or hex, unless the value is genuinely off-palette.
- Comments explain *why*, not *what*. If a line encodes a constraint that isn't
  visible from the code — a workaround, a platform quirk — say so. Otherwise
  don't.

## Adding a blok

Steps 1–4 happen in the **web repo**; only step 5 is here:

1. Schema in `packages/storyblok-sync/scripts/blocks/<group>.ts`
2. `pnpm --filter @httpjpg/storyblok-sync sync:components`
3. `Sb<Pascal>` component in `packages/storyblok-ui`
4. Register in `apps/portfolio/lib/storyblok.ts`
5. **Here:** a case in `PortfolioBlok` and a payload struct, both in
   `Sources/StoryblokCore/Content/`, then an `Sb<Pascal>View` in
   `Sources/StoryblokContent/Bloks/`, wired into `BlokView.swift`

Then run `npm run check:bloks` (needs a checkout of the web repo — see the
script header). CI runs it against the real schemas on every push.

## Tabs and player

- **Native tab bar.** `RootView` is a system `TabView` inside `SidebarContainer`. Each `AppModel.Tab` has its brand word as title, its plain name for VoiceOver, and an ASCII glyph as icon (ꗃ · ◉ · ツ, drawn by `AsciiIcon` as a template image), which the selected tab closes in brackets: `[◉]`. The bar wears the open project's accent (`chromeAccentToken`) while the screens keep the default tint. From iOS 26 it minimises on scroll. A tap on the selected tab pops to the root or scrolls to the top (`AppModel.select(tab:)`). On an iPhone Duo the system stands the bar on the side by itself.
- **Menu.** `SidebarContainer` pushes the page aside to show the index (`SidebarView`), but what moves is a still of the window (`WindowSnapshotSource` → `WindowSnapshotView`); the live page is only hidden under it, never moved, clipped or switched off. The iPhone Duo stands the bars on the screen's side only for a page that fills it: a page moved, even only where it was drawn, came back with its bars on top like an ordinary iPhone. Back in place, the still fades into the live page, which may meanwhile show what a tap in the menu opened. A catcher in the pushed page's place takes its taps and drags. Rows carry their number (`01`), the open project a `▸` in the link colour.
- **iPad.** From 1000pt wide on an iPad (`RootView.docksIndex`) the index stands beside the page as a column instead of sliding in, like the web's work nav from `lg` up; the page gets its own `ViewportReader`, so grids count columns from what is left. The menu button folds the column away (`AppModel.isDockedIndexHidden`), and navigating leaves it where it is. Phones, the Duo among them, keep the sliding menu. A hardware keyboard has ⌘1–3 for the tabs, ⌘K for search (as on the web) and ⌃⌘S for the index.
- **Now playing.** From iOS 26.1 the player is the tab bar's bottom accessory (`NowPlayingAccessory`). The cover turns like a record at 33⅓ rpm, driven by the playhead, and the site's lime (`Palette.accent`) fills the bar behind it with the progress, a hard edge at the playhead. Beside it the web widget's sparkles play (`PlayingSparkles`: ⋆ ˚ ✮ on the same keyframes, only while something plays). A tap zooms into `PlayerScreen`. Beside the minimised bar only the record, the title and play / pause stay. Before 26.1, `MiniPlayerBar` floats above the tab bar on every screen.
- **The cover's colour.** `ArtworkColor.vibrant(in:)` picks the cover's most vibrant colour, as the web widget glows in it (an average turns most covers grey); `AudioPlayerModel.artworkColor` holds it. The full player's tape and its play button wear it; a grey cover leaves them in the page's foreground. The tab accent never reaches the player.
- **Full player.** `PlayerScreen` sits on the cover blown up and blurred. `PlayerRecord` is the cover as a sleeve with a record behind it that slides out while playing and turns with the playhead. `PlayerScrubber` is the web's tape (`▰▰▰▱▱▱`) as a scrubber: a drag shows where it lands and seeks on release; VoiceOver adjusts it in 15-second steps.
- **The playhead runs on the display's clock** (`PlayheadTimeline`: a `TimelineView` carrying on every frame from the last playhead the player published), never through an animation. The records (`RecordTurn`) and the accessory's lime fill follow it. An animation keyed on the playhead also carried the accessory's own morph and shook the record out of it.
- **One record** (`Vinyl`): black in either theme, the cover as its round label, a sheen that stays put while it turns, so the turn reads. The accessory's 28pt copy has a half-size label and one groove; a track without a cover is a white label.
- **Music bloks know the player.** `\.audioPlayback` (`StoryblokCore`) tells a blok which track the app holds; the blok offering it shows pause, and a tap goes to `\.toggleAudioPlayback` instead of starting the track over. `RootView` sets both.
- Screens pad their last item by `Spacing.s4` only: the tab bar and the accessory inset the safe area themselves.

## Feed

The feed is the `post` stories in Storyblok's `feed/` folder — photo dumps and tracks, published from this app's composer. The web repo owns the schema and the publishing routes; see its `AGENTS.md` ("Feed").

- **Reading.** `ContentClient.feedPosts(page:)` → `[FeedPost]` (`PostBlok` with `PostImageBlok`s and at most one `MusicPlayerBlok`). `FeedScreen` shows them as a list or a three-column grid (`feed.layout` in the defaults); a grid cell pushes `FeedPostScreen` through `AppModel.feedPath`, with the zoom transition from iOS 18. `post` / `post_image` are not `PortfolioBlok` cases: they never sit in a page body, so `check:bloks` lists them as consciously unrendered. A post is signed with the config story's author (`author_name`, `author_avatar` → `SiteConfig.authorAvatarURL`), and `FeedPostActions` draws like and comment as on the web: decoration, nothing is stored or sent. Above the posts `FeedProfileHeader` mirrors the web's profile without its iPhone bar (the app has a real one) and without a wordmark: the author's avatar in a hairline ring of the page's foreground, the post count on a glass panel (`12+` while more pages wait — the CDN's total is not read) and a ticker of first caption lines.
- **One pool for TV and widgets.** `ContentClient.feedPool()` is the only source: the pictures, clips and tracks of the latest posts. The hand-built `feed-xml_html` page is unpublished: its contents were copied into posts. The TV's feed tab lists the pool's tracks, clips and photos; the feed widget and its ▶ open the feed tab (`WidgetDeepLink.feed`).
- **Fold.** While an iPhone Duo is partially open, `FeedScreen` hands the loaded feed to `FeedFoldView`; `FoldReader` (`DesignSystem`) reads the fold as a `division` region, iOS 27.1 on. Folded like a laptop, the standing half is the stage (`FeedPostFrame`, or the track's cover) and the flat half the deck: caption, track, ‹ post ›, and a sideways swipe changes posts. Folded like a book, a two-column grid fills one page and the chosen post the other. Flat, the feed stays the list or grid.
- **Video.** A `post_image` may hold a video (`PostImageBlok.videoURL`; `filename` stays nil for it). It loops muted in the frame (filled or fitted like a picture, only while its slide is shown), never opens the zoom viewer, and joins the pool as a clip.
- **Fit, not crop coordinates.** A post has one frame shape (`PostBlok.Format`) and each image a `fit`: `cover` fills, `contain` letterboxes in the page colour. A crop is applied here, on the device, before upload — readers never crop.
- **Publishing.** `FeedPublishAPI` talks to the site only: `signUpload` → `upload` (straight to the signed storage URL: a form POST to Storyblok's storage, or for a video a PUT into the site's R2 bucket when the site answers `method: "PUT"` — Storyblok stores videos only with a credit card on the space; the post then names the video by its `url` instead of an `assetId`) → `publish`; `update(slug:)` (`FeedEditRequest`: the caption alone — the site keeps whatever an edit leaves out, so a lossy decode can never drop a file) and `delete(slug:)` go to `/api/feed/posts/<slug>`, from the post's own screen when signed in; `FeedModel` then changes or drops the post in place instead of reloading page one. The publish token is the one secret; `FeedSession` checks it against `/api/feed/session` and keeps it in the keychain (`FeedTokenStore`). Nothing secret ships in the binary.
- **Refusals.** `FeedPublishAPI.error` reads the site's `error` code (`SiteErrorCode`, mirroring `API_ERROR` in the web repo's `lib/api-error-code.ts`) and never guesses from the status. Only `unauthorized` / `forbidden` mean the publish token was refused and sign out; `upstream_unauthorized` is the site's own Storyblok token, which a person replaces on the deployment.
- **Composer.** `ComposerModel` owns the draft; `CropGeometry` is the pure arithmetic (unit rects, so a crop survives a change of preview size); `CropScrollView` is the fixed frame with the photo panning underneath; `ImageExport` decides what bytes go up — the picked file for a fitted JPEG/PNG/GIF/WebP, a JPEG otherwise. A fitted file keeps its pixels and camera data but never its location: GPS is stripped without re-encoding, and a file that cannot be stripped is re-encoded. A file only an EXIF orientation turns upright is re-encoded too: Storyblok's WebP renditions keep the raw pixels and browsers ignore the tag in WebP, so it would show sideways on the web. A video is exported once when picked (`VideoExport.shareable`) and uploaded as that copy: re-encoded to H.264 `.mp4` at most 1080p — iPhone HEVC does not play in every browser — with `AVMetadataItemFilter.forSharing()`, which drops location and other personal metadata, and checked afterwards: a copy that still names a location is thrown away.
- A new field on `post` / `post_image` starts in the web repo's schema, then lands in `PostBlok` and the composer's `FeedPublishRequest`.

## Lightbox

Mirrors the web's lightbox: one per page, paging through every picture on it.

- **One gallery per screen.** `lightboxGallery()` on a screen collects the `LightboxItem`s of every `AssetImage` below it (a preference, so in page order) and presents them; `WorkDetailScreen` and `PageScreen` carry it. An image outside a gallery opens on its own. The feed post builds its items itself, pictures only — videos never open it.
- **UIKit owns the gestures** (`LightboxStage`, `LightboxPage`): a paging scroll view of zoomable pages plus one dismiss pan. A vertical drag on a picture at rest closes it (follows the finger, shrinks, fades the backdrop); zoomed in, the drag pans instead.
- **No opening mid-navigation.** `open` is ignored while the thumbnail's screen is still being pushed or popped (its controller has a `transitionCoordinator`): a second tap on a feed grid tile lands on the post zooming in, and a tap on the next tile can land on the one zooming out.
- **The flight is the stage's own**, on iOS 17 and 18 alike: the cover is presented without animation over a clear background, and the image flies out of the thumbnail and back into whichever one it was paged to (`lightboxSource`, which also hides that thumbnail while open). Reduce Motion fades instead. The system zoom transition is not used here: its interactive dismissal cannot be switched off while zoomed and fights the pan. The chrome stays hidden from the first frame of a close until the next open: the cover outlives `isPresented = false` by a frame, and a chrome shown again in it flashes its counter.

## Testing

Tests live next to the code they cover, in `httpjpg-kit/Tests/`. The package
declares no macOS slice, so `swift test` cannot run them on a Mac host — use
`xcodebuild test -scheme httpjpg-kit-Package -destination 'platform=iOS Simulator,…'`.

The decoding tests are the valuable ones: Storyblok is loose about field shapes
(numbers arriving as strings, cleared fields as `""`), and every tolerance in
`PortfolioBlok.swift` exists because a real payload broke without it. Add a
test when you add a tolerance.

The watch and TV apps are not built by the package tests. The iOS app embeds
the watch app, so `xcodebuild build -scheme httpjpg` compiles it for watchOS;
the TV app stands alone and CI builds it with `-scheme httpjpg-tv`, the Mac
app with `-scheme httpjpg-mac`.

## Mac

`MacRootView` is a three-column `NavigationSplitView`: the lists in the
sidebar (Projects · Websites · Feed, with the tab bar's glyphs), the chosen
list in the middle (works by year and numbered like the iPhone's index,
searchable; the feed pages in as its end comes into view), the work or post on
the right as a reading page. Clips play on the website: the reader links out.
The menu bar (`MacCommands`) reaches the frontmost window's `MacAppModel`
through a focused scene value, so each window keeps its own selection: ⌘1–3
for the lists, ⌘[ / ⌘] to step, ⇧⌘S to shuffle, ⇧⌘O for the page on the web,
⌘R to reload. The app is sandboxed with outgoing network only.

## When in Doubt

1. Open a neighbouring file in the same target and copy the shape.
2. Prefer fewer abstractions; three similar lines beat a half-baked helper.
3. Keep changes scoped — don't refactor and add features in one commit.
4. Read the code before reporting something as broken; some of what looks
   missing is a deliberate omission.
