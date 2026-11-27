import Observation

@MainActor
@Observable
final class ControlViewModel {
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

    let activeAlerts = "3 active"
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
