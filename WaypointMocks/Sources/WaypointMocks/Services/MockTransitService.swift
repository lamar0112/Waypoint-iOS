import Foundation

import WaypointFoundation

/// En kollektivtjeneste som aldri går ut på nettet.
nonisolated public struct MockTransitService: TransitServiceProtocol {

    public init() {
        // no-op
    }

    public func fetchNearbyStops(latitude: Double, longitude: Double, limit: Int) async throws -> [TransitStop] {
        [TransitStop(id: "NSR:StopPlace:58366", name: "Jernbanetorget", distanceInMeters: 240, transportModes: [.metro])]
    }

    public func fetchDepartures(forStopID stopID: String, limit: Int) async throws -> [Departure] {
        [Departure(id: "a", lineCode: "3", destination: "Mortensrud",
                   expectedDepartureTime: .now.addingTimeInterval(180), transportMode: .metro, isRealtime: true)]
    }
}
