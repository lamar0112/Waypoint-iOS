import Foundation

import WaypointFoundation

/// En værtjeneste som aldri går ut på nettet.
nonisolated public struct MockWeatherService: WeatherServiceProtocol {

    public init() {
        // no-op
    }

    public func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        WeatherSnapshot(temperatureCelsius: 12, windSpeedMetersPerSecond: 3, symbolCode: "fair_day")
    }
}
