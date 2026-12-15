import StoryblokCore

/// A work's rich text cut into the paragraphs and headings the Mac reader sets as plain text.
struct MacProseBlock: Equatable {
    let text: String
    let isHeading: Bool

    static func blocks(of node: RichTextNode) -> [MacProseBlock] {
        let top: [RichTextNode]
        if case .document(let children) = node {
            top = children
        } else {
            top = [node]
        }
        return top.compactMap { child in
            let text = extractPlainText(child)
            guard !text.isEmpty else { return nil }
            if case .heading = child {
                return MacProseBlock(text: text, isHeading: true)
            }
            return MacProseBlock(text: text, isHeading: false)
        }
    }
}
