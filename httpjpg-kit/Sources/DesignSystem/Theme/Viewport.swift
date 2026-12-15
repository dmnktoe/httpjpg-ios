import SwiftUI
import Tokens

private struct ViewportWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 393
}

public extension EnvironmentValues {
    var viewportWidth: CGFloat {
        get { self[ViewportWidthKey.self] }
        set { self[ViewportWidthKey.self] = newValue }
    }
}

private struct ViewportHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 852
}

public extension EnvironmentValues {
    var viewportHeight: CGFloat {
        get { self[ViewportHeightKey.self] }
        set { self[ViewportHeightKey.self] = newValue }
    }
}

public struct ViewportReader<Content: View>: View {
    private let content: Content

    @State private var width = ViewportWidthKey.defaultValue
    @State private var height = ViewportHeightKey.defaultValue

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { width = $0 }
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { height = $0 }
            .environment(\.viewportWidth, width)
            .environment(\.viewportHeight, height)
    }
}

public enum PageLayout {
    public static let gutter: CGFloat = Spacing.s4

    public static func cardWidth(viewport: CGFloat) -> CGFloat {
        max(viewport - gutter * 2, 0)
    }

    public static func columnWidth(viewport: CGFloat, columns: Int, spacing: CGFloat) -> CGFloat {
        let count = max(columns, 1)
        return max((cardWidth(viewport: viewport) - spacing * CGFloat(count - 1)) / CGFloat(count), 0)
    }

    public static let mediaAspectRatio: CGFloat = 16.0 / 9.0
}
