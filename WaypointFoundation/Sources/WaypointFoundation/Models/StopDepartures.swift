import Foundation

/// En holdeplass sammen med de neste avgangene, altså det «Slik kommer du deg dit» viser.
nonisolated public struct StopDepartures: Identifiable, Hashable, Sendable {
    public let stop: TransitStop
    public let departures: [Departure]

    public var id: String {
        stop.id
    }

    public init(stop: TransitStop, departures: [Departure]) {
        self.stop = stop
        self.departures = departures
    }

    public func upcomingDepartures(at date: Date) -> [Departure] {
        departures.filter { $0.expectedDepartureTime > date }
    }
}
