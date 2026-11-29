import Foundation
import Observation

@MainActor
@Observable
final class MissionViewModel {
    enum Period: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case allTime = "All time"
    }

    enum Status: String, CaseIterable {
        case completed = "Completed"
        case returned = "Returned"
        case aborted = "Aborted"

        var filterTitle: String { rawValue }
    }

    struct Summary {
        let title: String
        let collected: String
        let missions: String
        let onWater: String
        let covered: String
        let alerts: String
        let barHeights: [Double]
    }

    struct Mission: Identifiable {
        let row: MissionRecords.Mission
        let details: MissionDetails

        var id: Int { row.id }
        var dateValue: Date? { row.start_time ?? row.created_at }
        var date: String {
            guard let dateValue else { return "Date unavailable" }
            return dateValue.formatted(.dateTime.month(.abbreviated).day()).uppercased()
                + " · " + dateValue.formatted(date: .omitted, time: .shortened)
        }
        var title: String { row.location ?? "Mission #\(id)" }
        var status: Status? {
            Status.allCases.first { $0.rawValue.caseInsensitiveCompare(row.status ?? "") == .orderedSame }
        }
        var statusLabel: String {
            status?.rawValue ?? row.status?.replacingOccurrences(of: "_", with: " ").capitalized ?? "Status unavailable"
        }
        var durationSeconds: TimeInterval? {
            guard let start = row.start_time, let end = row.end_time, end >= start else { return nil }
            return end.timeIntervalSince(start)
        }
        var duration: String { Self.durationLabel(durationSeconds) }
        var distance: String { Self.distanceLabel(details.distanceMeters) }
        var collected: String { "\(details.itemCount) \(details.itemCount == 1 ? "item" : "items")" }

        static func durationLabel(_ seconds: TimeInterval?) -> String {
            guard let seconds else { return "—" }
            let minutes = Int(seconds / 60)
            return minutes >= 60 ? "\(minutes / 60) h \(minutes % 60) min" : "\(minutes) min"
        }

        static func distanceLabel(_ meters: Double?) -> String {
            guard let meters else { return "—" }
            return (meters / 1000).formatted(.number.precision(.fractionLength(1))) + " km"
        }
    }

    var period: Period = .month
    var statusFilter: Status?

    private let missions: [Mission]
    private let referenceDate: Date
    private let calendar: Calendar

    init(records: MissionRecords, referenceDate: Date = .now, calendar: Calendar = .current) {
        let wasteDetectionsByMissionID = Dictionary(grouping: records.waste_detection, by: \.mission_id)
        let collectionAttemptsByWasteDetectionID = Dictionary(grouping: records.collection_attempt, by: \.waste_detection_id)
        let telemetry = Dictionary(grouping: records.telemetry, by: \.mission_id)
        let alerts = Dictionary(grouping: records.alerts, by: \.mission_id)

        missions = records.mission.map { mission in
            Mission(row: mission, details: MissionDetails(
                mission: mission,
                waste_detection: wasteDetectionsByMissionID[mission.id, default: []],
                collectionAttemptsByWasteDetectionID: collectionAttemptsByWasteDetectionID,
                telemetry: telemetry[mission.id, default: []],
                alerts: alerts[mission.id, default: []]
            ))
        }.sorted { ($0.dateValue ?? .distantPast) > ($1.dateValue ?? .distantPast) }
        self.referenceDate = referenceDate
        self.calendar = calendar
    }

    private var periodMissions: [Mission] {
        let component: Calendar.Component
        switch period {
        case .week: component = .weekOfYear
        case .month: component = .month
        case .allTime: return missions
        }
        guard let window = calendar.dateInterval(of: component, for: referenceDate) else { return [] }
        return missions.filter { mission in
            guard let date = mission.dateValue else { return false }
            return date >= window.start && date < window.end
        }
    }

    var recentMissions: [Mission] {
        guard let statusFilter else { return periodMissions }
        return periodMissions.filter { $0.status == statusFilter }
    }

    var summary: Summary {
        let title: String = switch period {
        case .week: "Collected this week"
        case .month: "Collected in \(referenceDate.formatted(.dateTime.month(.wide)))"
        case .allTime: "Collected all time"
        }
        let missions = periodMissions
        let durations = missions.compactMap(\.durationSeconds)
        let distances = missions.compactMap(\.details.distanceMeters)
        let chartCounts = Dictionary(grouping: missions.compactMap { mission in
            mission.dateValue.map { (calendar.startOfDay(for: $0), mission.details.itemCount) }
        }, by: { $0.0 })
        let counts = chartCounts.keys.sorted().map { day in
            chartCounts[day, default: []].reduce(0) { $0 + $1.1 }
        }
        let maximum = max(counts.max() ?? 0, 1)
        return Summary(
            title: title,
            collected: String(missions.reduce(0) { $0 + $1.details.itemCount }),
            missions: String(missions.count),
            onWater: Mission.durationLabel(durations.isEmpty ? nil : durations.reduce(0, +)),
            covered: Mission.distanceLabel(distances.isEmpty ? nil : distances.reduce(0, +)),
            alerts: missions.reduce(0) { $0 + $1.details.alertCount }.formatted(),
            barHeights: counts.map { 58 * Double($0) / Double(maximum) }
        )
    }
}
