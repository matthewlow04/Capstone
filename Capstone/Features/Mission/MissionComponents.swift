import CoreLocation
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
    let status: MissionViewModel.Status?
    let label: String

    var body: some View {
        let icon: String? = switch status {
        case .completed: "CompletedDot"
        case .returned: "ReturnedDot"
        case .aborted: "AbortedDot"
        case nil: nil
        }

        return HStack(spacing: DesignSystem.Spacing.space2) {
            Group {
                if let icon {
                    Image("Mission/\(icon)")
                } else {
                    Circle().fill(DesignSystem.Colors.inkMuted)
                }
            }
            .frame(width: 8, height: 8)
            .accessibilityHidden(true)
            Text(label)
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

struct MissionRouteThumbnail: View {
    let route: [CLLocationCoordinate2D?]
    let isAborted: Bool

    var body: some View {
        Canvas { context, size in
            guard let reference = route.compactMap({ $0 }).first else { return }
            let longitudeScale = cos(reference.latitude * .pi / 180)
            let projected = route.map { coordinate -> CGPoint? in
                coordinate.map {
                    CGPoint(x: ($0.longitude - reference.longitude) * longitudeScale,
                            y: reference.latitude - $0.latitude)
                }
            }
            let points = projected.compactMap { $0 }
            let x = points.map(\.x)
            let y = points.map(\.y)
            guard let left = x.min(), let right = x.max(), let top = y.min(), let bottom = y.max() else { return }
            let center = CGPoint(x: (left + right) / 2, y: (top + bottom) / 2)
            let scale = min(size.width - 20, size.height - 20) / max(right - left, bottom - top, 0.000001)
            var path = Path()
            var drawing = false
            for point in projected {
                guard let point else {
                    drawing = false
                    continue
                }
                let scaled = CGPoint(x: size.width / 2 + (point.x - center.x) * scale,
                                     y: size.height / 2 + (point.y - center.y) * scale)
                if drawing { path.addLine(to: scaled) } else { path.move(to: scaled) }
                drawing = true
            }
            context.stroke(path, with: .color(isAborted ? DesignSystem.Colors.danger : DesignSystem.Colors.mapPath),
                           style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 72, height: 72)
        .background(DesignSystem.Colors.mapWater)
        .overlay {
            if !zip(route, route.dropFirst()).contains(where: { $0.0 != nil && $0.1 != nil }) {
                Image(systemName: "location.slash")
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
        }
    }
}
