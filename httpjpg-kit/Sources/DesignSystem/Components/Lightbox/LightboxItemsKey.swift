import SwiftUI

public struct LightboxItemsKey: PreferenceKey {
    public static let defaultValue: [LightboxItem] = []

    public static func reduce(value: inout [LightboxItem], nextValue: () -> [LightboxItem]) {
        value.append(contentsOf: nextValue())
    }
}
