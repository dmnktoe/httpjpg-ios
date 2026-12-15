import SwiftUI

struct MacFocusedModelKey: FocusedValueKey {
    typealias Value = MacAppModel
}

extension FocusedValues {
    var macModel: MacAppModel? {
        get { self[MacFocusedModelKey.self] }
        set { self[MacFocusedModelKey.self] = newValue }
    }
}
