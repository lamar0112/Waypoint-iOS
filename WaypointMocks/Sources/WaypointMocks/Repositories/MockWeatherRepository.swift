import Foundation

import WaypointFoundation

/// Gir lett regn etter en kort, falsk ventetid, eller en feil hvis `shouldFail` er satt.
public final class MockWeatherRepository: WeatherRepositoryProtocol {

    private let shouldFail: Bool
    private var fetchedCoordinates: Set<String> = []

    public init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }

    public func cachedCurrentWeather(atLatitude latitude: Double, longitude: Double) -> WeatherSnapshot? {
        fetchedCoordinates.contains("\(latitude),\(longitude)") ? MockData.lightRain : nil
    }

    public func fetchCurrentWeather(atLatitude latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        try await Task.sleep(for: .milliseconds(400))

        guard !shouldFail else {
            throw NetworkError.offline
        }

        fetchedCoordinates.insert("\(latitude),\(longitude)")
        return MockData.lightRain
    }
}
