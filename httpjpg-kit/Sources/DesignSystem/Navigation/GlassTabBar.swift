import SwiftUI
import Tokens

private let trackSpace = "glass-tab-bar.track"

public struct GlassTabBar<Item: Hashable, Label: View>: View {
    private let items: [Item]
    private let selection: Item
    private let accent: Color?
    private let onAccent: Color?
    private let namespace: Namespace.ID?
    private let axis: Axis
    private let onSelect: (Item) -> Void
    private let label: (Item) -> Label
    private let accessibilityName: (Item) -> String

    @Environment(\.pageTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Namespace private var indicator

    @State private var scrubbed: Item?
    @State private var segmentFrames: [Item: CGRect] = [:]

    public init(
        _ items: [Item],
        selection: Item,
        accent: Color? = nil,
        onAccent: Color? = nil,
        in namespace: Namespace.ID? = nil,
        axis: Axis = .horizontal,
        onSelect: @escaping (Item) -> Void,
        @ViewBuilder label: @escaping (Item) -> Label,
        accessibilityName: @escaping (Item) -> String
    ) {
        self.items = items
        self.selection = selection
        self.accent = accent
        self.onAccent = onAccent
        self.namespace = namespace
        self.axis = axis
        self.onSelect = onSelect
        self.label = label
        self.accessibilityName = accessibilityName
    }

    public var body: some View {
        stack {
            ForEach(items, id: \.self) { item in
                segment(for: item)
            }
        }
        .contentShape(.capsule)
        .coordinateSpace(.named(trackSpace))
        .gesture(scrub)
        .padding(PillMetrics.tabInset)
        .liquidGlass(in: .capsule, isInteractive: true)
        .liquidGlassID(ifPresent: AnyHashable(Self.glassID), in: namespace)
        .animation(reduceMotion ? nil : Motion.glide, value: highlighted)
        .animation(Motion.pressed, value: scrubbed == nil)
        .sensoryFeedback(.selection, trigger: highlighted)
        .accessibilityElement(children: .contain)
    }

    private static var glassID: String { "tab-bar" }

    private var stack: AnyLayout {
        axis == .horizontal ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
    }

    // The finger leads, like the system tab bar's lens: selection follows a touch, commits on release.
    private var highlighted: Item {
        scrubbed ?? selection
    }

    private var selectedTint: PillTint {
        .selected(theme, accent: accent, onAccent: onAccent)
    }

    private func segment(for item: Item) -> some View {
        let isHighlighted = item == highlighted
        let isSelected = item == selection

        return sized(label(item))
            .foregroundStyle(isHighlighted ? selectedTint.label : theme.foreground)
            .opacity(isHighlighted ? 1 : Opacities.muted)
            .background {
                if isHighlighted {
                    Capsule()
                        .fill(selectedTint.fill ?? theme.foreground)
                        .matchedGeometryEffect(id: Self.glassID, in: indicator)
                        .scaleEffect(
                            x: axis == .horizontal ? stretch : 1,
                            y: axis == .vertical ? stretch : 1
                        )
                }
            }
            .contentShape(.capsule)
            .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .named(trackSpace)) }) { frame in
                segmentFrames[item] = frame
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityName(item))
            .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
            .accessibilityAction { onSelect(item) }
    }

    @ViewBuilder
    private func sized(_ label: Label) -> some View {
        let fitted = label
            .lineLimit(1)
            .minimumScaleFactor(PillMetrics.labelScaleFloor)
        if axis == .vertical {
            fitted.frame(width: PillMetrics.railSegmentWidth, height: PillMetrics.railSegmentHeight)
        } else {
            fitted
                .frame(height: PillMetrics.labelHeight)
                .padding(.horizontal, PillMetrics.horizontalPadding)
                .padding(.vertical, PillMetrics.verticalPadding - PillMetrics.tabInset)
        }
    }

    private var scrub: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(trackSpace))
            .onChanged { value in
                scrubbed = item(at: position(of: value.location))
            }
            .onEnded { value in
                let target = item(at: position(of: value.location)) ?? selection
                scrubbed = nil
                // A tap on the current tab still reaches onSelect (scroll to top,
                // pop to root); a scrub that wanders back home does not.
                let isTap = abs(axis == .horizontal ? value.translation.width : value.translation.height) < PillMetrics.tapSlop
                if isTap || target != selection {
                    onSelect(target)
                }
            }
    }

    // Segments hug their labels, so widths differ; a touch past either end takes the nearest one.
    private func item(at position: CGFloat) -> Item? {
        let laidOut = items.filter { segmentFrames[$0] != nil }
        return laidOut.first { position < end(of: segmentFrames[$0]) } ?? laidOut.last
    }

    private func end(of frame: CGRect?) -> CGFloat {
        guard let frame else { return 0 }
        return axis == .horizontal ? frame.maxX : frame.maxY
    }

    private func position(of point: CGPoint) -> CGFloat {
        axis == .horizontal ? point.x : point.y
    }

    private var stretch: CGFloat {
        scrubbed == nil ? 1 : PillMetrics.scrubStretch
    }
}
