import Foundation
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

    var batteryDrop: String { format(mission.details.batteryDrop) }
    var averageSpeed: String { format(mission.details.averageSpeed) }

    private func format(_ value: Double?) -> String {
        value?.formatted(.number.precision(.fractionLength(0...2))) ?? "—"
    }

    var logCount: String {
        switch logFilter {
        case .allEvents: "\(events.count) events"
        case .garbageCollected: "\(mission.collected) collected"
        }
    }
}
