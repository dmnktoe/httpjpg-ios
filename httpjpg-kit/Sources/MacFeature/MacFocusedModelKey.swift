import SwiftUI

/// Hands the frontmost window's model to the menu bar, so every window keeps its own selection.
struct MacFocusedModelKey: FocusedValueKey {
    typealias Value = MacAppModel
}

extension FocusedValues {
    var macModel: MacAppModel? {
        get { self[MacFocusedModelKey.self] }
        set { self[MacFocusedModelKey.self] = newValue }
    }
}
