import SwiftUI

import WaypointFoundation

/// Domenemodellene vet ingenting om farger eller SF Symbols. UI-laget legger til hvordan de *ser ut* her.
extension WeatherSnapshot {

    /// Et SF Symbol for været, med måne i stedet for sol om natten.
    /// Vises med `.symbolRenderingMode(.multicolor)`, så sola er gul og regnet blått.
    var symbolName: String {
        switch condition {
        case .clear:
            isNight ? "moon.stars.fill" : "sun.max.fill"
        case .fair, .partlyCloudy:
            isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        case .cloudy:
            "cloud.fill"
        case .fog:
            "cloud.fog.fill"
        case .lightRain:
            "cloud.drizzle.fill"
        case .rain:
            "cloud.rain.fill"
        case .heavyRain:
            "cloud.heavyrain.fill"
        case .sleet:
            "cloud.sleet.fill"
        case .snow:
            "cloud.snow.fill"
        case .thunder:
            "cloud.bolt.rain.fill"
        }
    }
}
