import SwiftUI

struct MissionSegments<Option: RawRepresentable & Hashable>: View where Option.RawValue == String {
    let options: [Option]
    @Binding var selection: Option

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            ForEach(options, id: \.self) { period in
                let isSelected = period == selection
                Button {
                    selection = period
                } label: {
                    Text(period.rawValue)
                        .font(.custom("DMSans-Medium", size: 14, relativeTo: .subheadline))
                        .foregroundStyle(isSelected ? DesignSystem.Colors.ink : DesignSystem.Colors.inkMuted)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(DesignSystem.Colors.glassFillStrong)
                                    .overlay { Capsule().strokeBorder(DesignSystem.Colors.glassStroke) }
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(5)
        .glassSurface(in: Capsule(), sheen: false, shadow: false)
        .accessibilityElement(children: .contain)
    }
}

struct MissionStatusChip: View {
    let status: MissionViewModel.Status

    var body: some View {
        let icon: String = switch status {
        case .completed: "CompletedDot"
        case .returned: "ReturnedDot"
        case .aborted: "AbortedDot"
        }

        return HStack(spacing: DesignSystem.Spacing.space2) {
            Image("Mission/\(icon)")
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(status.rawValue)
                .typography(.label)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, DesignSystem.Spacing.space1)
        .frame(minHeight: 28)
        .glassSurface(in: Capsule(), shadow: false)
    }
}

struct MissionStats: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title2) private var statValueHeight: CGFloat = 26

    let items: [(value: String, label: String)]

    var body: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DesignSystem.Spacing.space2))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 0))

        return layout {
            ForEach(items.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 0) {
                    Text(items[index].value)
                        .font(DesignSystem.Typography.metricSmall.proportionalFont)
                        .tracking(-0.22)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(height: statValueHeight)
                    Text(items[index].label)
                        .typography(.caption)
                        .foregroundStyle(DesignSystem.Colors.inkMuted)
                        .frame(minHeight: 16)
                }
                .padding(.leading, !stacked && index > 0 ? DesignSystem.Spacing.space3 : 0)
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .leading) {
                    if !stacked && index > 0 {
                        Rectangle()
                            .fill(DesignSystem.Colors.divider)
                            .frame(width: 1)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, 13)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(DesignSystem.Colors.divider)
                .frame(height: 1)
                .accessibilityHidden(true)
        }
    }
}
