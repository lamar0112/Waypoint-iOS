import Foundation

import WaypointFoundation

extension Spot {

    /// «59.9222°, 10.7521°», vist under kartet på detaljsiden
    var coordinateDescription: String {
        String(format: "%.4f°, %.4f°", latitude, longitude)
    }
}

/// Gjør steder om til ren tekst som kan deles som en liten reiseguide i Meldinger, Mail og så videre.
/// Det trengs ingen konto eller server. Guiden sendes som tekst med lenker til Apple Kart.
extension Spot {

    var appleMapsURL: URL? {
        var components: URLComponents? = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [
            URLQueryItem(name: "ll", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "q", value: name)
        ]
        return components?.url
    }

    var shareText: String {
        var lines: [String] = [
            "📍 \(name)",
            "\(category.title) · \(String(repeating: "★", count: rating)) · \(priceLevel.shortLabel)"
        ]

        if !tip.isEmpty {
            lines.append("💡 \(tip)")
        }

        if let address {
            lines.append(address)
        }

        if let appleMapsURL {
            lines.append(appleMapsURL.absoluteString)
        }

        return lines.joined(separator: "\n")
    }

    /// Alle stedene som én guide, best vurdert først.
    static func guideText(for spots: [Spot]) -> String {
        let bestRatedFirst: [Spot] = spots.sorted { $0.rating > $1.rating }
        let header: String = "🗺️ My Waypoint guide: \(spots.count) spots worth a visit"

        return ([header] + bestRatedFirst.map(\.shareText)).joined(separator: "\n\n")
    }
}
