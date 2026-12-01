import Foundation

enum LightboxPaging {
    static func clamp(_ index: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(max(index, 0), count - 1)
    }

    // Steps wrap like the web's prev/next; the finger-driven pager stops at the ends.
    static func step(_ index: Int, by offset: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        let wrapped = (clamp(index, count: count) + offset) % count
        return wrapped < 0 ? wrapped + count : wrapped
    }

    static func neighbours(of index: Int, count: Int) -> [Int] {
        guard count > 1 else { return [] }
        let current = clamp(index, count: count)
        var result: [Int] = []
        for offset in [1, -1] {
            let neighbour = step(current, by: offset, count: count)
            if neighbour != current, !result.contains(neighbour) {
                result.append(neighbour)
            }
        }
        return result
    }

    // The first occurrence wins, as on the web, so a repeated asset opens where it first appears.
    static func gallery(_ items: [LightboxItem], opening id: String) -> (items: [LightboxItem], index: Int)? {
        var seen = Set<String>()
        let unique = items.filter { seen.insert($0.id).inserted }
        guard let index = unique.firstIndex(where: { $0.id == id }) else { return nil }
        return (unique, index)
    }

    static func counterLabel(position: Int, count: Int) -> String {
        count > 1 ? "[ \(pad(position)) / \(pad(count)) ]" : "[ 01 ]"
    }

    static func accessibilityCounter(position: Int, count: Int) -> String {
        "Image \(position) of \(count)"
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
    }
}
