/// Snakker med et API for kollektivtransport.
nonisolated public protocol TransitServiceProtocol: Sendable {
    func fetchNearbyStops(latitude: Double, longitude: Double, limit: Int) async throws -> [TransitStop]
    func fetchDepartures(forStopID stopID: String, limit: Int) async throws -> [Departure]
}
