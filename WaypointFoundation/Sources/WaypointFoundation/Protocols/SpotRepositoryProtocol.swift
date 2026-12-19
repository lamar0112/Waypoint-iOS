import Foundation

/// Eier brukerens steder og er det eneste stedet de kan endres.
///
/// Visningene leser `spots`, men kan bare endre dem gjennom disse metodene,
/// og det gjør repositoryet til den eneste kilden til sannhet.
public protocol SpotRepositoryProtocol: AnyObject {
    var spots: [Spot] { get }

    func fetchSpots() throws
    func createSpot(_ spot: Spot) throws
    func updateSpot(_ spot: Spot) throws
    func deleteSpot(withID spotID: UUID) throws
    /// `weather` og `photoData` er begge valgfrie: en innsjekking virker uten nett og uten bilde.
    func checkIn(atSpotWithID spotID: UUID, note: String, weather: WeatherSnapshot?, photoData: Data?) throws
}
