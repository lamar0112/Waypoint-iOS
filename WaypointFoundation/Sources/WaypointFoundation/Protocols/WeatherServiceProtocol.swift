/// Snakker med et vær-API.
nonisolated public protocol WeatherServiceProtocol: Sendable {
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherSnapshot
}
