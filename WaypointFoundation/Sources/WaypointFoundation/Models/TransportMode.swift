/// Hvordan en linje går. Råverdiene er de samme transportformene som Entur bruker.
nonisolated public enum TransportMode: String, Sendable, CaseIterable {
    case bus
    case tram
    case metro
    case rail
    case water
    case air
    case coach
    case unknown

    public var title: String {
        switch self {
        case .bus:
            "Bus"
        case .tram:
            "Tram"
        case .metro:
            "Metro"
        case .rail:
            "Train"
        case .water:
            "Ferry"
        case .air:
            "Plane"
        case .coach:
            "Coach"
        case .unknown:
            "Transit"
        }
    }
}
