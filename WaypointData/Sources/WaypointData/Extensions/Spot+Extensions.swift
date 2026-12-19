import WaypointFoundation

/// Hvordan en lagret entitet gjør seg selv om til en domenemodell
extension Spot {
    init(from spotEntity: SpotEntity) {
        let visits: [Visit] = spotEntity.visits
            .map(Visit.init(from:))
            // SwiftData tar ikke vare på rekkefølgen i en relasjon, så vi sorterer nyeste først selv
            .sorted { $0.date > $1.date }

        self.init(id: spotEntity.id,
                  name: spotEntity.name,
                  // Bruk en reserveverdi i stedet for å krasje hvis en lagret verdi en dag er ukjent
                  category: SpotCategory(rawValue: spotEntity.categoryRawValue) ?? .hiddenGem,
                  tip: spotEntity.tip,
                  rating: spotEntity.rating,
                  priceLevel: PriceLevel(rawValue: spotEntity.priceLevelRawValue) ?? .moderate,
                  latitude: spotEntity.latitude,
                  longitude: spotEntity.longitude,
                  address: spotEntity.address,
                  photoData: spotEntity.photoData,
                  createdAt: spotEntity.createdAt,
                  visits: visits)
    }
}
