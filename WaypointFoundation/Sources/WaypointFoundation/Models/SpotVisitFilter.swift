/// Hvilke lagrede steder som skal vises, ut fra om brukeren har sjekket inn der.
nonisolated public enum SpotVisitFilter: String, CaseIterable, Identifiable, Sendable {
    case all
    case visited
    case notVisited

    public var id: Self {
        self
    }

    public var title: String {
        switch self {
        case .all:
            "All"
        case .visited:
            "Visited"
        case .notVisited:
            "Not Visited"
        }
    }

    public var symbolName: String {
        switch self {
        case .all:
            "mappin.and.ellipse"
        case .visited:
            "checkmark.circle"
        case .notVisited:
            "circle.dashed"
        }
    }

    public func includes(_ spot: Spot) -> Bool {
        switch self {
        case .all:
            true
        case .visited:
            spot.isDiscovered
        case .notVisited:
            !spot.isDiscovered
        }
    }
}
