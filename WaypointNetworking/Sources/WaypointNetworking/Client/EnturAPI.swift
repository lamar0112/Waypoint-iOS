import Foundation

/// Adressene til Entur, den nasjonale reiseplanleggeren for kollektivtransport i Norge.
///
/// Dokumentasjon: https://developer.entur.org
/// Entur ber alle klienter identifisere seg med headeren `ET-Client-Name`.
enum EnturAPI {

    static let identificationHeaders: [String: String] = [
        "ET-Client-Name": "pg5602student-waypoint"
    ]

    static let journeyPlannerURL: URL? = URL(string: "https://api.entur.io/journey-planner/v3/graphql")

    /// Søk etter steder, adresser og holdeplasser på navn.
    /// Vet vi hvor brukeren er, rangeres treff i nærheten høyere.
    static func autocompleteURL(query: String, focusLatitude: Double?, focusLongitude: Double?) -> URL? {
        var components: URLComponents? = URLComponents(string: "https://api.entur.io/geocoder/v1/autocomplete")

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "text", value: query),
            URLQueryItem(name: "size", value: "15"),
            URLQueryItem(name: "lang", value: "no")
        ]

        if let focusLatitude, let focusLongitude {
            queryItems.append(URLQueryItem(name: "focus.point.lat", value: formatCoordinate(focusLatitude)))
            queryItems.append(URLQueryItem(name: "focus.point.lon", value: formatCoordinate(focusLongitude)))
        }

        components?.queryItems = queryItems
        return components?.url
    }

    /// Holdeplasser innenfor 1 km fra en koordinat, nærmeste først.
    static func nearbyStopsURL(latitude: Double, longitude: Double, limit: Int) -> URL? {
        var components: URLComponents? = URLComponents(string: "https://api.entur.io/geocoder/v1/reverse")

        components?.queryItems = [
            URLQueryItem(name: "point.lat", value: formatCoordinate(latitude)),
            URLQueryItem(name: "point.lon", value: formatCoordinate(longitude)),
            URLQueryItem(name: "boundary.circle.radius", value: "1"),
            URLQueryItem(name: "size", value: String(limit)),
            URLQueryItem(name: "layers", value: "venue")
        ]

        return components?.url
    }

    /// Fire desimaler er omtrent ti meter. Det holder, og vi sender ikke en mer nøyaktig posisjon enn nødvendig.
    private static func formatCoordinate(_ coordinate: Double) -> String {
        String(format: "%.4f", coordinate)
    }
}
