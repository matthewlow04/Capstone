import Foundation

// Collections and row properties use the database table and column names.
struct MissionRecords {
    let mission: [Mission]
    let waste_detection: [WasteDetection]
    let collection_attempt: [CollectionAttempt]
    let telemetry: [Telemetry]
    let alerts: [Alert]

    // Decode API timestamps using the API's date strategy, for example .iso8601 for ISO-8601 strings.
    struct Mission: Decodable {
        let id: Int
        let user_id: Int
        let vehicle_id: Int
        let location: String?
        let status: String?
        let start_time: Date?
        let end_time: Date?
        let notes: String?
        let created_at: Date?
    }

    struct WasteDetection: Decodable {
        let id: Int
        let mission_id: Int
        let object_type: String?
        let confidence: Double?
        let accepted: Bool?
        let success: Bool?
        let latitude: Double?
        let longitude: Double?
        let image_url: String?
        let detected_at: Date?

        var displayType: String {
            let label = object_type?.replacingOccurrences(of: "_", with: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return label.flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown type"
        }
    }

    struct CollectionAttempt: Decodable {
        let id: Int
        let waste_detection_id: Int
        let success: Bool?
        let failure_reason: String?
        let start_time: Date?
        let end_time: Date?
    }

    struct Telemetry: Decodable {
        let id: Int
        let mission_id: Int
        let battery_level: Double?
        let latitude: Double?
        let longitude: Double?
        let speed: Double?
        let vehicle_status: String?
        let recorded_at: Date?
    }

    struct Alert: Decodable {
        let id: Int
        let mission_id: Int?
        let vehicle_id: Int
        let type: String?
        let severity: String?
        let message: String?
        let acknowledged: Bool?
        let created_at: Date?
        let resolved_at: Date?
    }
}
