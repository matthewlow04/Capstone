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
    @ScaledMetric(relativeTo: .caption) private var labelHeight: CGFloat = 16

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            ForEach(CapstoneTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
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
            .background {
                if isSelected {
                    Capsule()
                        .fill(DesignSystem.Colors.glassFillStrong)
                        .overlay {
                            Capsule().strokeBorder(DesignSystem.Colors.glassStroke)
                        }
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
