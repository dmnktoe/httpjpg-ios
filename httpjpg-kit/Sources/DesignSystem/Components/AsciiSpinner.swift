import SwiftUI

public struct AsciiSpinner: View {
    private static let frames = ["|", "/", "-", "\\"]
    private static let interval: Duration = .milliseconds(120)

    @State private var frame = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        Text(Self.frames[frame % Self.frames.count])
            .task(id: reduceMotion) {
                guard !reduceMotion else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: Self.interval)
                    guard !Task.isCancelled else { return }
                    frame += 1
                }
            }
    }
}
