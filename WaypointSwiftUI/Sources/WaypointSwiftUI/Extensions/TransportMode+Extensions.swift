import SwiftUI

import WaypointFoundation

/// Domenemodellene vet ingenting om farger eller SF Symbols. UI-laget legger til hvordan de *ser ut* her.
extension TransportMode {

    var symbolName: String {
        switch self {
        case .bus:
            "bus.fill"
        case .tram:
            "tram.fill"
        case .metro:
            "tram.fill.tunnel"
        case .rail:
            "train.side.front.car"
        case .water:
            "ferry.fill"
        case .air:
            "airplane"
        case .coach:
            "bus.doubledecker.fill"
        case .unknown:
            "figure.walk"
        }
    }

    /// Omtrent fargene norsk kollektivtrafikk bruker, så merkene føles kjente.
    ///
    /// Linjenummeret er hvit tekst på denne fargen, så hver farge er mørk nok til å gi
    /// minst 4,5:1 i kontrast (WCAG 2.2, kriterium 1.4.3). Målt: 4,6–5,0:1.
    var color: Color {
        switch self {
        case .bus, .coach:
            Color(red: 0.86, green: 0.20, blue: 0.20)
        case .tram:
            Color(red: 0.13, green: 0.42, blue: 0.85)
        case .metro:
            Color(red: 0.75, green: 0.33, blue: 0.04)
        case .rail:
            Color(red: 0.10, green: 0.52, blue: 0.28)
        case .water:
            Color(red: 0.05, green: 0.50, blue: 0.60)
        case .air, .unknown:
            Color(red: 0.45, green: 0.45, blue: 0.47)
        }
    }
}
