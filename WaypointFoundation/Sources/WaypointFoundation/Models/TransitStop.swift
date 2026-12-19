/// En holdeplass for kollektivtransport nær et sted.
nonisolated public struct TransitStop: Identifiable, Hashable, Sendable {
    /// Den nasjonale holdeplass-ID-en, for eksempel «NSR:StopPlace:58366».
    public let id: String
    public let name: String
    public let distanceInMeters: Double
    public let transportModes: [TransportMode]

    public init(id: String, name: String, distanceInMeters: Double, transportModes: [TransportMode]) {
        self.id = id
        self.name = name
        self.distanceInMeters = distanceInMeters
        self.transportModes = transportModes
    }
}
