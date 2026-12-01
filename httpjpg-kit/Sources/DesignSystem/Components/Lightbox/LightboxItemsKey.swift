import SwiftUI

// Preferences reduce in view order, so a gallery comes out in page order.
public struct LightboxItemsKey: PreferenceKey {
    public static let defaultValue: [LightboxItem] = []

    public static func reduce(value: inout [LightboxItem], nextValue: () -> [LightboxItem]) {
        value.append(contentsOf: nextValue())
    }
}
