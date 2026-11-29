import SwiftUI

struct MissionView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var summaryValueHeight: CGFloat = 36
    @ScaledMetric(relativeTo: .title2) private var statValueHeight: CGFloat = 26
    @State private var viewModel = MissionViewModel()

    private let cardShape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
                header
                periodPicker
                summaryCard(viewModel.summary)

                Text("Recent")
                    .typography(.title)
                    .frame(minHeight: 28)
                    .accessibilityAddTraits(.isHeader)

                ForEach(viewModel.recentMissions) { mission in
                    Button {
                        viewModel.selectedMission = mission
                    } label: {
                        missionCard(mission)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Opens the mission summary")
                    .accessibilityIdentifier("mission-\(mission.id)")
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .padding(.top, 5)
            .padding(.bottom, 112)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .scrollIndicators(.hidden)
        .foregroundStyle(DesignSystem.Colors.ink)
        .sheet(item: $viewModel.selectedMission) { mission in
            missionSummary(mission)
        }
    }

    private var header: some View {
        HStack {
            Text("Missions")
                .typography(.display)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Menu {
                Button("All statuses") { viewModel.statusFilter = nil }
                ForEach(MissionViewModel.Status.allCases, id: \.self) { status in
                    Button(status.filterTitle) { viewModel.statusFilter = status }
                }
            } label: {
                Image("Mission/Filter")
                    .renderingMode(.template)
                    .foregroundStyle(viewModel.statusFilter == nil ? DesignSystem.Colors.ink : DesignSystem.Colors.accent)
                    .frame(width: 44, height: 44)
                    .glassSurface(in: Circle())
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Filter missions")
            .accessibilityValue(viewModel.statusFilter?.filterTitle ?? "All statuses")
        }
        .frame(minHeight: 44)
    }

    private var periodPicker: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            ForEach(MissionViewModel.Period.allCases, id: \.self) { period in
                let isSelected = period == viewModel.period
                Button {
                    viewModel.period = period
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
        .accessibilityLabel("Mission summary period")
    }

    private func summaryCard(_ summary: MissionViewModel.Summary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(summary.title)
                .typography(.label)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
                .frame(minHeight: 18)

            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.space1) {
                Text(summary.collected)
                    .font(DesignSystem.Typography.metric.proportionalFont)
                    .tracking(-0.68)
                Text("kg")
                    .font(.custom("DMSans-Medium", size: 15, relativeTo: .body))
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(height: summaryValueHeight)
            .padding(.top, DesignSystem.Spacing.space1)
            .padding(.bottom, DesignSystem.Spacing.space3)
            .accessibilityElement(children: .combine)

            barChart(summary.barHeights)

            stats([(summary.missions, "Missions"), (summary.onWater, "On water"), (summary.covered, "Covered")])
                .padding(.top, 14)
        }
        .padding(17)
        .glassSurface(in: cardShape)
    }

    private func barChart(_ heights: [Double]) -> some View {
        HStack(alignment: .bottom, spacing: DesignSystem.Spacing.space1) {
            ForEach(heights.indices, id: \.self) { index in
                UnevenRoundedRectangle(
                    topLeadingRadius: 4,
                    bottomLeadingRadius: 2,
                    bottomTrailingRadius: 2,
                    topTrailingRadius: 4
                )
                .fill(DesignSystem.Colors.accentFill)
                .frame(height: heights[index])
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 64, alignment: .bottom)
        .accessibilityHidden(true)
    }

    private func missionCard(_ mission: MissionViewModel.Mission) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
            HStack(alignment: .top, spacing: DesignSystem.Spacing.space4) {
                Image(mission.status == .aborted ? "Mission/AbortedMap" : "Mission/Map")
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: DesignSystem.Spacing.space1) {
                    Text(mission.date)
                        .typography(.caption)
                        .foregroundStyle(DesignSystem.Colors.inkMuted)
                        .frame(minHeight: 16)

                    Text(mission.title)
                        .typography(.headline)
                        .frame(minHeight: 22)

                    statusChip(mission.status)
                        .padding(.top, 10)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            stats([(mission.collected, "Collected"), (mission.duration, "Duration"), (mission.distance, "Distance")])
        }
        .multilineTextAlignment(.leading)
        .padding(17)
        .glassSurface(in: cardShape)
        .contentShape(cardShape)
        .accessibilityElement(children: .combine)
    }

    private func statusChip(_ status: MissionViewModel.Status) -> some View {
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

    private func stats(_ items: [(value: String, label: String)]) -> some View {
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

    private func missionSummary(_ mission: MissionViewModel.Mission) -> some View {
        NavigationStack {
            ScrollView {
                missionCard(mission)
                    .padding(DesignSystem.Spacing.space4)
            }
            .foregroundStyle(DesignSystem.Colors.ink)
            .background { ScreenBackground().ignoresSafeArea() }
            .navigationTitle("Mission summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { viewModel.selectedMission = nil }
                }
            }
        }
    }
}
