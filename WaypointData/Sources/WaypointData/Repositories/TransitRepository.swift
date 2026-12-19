import Foundation

import WaypointFoundation

/// Svarer på «hvordan kommer jeg dit med kollektivt?» for et sted.
///
/// Det finner de nærmeste holdeplassene, henter avganger for alle *samtidig*
/// og tar vare på svaret i ett minutt, så det å åpne samme sted igjen ikke bombarderer API-et.
public final class TransitRepository: TransitRepositoryProtocol {

    private let numberOfStops: Int = 3
    private let departuresPerStop: Int = 4
    private let cacheLifetime: TimeInterval = 60

    private let transitService: any TransitServiceProtocol
    private var cachedStopDepartures: [String: CachedStopDepartures] = [:]

    private struct CachedStopDepartures {
        let stopDepartures: [StopDepartures]
        let fetchedAt: Date
    }

    public init(transitService: any TransitServiceProtocol) {
        self.transitService = transitService
    }

    public func fetchStopDepartures(nearLatitude latitude: Double, longitude: Double) async throws -> [StopDepartures] {
        let cacheKey: String = String(format: "%.4f,%.4f", latitude, longitude)

        if let cachedResult = cachedStopDepartures[cacheKey],
           Date.now.timeIntervalSince(cachedResult.fetchedAt) < cacheLifetime {
            return cachedResult.stopDepartures
        }

        let nearbyStops: [TransitStop] = try await transitService.fetchNearbyStops(latitude: latitude,
                                                                                   longitude: longitude,
                                                                                   limit: numberOfStops)
        let stopDepartures: [StopDepartures] = try await fetchDeparturesConcurrently(for: nearbyStops)

        cachedStopDepartures[cacheKey] = CachedStopDepartures(stopDepartures: stopDepartures, fetchedAt: .now)
        return stopDepartures
    }

    /// Én forespørsel per holdeplass, alle i parallell i en task group, så tre holdeplasser tar like lang tid som den tregeste.
    private func fetchDeparturesConcurrently(for stops: [TransitStop]) async throws -> [StopDepartures] {
        let transitService: any TransitServiceProtocol = self.transitService
        let departuresPerStop: Int = self.departuresPerStop

        return try await withThrowingTaskGroup(of: StopDepartures.self) { group in
            for stop in stops {
                group.addTask {
                    let departures: [Departure] = try await transitService.fetchDepartures(forStopID: stop.id,
                                                                                           limit: departuresPerStop)
                    return StopDepartures(stop: stop, departures: departures)
                }
            }

            var stopDepartures: [StopDepartures] = []
            for try await result in group {
                stopDepartures.append(result)
            }

            // Oppgavene blir ferdige i vilkårlig rekkefølge, så vi sorterer tilbake til nærmeste holdeplass først
            return stopDepartures.sorted { $0.stop.distanceInMeters < $1.stop.distanceInMeters }
        }
    }
}
