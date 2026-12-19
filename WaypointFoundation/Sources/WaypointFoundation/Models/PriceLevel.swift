/// Hvor dyrt et sted er, så andre reisende vet hva de kan vente seg.
nonisolated public enum PriceLevel: Int, CaseIterable, Identifiable, Sendable {
    case free = 0
    case budget = 1
    case moderate = 2
    case expensive = 3

    public var id: Self {
        self
    }

    public var title: String {
        switch self {
        case .free:
            "Free"
        case .budget:
            "Budget"
        case .moderate:
            "Moderate"
        case .expensive:
            "Expensive"
        }
    }

    /// En kort etikett til rader og delt tekst, for eksempel «$$».
    public var shortLabel: String {
        switch self {
        case .free:
            "Free"
        case .budget, .moderate, .expensive:
            String(repeating: "$", count: rawValue)
        }
    }
}
