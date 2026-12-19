import SwiftUI

import WaypointFoundation

/// Hvordan radarens «temperatur» ser ut. Fargene går fra kald blå til varm oransje, som på et termometer.
extension RadarWarmth {

    var title: String {
        switch self {
        case .hot:
            "You're here! Check in"
        case .warm:
            "Warm"
        case .cool:
            "Cool"
        case .cold:
            "Cold"
        }
    }

    var color: Color {
        switch self {
        case .hot:
            .waypointOrange
        case .warm:
            .waypointYellow
        case .cool:
            .waypointGreen
        case .cold:
            .waypointBlue
        }
    }
}
