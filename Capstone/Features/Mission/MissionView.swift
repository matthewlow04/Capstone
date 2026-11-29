import SwiftUI

struct MissionView: View {
    @ScaledMetric(relativeTo: .largeTitle) private var summaryValueHeight: CGFloat = 36
    @State private var viewModel = MissionViewModel(
        records: .preview,
        referenceDate: MissionRecords.previewDate,
        calendar: MissionRecords.previewCalendar
    )

    let onSelectMission: (MissionViewModel.Mission) -> Void

    private let cardShape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
                header
                GlassSegmentedControl(options: MissionViewModel.Period.allCases, selection: $viewModel.period, title: \.rawValue)
                    .accessibilityLabel("Mission summary period")
                summaryCard(viewModel.summary)

                Text("Recent")
                    .typography(.title)
                    .frame(minHeight: 28)
                    .accessibilityAddTraits(.isHeader)

                ForEach(viewModel.recentMissions) { mission in
                    Button {
                        onSelectMission(mission)
                    } label: {
                        missionCard(mission)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Opens the mission details")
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

    private func summaryCard(_ summary: MissionViewModel.Summary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.space2) {
                Text(summary.title)
                    .typography(.label)
                Spacer(minLength: 0)
                Text(summary.alerts == "1" ? "1 alert" : "\(summary.alerts) alerts")
                    .typography(.caption)
            }
            .foregroundStyle(DesignSystem.Colors.inkMuted)
            .frame(minHeight: 18)

            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.space1) {
                Text(summary.collected)
                    .font(DesignSystem.Typography.metric.proportionalFont)
                    .tracking(-0.68)
                Text(summary.collected == "1" ? "item" : "items")
                    .font(.custom("DMSans-Medium", size: 15, relativeTo: .body))
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(height: summaryValueHeight)
            .padding(.top, DesignSystem.Spacing.space1)
            .padding(.bottom, DesignSystem.Spacing.space3)
            .accessibilityElement(children: .combine)

            barChart(summary.barHeights)

            MissionStats(items: [
                (summary.missions, "Missions"),
                (summary.onWater, "On water"),
                (summary.covered, "Covered")
            ])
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
                MissionRouteThumbnail(route: mission.details.route, isAborted: mission.status == .aborted)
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

                    MissionStatusChip(status: mission.status, label: mission.statusLabel)
                        .padding(.top, 10)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            MissionStats(items: [
                (mission.details.itemCount.formatted(), "Items"),
                (mission.duration, "Duration"),
                (mission.distance, "Distance"),
                (mission.details.alertCount.formatted(), "Alerts")
            ])
        }
        .multilineTextAlignment(.leading)
        .padding(17)
        .glassSurface(in: cardShape)
        .contentShape(cardShape)
        .accessibilityElement(children: .combine)
    }
}
