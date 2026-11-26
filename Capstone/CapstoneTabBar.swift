import SwiftUI

enum CapstoneTab: String, CaseIterable {
    case control = "Control"
    case missions = "Missions"

    func icon(isSelected: Bool) -> Image {
        let state = isSelected ? "Active" : "Inactive"
        return Image("TabBar/\(rawValue)\(state)")
    }
}

struct CapstoneTabBar: View {
    @Binding var selection: CapstoneTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection
    @ScaledMetric(relativeTo: .caption) private var labelHeight: CGFloat = 16

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            ForEach(CapstoneTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
        .background { selectionHighlight }
        .padding(7)
        .frame(maxWidth: 358)
        .background {
            Capsule()
                .fill(DesignSystem.Colors.glassFillStrong)
                .overlay {
                    Capsule().fill(
                        LinearGradient(
                            stops: [
                                .init(color: DesignSystem.Colors.glassSheen, location: 0),
                                .init(color: .clear, location: 0.45)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .overlay {
                    Capsule().strokeBorder(DesignSystem.Colors.glassStroke)
                }
                .background(.ultraThinMaterial.opacity(0.15), in: .capsule)
        }
        .shadow(color: .black.opacity(0.45), radius: 15, y: 10)
        .accessibilityElement(children: .contain)
    }

    private var selectionHighlight: some View {
        GeometryReader { geometry in
            let gap = DesignSystem.Spacing.space1
            let cellWidth = max(0, (geometry.size.width - gap) / 2)
            let selectedIndex = selection == .control ? 0 : 1
            let visualIndex = layoutDirection == .leftToRight ? selectedIndex : 1 - selectedIndex

            Capsule()
                .fill(DesignSystem.Colors.glassFillStrong)
                .overlay {
                    Capsule().strokeBorder(DesignSystem.Colors.glassStroke)
                }
                .frame(width: cellWidth, height: geometry.size.height)
                .position(
                    x: cellWidth / 2 + CGFloat(visualIndex) * (cellWidth + gap),
                    y: geometry.size.height / 2
                )
                .animation(reduceMotion ? nil : .smooth(duration: 0.28), value: selection)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func tabButton(_ tab: CapstoneTab) -> some View {
        let isSelected = tab == selection
        let labelColor = isSelected ? DesignSystem.Colors.ink : DesignSystem.Colors.inkSubtle
        let iconColor = isSelected ? DesignSystem.Colors.accent : DesignSystem.Colors.inkSubtle

        return Button {
            selection = tab
        } label: {
            VStack(spacing: 2) {
                tab.icon(isSelected: isSelected)
                    .renderingMode(.template)
                    .foregroundStyle(iconColor)
                    .accessibilityHidden(true)
                Text(tab.rawValue)
                    .font(DesignSystem.Typography.caption.font)
                    .lineLimit(1)
                    .frame(minHeight: labelHeight)
                    .foregroundStyle(labelColor)
            }
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .padding(.vertical, DesignSystem.Spacing.space2)
            .frame(maxWidth: .infinity, minHeight: 58)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
