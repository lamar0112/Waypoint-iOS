import Foundation
import CoreLocation

import WaypointFoundation

/// Gir eksempelforslag som passer søket, etter en kort, falsk ventetid.
public final class MockPlaceSearchRepository: PlaceSearchRepositoryProtocol {

    public init() {
        // no-op
    }

    public func searchPlaces(matching query: String, near location: CLLocation?) async throws -> [PlaceSuggestion] {
        try await Task.sleep(for: .milliseconds(300))
        return MockData.placeSuggestions.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
}
