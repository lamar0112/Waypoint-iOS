import Foundation
import Observation

import WaypointFoundation

/// Et repository for steder som bare lever i minnet, til previews. Alt virker, men ingenting lagres.
@Observable
public final class MockSpotRepository: SpotRepositoryProtocol {

    public private(set) var spots: [Spot]

    public init(spots: [Spot] = MockData.spots) {
        self.spots = spots
    }

    public func fetchSpots() throws {
        // no-op, stedene ligger allerede i minnet
    }

    public func createSpot(_ spot: Spot) throws {
        spots.insert(spot, at: 0)
    }

    public func updateSpot(_ spot: Spot) throws {
        guard let index = spots.firstIndex(where: { $0.id == spot.id }) else {
            throw PersistenceError.spotNotFound
        }
        spots[index] = spot
    }

    public func deleteSpot(withID spotID: UUID) throws {
        spots.removeAll { $0.id == spotID }
    }

    public func checkIn(atSpotWithID spotID: UUID, note: String, weather: WeatherSnapshot?, photoData: Data?) throws {
        guard let index = spots.firstIndex(where: { $0.id == spotID }) else {
            throw PersistenceError.spotNotFound
        }
        spots[index].visits.insert(Visit(note: note, weather: weather, photoData: photoData), at: 0)
    }
}
