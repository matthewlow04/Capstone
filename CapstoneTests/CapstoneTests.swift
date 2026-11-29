import Foundation
import Testing
@testable import Capstone

struct CapstoneTests {
    @MainActor
    @Test func missionDerivesCountsAndLogFromRelatedRows() throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let mission = try decoder.decode(MissionRecords.Mission.self, from: Data("""
        {"id":11,"user_id":20,"vehicle_id":30,"location":"Harbour","status":"completed",
         "start_time":"2026-11-22T14:00:00Z","end_time":"2026-11-22T14:10:00Z"}
        """.utf8))
        let detections = try decoder.decode([MissionRecords.WasteDetection].self, from: Data("""
        [{"id":1,"mission_id":11,"object_type":"plastic_bottle","success":false},
         {"id":2,"mission_id":11,"object_type":"can","success":true},
         {"id":3,"mission_id":11,"object_type":"wrapper","success":true},
         {"id":4,"mission_id":12,"object_type":"can","success":true}]
        """.utf8))
        let attempts = try decoder.decode([MissionRecords.CollectionAttempt].self, from: Data("""
        [{"id":1,"waste_detection_id":1,"success":false,"failure_reason":"Missed"},
         {"id":2,"waste_detection_id":1,"success":true},
         {"id":3,"waste_detection_id":1,"success":true},
         {"id":4,"waste_detection_id":3,"success":false}]
        """.utf8))
        let alerts = try decoder.decode([MissionRecords.Alert].self, from: Data("""
        [{"id":1,"mission_id":11,"vehicle_id":30,"type":"weak_signal","severity":"warning"},
         {"id":2,"vehicle_id":30,"type":"weak_signal"},
         {"id":3,"mission_id":12,"vehicle_id":30,"type":"weak_signal"}]
        """.utf8))
        let model = MissionViewModel(records: .init(mission: [mission], waste_detection: detections,
                                                    collection_attempt: attempts, telemetry: [], alerts: alerts))
        model.period = .allTime
        let item = try #require(model.recentMissions.first)
        #expect(item.id == 11)
        #expect(item.row.user_id == 20)
        #expect(item.duration == "10 min")
        #expect(item.details.itemCount == 2)
        #expect(item.details.collection.map(\.label) == ["can", "plastic bottle"])
        #expect(item.details.alertCount == 1)
        #expect(item.details.events.filter { $0.title.hasPrefix("Collection failed") }.count == 2)
        #expect(item.details.distanceMeters == nil)
        #expect(item.details.averageSpeed == nil)
        #expect(model.summary.collected == "2")
        #expect(model.summary.alerts == "1")

        let detail = MissionDetailViewModel(mission: item)
        detail.logFilter = .garbageCollected
        #expect(detail.events.count == 2)
        #expect(detail.logCount == "2 items collected")
    }

    @MainActor
    @Test func telemetryUsesTimestampOrderAndAvoidsGaps() throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let mission = try decoder.decode(MissionRecords.Mission.self, from: Data("""
        {"id":11,"user_id":20,"vehicle_id":30}
        """.utf8))
        let telemetry = try decoder.decode([MissionRecords.Telemetry].self, from: Data("""
        [{"id":3,"mission_id":11,"battery_level":72,"speed":4,"latitude":43.64,"longitude":-79.39,"recorded_at":"2026-11-22T14:03:00Z"},
         {"id":1,"mission_id":11,"battery_level":90,"speed":2,"latitude":43.63,"longitude":-79.40,"recorded_at":"2026-11-22T14:00:00Z"},
         {"id":2,"mission_id":11,"recorded_at":"2026-11-22T14:01:00Z"}]
        """.utf8))
        let details = MissionDetails(mission: mission, waste_detection: [], collectionAttemptsByWasteDetectionID: [:],
                                     telemetry: telemetry, alerts: [])
        #expect(details.batteryDrop == 18)
        #expect(details.averageSpeed == 3)
        #expect(details.distanceMeters == nil)

        let continuous = MissionDetails(mission: mission, waste_detection: [], collectionAttemptsByWasteDetectionID: [:],
                                        telemetry: telemetry.filter { $0.id != 2 }, alerts: [])
        #expect((continuous.distanceMeters ?? 0) > 1_000)
    }
}
