import Observation

@MainActor
@Observable
final class MissionDetailViewModel {
    enum LogFilter: String, CaseIterable {
        case allEvents = "All events"
        case garbageCollected = "Garbage collected"
    }

    let mission: MissionViewModel.Mission
    var logFilter: LogFilter = .allEvents

    init(mission: MissionViewModel.Mission) {
        self.mission = mission
    }

    var events: [MissionDetails.Event] {
        switch logFilter {
        case .allEvents: mission.details.events
        case .garbageCollected: mission.details.events.filter { $0.kind == .collected }
        }
    }

    var logCount: String {
        switch logFilter {
        case .allEvents: "\(events.count) events"
        case .garbageCollected: "\(events.count) pickups · \(mission.details.itemCount) items"
        }
    }
}
