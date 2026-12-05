import SwiftUI

/// Hands its content the frame of the display's fold while an iPhone Duo is partially open, in the
/// reader's own coordinates; nil when the display is flat and before iOS 27.1.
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
