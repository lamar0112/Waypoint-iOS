import WaypointFoundation

/// De tre sidene i velkomsten, i rekkefølge.
enum WelcomePage: Int, CaseIterable, Identifiable {
    case collect
    case checkIn
    case gettingThere

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .collect:
            "Save the spots worth the trip"
        case .checkIn:
            "Be there to check in"
        case .gettingThere:
            "Know how to get there"
        }
    }

    var message: String {
        switch self {
        case .collect:
            "Pin the places you want to go. Nearby Walk suggests a short outing from the places you save."
        case .checkIn:
            "Check in within \(Int(CheckInRule.maximumDistanceInMeters)) m. Add a note or photo to your journal, then turn the visit into a postcard."
        case .gettingThere:
            "Every spot shows the weather right now and nearby public transport departures. Waypoint uses your location while the app is open to show distances, enable check-ins and rank nearby searches. Nearby searches send rounded coordinates to Entur; weather requests send spot coordinates to MET Norway. Waypoint does not keep a location history."
        }
    }

    var next: WelcomePage? {
        WelcomePage(rawValue: rawValue + 1)
    }
}
