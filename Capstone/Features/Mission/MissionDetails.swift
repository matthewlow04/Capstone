import CoreLocation
import Foundation

struct MissionDetails {
    struct Collection: Identifiable {
        let label: String
        let count: Int

        var id: String { label }
    }

    struct Event: Identifiable {
        enum Kind: String {
            case start, collected, wave, signalWarning, warning, completed, returned, signalDanger, aborted
        }

        let id: String
        let timestamp: Date?
        let title: String
        let detail: String
        let kind: Kind

        var time: String { timestamp?.formatted(date: .omitted, time: .shortened) ?? "—" }
    }

    let batteryDrop: Double?
    let averageSpeed: Double?
    let distanceMeters: Double?
    let route: [CLLocationCoordinate2D?]
    let alertCount: Int
    let collection: [Collection]
    let events: [Event]

    var itemCount: Int { collection.reduce(0) { $0 + $1.count } }

    init(
        mission: MissionRecords.Mission,
        waste_detection: [MissionRecords.WasteDetection],
        collectionAttemptsByWasteDetectionID: [Int: [MissionRecords.CollectionAttempt]],
        telemetry: [MissionRecords.Telemetry],
        alerts: [MissionRecords.Alert]
    ) {
        var log: [Event] = []
        var counts: [String: Collection] = [:]

        if let start = mission.start_time {
            log.append(Event(id: "mission-start", timestamp: start, title: "Mission started", detail: "", kind: .start))
        }

        for detection in waste_detection {
            let attempts = collectionAttemptsByWasteDetectionID[detection.id, default: []]
            let completed = attempts.filter { $0.success != nil }
            let successful = completed.filter { $0.success == true }
            let type = detection.displayType

            // A detection represents one item. Completed attempts take precedence over the detection's stored result.
            if !successful.isEmpty || (completed.isEmpty && detection.success == true) {
                let key = type.lowercased()
                let existing = counts[key]
                counts[key] = Collection(label: existing?.label ?? type, count: (existing?.count ?? 0) + 1)
                let pickupTime = successful.compactMap { $0.end_time ?? $0.start_time }.min()
                log.append(Event(id: "collected-\(detection.id)", timestamp: pickupTime ?? detection.detected_at,
                                 title: "Collected · \(type)", detail: "", kind: .collected))
            } else if detection.accepted == false || completed.isEmpty {
                let title = detection.accepted == false ? "Detection rejected" : "Waste detected"
                log.append(Event(id: "detection-\(detection.id)", timestamp: detection.detected_at,
                                 title: title, detail: type, kind: .wave))
            }

            for attempt in completed where attempt.success == false {
                log.append(Event(id: "attempt-\(attempt.id)", timestamp: attempt.end_time ?? attempt.start_time ?? detection.detected_at,
                                 title: "Collection failed · \(type)", detail: attempt.failure_reason ?? "", kind: .warning))
            }
        }

        for alert in alerts {
            let type = alert.type?.replacingOccurrences(of: "_", with: " ")
            let severity = alert.severity?.lowercased()
            let signal = type?.lowercased().contains("signal") == true || type?.lowercased().contains("connection") == true
            let kind: Event.Kind
            switch severity {
            case "critical", "error", "danger": kind = signal ? .signalDanger : .aborted
            case "warning": kind = signal ? .signalWarning : .warning
            default: kind = .wave
            }
            let title = type.map { $0.prefix(1).uppercased() + $0.dropFirst() } ?? "Alert"
            log.append(Event(id: "alert-\(alert.id)", timestamp: alert.created_at, title: title,
                             detail: alert.message ?? "", kind: kind))
        }

        if let end = mission.end_time {
            let (title, kind): (String, Event.Kind)
            switch mission.status?.lowercased() {
            case "completed": (title, kind) = ("Mission completed", .completed)
            case "returned": (title, kind) = ("Returned to dock", .returned)
            case "aborted": (title, kind) = ("Mission aborted", .aborted)
            default: (title, kind) = ("Mission ended", .wave)
            }
            log.append(Event(id: "mission-end", timestamp: end, title: title, detail: mission.notes ?? "", kind: kind))
        }

        self.events = log.sorted { ($0.timestamp ?? .distantFuture) < ($1.timestamp ?? .distantFuture) }
        self.collection = counts.values.sorted {
            $0.count == $1.count ? $0.label.localizedStandardCompare($1.label) == .orderedAscending : $0.count > $1.count
        }
        alertCount = alerts.count

        let ordered = telemetry.filter { $0.recorded_at != nil }.sorted {
            ($0.recorded_at ?? .distantPast) < ($1.recorded_at ?? .distantPast)
        }
        let batteries = ordered.compactMap(\.battery_level).filter(\.isFinite)
        if batteries.count >= 2, let start = batteries.first, let end = batteries.last {
            batteryDrop = start - end
        } else {
            batteryDrop = nil
        }
        let speeds = ordered.compactMap(\.speed).filter { $0.isFinite && $0 >= 0 }
        averageSpeed = speeds.isEmpty ? nil : speeds.reduce(0, +) / Double(speeds.count)

        let locations = ordered.map { sample -> CLLocation? in
            guard let latitude = sample.latitude, let longitude = sample.longitude,
                  CLLocationCoordinate2DIsValid(CLLocationCoordinate2D(latitude: latitude, longitude: longitude)) else { return nil }
            return CLLocation(latitude: latitude, longitude: longitude)
        }
        route = locations.map { $0?.coordinate }
        let segments = zip(locations, locations.dropFirst()).compactMap { start, end -> Double? in
            guard let start, let end else { return nil }
            return end.distance(from: start)
        }
        distanceMeters = segments.isEmpty ? nil : segments.reduce(0, +)
    }
}
