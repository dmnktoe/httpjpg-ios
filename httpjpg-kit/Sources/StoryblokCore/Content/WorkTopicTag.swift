import Foundation

public struct WorkTopicTag: Hashable, Sendable {
    public enum Group: String, Sendable, CaseIterable {
        case discipline
        case platform
        case kind
    }

    public let value: String
    public let label: String
    public let group: Group

    public static let catalog: [WorkTopicTag] = [
        .discipline("development", "Development"),
        .discipline("ui-design", "UI Design"),
        .discipline("branding", "Branding"),
        .discipline("typography", "Typography & Editorial"),
        .discipline("illustration", "Illustration"),
        .discipline("motion", "Motion & Sound"),
        .discipline("education", "Education"),

        .platform("web", "Web"),
        .platform("ios", "iOS"),
        .platform("print", "Print"),
        .platform("installation", "Installation"),

        .kind("client-work", "Client Work"),
        .kind("collaboration", "Collaboration"),
        .kind("open-source", "Open Source"),
        .kind("student-work", "Student Work"),
        .kind("community", "Community"),
    ]

    private static let byValue: [String: WorkTopicTag] = {
        Dictionary(uniqueKeysWithValues: catalog.map { ($0.value, $0) })
    }()

    private static let catalogIndex: [String: Int] = {
        Dictionary(uniqueKeysWithValues: catalog.enumerated().map { ($0.element.value, $0.offset) })
    }()

    private static let groupOrder: [Group: Int] = {
        Dictionary(uniqueKeysWithValues: Group.allCases.enumerated().map { ($0.element, $0.offset) })
    }()

    public static func named(_ value: String) -> WorkTopicTag? {
        byValue[value]
    }

    public static func resolve(_ values: [String]) -> [WorkTopicTag] {
        var seen = Set<String>()
        var resolved: [WorkTopicTag] = []
        for value in values {
            guard let tag = byValue[value], seen.insert(tag.value).inserted else { continue }
            resolved.append(tag)
        }
        return resolved.sorted { lhs, rhs in
            let groupDelta = (groupOrder[lhs.group] ?? 0) - (groupOrder[rhs.group] ?? 0)
            if groupDelta != 0 { return groupDelta < 0 }
            return (catalogIndex[lhs.value] ?? 0) < (catalogIndex[rhs.value] ?? 0)
        }
    }

    public static func labels(for values: [String]) -> [String] {
        resolve(values).map(\.label)
    }

    private static func discipline(_ value: String, _ label: String) -> WorkTopicTag {
        WorkTopicTag(value: value, label: label, group: .discipline)
    }

    private static func platform(_ value: String, _ label: String) -> WorkTopicTag {
        WorkTopicTag(value: value, label: label, group: .platform)
    }

    private static func kind(_ value: String, _ label: String) -> WorkTopicTag {
        WorkTopicTag(value: value, label: label, group: .kind)
    }
}
