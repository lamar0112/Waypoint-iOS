import CoreLocation

/// Finner steder brukeren kanskje vil lagre.
public protocol PlaceSearchRepositoryProtocol: AnyObject {
    func searchPlaces(matching query: String, near location: CLLocation?) async throws -> [PlaceSuggestion]
}
