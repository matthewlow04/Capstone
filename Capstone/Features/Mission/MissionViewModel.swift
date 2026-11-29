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
        case returned = "Returned · bin full"
        case aborted = "Aborted · signal"

        var filterTitle: String {
            switch self {
            case .completed: "Completed"
            case .returned: "Returned"
            case .aborted: "Aborted"
            }
        }
    }

    struct Summary {
        let title: String
        let collected: String
        let missions: String
        let onWater: String
        let covered: String
        let barHeights: [Double]
    }

    struct Mission: Identifiable {
        let date: String
        let title: String
        let status: Status
        let collectedKilograms: String
        let duration: String
        let distance: String
        let details: MissionDetails

        var id: String { title }
        var collected: String { "\(collectedKilograms) kg" }
    }

    var period: Period = .month
    var statusFilter: Status?
    var selectedMission: Mission?

    private let missions = [
        Mission(date: "NOV 22 · 9:14 AM", title: "Harbourfront West sweep", status: .completed,
                collectedKilograms: "6.2", duration: "47 min", distance: "3.4 km", details: .harbourfront),
        Mission(date: "NOV 20 · 7:55 AM", title: "Marina Basin", status: .returned,
                collectedKilograms: "7.9", duration: "38 min", distance: "2.1 km", details: .marina),
        Mission(date: "NOV 19 · 2:40 PM", title: "Sunnyside Beach", status: .aborted,
                collectedKilograms: "1.1", duration: "12 min", distance: "0.8 km", details: .sunnyside)
    ]

    var recentMissions: [Mission] {
        guard let statusFilter else { return missions }
        return missions.filter { $0.status == statusFilter }
    }

    var summary: Summary {
        switch period {
        case .week:
            Summary(title: "Collected this week", collected: "15.2", missions: "3",
                    onWater: "1.6 h", covered: "6.3 km", barHeights: [0, 0, 0, 8, 58, 0, 46])
        case .month, .allTime:
            Summary(title: period == .month ? "Collected in November" : "Collected all time",
                    collected: "48.6", missions: "12", onWater: "9.4 h", covered: "31.2 km",
                    barHeights: [26, 42, 19, 54, 35, 13, 46, 31, 58, 38, 22, 50])
        }
    }
}
