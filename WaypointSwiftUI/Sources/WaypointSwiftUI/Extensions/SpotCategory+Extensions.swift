import SwiftUI

import WaypointFoundation

/// Domenemodellene vet ingenting om farger eller SF Symbols. UI-laget legger til hvordan de *ser ut* her.
extension SpotCategory {

    var color: Color {
        switch self {
        case .food:
            .waypointOrange
        case .sight:
            .waypointBlue
        case .activity:
            .waypointPurple
        case .nature:
            .waypointGreen
        case .nightlife:
            .waypointPink
        case .hiddenGem:
            .waypointYellow
        }
    }

    var symbolName: String {
        switch self {
        case .food:
            "fork.knife"
        case .sight:
            "binoculars.fill"
        case .activity:
            "ticket.fill"
        case .nature:
            "leaf.fill"
        case .nightlife:
            "music.note"
        case .hiddenGem:
            "sparkles"
        }
    }
}
