import WaypointFoundation

// MARK: - Hvordan en domenemodell gjør seg selv om til noe vi kan lagre

extension SpotEntity {
    convenience init(from spot: Spot) {
        self.init(id: spot.id,
                  name: spot.name,
                  categoryRawValue: spot.category.rawValue,
                  tip: spot.tip,
                  rating: spot.rating,
                  priceLevelRawValue: spot.priceLevel.rawValue,
                  latitude: spot.latitude,
                  longitude: spot.longitude,
                  address: spot.address,
                  photoData: spot.photoData,
                  createdAt: spot.createdAt)
    }

    /// Kopierer alt brukeren kan redigere. Besøkene røres ikke, de endres bare gjennom innsjekking.
    func update(from spot: Spot) {
        name = spot.name
        categoryRawValue = spot.category.rawValue
        tip = spot.tip
        rating = spot.rating
        priceLevelRawValue = spot.priceLevel.rawValue
        latitude = spot.latitude
        longitude = spot.longitude
        address = spot.address
        photoData = spot.photoData
    }
}
