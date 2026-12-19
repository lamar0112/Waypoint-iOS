import Foundation

/// Én innsjekking på et `Spot`. Et besøk kan bare lages når brukeren er fysisk nær stedet.
nonisolated public struct Visit: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let date: Date
    /// Et valgfritt kort notat, for eksempel «Solnedgangen var helt rå i kveld».
    public var note: String
    /// Hvordan været var da brukeren sjekket inn. `nil` hvis det ikke kunne hentes, for eksempel uten nett.
    public let weather: WeatherSnapshot?
    /// JPEG-data for et valgfritt bilde fra denne innsjekkingen, så besøkshistorikken blir en fotodagbok.
    public let photoData: Data?

    public init(id: UUID = UUID(),
                date: Date = .now,
                note: String = "",
                weather: WeatherSnapshot? = nil,
                photoData: Data? = nil) {
        self.id = id
        self.date = date
        self.note = note
        self.weather = weather
        self.photoData = photoData
    }
}
