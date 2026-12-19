/// Et sted fra et stedssøk, brukt til å fylle ut et nytt `Spot`.
///
/// Dette er ikke noe brukeren eier ennå. Det blir først et `Spot` når brukeren lagrer det.
nonisolated public struct PlaceSuggestion: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    /// Området stedet hører til, for eksempel «Oslo».
    public let locality: String?
    /// En ferdig etikett fra API-et, for eksempel «Mathallen, Oslo».
    public let label: String
    public let latitude: Double
    public let longitude: Double
    /// Rå merkelapper for interessepunkter fra API-et, for eksempel `["poi", "food_court"]`.
    public let pointOfInterestTags: [String]

    public init(id: String,
                name: String,
                locality: String?,
                label: String,
                latitude: Double,
                longitude: Double,
                pointOfInterestTags: [String]) {
        self.id = id
        self.name = name
        self.locality = locality
        self.label = label
        self.latitude = latitude
        self.longitude = longitude
        self.pointOfInterestTags = pointOfInterestTags
    }

    /// Kategorien vi tror passer best, ut fra merkelappene til API-et.
    public var suggestedCategory: SpotCategory? {
        SpotCategory.suggested(forPointOfInterestTags: pointOfInterestTags)
    }
}
