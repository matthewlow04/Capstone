import Foundation

extension MissionRecords {
    static let previewDate = previewTime("2026-11-22T23:00:00Z")

    static var previewCalendar: Calendar {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = .gmt
        return calendar
    }

    static let preview: Self = {
        let examples: [(mission: Mission, counts: [(String, Int)], startBattery: Double, endBattery: Double, speed: Double)] = [
            (.init(id: 1, user_id: 1, vehicle_id: 1, location: "Harbourfront West sweep", status: "completed",
                   start_time: previewTime("2026-11-22T14:14:00Z"), end_time: previewTime("2026-11-22T15:01:00Z"),
                   notes: "Back at dock", created_at: nil),
             [("Plastic bottles", 9), ("Bags and film", 7), ("Wrappers", 6), ("Cans", 5), ("Other", 4)], 95, 58, 1.6),
            (.init(id: 2, user_id: 1, vehicle_id: 1, location: "Marina Basin", status: "returned",
                   start_time: previewTime("2026-11-20T12:55:00Z"), end_time: previewTime("2026-11-20T13:33:00Z"),
                   notes: "Bin full", created_at: nil),
             [("Plastic bottles", 14), ("Bags and film", 11), ("Cups and lids", 8), ("Cans", 5), ("Other", 4)], 91, 62, 1.8),
            (.init(id: 3, user_id: 1, vehicle_id: 1, location: "Sunnyside Beach", status: "aborted",
                   start_time: previewTime("2026-11-19T19:40:00Z"), end_time: previewTime("2026-11-19T19:52:00Z"),
                   notes: "No signal · returned to dock on its own", created_at: nil),
             [("Plastic bottles", 2), ("Bags and film", 2), ("Wrappers", 1), ("Other", 1)], 86, 77, 2.1)
        ]
        var waste_detection: [WasteDetection] = []
        var collection_attempt: [CollectionAttempt] = []
        var telemetry: [Telemetry] = []
        for example in examples {
            let start = example.mission.start_time ?? previewDate
            let end = example.mission.end_time ?? start
            let types = example.counts.flatMap { type, count in Array(repeating: type, count: count) }
            for (index, type) in types.enumerated() {
                let id = waste_detection.count + 1
                let seconds = end.timeIntervalSince(start) * Double(index + 1) / Double(types.count + 1)
                let detected_at = start.addingTimeInterval(seconds)
                waste_detection.append(.init(id: id, mission_id: example.mission.id, object_type: type,
                                        confidence: nil, accepted: true, success: true, latitude: nil, longitude: nil,
                                        image_url: nil, detected_at: detected_at))
                collection_attempt.append(.init(id: collection_attempt.count + 1, waste_detection_id: id, success: true,
                                      failure_reason: nil, start_time: detected_at, end_time: detected_at.addingTimeInterval(2)))
            }
            for index in 0...1 {
                let startSample = index == 0
                telemetry.append(.init(
                    id: telemetry.count + 1, mission_id: example.mission.id,
                    battery_level: startSample ? example.startBattery : example.endBattery,
                    latitude: 43.63, longitude: -79.40 + Double(index * (4 - example.mission.id)) * 0.01,
                    speed: example.speed, vehicle_status: nil, recorded_at: startSample ? start : end
                ))
            }
        }
        let alerts = [
            Alert(id: 1, mission_id: 1, vehicle_id: 1, type: "weak_signal", severity: "warning",
                  message: "2 bars · kept cleaning", acknowledged: nil,
                  created_at: previewTime("2026-11-22T14:33:00Z"), resolved_at: nil),
            Alert(id: 2, mission_id: 2, vehicle_id: 1, type: "bin_full", severity: "warning",
                  message: "Returning to dock", acknowledged: nil,
                  created_at: previewTime("2026-11-20T13:31:00Z"), resolved_at: nil),
            Alert(id: 3, mission_id: 3, vehicle_id: 1, type: "connection_lost", severity: "critical",
                  message: "Held position · retrying", acknowledged: nil,
                  created_at: previewTime("2026-11-19T19:51:00Z"), resolved_at: nil)
        ]
        return Self(mission: examples.map(\.mission), waste_detection: waste_detection, collection_attempt: collection_attempt,
                    telemetry: telemetry, alerts: alerts)
    }()

    private static func previewTime(_ value: String) -> Date {
        guard let date = try? Date(value, strategy: .iso8601) else {
            preconditionFailure("Invalid preview timestamp: \(value)")
        }
        return date
    }
}
