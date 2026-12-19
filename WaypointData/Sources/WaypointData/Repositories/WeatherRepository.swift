import Foundation

import WaypointFoundation

/// Vet hvordan været er akkurat nå ved brukerens steder.
///
/// Vær er et eget ansvarsområde, så det får eget repository og egen tjeneste, akkurat som kollektivdata.
/// Svarene mellomlagres i minst en halvtime, i tråd med METs grense for like forespørsler i Norden.
/// Det gjør også innsjekkingen øyeblikkelig når detaljsiden allerede har hentet været.
public final class WeatherRepository: WeatherRepositoryProtocol {

    private let cacheLifetime: TimeInterval = 30 * 60

    private let weatherService: any WeatherServiceProtocol
    private let now: () -> Date
    private var cachedWeather: [String: CachedWeather] = [:]

    private struct CachedWeather {
        let weather: WeatherSnapshot
        let fetchedAt: Date
    }

    public init(weatherService: any WeatherServiceProtocol) {
        self.weatherService = weatherService
        self.now = { .now }
    }

    init(weatherService: any WeatherServiceProtocol, now: @escaping () -> Date) {
        self.weatherService = weatherService
        self.now = now
    }

    public func cachedCurrentWeather(atLatitude latitude: Double, longitude: Double) -> WeatherSnapshot? {
        guard let cachedResult = cachedWeather[cacheKey(latitude: latitude, longitude: longitude)],
              now().timeIntervalSince(cachedResult.fetchedAt) < cacheLifetime else {
            return nil
        }

        return cachedResult.weather
    }

    public func fetchCurrentWeather(atLatitude latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        if let cachedResult = cachedCurrentWeather(atLatitude: latitude, longitude: longitude) {
            return cachedResult
        }

        let currentWeather: WeatherSnapshot = try await weatherService.fetchCurrentWeather(latitude: latitude,
                                                                                         longitude: longitude)
        cachedWeather[cacheKey(latitude: latitude, longitude: longitude)] = CachedWeather(weather: currentWeather,
                                                                                         fetchedAt: now())
        return currentWeather
    }

    private func cacheKey(latitude: Double, longitude: Double) -> String {
        // Bruk samme presisjon som MET, så koordinater i nærheten kan dele svar.
        String(format: "%.4f,%.4f", latitude, longitude)
    }
}
