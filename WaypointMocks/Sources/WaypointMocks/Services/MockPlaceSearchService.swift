import Foundation

import WaypointFoundation

/// En stedssøketjeneste som aldri går ut på nettet, til previews og tester av repositories.
nonisolated public struct MockPlaceSearchService: PlaceSearchServiceProtocol {

    public init() {
        // no-op
    }

    public func searchPlaces(matching query: String,
                             focusLatitude: Double?,
                             focusLongitude: Double?) async throws -> [PlaceSuggestion] {
        [
            PlaceSuggestion(id: "1", name: "Mathallen", locality: "Oslo", label: "Mathallen, Oslo",
                            latitude: 59.9222, longitude: 10.7521, pointOfInterestTags: ["poi", "food_court"])
        ]
    }
}
