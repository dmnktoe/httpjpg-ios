import StoryblokCore
import SwiftUI
import Tokens

struct MacPostRow: View {
    let post: FeedPost

    @Environment(\.pageTheme) private var theme

    var body: some View {
        HStack(spacing: Spacing.s3) {
            MacImage(filename: cover, targetWidth: Self.thumb)
                .frame(width: Self.thumb, height: Self.thumb)
                .clipShape(RoundedRectangle(cornerRadius: Radii.base))
                .overlay(alignment: .bottomTrailing) {
                    if post.blok.music != nil {
                        Text("♪")
                            .font(Typography.mono(Typography.Size.xxs))
                            .foregroundStyle(Palette.white)
                            .padding(Spacing.s1)
                            .shadow(radius: 2)
                    }
                }

            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text(title)
                    .font(Typography.sans(Typography.Size.md))
                    .lineLimit(2)
                if let date = post.blok.relativeDateLabel() ?? post.blok.dateLabel {
                    Text(date)
                        .font(Typography.mono(Typography.Size.xxs))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            if post.blok.images.count > 1 {
                Text("\(post.blok.images.count)")
                    .font(Typography.mono(Typography.Size.xxs))
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("\(post.blok.images.count) pictures")
            }
        }
        .padding(.vertical, Spacing.s1)
        .accessibilityElement(children: .combine)
    }

    private var cover: String? {
        post.blok.images.lazy.compactMap(\.filename).first ?? post.blok.music?.artworkURL
    }

    private var title: String {
        if let caption = post.blok.caption?.trimmingCharacters(in: .whitespacesAndNewlines), !caption.isEmpty {
            return caption
        }
        if let music = post.blok.music {
            return [music.title, music.artist].compactMap { $0 }.joined(separator: " — ")
        }
        return "untitled"
    }

    static let thumb: CGFloat = 52
}
