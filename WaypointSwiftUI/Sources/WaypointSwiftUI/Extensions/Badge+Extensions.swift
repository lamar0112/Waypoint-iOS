import SwiftUI

import WaypointFoundation

/// Domenemodellene vet ingenting om farger eller SF Symbols. UI-laget legger til hvordan de *ser ut* her.
extension Badge {

    var symbolName: String {
        switch self {
        case .firstSteps:
            "shoeprints.fill"
        case .bootsOnTheGround:
            "flag.checkered"
        case .collector:
            "square.stack.3d.up.fill"
        case .explorer:
            "map.fill"
        case .foodie:
            "fork.knife"
        case .gemHunter:
            "sparkles"
        case .regular:
            "repeat"
        case .localLegend:
            "crown.fill"
        case .rainOrShine:
            "umbrella.fill"
        case .sunseeker:
            "sun.max.fill"
        case .allRounder:
            "circle.hexagongrid.fill"
        case .shutterbug:
            "camera.fill"
        case .roadTripper:
            "car.fill"
        case .earlyBird:
            "sunrise.fill"
        case .nightOwl:
            "moon.stars.fill"
        }
    }

    var color: Color {
        switch self {
        case .firstSteps, .collector, .rainOrShine:
            .waypointBlue
        case .bootsOnTheGround, .explorer, .allRounder:
            .waypointGreen
        case .foodie, .roadTripper, .earlyBird:
            .waypointOrange
        case .gemHunter, .sunseeker:
            .waypointYellow
        case .regular, .shutterbug:
            .waypointPink
        case .localLegend, .nightOwl:
            .waypointPurple
        }
    }
}
