import Foundation
import CoreLocation

import WaypointFoundation

/// Lar brukeren finne et ekte sted å gjøre om til et lagret sted.
///
/// Repositoryet bestemmer *hva* vi spør om (et ryddet søk, rangert rundt brukeren),
/// mens tjenesten bare vet *hvordan* man spør API-et.
public final class PlaceSearchRepository: PlaceSearchRepositoryProtocol {

    /// Et søk på én bokstav gir tusenvis av ubrukelige treff
    private let minimumQueryLength: Int = 2

    private let placeSearchService: any PlaceSearchServiceProtocol

    public init(placeSearchService: any PlaceSearchServiceProtocol) {
        self.placeSearchService = placeSearchService
    }

    public func searchPlaces(matching query: String, near location: CLLocation?) async throws -> [PlaceSuggestion] {
        let trimmedQuery: String = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedQuery.count >= minimumQueryLength else {
            return []
        }

        return try await placeSearchService.searchPlaces(matching: trimmedQuery,
                                                         focusLatitude: location?.coordinate.latitude,
                                                         focusLongitude: location?.coordinate.longitude)
    }
}
