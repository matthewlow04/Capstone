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

        let time: String
        let title: String
        let detail: String
        let kind: Kind

        var id: String { time }
    }

    let batteryUsed: String
    let averageSpeed: String
    let alerts: String
    let collection: [Collection]
    let events: [Event]

    var itemCount: Int { collection.reduce(0) { count, item in count + item.count } }
}

extension MissionDetails {
    static let harbourfront = Self(
        batteryUsed: "37%",
        averageSpeed: "1.6 kn",
        alerts: "3",
        collection: [
            .init(label: "Plastic bottles", count: 9),
            .init(label: "Bags and film", count: 7),
            .init(label: "Wrappers", count: 6),
            .init(label: "Cans", count: 5),
            .init(label: "Other", count: 4)
        ],
        events: [
            .init(time: "9:14 AM", title: "Mission started", detail: "Autonomous · left the dock", kind: .start),
            .init(time: "9:18 AM", title: "Collected · plastic bottle", detail: "Confirmed by you", kind: .collected),
            .init(time: "9:22 AM", title: "Collected · food wrapper", detail: "Auto-confirmed · 96% match", kind: .collected),
            .init(time: "9:25 AM", title: "Debris cluster ahead", detail: "Slowed down to collect", kind: .wave),
            .init(time: "9:27 AM", title: "Collected · 12 items", detail: "Bags, cups and film from the cluster", kind: .collected),
            .init(time: "9:33 AM", title: "Weak signal", detail: "2 bars · kept cleaning", kind: .signalWarning),
            .init(time: "9:38 AM", title: "Collected · plastic bottle", detail: "Confirmed by you", kind: .collected),
            .init(time: "9:41 AM", title: "Not litter · driftwood", detail: "Denied by you · steered around", kind: .wave),
            .init(time: "9:44 AM", title: "Collected · 7 items", detail: "Bags and film near the pier", kind: .collected),
            .init(time: "9:49 AM", title: "Collected · aluminium can", detail: "Auto-confirmed · 91% match", kind: .collected),
            .init(time: "9:55 AM", title: "Obstacle ahead", detail: "Kayak · slowed down", kind: .warning),
            .init(time: "9:58 AM", title: "Collected · 8 items", detail: "Wrappers, cans and a bottle", kind: .collected),
            .init(time: "10:01 AM", title: "Mission completed", detail: "Back at dock · 31 items", kind: .completed)
        ]
    )

    static let marina = Self(
        batteryUsed: "29%",
        averageSpeed: "1.8 kn",
        alerts: "3",
        collection: [
            .init(label: "Plastic bottles", count: 14),
            .init(label: "Bags and film", count: 11),
            .init(label: "Cups and lids", count: 8),
            .init(label: "Cans", count: 5),
            .init(label: "Other", count: 4)
        ],
        events: [
            .init(time: "7:55 AM", title: "Mission started", detail: "Autonomous · left the dock", kind: .start),
            .init(time: "7:59 AM", title: "Collected · 9 items", detail: "Bottles along the east pontoon", kind: .collected),
            .init(time: "8:06 AM", title: "Collected · plastic bag", detail: "Confirmed by you", kind: .collected),
            .init(time: "8:09 AM", title: "Debris cluster ahead", detail: "Slowed down to collect", kind: .wave),
            .init(time: "8:12 AM", title: "Collected · 18 items", detail: "Cups, lids and film from the cluster", kind: .collected),
            .init(time: "8:21 AM", title: "Collected · 13 items", detail: "Bottles and cans by the fuel dock", kind: .collected),
            .init(time: "8:24 AM", title: "Collected · plastic bottle", detail: "Auto-confirmed · 94% match", kind: .collected),
            .init(time: "8:27 AM", title: "Bin nearly full", detail: "88% · heading back soon", kind: .warning),
            .init(time: "8:31 AM", title: "Bin full", detail: "Returning to dock", kind: .warning),
            .init(time: "8:33 AM", title: "Returned to dock", detail: "Bin full · 42 items", kind: .returned)
        ]
    )

    static let sunnyside = Self(
        batteryUsed: "9%",
        averageSpeed: "2.1 kn",
        alerts: "4",
        collection: [
            .init(label: "Plastic bottles", count: 2),
            .init(label: "Bags and film", count: 2),
            .init(label: "Wrappers", count: 1),
            .init(label: "Other", count: 1)
        ],
        events: [
            .init(time: "2:40 PM", title: "Mission started", detail: "Autonomous · left the dock", kind: .start),
            .init(time: "2:43 PM", title: "Collected · plastic bottle", detail: "Confirmed by you", kind: .collected),
            .init(time: "2:46 PM", title: "Collected · 4 items", detail: "Bags and a wrapper near the beach", kind: .collected),
            .init(time: "2:48 PM", title: "Weak signal", detail: "1 bar · kept cleaning", kind: .signalWarning),
            .init(time: "2:49 PM", title: "Collected · plastic bottle", detail: "Auto-confirmed · 89% match", kind: .collected),
            .init(time: "2:50 PM", title: "Weak signal", detail: "0 bars · slowing down", kind: .signalWarning),
            .init(time: "2:51 PM", title: "Connection lost", detail: "Held position · retrying", kind: .signalDanger),
            .init(time: "2:52 PM", title: "Mission aborted", detail: "No signal · returned to dock on its own", kind: .aborted)
        ]
    )
}
