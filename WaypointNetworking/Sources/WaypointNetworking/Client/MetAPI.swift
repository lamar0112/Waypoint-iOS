import Foundation

/// Adressene til Meteorologisk institutt (MET Norway).
///
/// Dokumentasjon: https://api.met.no/doc/
/// Vilkårene til MET sier at alle apper må sende en `User-Agent` som identifiserer dem, og at koordinater
/// ikke skal ha mer enn fire desimaler. Ellers kan forespørslene bli strupet eller blokkert.
enum MetAPI {

    static let identificationHeaders: [String: String] = [
        "User-Agent": "Waypoint/1.0 (PG5602 student project)"
    ]

    /// «Compact»-varselet har alt vi trenger (temperatur, vind, nedbør og et symbol) og er lite å laste ned.
    static func locationForecastURL(latitude: Double, longitude: Double) -> URL? {
        var components: URLComponents? = URLComponents(string: "https://api.met.no/weatherapi/locationforecast/2.0/compact")

        components?.queryItems = [
            URLQueryItem(name: "lat", value: String(format: "%.4f", latitude)),
            URLQueryItem(name: "lon", value: String(format: "%.4f", longitude))
        ]

        return components?.url
    }
}
