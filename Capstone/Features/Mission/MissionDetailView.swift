import SwiftUI

struct MissionDetailView: View {
    @ScaledMetric(relativeTo: .largeTitle) private var itemCountHeight: CGFloat = 36
    @ScaledMetric(relativeTo: .caption) private var timeWidth: CGFloat = 52
    @State private var viewModel: MissionDetailViewModel

    private let cardShape = RoundedRectangle(cornerRadius: 24)
    private let onBack: () -> Void

    init(mission: MissionViewModel.Mission, onBack: @escaping () -> Void) {
        _viewModel = State(initialValue: MissionDetailViewModel(mission: mission))
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { viewport in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: DesignSystem.Spacing.space4) {
                    backButton
                    heading
                    summary
                    collectionBreakdown
                    logHeader
                    GlassSegmentedControl(
                        options: MissionDetailViewModel.LogFilter.allCases,
                        selection: $viewModel.logFilter,
                        title: \.rawValue
                    )
                        .accessibilityLabel("Mission log filter")
                    missionLog
                }
                .padding(.horizontal, DesignSystem.Spacing.space4)
                .padding(.top, max(52, viewport.safeAreaInsets.top + DesignSystem.Spacing.space1))
                .padding(.bottom, max(DesignSystem.Spacing.space10, viewport.safeAreaInsets.bottom))
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(.container, edges: .vertical)
        }
        .background {
            ScreenBackground()
                .ignoresSafeArea()
        }
        .foregroundStyle(DesignSystem.Colors.ink)
        .accessibilityAction(.escape) { onBack() }
    }

    private var backButton: some View {
        Button {
            onBack()
        } label: {
            HStack(spacing: DesignSystem.Spacing.space2) {
                Image("MissionDetail/back")
                    .renderingMode(.template)
                    .flipsForRightToLeftLayoutDirection(true)
                    .frame(width: 44, height: 44)
                    .glassSurface(in: Circle())
                    .accessibilityHidden(true)

                Text("Missions")
                    .typography(.label)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back to Missions")
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space1) {
            Text(viewModel.mission.date)
                .typography(.caption)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
                .frame(minHeight: 16)

            Text(viewModel.mission.title)
                .typography(.display)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            MissionStatusChip(status: viewModel.mission.status, label: viewModel.mission.statusLabel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var summary: some View {
        let mission = viewModel.mission
        return VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
            Text("Collected")
                .typography(.label)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
                .frame(minHeight: 18)

            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.space1) {
                Text(mission.details.itemCount.formatted())
                    .font(DesignSystem.Typography.metric.proportionalFont)
                    .tracking(-0.68)
                Text(mission.details.itemCount == 1 ? "item" : "items")
                    .font(.custom("DMSans-Medium", size: 15, relativeTo: .body))
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(height: itemCountHeight)
            .accessibilityElement(children: .combine)

            MissionStats(items: [
                (mission.duration, "Duration"),
                (mission.distance, "Distance"),
                (mission.details.itemCount.formatted(), "Items")
            ])
            MissionStats(items: [
                (viewModel.batteryDrop, "Battery drop"),
                (viewModel.averageSpeed, "Avg speed"),
                (mission.details.alertCount.formatted(), "Alerts")
            ])
        }
        .padding(17)
        .glassSurface(in: cardShape)
    }

    private var collectionBreakdown: some View {
        let collection = viewModel.mission.details.collection
        let largestCount = collection.map(\.count).max() ?? 1

        return VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
            Text("What was collected")
                .typography(.headline)
                .frame(minHeight: 22)
                .accessibilityAddTraits(.isHeader)

            if collection.isEmpty {
                Text("No items collected")
                    .typography(.label)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            ForEach(collection) { item in
                VStack(spacing: DesignSystem.Spacing.space1) {
                    HStack {
                        Text(item.label)
                            .typography(.label)
                        Spacer()
                        Text(item.count.formatted())
                            .typography(.label)
                            .foregroundStyle(DesignSystem.Colors.inkMuted)
                            .monospacedDigit()
                    }

                    Capsule()
                        .fill(DesignSystem.Colors.track)
                        .overlay {
                            GeometryReader { track in
                                Capsule()
                                    .fill(DesignSystem.Colors.accentFill)
                                    .frame(width: track.size.width * CGFloat(item.count) / CGFloat(largestCount))
                            }
                        }
                        .frame(height: 6)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(17)
        .glassSurface(in: cardShape)
    }

    private var logHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Mission log")
                .typography(.headline)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DesignSystem.Spacing.space2)
            Text(viewModel.logCount)
                .typography(.caption)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
                .multilineTextAlignment(.trailing)
        }
        .padding(.top, DesignSystem.Spacing.space2)
    }

    private var missionLog: some View {
        let events = viewModel.events
        return VStack(spacing: 0) {
            if events.isEmpty {
                Text("No events recorded")
                    .typography(.label)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(DesignSystem.Spacing.space4)
            }
            ForEach(events) { event in
                logRow(event)
                if event.id != events.last?.id {
                    Rectangle()
                        .fill(DesignSystem.Colors.divider)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.vertical, 5)
        .glassSurface(in: cardShape)
    }

    private func logRow(_ event: MissionDetails.Event) -> some View {
        let (foreground, tint) = eventColors(event.kind)
        return HStack(spacing: DesignSystem.Spacing.space3) {
            Text(event.time)
                .typography(.caption)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
                .frame(width: timeWidth, alignment: .leading)

            Image("MissionDetail/\(event.kind.rawValue)")
                .renderingMode(.template)
                .foregroundStyle(foreground)
                .frame(width: 36, height: 36)
                .background(tint, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(event.title)
                    .font(.custom("DMSans-SemiBold", size: 15, relativeTo: .body))
                    .lineHeight(.multiple(factor: 20.0 / 15.0))
                if !event.detail.isEmpty {
                    Text(event.detail)
                        .typography(.label)
                        .foregroundStyle(foreground)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, DesignSystem.Spacing.space4)
        .padding(.vertical, DesignSystem.Spacing.space3)
        .accessibilityElement(children: .combine)
    }

    private func eventColors(_ kind: MissionDetails.Event.Kind) -> (Color, Color) {
        switch kind {
        case .start, .wave:
            (DesignSystem.Colors.inkMuted, DesignSystem.Colors.glassFillStrong)
        case .collected:
            (DesignSystem.Colors.accent, DesignSystem.Colors.accentTint)
        case .warning, .signalWarning:
            (DesignSystem.Colors.warning, DesignSystem.Colors.warningTint)
        case .completed, .returned:
            (DesignSystem.Colors.success, DesignSystem.Colors.success.opacity(0.16))
        case .signalDanger, .aborted:
            (DesignSystem.Colors.danger, DesignSystem.Colors.dangerTint)
        }
    }
}
