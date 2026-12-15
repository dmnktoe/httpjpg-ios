import StoryblokCore
import SwiftUI
import Tokens

/// One work as a reading page: the lead picture, the title in the site's headline face, the text, then every still.
struct MacWorkDetail: View {
    let item: WorkItem

    @Environment(MacAppModel.self) private var model
    @Environment(\.openURL) private var openURL

    @State private var detail: WorkDetail?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s8) {
                if let lead = stills.first {
                    picture(lead, width: Self.readingWidth)
                }
                header
                prose
                if stills.count > 1 || !clips.isEmpty {
                    gallery
                }
            }
            .frame(maxWidth: Self.readingWidth, alignment: .leading)
            .padding(.horizontal, Spacing.s10)
            .padding(.vertical, Spacing.s10)
            .frame(maxWidth: .infinity)
        }
        .pageSurface(forcingDark: item.isDark)
        .tint(Palette.named(item.accentColor) ?? Palette.primary.s500)
        .navigationTitle(item.title)
        .toolbar {
            ToolbarItemGroup {
                if let url = pageURL {
                    ShareLink(item: url)
                    Button {
                        openURL(url)
                    } label: {
                        Label("Open on httpjpg.com", systemImage: "safari")
                    }
                    .help("Open this work on httpjpg.com")
                }
            }
        }
        .task {
            detail = try? await model.client.workDetail(slug: item.slug)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.s3) {
            Text(Ascii.tape)
                .font(Typography.mono(Typography.Size.xs))
                .opacity(Opacities.tape)
                .accessibilityHidden(true)

            Text(item.title)
                .font(Typography.headline(Self.display))
                .tracking(Typography.Tracking.tight(Self.display))
                .textSelection(.enabled)

            HStack(spacing: Spacing.s4) {
                if let date = item.date {
                    Text(dateLine(from: date))
                }
                if !item.tags.isEmpty {
                    Text(item.tags.map { "#" + $0 }.joined(separator: " "))
                }
            }
            .font(Typography.mono(Typography.Size.sm))
            .opacity(Opacities.muted)

            if let external = externalURL {
                Link(destination: external) {
                    Text("visit \(external.host() ?? external.absoluteString) \(ExternalArrow.glyph)")
                        .font(Typography.mono(Typography.Size.sm))
                }
                .padding(.top, Spacing.s2)
            }
        }
    }

    @ViewBuilder
    private var prose: some View {
        let blocks = paragraphs
        if blocks.isEmpty {
            if !item.summary.isEmpty {
                paragraph(item.summary)
            }
        } else {
            VStack(alignment: .leading, spacing: Spacing.s4) {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                    if block.isHeading {
                        Text(block.text)
                            .font(Typography.sansBold(Typography.Size.xl, relativeTo: .title3))
                            .padding(.top, Spacing.s2)
                    } else {
                        paragraph(block.text)
                    }
                }
            }
            .textSelection(.enabled)
        }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(Typography.sans(Typography.Size.base))
            .lineSpacing(Typography.Size.base * 0.4)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var gallery: some View {
        VStack(alignment: .leading, spacing: Spacing.s4) {
            Text(Ascii.dividerDots)
                .font(Typography.mono(Typography.Size.xs))
                .opacity(Opacities.subtle)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: Self.tile), spacing: Spacing.s4)], spacing: Spacing.s4) {
                ForEach(stills.dropFirst(), id: \.filename) { media in
                    picture(media, width: Self.tile * 1.5)
                }
                ForEach(clips, id: \.filename) { clip in
                    clipTile(clip)
                }
            }
        }
    }

    private func picture(_ media: WorkMedia, width: CGFloat) -> some View {
        MacImage(filename: media.filename, targetWidth: width, contentMode: .fit)
            .aspectRatio(ImageService.aspectRatio(of: media.filename) ?? 4 / 3, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottomTrailing) {
                if let credit = media.copyright ?? media.source {
                    Text("© \(credit)")
                        .font(Typography.mono(Typography.Size.xxs))
                        .padding(.horizontal, Spacing.s1)
                        .background(.thinMaterial)
                        .padding(Spacing.s2)
                }
            }
    }

    /// Clips play on the website: the Mac reader has no player of its own.
    private func clipTile(_ clip: WorkMedia) -> some View {
        Button {
            if let pageURL { openURL(pageURL) }
        } label: {
            ZStack {
                Rectangle().fill(.quaternary)
                Text("[ ▶ clip ]")
                    .font(Typography.mono(Typography.Size.sm))
            }
            .aspectRatio(16 / 9, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .help("Play on httpjpg.com")
    }

    private var stills: [WorkMedia] {
        let media = item.media.filter { !$0.isVideo }
        guard media.isEmpty else { return media }
        return item.imageFilenames.map { WorkMedia(filename: $0, isVideo: false) }
    }

    private var clips: [WorkMedia] {
        item.media.filter(\.isVideo)
    }

    private var pageURL: URL? {
        model.siteOrigin.appending(path: item.fullSlug)
    }

    private var externalURL: URL? {
        if let url = detail?.link?.resolvedURL(siteOrigin: model.siteOrigin), detail?.link?.isExternal == true {
            return url
        }
        return item.externalURL
    }

    private func dateLine(from start: Date) -> String {
        guard let end = detail?.dateEnd else { return WorkCardDate.stamp(of: start) }
        return "\(WorkCardDate.stamp(of: start)) – \(WorkCardDate.stamp(of: end))"
    }

    private var paragraphs: [MacProseBlock] {
        guard let details = detail?.details else { return [] }
        return MacProseBlock.blocks(of: details)
    }

    static let readingWidth: CGFloat = 720
    static let display: CGFloat = 64
    static let tile: CGFloat = 200
}
