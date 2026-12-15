import UIKit

public enum AsciiIcon {
    // System bars take images only, and tint a template themselves: the glyphs are drawn in black
    // once, at a fixed size, because a bar icon does not follow Dynamic Type.
    public static func image(_ glyphs: String, pointSize: CGFloat) -> UIImage {
        let text = NSAttributedString(
            string: glyphs,
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: pointSize, weight: .bold),
                .foregroundColor: UIColor.black,
            ]
        )
        // The line fragment is measured with the fallback fonts a glyph like ツ pulls in, so a taller
        // glyph is not clipped.
        let bounds = text.boundingRect(
            with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            context: nil
        ).integral
        return UIGraphicsImageRenderer(size: bounds.size)
            .image { _ in text.draw(at: .zero) }
            .withRenderingMode(.alwaysTemplate)
    }
}
