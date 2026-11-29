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

    var mode: Mode = .autonomous
    var showsDetectionLog = false
    private(set) var detectionLog: DetectionLog?

    let boatID = "SKIMMER-01"
    let missionName = "Harbourfront West"
    let operatingStatus = "Cleaning · Auto"

    let batteryLevel = "78"
    let binLevel = "62"
    let speed = "1.8"
    let speedUnit = "km"
    let elapsedTime = "23 min in"

    let cameraName = "Bow camera"
    let cameraDelay = "0.4 s delay"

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
    var showsMessage = false
    private(set) var messageTitle = ""
    private(set) var messageBody = ""

    var cameraStatus: String {
        "Live · \(cameraName)"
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
