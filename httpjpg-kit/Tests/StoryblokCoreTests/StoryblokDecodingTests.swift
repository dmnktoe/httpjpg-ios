import StoryblokClient
import Tokens
import XCTest

@testable import StoryblokCore

final class StoryblokDecodingTests: XCTestCase {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try ContentClient.decoder().decode(T.self, from: Data(json.utf8))
    }

    func testClearedAssetDecodesInsteadOfThrowing() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"id":null,"alt":null,"name":"","focus":null,"title":null,
         "filename":null,"copyright":null,"fieldtype":"asset"}
        """)
        XCTAssertTrue(asset.isEmpty)
        XCTAssertNil(asset.filename)
    }

    func testAssetAccessibilityTextFallsThroughFields() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://a.storyblok.com/f/1/x/p.jpg","alt":"","title":"A title"}
        """)
        XCTAssertEqual(asset.accessibilityText(fallback: "fallback"), "A title")
    }

    func testFirstImageFilenameSkipsVideos() throws {
        let assets = try decode([StoryblokAsset].self, """
        [{"filename":"https://a.storyblok.com/f/1/x/clip.mp4","content_type":"video/mp4"},
         {"filename":"https://a.storyblok.com/f/1/x/photo.jpg"}]
        """)
        XCTAssertEqual(assets.firstImageFilename, "https://a.storyblok.com/f/1/x/photo.jpg")
        XCTAssertEqual(assets.images.count, 1)
    }

    func testStoryLinkResolvesAgainstSiteOrigin() throws {
        let link = try decode(StoryblokLink.self, """
        {"id":"abc","url":"","linktype":"story","fieldtype":"multilink","cached_url":"work/atlas"}
        """)
        XCTAssertEqual(link.href, "/work/atlas")
        XCTAssertEqual(
            link.resolvedURL(siteOrigin: URL(string: "https://www.httpjpg.com")!)?.absoluteString,
            "https://www.httpjpg.com/work/atlas"
        )
    }

    func testEmailLinkBecomesMailto() throws {
        let link = try decode(StoryblokLink.self, """
        {"linktype":"email","email":"hi@httpjpg.com","fieldtype":"multilink"}
        """)
        XCTAssertEqual(link.href, "mailto:hi@httpjpg.com")
        XCTAssertTrue(link.isExternal)
    }

    func testAbsoluteUrlLinkIsExternal() throws {
        let link = try decode(StoryblokLink.self, """
        {"linktype":"url","url":"https://outlet.delivery/store","fieldtype":"multilink"}
        """)
        XCTAssertTrue(link.isExternal)
    }

    func testStoryLinkIsNotExternal() throws {
        let link = try decode(StoryblokLink.self, """
        {"id":"abc","url":"","linktype":"story","fieldtype":"multilink","cached_url":"work/atlas"}
        """)
        XCTAssertFalse(link.isExternal)
    }

    func testClearedLinkIsEmpty() throws {
        let link = try decode(StoryblokLink.self, """
        {"id":"","url":"","linktype":"story","fieldtype":"multilink","cached_url":""}
        """)
        XCTAssertTrue(link.isEmpty)
    }

    func testHeadlineBlokReadsNumericOptionAsString() throws {
        let blok = try decode(PortfolioBlok.self, """
        {"_uid":"u1","component":"headline","text":"Hello","level":"1","align":"center","mt":"8"}
        """)
        guard case .headline(let headline) = blok else {
            return XCTFail("expected a headline blok, got \(blok.component)")
        }
        XCTAssertEqual(headline.level, 1)
        XCTAssertEqual(headline.text, "Hello")
        XCTAssertEqual(headline.align, "center")
        XCTAssertEqual(headline.spacing.marginTop, 32)
        XCTAssertEqual(blok.id, "u1")
    }

    func testUnknownComponentFallsBackInsteadOfThrowing() throws {
        let blok = try decode(PortfolioBlok.self, """
        {"_uid":"u2","component":"music_player","spotify_url":"https://open.spotify.com/x"}
        """)
        XCTAssertEqual(blok.component, "music_player")
        XCTAssertEqual(blok.id, "u2")
    }

    func testNestedBloksDecodeRecursively() throws {
        let blok = try decode(PortfolioBlok.self, """
        {"_uid":"s1","component":"section","bgColor":"neutral.900","content":[
          {"_uid":"h1","component":"headline","text":"Nested","level":"2"},
          {"_uid":"d1","component":"divider","variant":"ascii","pattern":"~~~"}
        ]}
        """)
        guard case .section(let section) = blok else {
            return XCTFail("expected a section blok, got \(blok.component)")
        }
        XCTAssertEqual(section.content.count, 2)
        XCTAssertEqual(section.backgroundColor, "neutral.900")
        XCTAssertEqual(section.content.map(\.component), ["headline", "divider"])
    }

    func testDividerKeepsItsOwnSpacingFieldSeparateFromTheMatrix() throws {
        let blok = try decode(DividerBlok.self, """
        {"_uid":"d1","component":"divider","variant":"dashed","spacing":"6","mt":"4"}
        """)
        XCTAssertEqual(blok.gap, "6")
        XCTAssertEqual(blok.spacing.marginTop, 16)
        XCTAssertEqual(blok.thickness, 1)
    }

    func testDividerDecodesThicknessFromCSSLength() throws {
        let blok = try decode(DividerBlok.self, """
        {"_uid":"d2","component":"divider","thickness":"4px"}
        """)
        XCTAssertEqual(blok.thickness, 4)
    }

    func testSpacingDecodesFromNumbersAsWellAsStrings() throws {
        let blok = try decode(ImageBlok.self, """
        {"_uid":"i1","component":"image","mt":8,"mb":"12","pt":4,"pb":"0",
         "image":{"filename":"https://a.storyblok.com/f/1/1200x800/x/p.jpg"}}
        """)
        XCTAssertEqual(blok.spacing.marginTop, 32)
        XCTAssertEqual(blok.spacing.marginBottom, 48)
        XCTAssertEqual(blok.spacing.paddingTop, 16)
        XCTAssertEqual(blok.spacing.paddingBottom, 0)
    }

    func testWorkListKeepsRelationUUIDsForTheSecondFetch() throws {
        let blok = try decode(WorkListBlok.self, """
        {"_uid":"w1","component":"work_list","work":["uuid-a","uuid-b"],
         "variant":"compact","showDividers":true,"dividerVariant":"ascii"}
        """)
        XCTAssertEqual(blok.workUUIDs, ["uuid-a", "uuid-b"])
        XCTAssertTrue(blok.work.isEmpty)
        XCTAssertTrue(blok.showsDividers)
        XCTAssertEqual(blok.dividerVariant, "ascii")
        XCTAssertEqual(blok.gap, Spacing.s6)
        XCTAssertEqual(blok.dividerSpacing, Spacing.s4)
        XCTAssertTrue(blok.isStacked)
        XCTAssertEqual(blok.columnCount(viewportWidth: 390), 1)
    }

    func testWorkListDecodesGapColumnsAndDividerChrome() throws {
        let blok = try decode(WorkListBlok.self, """
        {"_uid":"w2","component":"work_list","work":[],
         "gap":"3","columns":"1","columnsMd":"2","columnsLg":"3",
         "showDividers":true,"dividerVariant":"dashed",
         "dividerColor":"neutral.400","dividerSpacing":"2"}
        """)
        XCTAssertEqual(blok.gap, Spacing.s3)
        XCTAssertEqual(blok.columns, 1)
        XCTAssertEqual(blok.columnsMd, 2)
        XCTAssertEqual(blok.columnsLg, 3)
        XCTAssertFalse(blok.isStacked)
        XCTAssertEqual(blok.columnCount(viewportWidth: 390), 1)
        XCTAssertEqual(blok.columnCount(viewportWidth: 800), 2)
        XCTAssertEqual(blok.columnCount(viewportWidth: 1200), 3)
        XCTAssertEqual(blok.dividerColor, "neutral.400")
        XCTAssertEqual(blok.dividerSpacing, Spacing.s2)
    }

    func testSlideshowDecodesPresentationFieldsOnly() throws {
        let blok = try decode(SlideshowBlok.self, """
        {"_uid":"s1","component":"slideshow","aspectRatio":"4/3","showCounter":true,
         "effect":"fade","autoplayDelay":"5000","speed":200,"showNavigation":"false",
         "overlay":"stars","overlayInset":"4",
         "images":[{"filename":"https://a.storyblok.com/f/1/1200x900/x/a.jpg"},
                   {"filename":"https://a.storyblok.com/f/1/1200x900/x/b.jpg"}]}
        """)
        XCTAssertEqual(blok.images.count, 2)
        XCTAssertTrue(blok.showsCounter)
        XCTAssertEqual(blok.aspectRatio ?? 0, 4.0 / 3.0, accuracy: 0.001)
        XCTAssertEqual(blok.effect, "fade")
        XCTAssertEqual(blok.autoplayDelay, 5, accuracy: 0.001)
        XCTAssertEqual(blok.transitionSpeed, 0.2, accuracy: 0.001)
        XCTAssertFalse(blok.showsNavigation)
        XCTAssertEqual(blok.overlay, "stars")
        XCTAssertEqual(blok.overlayInset, 4, accuracy: 0.001)
    }

    func testMusicPlayerMp3BecomesAPlayableTrack() throws {
        let blok = try decode(MusicPlayerBlok.self, """
        {"_uid":"mp1","component":"music_player","source":"mp3",
         "src":"https://example.com/final-pak.mp3?raw=1",
         "title":"te3k23 final pak","artist":"te3shay",
         "artwork":"https://example.com/artwork.jpg",
         "headerText":"outlet delivery store-exclusive","footerText":"FINAL PAK"}
        """)
        let track = try XCTUnwrap(blok.track)
        XCTAssertEqual(track.title, "te3k23 final pak")
        XCTAssertEqual(track.artist, "te3shay")
        XCTAssertEqual(track.streamURL.host, "example.com")
        XCTAssertNotNil(track.artworkURL)
        XCTAssertEqual(blok.headerText, "outlet delivery store-exclusive")
        XCTAssertTrue(blok.showsInfo)
        XCTAssertTrue(blok.showsArtwork)
    }

    func testMusicPlayerSpotifyHasNoTrack() throws {
        let blok = try decode(MusicPlayerBlok.self, """
        {"_uid":"mp2","component":"music_player","source":"spotify",
         "src":"https://open.spotify.com/track/abc"}
        """)
        XCTAssertNil(blok.track)
        XCTAssertEqual(blok.externalURL?.host, "open.spotify.com")
        XCTAssertEqual(blok.decoration, Ascii.dividerMusic)
    }

    func testImageWidthOptionParsesToAFraction() throws {
        let scaled = try decode(ImageBlok.self, """
        {"_uid":"i2","component":"image","width":"5%",
         "image":{"filename":"https://a.storyblok.com/f/1/512x512/x/logo.png"}}
        """)
        XCTAssertEqual(scaled.widthFraction(viewportWidth: 393) ?? 0, 0.05, accuracy: 0.0001)

        let full = try decode(ImageBlok.self, """
        {"_uid":"i3","component":"image","width":"100%",
         "image":{"filename":"https://a.storyblok.com/f/1/512x512/x/logo.png"}}
        """)
        XCTAssertNil(full.widthFraction(viewportWidth: 393))

        let unset = try decode(ImageBlok.self, """
        {"_uid":"i4","component":"image","width":"",
         "image":{"filename":"https://a.storyblok.com/f/1/512x512/x/logo.png"}}
        """)
        XCTAssertNil(unset.widthFraction(viewportWidth: 393))

        let tablet = try decode(ImageBlok.self, """
        {"_uid":"i5","component":"image","width":"100%","widthMd":"50%",
         "image":{"filename":"https://a.storyblok.com/f/1/512x512/x/logo.png"}}
        """)
        XCTAssertEqual(tablet.widthFraction(viewportWidth: 800), 0.5)
        XCTAssertNil(tablet.widthFraction(viewportWidth: 393))
    }

    func testImageHonoursLightboxParallaxAndBlurToggles() throws {
        let blok = try decode(ImageBlok.self, """
        {"_uid":"i6","component":"image","lightbox":true,"blurOnLoad":false,"parallax":"0.2",
         "overlay":"tape","image":{"filename":"https://a.storyblok.com/f/1/512x512/x/logo.png"}}
        """)
        XCTAssertTrue(blok.opensLightbox)
        XCTAssertFalse(blok.blurOnLoad)
        XCTAssertEqual(blok.parallax, 0.2, accuracy: 0.001)
        XCTAssertEqual(blok.overlay, "tape")
    }

    func testVideoLightboxToggleDecodes() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v5","component":"video","source":"native","lightbox":true,
         "video":{"filename":"https://a.storyblok.com/f/1/1920x200/x/banner.mp4"}}
        """)
        XCTAssertTrue(blok.opensLightbox)
        XCTAssertEqual(
            try XCTUnwrap(ImageService.aspectRatio(of: blok.asset?.filename)),
            1920.0 / 200.0,
            accuracy: 0.001
        )
    }

    func testNativeCdnVideoKeepsPosterDimensionsWhenAspectRatioIsEmpty() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v6","component":"video","source":"native","aspectRatio":"",
         "video":{"filename":"https://cdn.httpjpg.com/blence-network/clip.mp4",
                  "is_external_url":true},
         "poster":{"filename":"https://a.storyblok.com/f/281211/3388x1672/x/cover.png"}}
        """)
        XCTAssertNil(blok.aspectRatio)
        XCTAssertNil(blok.asset?.mediaAspectRatio)
        XCTAssertNil(ImageService.aspectRatio(of: blok.asset?.filename))
        XCTAssertEqual(
            try XCTUnwrap(ImageService.aspectRatio(of: blok.poster?.filename)),
            3388.0 / 1672.0,
            accuracy: 0.001
        )
    }

    func testAssetDimensionsDecodeAndDriveMediaAspectRatio() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://cdn.httpjpg.com/clip.mp4","is_external_url":true,
         "width":"1920","height":200}
        """)
        XCTAssertEqual(asset.width, 1920)
        XCTAssertEqual(asset.height, 200)
        XCTAssertEqual(try XCTUnwrap(asset.mediaAspectRatio), 1920.0 / 200.0, accuracy: 0.001)
        XCTAssertNil(ImageService.aspectRatio(of: asset.filename))
    }

    func testAssetDimensionsRejectZeroAndJunk() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://cdn.httpjpg.com/clip.mp4","width":0,"height":"abc"}
        """)
        XCTAssertNil(asset.width)
        XCTAssertNil(asset.height)
        XCTAssertNil(asset.mediaAspectRatio)
    }

    func testExternalDropboxClipIsDetectedAsVideo() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://www.dropbox.com/scl/fi/x/logo-loop.mp4?rlkey=abc&raw=1",
         "is_external_url":true}
        """)
        XCTAssertTrue(asset.isVideo)
    }

    func testSlideshowKeepsVideoAssetsAsSlides() throws {
        let blok = try decode(SlideshowBlok.self, """
        {"_uid":"s4","component":"slideshow","images":[
          {"filename":"https://a.storyblok.com/f/1/x/clip.mp4","content_type":"video/mp4"},
          {"filename":"https://a.storyblok.com/f/1/1200x900/x/still.jpg"},
          {"id":null,"filename":null,"fieldtype":"asset"}]}
        """)
        XCTAssertEqual(blok.images.count, 2, "the cleared asset goes, the clip stays")
        XCTAssertTrue(blok.images[0].isVideo)
    }

    func testVideoBlokReadsTheUploadedFileFromTheCmsFieldName() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v1","component":"video","source":"native","videoUrl":"","aspectRatio":"4/3",
         "video":{"filename":"https://a.storyblok.com/f/1/x/clip.mp4",
                  "content_type":"video/mp4","copyright":"© dmnktoe"},
         "poster":{"filename":"https://a.storyblok.com/f/1/1200x900/x/still.jpg"},
         "controls":"false","autoPlay":"true","loop":true,"muted":"1"}
        """)
        XCTAssertEqual(blok.nativeURL?.absoluteString, "https://a.storyblok.com/f/1/x/clip.mp4")
        XCTAssertNil(blok.embedURL)
        XCTAssertEqual(blok.copyright, "© dmnktoe")
        XCTAssertNotNil(blok.poster)
        XCTAssertFalse(blok.showsControls)
        XCTAssertTrue(blok.autoPlays)
        XCTAssertTrue(blok.loops)
        XCTAssertTrue(blok.isMuted)
        XCTAssertEqual(blok.aspectRatio ?? 0, 4.0 / 3.0, accuracy: 0.0001)
    }

    func testVideoControlsStayOnWhenThePlaybackTabWasNeverTouched() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v2","component":"video",
         "video":{"filename":"https://a.storyblok.com/f/1/x/clip.mp4"}}
        """)
        XCTAssertEqual(blok.source, "native")
        XCTAssertTrue(blok.showsControls)
        XCTAssertFalse(blok.autoPlays)
        XCTAssertFalse(blok.loops)
        XCTAssertFalse(blok.isMuted)
    }

    func testEmbedVideoIgnoresAStaleUploadedFile() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v3","component":"video","source":"youtube",
         "videoUrl":"https://youtu.be/dQw4w9WgXcQ",
         "video":{"filename":"https://a.storyblok.com/f/1/x/stale.mp4"}}
        """)
        XCTAssertNil(blok.nativeURL)
        XCTAssertEqual(blok.embedURL?.absoluteString, "https://youtu.be/dQw4w9WgXcQ")
    }

    func testNativeVideoFallsBackToTheUrlFieldWithoutAnUpload() throws {
        let blok = try decode(VideoBlok.self, """
        {"_uid":"v4","component":"video","source":"native",
         "videoUrl":"https://cdn.example.com/clip.mp4",
         "video":{"id":null,"filename":null,"fieldtype":"asset"}}
        """)
        XCTAssertEqual(blok.nativeURL?.absoluteString, "https://cdn.example.com/clip.mp4")
    }

    func testWorkBlokDecodesEveryField() throws {
        let blok = try decode(WorkBlok.self, """
        {"_uid":"w1","component":"work","title":"Atlas","date":"2024-06-15 00:00",
         "date_end":"","external_only":false,"isDark":true,"accentColor":"#3B82F6",
         "images":[{"filename":"https://a.storyblok.com/f/1/x/a.jpg","alt":"A"}],
         "description":{"type":"doc","content":[
           {"type":"paragraph","content":[{"type":"text","text":"Hello"}]}]},
         "body":[]}
        """)
        XCTAssertEqual(blok.title, "Atlas")
        XCTAssertTrue(blok.isDark)
        XCTAssertEqual(blok.accentColor, "#3B82F6")
        XCTAssertFalse(blok.isExternalOnly)
        XCTAssertNil(blok.dateEnd)
        XCTAssertEqual(blok.images.count, 1)
        XCTAssertEqual(extractPlainText(blok.details), "Hello")
        XCTAssertEqual(blok.tags, [])
    }

    func testWorkBlokReadsTheTopicTagVocabulary() throws {
        let blok = try decode(WorkBlok.self, """
        {"_uid":"w1","component":"work","title":"Atlas","tags":["swift","ios"]}
        """)
        XCTAssertEqual(blok.tags, ["swift", "ios"])
    }

    func testMalformedNodesDoNotDiscardTheDocument() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"paragraph","content":[{"type":"text","text":"First"}]},
          {"type":"heading"},
          {"type":"emoji"},
          {"type":"time_machine","content":[]},
          {"type":"paragraph","content":[{"type":"text","text":"Last"}]}
        ]}
        """)
        XCTAssertTrue(extractPlainText(document).hasPrefix("First"))
        XCTAssertTrue(extractPlainText(document).hasSuffix("Last"))
        XCTAssertEqual(document.children.count, 5)
    }

    func testDecodesTheNodeTypesTheSiteActuallyUses() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"paragraph","attrs":{"textAlign":"center"},"content":[
            {"type":"text","text":"plain "},
            {"type":"text","text":"bold","marks":[{"type":"bold"}]},
            {"type":"hard_break"},
            {"type":"text","text":"link","marks":[
              {"type":"link","attrs":{"href":"https://example.com","linktype":"url"}}]}]},
          {"type":"horizontal_rule"},
          {"type":"ordered_list","content":[
            {"type":"list_item","content":[
              {"type":"paragraph","content":[{"type":"text","text":"one"}]}]}]}
        ]}
        """)

        guard case .document(let children) = document, children.count == 3 else {
            return XCTFail("expected a three-node document")
        }
        guard case .paragraph(let alignment, let inline) = children[0] else {
            return XCTFail("expected a paragraph")
        }
        XCTAssertEqual(alignment, .center)
        XCTAssertEqual(inline.count, 4)

        guard case .text(_, let marks) = inline[1] else {
            return XCTFail("expected a marked text run")
        }
        XCTAssertEqual(marks.first?.kind, .bold)

        guard case .text(_, let linkMarks) = inline[3] else {
            return XCTFail("expected a linked text run")
        }
        XCTAssertEqual(linkMarks.first?.href, "https://example.com")

        guard case .horizontalRule = children[1] else {
            return XCTFail("expected a rule")
        }
        guard case .orderedList(let items) = children[2], items.count == 1 else {
            return XCTFail("expected a one-item ordered list")
        }
    }

    func testClearedCaptionDecodesButHasNoContent() throws {
        let cleared = try decode(RichTextNode.self, #"{"type":"doc","content":[{"type":"paragraph"}]}"#)
        XCTAssertFalse(cleared.hasContent)

        let blank = try decode(RichTextNode.self, """
        {"type":"doc","content":[{"type":"paragraph","content":[{"type":"text","text":"  "}]}]}
        """)
        XCTAssertFalse(blank.hasContent)

        let written = try decode(RichTextNode.self, """
        {"type":"doc","content":[{"type":"paragraph","content":[{"type":"text","text":"Foto: Lucas Melzer"}]}]}
        """)
        XCTAssertTrue(written.hasContent)

        let rule = try decode(RichTextNode.self, #"{"type":"doc","content":[{"type":"horizontal_rule"}]}"#)
        XCTAssertTrue(rule.hasContent)
    }

    func testRichTextDecodesTableNodes() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"table","content":[
            {"type":"tableRow","content":[
              {"type":"tableHeader","attrs":{"colspan":1,"rowspan":1,"colwidth":null},"content":[
                {"type":"paragraph","content":[{"type":"text","text":"Title"}]}]},
              {"type":"tableCell","attrs":{"colspan":1,"rowspan":1,"colwidth":null,"backgroundColor":null},"content":[
                {"type":"paragraph","content":[{"type":"text","text":"BLENCE NETWORK"}]}]}]}]}
        ]}
        """)
        guard case .document(let children) = document, case .table(let rows) = children.first else {
            return XCTFail("expected a table")
        }
        guard case .tableRow(let cells) = rows.first, cells.count == 2 else {
            return XCTFail("expected a two-cell row")
        }
        guard case .tableCell(let isHeader, _) = cells[0], case .tableCell(let isPlain, _) = cells[1] else {
            return XCTFail("expected two cells")
        }
        XCTAssertTrue(isHeader)
        XCTAssertFalse(isPlain)
        XCTAssertTrue(document.hasContent, "a table full of text is content, not an empty field")
        XCTAssertEqual(extractPlainText(document), "Title BLENCE NETWORK")
    }

    func testHeadingLevelFallsBackWhenAttrsAreMissing() throws {
        let node = try decode(RichTextNode.self, #"{"type":"heading","content":[]}"#)
        guard case .heading(let level, _, _) = node else {
            return XCTFail("expected a heading")
        }
        XCTAssertEqual(level, 2, "an attrs-less heading reads as h2, not a decoding failure")
    }

    func testRichTextAppliesTextAlignOnParagraphsAndHeadings() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"paragraph","attrs":{"textAlign":"right"},"content":[
            {"type":"text","text":"flush right"}]},
          {"type":"heading","attrs":{"level":2,"textAlign":"center"},"content":[
            {"type":"text","text":"centred"}]},
          {"type":"paragraph","attrs":{"textAlign":"justify"},"content":[
            {"type":"text","text":"justified"}]}
        ]}
        """)
        guard case .document(let children) = document, children.count == 3 else {
            return XCTFail("expected three aligned blocks")
        }
        guard case .paragraph(let paragraphAlign, _) = children[0] else {
            return XCTFail("expected a right-aligned paragraph")
        }
        XCTAssertEqual(paragraphAlign, .right)
        guard case .heading(_, let headingAlign, _) = children[1] else {
            return XCTFail("expected a centred heading")
        }
        XCTAssertEqual(headingAlign, .center)
        guard case .paragraph(let justified, _) = children[2] else {
            return XCTFail("expected a justified paragraph")
        }
        XCTAssertEqual(justified, .justify)
    }

    func testRichTextIgnoresUnknownTextAlign() throws {
        let paragraph = try decode(RichTextNode.self, """
        {"type":"paragraph","attrs":{"textAlign":"start"},"content":[{"type":"text","text":"x"}]}
        """)
        guard case .paragraph(let paragraphAlign, _) = paragraph else {
            return XCTFail("expected a paragraph")
        }
        XCTAssertNil(paragraphAlign, "Storyblok's start is not a CMS align value")

        let heading = try decode(RichTextNode.self, """
        {"type":"heading","attrs":{"level":3,"textAlign":"start"},"content":[{"type":"text","text":"x"}]}
        """)
        guard case .heading(let level, let headingAlign, _) = heading else {
            return XCTFail("expected a heading")
        }
        XCTAssertEqual(level, 3)
        XCTAssertNil(headingAlign)
    }

    func testParagraphBlokReadsAlignIncludingJustify() throws {
        let blok = try decode(ParagraphBlok.self, """
        {"_uid":"p1","component":"paragraph","text":"Hello","align":"justify","size":"md"}
        """)
        XCTAssertEqual(blok.align, "justify")
        XCTAssertEqual(blok.size, "md")
    }

    func testConfigDecodesMenuAndFooter() throws {
        let config = try decode(SiteConfig.self, """
        {"header_menu":[
           {"_uid":"m1","component":"menu_link","label":"Websites","variant":"websites",
            "link":{"linktype":"url","url":"https://example.com","fieldtype":"multilink"}}],
         "footer_config":[
           {"_uid":"f1","component":"footer_config","copyright_text":"© httpjpg"}],
         "seo_title":"httpjpg"}
        """)
        XCTAssertEqual(config.headerMenu.count, 1)
        XCTAssertEqual(config.headerMenu.first?.variant, .websites)
        XCTAssertEqual(config.footer?.copyrightText, "© httpjpg")
        XCTAssertEqual(config.footer?.userbars ?? [], [])
        XCTAssertEqual(config.seoTitle, "httpjpg")
        XCTAssertNil(config.siteName)
        XCTAssertFalse(config.features.isRelatedWorkEnabled)
        XCTAssertFalse(config.features.isPrevNextWorkEnabled)
        XCTAssertFalse(config.features.isLastUpdatedBadgeEnabled)
        XCTAssertFalse(config.features.isRSSFeedEnabled)
        XCTAssertFalse(config.features.isWebVitalsBadgeEnabled)
        XCTAssertFalse(config.features.isBuildBadgeEnabled)
    }

    func testFooterConfigDecodesUserbars() throws {
        let config = try decode(SiteConfig.self, """
        {"footer_config":[{
           "_uid":"f1","component":"footer_config","copyright_text":"© httpjpg",
           "userbars":[
             {"_uid":"u1","component":"userbar",
              "image":{"filename":"https://cdn.example/bar.gif","alt":"from-asset"},
              "alt":"authored",
              "link":{"linktype":"url","url":"https://example.com/profile","fieldtype":"multilink"}},
             {"_uid":"u2","component":"userbar",
              "image":{"filename":"","alt":""},
              "alt":"skipped-empty"},
             {"_uid":"u3","component":"userbar",
              "image":{"filename":"https://cdn.example/plain.gif","alt":"asset-alt"}}
           ]
         }]}
        """)
        let bars = config.footer?.userbars ?? []
        XCTAssertEqual(bars.count, 3)

        XCTAssertEqual(bars[0].accessibilityText, "authored")
        XCTAssertEqual(bars[0].imageURL?.absoluteString, "https://cdn.example/bar.gif")
        XCTAssertEqual(bars[0].link?.href, "https://example.com/profile")

        XCTAssertNil(bars[1].imageURL)
        XCTAssertEqual(bars[1].accessibilityText, "skipped-empty")

        XCTAssertEqual(bars[2].accessibilityText, "asset-alt")
        XCTAssertNil(bars[2].link?.href)
    }

    func testUserbarFallsBackToDefaultAlt() throws {
        let bar = try decode(Userbar.self, """
        {"_uid":"u1","component":"userbar",
         "image":{"filename":"https://cdn.example/bar.gif","alt":""}}
        """)
        XCTAssertEqual(bar.accessibilityText, "userbar")
    }

    func testFeatureFlagsHonorTheCMSToggles() throws {
        let config = try decode(SiteConfig.self, """
        {"site_name":"㋡httpjpg.com",
         "related_work_enabled":false,"prev_next_work_enabled":"false",
         "last_updated_badge_enabled":false,"rss_feed_enabled":"0",
         "web_vitals_badge_enabled":true,"build_badge_enabled":"true"}
        """)
        XCTAssertEqual(config.siteName, "㋡httpjpg.com")
        XCTAssertFalse(config.features.isRelatedWorkEnabled)
        XCTAssertFalse(config.features.isPrevNextWorkEnabled)
        XCTAssertFalse(config.features.isLastUpdatedBadgeEnabled)
        XCTAssertFalse(config.features.isRSSFeedEnabled)
        XCTAssertTrue(config.features.isWebVitalsBadgeEnabled)
        XCTAssertTrue(config.features.isBuildBadgeEnabled)
    }

    func testClearedFeatureFlagsFallBackToTheirDefaults() throws {
        let config = try decode(SiteConfig.self, """
        {"related_work_enabled":"","prev_next_work_enabled":"",
         "web_vitals_badge_enabled":"","build_badge_enabled":""}
        """)
        XCTAssertFalse(config.features.isRelatedWorkEnabled)
        XCTAssertFalse(config.features.isPrevNextWorkEnabled)
        XCTAssertFalse(config.features.isWebVitalsBadgeEnabled)
        XCTAssertFalse(config.features.isBuildBadgeEnabled)
    }

    func testTheAuthorAvatarBecomesASquareRendition() throws {
        let config = try decode(SiteConfig.self, """
        {"author_name":"httpjpg",
         "author_avatar":{"filename":"https://a.storyblok.com/f/281211/800x800/abc123/me.jpg"}}
        """)
        XCTAssertEqual(config.authorName, "httpjpg")
        XCTAssertEqual(
            config.authorAvatarURL?.absoluteString.hasPrefix(
                "https://a.storyblok.com/f/281211/800x800/abc123/me.jpg/m/192x192/smart"
            ),
            true
        )
    }

    func testAClearedOrMovingAvatarIsNoAvatar() throws {
        let cleared = try decode(SiteConfig.self, #"{"author_avatar":{"filename":""}}"#)
        let moving = try decode(
            SiteConfig.self,
            #"{"author_avatar":{"filename":"https://a.storyblok.com/f/281211/x/abc123/me.mp4"}}"#
        )
        XCTAssertNil(cleared.authorAvatarURL)
        XCTAssertNil(moving.authorAvatarURL)
        XCTAssertNil(SiteConfig.fallback.authorAvatarURL)
    }

    func testFallbackConfigOffersBothVariants() {
        XCTAssertEqual(SiteConfig.fallback.headerMenu.map(\.variant), [.projects, .websites])
        XCTAssertFalse(SiteConfig.fallback.features.isRelatedWorkEnabled)
        XCTAssertFalse(SiteConfig.fallback.features.isPrevNextWorkEnabled)
        XCTAssertEqual(SiteConfig.fallback.defaultPageTitle, SiteConfig.fallbackName)
        XCTAssertEqual(SiteConfig.fallback.displayName, SiteConfig.fallbackName)
    }

    func testDefaultPageTitleComesFromTheSEOTabNotTheSiteName() throws {
        let config = try decode(
            SiteConfig.self,
            #"{"site_name":"㋡httpjpg.com","seo_title":"Domenik Toefflinger"}"#
        )
        XCTAssertEqual(config.displayName, "㋡httpjpg.com")
        XCTAssertEqual(config.defaultPageTitle, "Domenik Toefflinger")
    }

    func testDefaultPageTitleFallsBackToTheSiteName() throws {
        let config = try decode(SiteConfig.self, #"{"site_name":"㋡httpjpg.com"}"#)
        XCTAssertEqual(config.defaultPageTitle, "㋡httpjpg.com")
        XCTAssertEqual(config.displayName, "㋡httpjpg.com")
    }

    func testDisplayNameFallsBackThroughTheSEOTitle() throws {
        let config = try decode(SiteConfig.self, #"{"seo_title":"httpjpg"}"#)
        XCTAssertEqual(config.displayName, "httpjpg")
        XCTAssertEqual(config.defaultPageTitle, "httpjpg")
    }

    func testWidgetFlagsDefaultTheSameWayTheWebDoes() throws {
        let config = try decode(SiteConfig.self, #"{"seo_title":"httpjpg"}"#)
        XCTAssertTrue(config.widgets.isDiscordEnabled)
        XCTAssertTrue(config.widgets.isLetterboxdEnabled)
        XCTAssertFalse(config.widgets.isPsnTrophyEnabled)
        XCTAssertFalse(config.widgets.isDiscogsEnabled)
        XCTAssertFalse(config.widgets.isXEnabled)
        XCTAssertFalse(config.widgets.isSchalkeEnabled)
        XCTAssertFalse(config.widgets.isListenbrainzEnabled)
        XCTAssertFalse(config.widgets.isSpotifyStatusEnabled)
        XCTAssertFalse(config.widgets.isSteamEnabled)
        XCTAssertFalse(config.widgets.isYoutubeEnabled)
        XCTAssertFalse(config.widgets.isGithubEnabled)
        XCTAssertNil(config.widgets.reddit)
        XCTAssertFalse(config.widgets.isAskEnabled)
    }

    func testWidgetFlagsReadBothBooleansAndStrings() throws {
        let config = try decode(SiteConfig.self, """
        {"discord_enabled":false,"letterboxd_enabled":"false",
         "psn_trophy_enabled":true,"discogs_enabled":"1","x_enabled":"true",
         "schalke_enabled":"true","ask_enabled":"true",
         "listenbrainz_enabled":true,"spotify_status_enabled":"true",
         "steam_enabled":"true","youtube_enabled":"1","github_enabled":"false"}
        """)
        XCTAssertTrue(config.widgets.isListenbrainzEnabled)
        XCTAssertTrue(config.widgets.isSpotifyStatusEnabled)
        XCTAssertTrue(config.widgets.isSteamEnabled)
        XCTAssertTrue(config.widgets.isYoutubeEnabled)
        XCTAssertFalse(config.widgets.isGithubEnabled)
        XCTAssertFalse(config.widgets.isDiscordEnabled)
        XCTAssertFalse(config.widgets.isLetterboxdEnabled)
        XCTAssertTrue(config.widgets.isPsnTrophyEnabled)
        XCTAssertTrue(config.widgets.isDiscogsEnabled)
        XCTAssertTrue(config.widgets.isXEnabled)
        XCTAssertTrue(config.widgets.isSchalkeEnabled)
        XCTAssertTrue(config.widgets.isAskEnabled)
    }

    func testRedditKarmaIsTypedIntoTheConfigStory() throws {
        let config = try decode(SiteConfig.self, #"{"reddit_enabled":true,"reddit_username":"dmnktoe","reddit_karma":"12345"}"#)
        let reddit = try XCTUnwrap(config.widgets.reddit)

        XCTAssertEqual(reddit.handle, "u/dmnktoe")
        XCTAssertEqual(reddit.compactKarma, "12.3K karma")
        XCTAssertEqual(reddit.url, "https://www.reddit.com/user/dmnktoe/")
    }

    func testRedditIsLeftOutWhenOffOrIncomplete() throws {
        let off = try decode(SiteConfig.self, #"{"reddit_enabled":false,"reddit_username":"dmnktoe","reddit_karma":1}"#)
        let noKarma = try decode(SiteConfig.self, #"{"reddit_enabled":"true","reddit_username":"dmnktoe","reddit_karma":""}"#)
        let badName = try decode(SiteConfig.self, #"{"reddit_enabled":true,"reddit_username":"u/dmnktoe","reddit_karma":1}"#)

        XCTAssertNil(off.widgets.reddit)
        XCTAssertNil(noKarma.widgets.reddit)
        XCTAssertNil(badName.widgets.reddit)
    }

    func testSchalkeStatusReadsTheResultAndTheStanding() throws {
        let status = try decode(SchalkeStatus.self, """
        {"fixture":{"home":"Hoffenheim","away":"S04","homeGoals":2,"awayGoals":"1","outcome":"loss"},
         "standing":{"position":17,"previousPosition":16,"trend":"down","points":6},
         "url":"https://schalke04.de"}
        """)
        XCTAssertEqual(status.fixture?.score, "Hoffenheim 2:1 S04")
        XCTAssertEqual(status.fixture?.outcome, .loss)
        XCTAssertEqual(status.standing?.position, 17)
        XCTAssertEqual(status.standing?.previousPosition, 16)
        XCTAssertEqual(status.standing?.trend, .down)
        XCTAssertFalse(status.isEmpty)
    }

    func testFooterSourcesCarryTheSitesPixelArt() throws {
        let presence = try decode(DiscordPresence.self, """
        {"status":"online","activity":"Xcode","activityDetails":{"icon":"data:image/png;base64,aWNvbg=="}}
        """)
        let film = try decode(LetterboxdFilm.self, #"{"title":"Babystar","poster":"data:image/png;base64,cG9zdGVy"}"#)
        let trophy = try decode(PsnTrophy.self, #"{"name":"Pathfinder","type":"bronze","image":"data:image/png;base64,dA=="}"#)
        let record = try decode(DiscogsRelease.self, #"{"title":"All I Want","thumb":"data:image/png;base64,dGh1bWI="}"#)
        let profile = try decode(XProfile.self, #"{"username":"dmnktoe","avatar":"data:image/png;base64,YXZhdGFy"}"#)

        XCTAssertEqual(presence.activityIcon, Data("icon".utf8))
        XCTAssertEqual(film.poster, Data("poster".utf8))
        XCTAssertEqual(trophy.image, Data("t".utf8))
        XCTAssertEqual(record.thumb, Data("thumb".utf8))
        XCTAssertEqual(profile.avatar, Data("avatar".utf8))
    }

    func testAnImageAddressFromAnOlderDeployIsLeftOutRatherThanFetched() throws {
        let film = try decode(LetterboxdFilm.self, #"{"title":"Babystar","poster":"https://a.ltrbxd.com/poster.jpg"}"#)
        let profile = try decode(XProfile.self, #"{"username":"dmnktoe","avatar":"https://pbs.twimg.test/a.jpg"}"#)

        XCTAssertNil(film.poster)
        XCTAssertNil(profile.avatar)
        XCTAssertNil(PixelImage.data(fromDataURI: "data:text/plain;base64,aGk="))
        XCTAssertNil(PixelImage.data(fromDataURI: nil))
    }

    func testListenbrainzListensReadTheLatestTrackAndTheTotal() throws {
        let listens = try decode(ListenbrainzListens.self, """
        {"tracks":[{"title":"Angel","artist":"Massive Attack","url":"https://musicbrainz.org/recording/x","image":"data:image/png;base64,Y292ZXI=",
                    "nowPlaying":true,"listenedAt":null},
                   {"title":"Teardrop","artist":"Massive Attack","listenedAt":"2026-11-24T16:00:00.000Z"}],
         "total":"48213"}
        """)
        let latest = try XCTUnwrap(listens.latest)

        XCTAssertEqual(latest.title, "Angel")
        XCTAssertTrue(latest.isNowPlaying)
        XCTAssertEqual(latest.image, Data("cover".utf8))
        XCTAssertNil(latest.listenedAt)
        XCTAssertEqual(listens.tracks[1].listenedAt, Date(timeIntervalSince1970: 1_795_536_000))
        XCTAssertEqual(listens.compactTotal, "48.2K")
    }

    func testListenbrainzCountsShowThePlaysThenTheTotal() throws {
        let listens = try decode(ListenbrainzListens.self, """
        {"tracks":[{"title":"Teardrop","artist":"Massive Attack"}],"total":48213,"playCount":"12"}
        """)

        XCTAssertEqual(listens.playCount, 12)
        XCTAssertEqual(listens.counts, "×12 · 48.2K")
    }

    func testListenbrainzCountsTheTotalAloneWithoutStats() throws {
        let listens = try decode(ListenbrainzListens.self, #"{"tracks":[{"title":"a","artist":"b"}],"total":42,"playCount":null}"#)

        XCTAssertEqual(listens.counts, "42")
    }

    func testListenbrainzDropsTracksWithoutTitleOrArtistAndToleratesNoTotal() throws {
        let listens = try decode(ListenbrainzListens.self, #"{"tracks":[{"title":"","artist":"x"},{"title":"y"}],"total":null}"#)
        XCTAssertNil(listens.latest)
        XCTAssertNil(listens.compactTotal)
        XCTAssertNil(listens.counts)
    }

    func testSpotifyStatusReadsTheTrackThatIsOn() throws {
        let status = try decode(SpotifyStatus.self, """
        {"track":{"title":"Angel","artist":"Massive Attack","url":"https://open.spotify.com/track/x",
                  "image":"data:image/png;base64,Y292ZXI=","isPlaying":true}}
        """)
        let track = try XCTUnwrap(status.track)

        XCTAssertEqual(track.title, "Angel")
        XCTAssertEqual(track.artist, "Massive Attack")
        XCTAssertEqual(track.url, "https://open.spotify.com/track/x")
        XCTAssertEqual(track.image, Data("cover".utf8))
        XCTAssertTrue(track.isPlaying)
        XCTAssertEqual(track.detail, "Massive Attack ▶")
    }

    func testSpotifyStatusMarksAPausedTrack() throws {
        let status = try decode(SpotifyStatus.self, #"{"track":{"title":"Angel","artist":"Massive Attack","image":null,"url":null,"isPlaying":false}}"#)
        let track = try XCTUnwrap(status.track)

        XCTAssertFalse(track.isPlaying)
        XCTAssertNil(track.image)
        XCTAssertNil(track.url)
        XCTAssertEqual(track.detail, "Massive Attack · paused")
    }

    func testSpotifyStatusIsEmptyWhenNothingIsOnOrTheTrackIsIncomplete() throws {
        XCTAssertNil(try decode(SpotifyStatus.self, #"{"track":null}"#).track)
        XCTAssertNil(try decode(SpotifyStatus.self, #"{}"#).track)
        XCTAssertNil(try decode(SpotifyStatus.self, #"{"track":{"title":"Angel","artist":""}}"#).track)
    }

    func testSteamLeadsWithTheGameRunningNow() throws {
        let status = try decode(SteamStatus.self, """
        {"profile":{"name":"dmnktoe","inGame":{"appId":1245620,"name":"ELDEN RING"}},
         "games":[{"appId":10,"name":"Counter-Strike","minutesTwoWeeks":45},
                  {"appId":"1245620","name":"ELDEN RING","minutesTwoWeeks":845,"icon":"data:image/png;base64,aWNvbg=="}]}
        """)
        let game = try XCTUnwrap(status.featured)

        XCTAssertEqual(game.name, "ELDEN RING")
        XCTAssertTrue(status.isPlaying)
        XCTAssertEqual(game.recentPlaytime, "14h / 2w")
        XCTAssertEqual(game.icon, Data("icon".utf8))
        XCTAssertEqual(status.games[0].recentPlaytime, "45m / 2w")
    }

    func testSteamFallsBackToTheMostPlayedGameAndBuildsOneForAnUnlistedRun() throws {
        let idle = try decode(SteamStatus.self, #"{"profile":{"inGame":null},"games":[{"appId":10,"name":"Counter-Strike"}]}"#)
        let unlisted = try decode(SteamStatus.self, #"{"profile":{"inGame":{"appId":400,"name":"Portal"}},"games":[]}"#)
        let empty = try decode(SteamStatus.self, #"{"profile":{},"games":[]}"#)

        XCTAssertEqual(idle.featured?.name, "Counter-Strike")
        XCTAssertFalse(idle.isPlaying)
        XCTAssertNil(idle.featured?.recentPlaytime)
        XCTAssertEqual(unlisted.featured?.name, "Portal")
        XCTAssertEqual(unlisted.featured?.url, "https://store.steampowered.com/app/400/")
        XCTAssertTrue(unlisted.isPlaying)
        XCTAssertNil(empty.featured)
    }

    func testSteamLineShowsWhateverIsMostCurrent() throws {
        let playing = try decode(SteamStatus.self, """
        {"profile":{"name":"yl33lyxx","inGame":{"appId":10,"name":"Counter-Strike"}},
         "games":[{"appId":10,"name":"Counter-Strike","minutesTwoWeeks":845}]}
        """)
        let recent = try decode(SteamStatus.self, #"{"profile":{},"games":[{"appId":10,"name":"CS","minutesTwoWeeks":45}]}"#)
        let lifetime = try decode(SteamStatus.self, #"{"profile":{},"games":[{"appId":10,"name":"CS","minutesTotal":"18720"}]}"#)
        let profile = try decode(SteamStatus.self, """
        {"profile":{"name":"yl33lyxx","isOnline":true,"avatar":"data:image/png;base64,YXZhdGFy"},"games":[]}
        """)
        let nothing = try decode(SteamStatus.self, #"{"profile":{},"games":[]}"#)

        XCTAssertEqual(playing.line?.kind, .playing)
        XCTAssertEqual(playing.line?.detail, "14h / 2w")
        XCTAssertEqual(recent.line?.kind, .recent)
        XCTAssertEqual(recent.line?.detail, "45m / 2w")
        XCTAssertEqual(lifetime.line?.kind, .lifetime)
        XCTAssertEqual(lifetime.line?.detail, "312h total")
        XCTAssertEqual(profile.line?.kind, .profile)
        XCTAssertEqual(profile.line?.detail, "online")
        XCTAssertEqual(profile.avatar, Data("avatar".utf8))
        XCTAssertNil(nothing.line)
    }

    func testSteamGamesAndPostsCarryWhenTheyHappened() throws {
        let steam = try decode(SteamStatus.self, """
        {"profile":{},"games":[{"appId":400,"name":"Portal","lastPlayedAt":"2020-09-13T12:26:40.000Z"}]}
        """)
        let post = try decode(XPost.self, #"{"text":"shipping","createdAt":"2026-11-20T10:00:00Z"}"#)

        XCTAssertEqual(steam.featured?.lastPlayedAt, Date(timeIntervalSince1970: 1_600_000_000))
        XCTAssertEqual(post.createdAt, StoryblokDate.parse("2026-11-20T10:00:00Z"))
    }

    func testYoutubeReadsTheChannelAndTheLatestUpload() throws {
        let status = try decode(YoutubeStatus.self, """
        {"channel":{"id":"UC","title":"httpjpg","avatar":"data:image/png;base64,YXZhdGFy","url":"https://www.youtube.com/@httpjpg",
                    "subscriberCount":1230},
         "videos":[{"id":"v","title":"Studio tour","url":"https://www.youtube.com/watch?v=v","publishedAt":"2026-11-20T10:00:00Z"}]}
        """)

        XCTAssertEqual(status.channel.compactSubscriberCount, "1.2K")
        XCTAssertEqual(status.channel.avatar, Data("avatar".utf8))
        XCTAssertEqual(status.latestVideo?.title, "Studio tour")
        XCTAssertEqual(status.latestVideo?.publishedAt, StoryblokDate.parse("2026-11-20T10:00:00Z"))
    }

    func testYoutubeToleratesAHiddenCountAndNoUploads() throws {
        let status = try decode(YoutubeStatus.self, #"{"channel":{"title":"httpjpg","subscriberCount":null},"videos":[]}"#)
        XCTAssertNil(status.channel.compactSubscriberCount)
        XCTAssertNil(status.latestVideo)
    }

    func testGithubReadsTheLatestActivityAndTheAvatar() throws {
        let status = try decode(GithubStatus.self, """
        {"profile":{"login":"dmnktoe","avatar":"data:image/png;base64,YXZhdGFy"},
         "activity":[{"kind":"push","verb":"pushed to","repo":"dmnktoe/httpjpg","detail":"main",
                      "url":"https://github.com/dmnktoe/httpjpg/commit/abc","createdAt":"2026-11-24T12:00:00Z"},
                     {"kind":"star","verb":"","repo":"x/y"}]}
        """)
        let latest = try XCTUnwrap(status.latest)

        XCTAssertEqual(status.avatar, Data("avatar".utf8))
        XCTAssertEqual(latest.verb, "pushed to")
        XCTAssertEqual(latest.repo, "dmnktoe/httpjpg")
        XCTAssertEqual(latest.detail, "main")
        XCTAssertEqual(status.activity.count, 1, "an entry without a verb is dropped")
    }

    func testFooterImagesToleratePresenceWithoutDetailsAndClearedFields() throws {
        let idle = try decode(DiscordPresence.self, #"{"status":"offline","activity":null,"activityDetails":null}"#)
        let clearedIcon = try decode(DiscordPresence.self, #"{"status":"online","activityDetails":{"icon":""}}"#)
        let film = try decode(LetterboxdFilm.self, #"{"title":"Babystar","poster":""}"#)

        XCTAssertNil(idle.activityIcon)
        XCTAssertNil(clearedIcon.activityIcon)
        XCTAssertNil(film.poster)
    }

    func testSchalkeStatusReadsTheNextMatchInPlaceOfAResult() throws {
        let status = try decode(SchalkeStatus.self, """
        {"fixture":null,
         "upcoming":{"home":"S04","away":"Stuttgart","homeCrest":"data:image/png;base64,aG9tZQ==","awayCrest":null,
                     "competition":"bl1","kickoff":"2026-11-21T17:30:00Z"},
         "standing":{"position":17,"previousPosition":17,"trend":"same","points":6,"teams":18,"league":"bl1"}}
        """)
        let upcoming = try XCTUnwrap(status.upcoming)
        XCTAssertNil(status.fixture)
        XCTAssertEqual(upcoming.pairing, "S04 – Stuttgart")
        XCTAssertEqual(upcoming.homeCrest, Data("home".utf8))
        XCTAssertNil(upcoming.awayCrest)
        XCTAssertEqual(upcoming.kickoff, Date(timeIntervalSince1970: 1_795_282_200))
        XCTAssertFalse(status.isEmpty)
    }

    func testSchalkeKickoffReadsOnTheBerlinClock() throws {
        let upcoming = try decode(SchalkeUpcoming.self, #"{"home":"S04","away":"Stuttgart","kickoff":"2026-11-21T17:30:00Z"}"#)
        let kickoff = try XCTUnwrap(upcoming.kickoff)

        XCTAssertEqual(upcoming.kickoffLabel(now: kickoff.addingTimeInterval(-4 * 86_400)), "Sat 18:30")
        XCTAssertEqual(upcoming.kickoffLabel(now: kickoff.addingTimeInterval(-10 * 86_400)), "21 Nov 18:30")
        XCTAssertEqual(upcoming.kickoffLabel(now: kickoff.addingTimeInterval(60)), "live")
    }

    func testSchalkeStatusDropsANextMatchWithoutItsPairing() throws {
        let status = try decode(SchalkeStatus.self, #"{"upcoming":{"home":"S04","away":""}}"#)
        XCTAssertNil(status.upcoming)
        XCTAssertTrue(status.isEmpty)
    }

    func testFooterSourcesCarryWhenTheyHappened() throws {
        let film = try decode(LetterboxdFilm.self, #"{"title":"Babystar","watchedDate":"2026-11-05"}"#)
        let trophy = try decode(PsnTrophy.self, #"{"name":"Pathfinder","earnedAt":"2026-11-14T22:42:29Z"}"#)
        let record = try decode(DiscogsRelease.self, #"{"title":"All I Want","addedAt":"2020-07-08T21:36:57-07:00"}"#)
        let fixture = try decode(SchalkeFixture.self, #"{"home":"Hoffenheim","away":"S04","playedAt":"2026-11-08T18:30:00Z"}"#)

        XCTAssertEqual(film.watchedDate, StoryblokDate.parse("2026-11-05"))
        XCTAssertEqual(trophy.earnedAt, Date(timeIntervalSince1970: 1_794_696_149))
        XCTAssertEqual(record.addedAt, Date(timeIntervalSince1970: 1_594_269_417))
        XCTAssertEqual(fixture.playedAt, Date(timeIntervalSince1970: 1_794_162_600))
    }

    func testAClearedOrMissingFooterDateIsNil() throws {
        let film = try decode(LetterboxdFilm.self, #"{"title":"Babystar","watchedDate":""}"#)
        let trophy = try decode(PsnTrophy.self, #"{"name":"Pathfinder"}"#)
        XCTAssertNil(film.watchedDate)
        XCTAssertNil(trophy.earnedAt)
    }

    func testSchalkeCrestsDecodeFromDataURIsAndIgnoreAnythingElse() throws {
        let fixture = try decode(SchalkeFixture.self, """
        {"home":"Hoffenheim","away":"S04",
         "homeCrest":"data:image/png;base64,aG9tZQ==","awayCrest":"https://crests.test/s04.png"}
        """)
        XCTAssertEqual(fixture.homeCrest, Data("home".utf8))
        XCTAssertNil(fixture.awayCrest)
    }

    func testSchalkeStatusToleratesAnOffSeasonPayload() throws {
        let status = try decode(SchalkeStatus.self, #"{"fixture":null,"standing":null}"#)
        XCTAssertTrue(status.isEmpty)
    }

    func testSchalkeStatusDropsAHalfWithoutItsKeyFields() throws {
        let status = try decode(SchalkeStatus.self, """
        {"fixture":{"home":"","away":"S04"},"standing":{"position":3,"trend":"sideways"}}
        """)
        XCTAssertNil(status.fixture)
        XCTAssertEqual(status.standing?.trend, .same, "an unknown trend reads as no movement")
        XCTAssertNil(status.standing?.previousPosition)
    }

    func testClearedWidgetFlagsFallBackToTheirDefaults() throws {
        let config = try decode(SiteConfig.self, """
        {"discord_enabled":"","psn_trophy_enabled":"","discogs_enabled":"","x_enabled":"","ask_enabled":""}
        """)
        XCTAssertTrue(config.widgets.isDiscordEnabled, "a cleared field is not an off switch")
        XCTAssertFalse(config.widgets.isPsnTrophyEnabled)
        XCTAssertFalse(config.widgets.isDiscogsEnabled)
        XCTAssertFalse(config.widgets.isXEnabled)
        XCTAssertFalse(config.widgets.isAskEnabled)
    }

    func testMarqueeCarriesSpeedDirectionAndRepeat() throws {
        let blok = try decode(MarqueeBlok.self, """
        {"_uid":"m1","component":"marquee","text":"+++ON AIR+++",
         "speed":"5","direction":"right","repeat":"12"}
        """)
        XCTAssertEqual(blok.secondsPerCopy, 5)
        XCTAssertTrue(blok.isReversed)
        XCTAssertEqual(blok.repeatCount, 12)
    }

    func testMarqueeDefaultsToThreeCopies() throws {
        let blok = try decode(MarqueeBlok.self, #"{"_uid":"m2","component":"marquee","text":"hi"}"#)
        XCTAssertEqual(blok.repeatCount, 3)
        XCTAssertEqual(blok.secondsPerCopy, 20)
        XCTAssertFalse(blok.isReversed)
    }

    func testExtractPlainTextClampsAtWordBoundaryWithEllipsis() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"paragraph","content":[{"type":"text",
           "text":"removing the friction of typical time-tracking tools that drown users in sub-menus, team-chat integrations, and complex project management overhead"}]}
        ]}
        """)
        let excerpt = extractPlainText(document, maxLength: 120)
        XCTAssertTrue(excerpt.hasSuffix("…"))
        XCTAssertFalse(excerpt.hasSuffix(" …"))
        XCTAssertFalse(excerpt.dropLast().contains("…"))
        let lastWord = excerpt.dropLast().split(separator: " ").last ?? ""
        XCTAssertTrue("team-chat integrations, and complex project management overhead".contains(lastWord))
    }

    func testListBlokDecodesItsChildrenAndStyleOptions() throws {
        let blok = try decode(ListBlok.self, """
        {"_uid":"l1","component":"list","ordered":true,"size":"md","itemSpacing":"4",
         "orderedStyle":"upper-roman","unorderedStyle":"square","color":"primary.500",
         "items":[{"_uid":"li1","component":"list_item","text":"First"},
                  {"_uid":"li2","component":"list_item","text":"Second"}]}
        """)
        XCTAssertEqual(blok.items.map(\.text), ["First", "Second"])
        XCTAssertTrue(blok.isOrdered)
        XCTAssertEqual(blok.size, "md")
        XCTAssertEqual(blok.itemSpacing, 16)
        XCTAssertEqual(blok.orderedStyle, "upper-roman")
        XCTAssertEqual(blok.color, "primary.500")
    }

    func testListBlokFallsBackToTheSchemaDefaults() throws {
        let blok = try decode(ListBlok.self, """
        {"_uid":"l2","component":"list","items":[],"color":""}
        """)
        XCTAssertFalse(blok.isOrdered)
        XCTAssertEqual(blok.size, "sm")
        XCTAssertEqual(blok.itemSpacing, 8)
        XCTAssertEqual(blok.unorderedStyle, "disc")
        XCTAssertNil(blok.color, "a cleared datasource field must not become an empty colour")
    }

    func testLinkBlokKeepsItsMultilink() throws {
        let blok = try decode(LinkBlok.self, """
        {"_uid":"k1","component":"link","text":"Imprint","showExternalIcon":"true",
         "link":{"id":"abc","url":"","linktype":"story","fieldtype":"multilink",
                 "cached_url":"imprint"}}
        """)
        XCTAssertEqual(blok.text, "Imprint")
        XCTAssertTrue(blok.showsExternalIcon)
        XCTAssertEqual(blok.link?.href, "/imprint")
    }

    func testIconBlokParsesCssLengths() throws {
        let blok = try decode(IconBlok.self, """
        {"_uid":"n1","component":"icon","name":"arrow-right","size":"48px","label":"Next"}
        """)
        XCTAssertEqual(blok.name, "arrow-right")
        XCTAssertEqual(blok.size, 48)
        XCTAssertEqual(blok.label, "Next")

        XCTAssertEqual(CSSLength.points("2rem"), 32)
        XCTAssertEqual(CSSLength.points(" 24 "), 24)
        XCTAssertNil(CSSLength.points(""))
        XCTAssertNil(CSSLength.points("auto"))
    }

    func testStatsBlokClampsColumnsToTheSchemaRange() throws {
        let blok = try decode(StatsBlok.self, """
        {"_uid":"t1","component":"stats","columns":"9","variant":"boxed","align":"center",
         "items":[{"_uid":"si1","component":"stat_item","value":"12","label":"Works",
                   "caption":""}]}
        """)
        XCTAssertEqual(blok.columns, 4)
        XCTAssertEqual(blok.variant, "boxed")
        XCTAssertEqual(blok.items.first?.value, "12")
        XCTAssertNil(blok.items.first?.caption)

        let bare = try decode(StatsBlok.self, """
        {"_uid":"t2","component":"stats","items":[]}
        """)
        XCTAssertEqual(bare.columns, 3)
        XCTAssertEqual(bare.align, "left")
    }

    func testAccordionBlokCarriesTheDefaultOpenFlag() throws {
        let blok = try decode(AccordionBlok.self, """
        {"_uid":"a1","component":"accordion","allowMultiple":true,"variant":"brutalist",
         "items":[{"_uid":"ai1","component":"accordion_item","title":"One",
                   "content":"Body","defaultOpen":true},
                  {"_uid":"ai2","component":"accordion_item","title":"Two","content":"Body"}]}
        """)
        XCTAssertTrue(blok.allowsMultiple)
        XCTAssertEqual(blok.size, "md", "the size field defaults even when the tab was untouched")
        XCTAssertEqual(blok.items.filter(\.isOpenByDefault).map(\.id), ["ai1"])
    }

    func testBadgesBlokResolvesHeightAndDropsSourcelessItems() throws {
        let blok = try decode(BadgesBlok.self, """
        {"_uid":"b1","component":"badges","align":"end","justify":"center","height":"2em",
         "items":[{"_uid":"bi1","component":"badge_item",
                   "src":"https://img.shields.io/badge/swift-6.2-orange","alt":"Swift 6.2",
                   "href":"https://swift.org","title":"Swift"},
                  {"_uid":"bi2","component":"badge_item","src":"","alt":"empty"}]}
        """)
        XCTAssertEqual(blok.items.count, 1, "a badge without a source cannot render")
        XCTAssertEqual(blok.height, 32, "2em resolves against the 16pt root")
        XCTAssertEqual(blok.align, "end")
        XCTAssertEqual(blok.justify, "center")
        XCTAssertEqual(blok.items.first?.linkURL?.absoluteString, "https://swift.org")
    }

    func testBadgesBlokFallsBackToTheSchemaDefaults() throws {
        let blok = try decode(BadgesBlok.self, """
        {"_uid":"b2","component":"badges",
         "items":[{"_uid":"bi3","component":"badge_item",
                   "src":"https://example.com/b.png","alt":"B","href":"","title":""}]}
        """)
        XCTAssertEqual(blok.height, 24, "the CMS default of 1.5em")
        XCTAssertEqual(blok.align, "center")
        XCTAssertEqual(blok.justify, "start")
        XCTAssertNil(blok.items.first?.linkURL, "a cleared href must not become a link")
        XCTAssertNil(blok.items.first?.title)
    }

    func testBadgeRejectsEveryHrefTheSystemCannotSafelyOpen() throws {
        let rejected = [
            "javascript:alert(1)",
            "data:text/html,<script>x</script>",
            "file:///etc/passwd",
            "/imprint",
        ]
        for href in rejected {
            let blok = try decode(BadgeItemBlok.self, """
            {"_uid":"bi4","component":"badge_item","src":"https://example.com/b.png","alt":"B",
             "href":"\(href)"}
            """)
            XCTAssertNil(blok.linkURL, "only http/https/mailto/tel may open: \(href)")
        }

        let allowed = try decode(BadgeItemBlok.self, """
        {"_uid":"bi5","component":"badge_item","src":"https://example.com/b.png","alt":"B",
         "href":"mailto:hi@httpjpg.com"}
        """)
        XCTAssertEqual(allowed.linkURL?.absoluteString, "mailto:hi@httpjpg.com")
    }

    func testScrollClipImageReadsTheRevealNumbersAsStrings() throws {
        let blok = try decode(ScrollClipImageBlok.self, """
        {"_uid":"c1","component":"scroll_clip_image","pin":true,"maxClipRatio":"25",
         "maxScale":"1.4","brackets":false,"aspectRatio":"1/1","width":"50%",
         "image":{"filename":"https://a.storyblok.com/f/1/1200x1200/x/plate.jpg"}}
        """)
        XCTAssertTrue(blok.isPinned)
        XCTAssertEqual(blok.maxClipRatio, 0.25, accuracy: 0.0001)
        XCTAssertEqual(blok.maxScale, 1.4, accuracy: 0.0001)
        XCTAssertFalse(blok.showsBrackets)
        XCTAssertTrue(blok.showsProgress, "the progress label defaults on, like the web renderer")
        XCTAssertEqual(blok.widthFraction, 0.5)
        XCTAssertEqual(blok.aspectRatio, 1)
    }

    func testScrollClipImageFallsBackToTheWebDefaults() throws {
        let blok = try decode(ScrollClipImageBlok.self, """
        {"_uid":"c2","component":"scroll_clip_image",
         "image":{"filename":"https://a.storyblok.com/f/1/1200x1200/x/plate.jpg"}}
        """)
        XCTAssertEqual(blok.maxClipRatio, 0.1, accuracy: 0.0001)
        XCTAssertEqual(blok.maxScale, 1.1, accuracy: 0.0001)
        XCTAssertTrue(blok.showsBrackets)
        XCTAssertFalse(blok.isPinned)
        XCTAssertNil(blok.widthFraction)
    }

    func testEveryNewBlokDispatchesInsteadOfFallingBack() throws {
        func decodeBare(_ component: String) throws -> PortfolioBlok {
            try decode(PortfolioBlok.self, """
            {"_uid":"d-\(component)","component":"\(component)"}
            """)
        }
        guard case .list = try decodeBare("list") else { return XCTFail("list") }
        guard case .link = try decodeBare("link") else { return XCTFail("link") }
        guard case .icon = try decodeBare("icon") else { return XCTFail("icon") }
        guard case .stats = try decodeBare("stats") else { return XCTFail("stats") }
        guard case .accordion = try decodeBare("accordion") else { return XCTFail("accordion") }
        guard case .badges = try decodeBare("badges") else { return XCTFail("badges") }
        guard case .buttonGroup = try decodeBare("button_group") else { return XCTFail("button_group") }
        guard case .scrollClipImage = try decodeBare("scroll_clip_image") else {
            return XCTFail("scroll_clip_image")
        }
    }

    func testScrollClipRevealInputsAreClampedToUsableRanges() throws {
        let blok = try decode(ScrollClipImageBlok.self, """
        {"_uid":"c3","component":"scroll_clip_image","maxClipRatio":"400","maxScale":"0.2",
         "image":{"filename":"https://a.storyblok.com/f/1/1200x1200/x/plate.jpg"}}
        """)
        XCTAssertEqual(blok.maxClipRatio, 0.5, accuracy: 0.0001, "a full-frame inset would hide the image")
        XCTAssertEqual(blok.maxScale, 1, accuracy: 0.0001, "scaling below 1 shrinks instead of revealing")
    }

    func testOrderedListMarkersFollowTheCssStyles() {
        XCTAssertEqual(ListMarker.ordinal(4, style: "decimal"), "4")
        XCTAssertEqual(ListMarker.ordinal(4, style: "lower-alpha"), "d")
        XCTAssertEqual(ListMarker.ordinal(27, style: "upper-alpha"), "AA")
        XCTAssertEqual(ListMarker.ordinal(26, style: "upper-alpha"), "Z")
        XCTAssertEqual(ListMarker.ordinal(4, style: "upper-roman"), "IV")
        XCTAssertEqual(ListMarker.ordinal(1994, style: "lower-roman"), "mcmxciv")
        XCTAssertEqual(ListMarker.bullet(style: "square"), "▪")
        XCTAssertEqual(ListMarker.bullet(style: "none"), "")
        XCTAssertEqual(ListMarker.bullet(style: "unknown"), "•")
    }

    func testRegionsMapToTheirCDNHosts() {
        XCTAssertEqual(ContentRegion.eu.baseURL.host, "api.storyblok.com")
        XCTAssertEqual(ContentRegion.usa.baseURL.host, "api-us.storyblok.com")
        XCTAssertEqual(ContentRegion.can.baseURL.host, "api-ca.storyblok.com")
        XCTAssertEqual(ContentRegion.aus.baseURL.host, "api-ap.storyblok.com")
        for region in ContentRegion.allCases {
            XCTAssertTrue(
                region.baseURL.absoluteString.hasSuffix("/v2/cdn/"),
                "\(region) must point at the v2 CDN root"
            )
        }
    }

    func testAssetSourceDecodesBesideCopyright() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://a.storyblok.com/f/1/x/p.jpg","copyright":"Studio XYZ",
         "source":"flickr.com/photo"}
        """)
        XCTAssertEqual(asset.copyrightText, "Studio XYZ")
        XCTAssertEqual(asset.sourceText, "flickr.com/photo")
        XCTAssertTrue(asset.hasCredit)
    }

    func testClearedAssetSourceIsDropped() throws {
        let asset = try decode(StoryblokAsset.self, """
        {"filename":"https://a.storyblok.com/f/1/x/p.jpg","copyright":"","source":""}
        """)
        XCTAssertFalse(asset.hasCredit)
        XCTAssertNil(asset.copyrightText)
        XCTAssertNil(asset.sourceText)
    }

    func testButtonGroupDecodesNestedButtonsAndLayout() throws {
        let blok = try decode(PortfolioBlok.self, """
        {"_uid":"g1","component":"button_group","direction":"column","align":"start",
         "justify":"center","gap":"4","wrap":false,"stretch":true,
         "buttons":[{"_uid":"b1","component":"button","text":"Get in touch","variant":"primary",
                     "size":"md","link":{"linktype":"url","url":"https://example.com","fieldtype":"multilink"}},
                    {"_uid":"b2","component":"button","text":"See the work","variant":"secondary",
                     "size":"sm"}]}
        """)
        guard case .buttonGroup(let group) = blok else {
            return XCTFail("expected a button_group blok, got \(blok.component)")
        }
        XCTAssertEqual(group.buttons.map(\.text), ["Get in touch", "See the work"])
        XCTAssertEqual(group.direction, "column")
        XCTAssertEqual(group.align, "start")
        XCTAssertEqual(group.justify, "center")
        XCTAssertEqual(group.gap, 16)
        XCTAssertFalse(group.wraps)
        XCTAssertTrue(group.stretches)
    }

    func testButtonGroupFallsBackToTheSchemaDefaults() throws {
        let blok = try decode(ButtonGroupBlok.self, """
        {"_uid":"g2","component":"button_group","buttons":[]}
        """)
        XCTAssertEqual(blok.direction, "row")
        XCTAssertEqual(blok.align, "center")
        XCTAssertEqual(blok.justify, "start")
        XCTAssertEqual(blok.gap, 12)
        XCTAssertTrue(blok.wraps)
        XCTAssertFalse(blok.stretches)
    }

    func testRichTextImageKeepsCopyrightAndSource() throws {
        let document = try decode(RichTextNode.self, """
        {"type":"doc","content":[
          {"type":"image","attrs":{
            "src":"https://a.storyblok.com/f/1/800x600/x/p.jpg",
            "alt":"A print",
            "copyright":"Studio XYZ",
            "source":"flickr.com/photo"
          }}
        ]}
        """)
        guard case .document(let children) = document,
              case .image(let source, let alt, let copyright, let credit) = children.first
        else {
            return XCTFail("expected a richtext image")
        }
        XCTAssertEqual(source, "https://a.storyblok.com/f/1/800x600/x/p.jpg")
        XCTAssertEqual(alt, "A print")
        XCTAssertEqual(copyright, "Studio XYZ")
        XCTAssertEqual(credit, "flickr.com/photo")
    }
}
