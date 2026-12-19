import SwiftUI
import CoreLocation

import WaypointFoundation

// MARK: - Plassholdere

// Brukes når en visning vises uten at de ekte repositoriene er lagt inn.
// De gjør ingenting, så en manglende `.environment(...)` gir en tom skjerm i stedet for et krasj.

final class PlaceholderSpotRepository: SpotRepositoryProtocol {
    let spots: [Spot] = []

    func fetchSpots() throws {
        // no-op
    }

    func createSpot(_ spot: Spot) throws {
        // no-op
    }

    func updateSpot(_ spot: Spot) throws {
        // no-op
    }

    func deleteSpot(withID spotID: UUID) throws {
        // no-op
    }

    func checkIn(atSpotWithID spotID: UUID, note: String, weather: WeatherSnapshot?, photoData: Data?) throws {
        // no-op
    }
}

final class PlaceholderWeatherRepository: WeatherRepositoryProtocol {
    func cachedCurrentWeather(atLatitude latitude: Double, longitude: Double) -> WeatherSnapshot? {
        nil
    }

    func fetchCurrentWeather(atLatitude latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        throw NetworkError.requestFailed
    }
}

final class PlaceholderPlaceSearchRepository: PlaceSearchRepositoryProtocol {
    func searchPlaces(matching query: String, near location: CLLocation?) async throws -> [PlaceSuggestion] {
        []
    }
}

final class PlaceholderTransitRepository: TransitRepositoryProtocol {
    func fetchStopDepartures(nearLatitude latitude: Double, longitude: Double) async throws -> [StopDepartures] {
        []
    }
}

final class PlaceholderUserLocationRepository: UserLocationRepositoryProtocol {
    let currentLocation: CLLocation? = nil
    let currentHeading: CLHeading? = nil
    let authorizationStatus: CLAuthorizationStatus = .notDetermined
    let accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy

    func requestAuthorization() {
        // no-op
    }
}

// MARK: - Environment-nøkler

/// Appen lager én ekte instans av hvert repository og legger den i environment,
/// så alle visninger i alle vinduer deler de samme dataene.
public extension EnvironmentValues {
    @Entry var spotRepository: any SpotRepositoryProtocol = PlaceholderSpotRepository()
    @Entry var placeSearchRepository: any PlaceSearchRepositoryProtocol = PlaceholderPlaceSearchRepository()
    @Entry var transitRepository: any TransitRepositoryProtocol = PlaceholderTransitRepository()
    @Entry var weatherRepository: any WeatherRepositoryProtocol = PlaceholderWeatherRepository()
    @Entry var userLocationRepository: any UserLocationRepositoryProtocol = PlaceholderUserLocationRepository()
}
