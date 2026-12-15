import Foundation

public enum GlyphDigits {
    // These lookalikes are decoration, so the plain number has to stay in the accessibility label.
    private static let glyphs = ["⊘", "𝟙", "ϩ", "Ӡ", "५", "Ƽ", "Ϭ", "7", "𝟠", "९"]

    public static func format(_ value: Int) -> String {
        String(value).map { character -> String in
            guard let digit = character.wholeNumberValue, glyphs.indices.contains(digit) else {
                return String(character)
            }
            return glyphs[digit]
        }.joined()
    }
}
