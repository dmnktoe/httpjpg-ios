import SwiftUI

private struct LightboxControllerKey: EnvironmentKey {
    static let defaultValue: LightboxController? = nil
}

public extension EnvironmentValues {
    var lightboxController: LightboxController? {
        get { self[LightboxControllerKey.self] }
        set { self[LightboxControllerKey.self] = newValue }
    }
}
