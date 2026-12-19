import Foundation

import WaypointFoundation

/// Henter korttidsvarselet for en koordinat fra Locationforecast-API-et til MET.
public struct MetWeatherService: WeatherServiceProtocol {

    private let httpClient: HTTPClient = HTTPClient(identificationHeaders: MetAPI.identificationHeaders)

    public init() {
        // no-op
    }

    public func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        guard let url = MetAPI.locationForecastURL(latitude: latitude, longitude: longitude) else {
            throw NetworkError.invalidURL
        }

        let response: LocationForecastResponse = try await httpClient.get(LocationForecastResponse.self, from: url)

        guard let currentWeather = WeatherSnapshot(from: response) else {
            throw NetworkError.invalidResponse
        }

        return currentWeather
    }
}
