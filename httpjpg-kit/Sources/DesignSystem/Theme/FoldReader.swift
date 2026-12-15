import SwiftUI

public struct FoldReader<Content: View>: View {
    private let content: (CGRect?) -> Content

    public init(@ViewBuilder content: @escaping (CGRect?) -> Content) {
        self.content = content
    }

    public var body: some View {
        if #available(iOS 27.1, *) {
            GeometryReader { proxy in
                content(proxy.reservedRegions(kind: .division).first?.frame)
            }
        } else {
            content(nil)
        }
    }
}
