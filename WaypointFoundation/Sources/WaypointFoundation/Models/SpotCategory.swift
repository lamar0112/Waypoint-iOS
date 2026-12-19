/// Hva slags sted et `Spot` er. Lagres med råverdien, så råverdiene må aldri endres.
nonisolated public enum SpotCategory: String, CaseIterable, Identifiable, Sendable {
    case food
    case sight
    case activity
    case nature
    case nightlife
    case hiddenGem

    public var id: Self {
        self
    }

    public var title: String {
        switch self {
        case .food:
            "Food & Drink"
        case .sight:
            "Sight"
        case .activity:
            "Activity"
        case .nature:
            "Nature"
        case .nightlife:
            "Nightlife"
        case .hiddenGem:
            "Hidden Gem"
        }
    }

    /// Foreslår en kategori ut fra merkelappene et søke-API gir,
    /// for eksempel blir `["poi", "restaurant"]` til `.food`.
    ///
    /// Gir `nil` når ingen av merkelappene er kjent, så den som kaller kan beholde brukerens valg.
    public static func suggested(forPointOfInterestTags tags: [String]) -> SpotCategory? {
        for tag in tags {
            switch tag {
            case "restaurant", "cafe", "fast_food", "food_court", "bakery", "ice_cream":
                return .food
            case "bar", "pub", "nightclub", "biergarten":
                return .nightlife
            case "museum", "attraction", "viewpoint", "monument", "memorial", "castle", "artwork", "church", "gallery":
                return .sight
            case "park", "nature_reserve", "peak", "beach", "forest", "garden", "water", "lake":
                return .nature
            case "cinema", "theatre", "sports_centre", "stadium", "swimming_pool", "zoo", "theme_park", "climbing":
                return .activity
            default:
                continue
            }
        }
        return nil
    }
}
