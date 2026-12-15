import StoryblokCore

enum MacSection: String, CaseIterable, Identifiable, Hashable {
    case projects
    case websites
    case feed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .projects: "Projects"
        case .websites: "Websites"
        case .feed: "Feed"
        }
    }

    var glyph: String {
        switch self {
        case .projects: "ꗃ"
        case .websites: "▦"
        case .feed: "◉"
        }
    }

    var variant: MenuLink.Variant? {
        switch self {
        case .projects: .projects
        case .websites: .websites
        case .feed: nil
        }
    }

    var shortcut: Character {
        switch self {
        case .projects: "1"
        case .websites: "2"
        case .feed: "3"
        }
    }
}
