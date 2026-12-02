import CoreLocation
import Foundation
import Observation

@MainActor
@Observable
final class ControlViewModel {
    enum Mode: String {
        case autonomous = "Autonomous"
        case manual = "Manual"
    }

    struct DetectionLog {
        let accepted: Bool
        let success: Bool
    }

    struct MissionLocation: Identifiable {
        let name: String
        let detail: String
        let coordinate: CLLocationCoordinate2D?

        var id: String { name }

        init(name: String, detail: String, coordinate: CLLocationCoordinate2D? = nil) {
            self.name = name
            self.detail = detail
            self.coordinate = coordinate
        }
    }

    struct ActiveMission {
        let name: String
        let location: MissionLocation
        let startedAt: Date
    }

    let savedLocations = [
        MissionLocation(name: "Harbourfront West", detail: "Last used Nov 22 · 3.4 km route"),
        MissionLocation(name: "Marina Basin", detail: "Last used Nov 20 · 2.1 km route"),
        MissionLocation(name: "Sunnyside Beach", detail: "Last used Nov 19 · 0.8 km route")
    ]
    var draftMissionName = ""
    private(set) var activeMission: ActiveMission?
    private(set) var customLocation: MissionLocation?
    private var selectedLocationID: MissionLocation.ID?

    var locations: [MissionLocation] {
        guard let customLocation else { return savedLocations }
        return savedLocations + [customLocation]
    }

    var selectedLocation: MissionLocation {
        locations.first { $0.id == selectedLocationID } ?? savedLocations[0]
    }

    private let raspberryPi: RaspberryPiClient

    init(raspberryPi: RaspberryPiClient? = nil) {
        self.raspberryPi = raspberryPi ?? .boatClient()
    }

    var mode: Mode = .autonomous {
        didSet {
            if mode != oldValue { stopSteering() }
        }
    }
    var showsDetectionLog = false {
        didSet {
            if showsDetectionLog { stopSteering() }
        }
    }
    private(set) var detectionLog: DetectionLog?

    let boatID = "Raspberry Pi"
    var missionName: String { activeMission?.name ?? selectedLocation.name }
    let operatingStatus = "Cleaning · Auto"

    let batteryLevel = "78"
    let binLevel = "62"
    let speed = "1.8"
    let speedUnit = "km"
    let elapsedTime = "23 min in"

    let cameraName = "Bow camera"

    let alertCount = "3"
    var activeAlerts: String { "\(alertCount) active" }
    var manualBoatLabel: String { "\(boatID) · MANUAL" }
    let manualSpeed = "1.4"
    let manualSpeedUnit = "kn"
    let throttle = "Throttle 40%"
    let detectionCaption = "LATEST DETECTION · 12 S AGO"
    let detectionTitle = "Plastic bottle"
    let detectionPosition = "8 m ahead · port"
    let detectionConfidencePercentage = "92%"
    var detectionConfidence: String { "\(detectionConfidencePercentage) match" }
    var detectionCameraSource: String { "\(cameraName) · 9:41 AM" }
    let signalAlertTitle = "Weak signal"
    let signalAlertDetail = "2 bars · video may lag"
    let debrisAlertTitle = "Debris cluster ahead"
    let debrisAlertDetail = "In 12 m · slowing to collect"

    var showsCamera = false
    var showsMessage = false {
        didSet {
            if showsMessage { stopSteering() }
        }
    }
    private(set) var messageTitle = ""
    private(set) var messageBody = ""

    func cameraSocket(accessKey: String) throws -> URLSessionWebSocketTask {
        try raspberryPi.cameraSocket(accessKey: accessKey)
    }

    var steeringConnection: RaspberryPiClient.SteeringConnection {
        raspberryPi.steeringConnection
    }

    var canSteer: Bool {
        activeMission != nil && mode == .manual && isPiConnected && !showsDetectionLog && !showsMessage
    }

    var isPiConnected: Bool { steeringConnection == .connected }

    func selectLocation(_ location: MissionLocation) {
        selectedLocationID = location.id
    }

    func setCustomLocation(_ coordinate: CLLocationCoordinate2D) {
        let location = MissionLocation(
            name: "Pinned location",
            detail: coordinate.latitude.formatted(.number.precision(.fractionLength(4))) +
                "°, " + coordinate.longitude.formatted(.number.precision(.fractionLength(4))) + "°",
            coordinate: coordinate
        )
        customLocation = location
        selectLocation(location)
    }

    func connectToPi() {
        raspberryPi.connectSteering()
    }

    func startMission(at date: Date = .now) {
        guard isPiConnected, activeMission == nil else { return }
        let name = draftMissionName.trimmingCharacters(in: .whitespacesAndNewlines)
        let location = selectedLocation
        mode = .autonomous
        activeMission = ActiveMission(name: name.isEmpty ? location.name : name, location: location, startedAt: date)
    }

    func steer(x: Double, y: Double) {
        guard canSteer else { return }
        raspberryPi.steer(x: x, y: y)
    }

    func stopSteering() {
        raspberryPi.stopSteering()
    }

    func disconnectSteering() {
        raspberryPi.disconnectSteering()
    }

    func emergencyStop() {
        switch steeringConnection {
        case .connecting, .connected, .disconnecting:
            disconnectSteering()
        case .disconnected, .failed:
            previewCommand("Emergency stop")
        }
    }

    func saveDetectionLog(accepted: Bool, success: Bool) {
        detectionLog = DetectionLog(accepted: accepted, success: success)
        showsDetectionLog = false
    }

    func showAllAlerts() {
        showMessage(
            "Alerts",
            "\(signalAlertTitle) · 2 bars, video may lag\n\n\(debrisAlertTitle) · In 12 m, slowing to collect"
        )
    }

    func previewCommand(_ title: String) {
        showMessage(title, "Boat commands are unavailable in this preview.")
    }

    func showMessage(_ title: String, _ body: String) {
        messageTitle = title
        messageBody = body
        showsMessage = true
    }
}
