/// Vet hvordan været er akkurat nå på et sted.
public protocol WeatherRepositoryProtocol: AnyObject {
    /// Gir nylig hentet vær uten et nettverkskall, slik at en innsjekking kan lagres med én gang.
    func cachedCurrentWeather(atLatitude latitude: Double, longitude: Double) -> WeatherSnapshot?
    func fetchCurrentWeather(atLatitude latitude: Double, longitude: Double) async throws -> WeatherSnapshot
}
