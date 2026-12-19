import Foundation
import CoreLocation

import WaypointFoundation

/// Verdiene i skjemaet mens brukeren skriver.
///
/// En egen verditype betyr at skjemaet aldri rører det ekte stedet før brukeren trykker Save,
/// og å sammenligne to utkast med `==` forteller om det finnes endringer som ikke er lagret.
struct SpotDraft: Equatable {
    var name: String = ""
    var category: SpotCategory = .food
    var tip: String = ""
    var rating: Int = 3
    var priceLevel: PriceLevel = .moderate
    var latitude: Double?
    var longitude: Double?
    var address: String?
    var photoData: Data?

    var hasLocation: Bool {
        latitude != nil && longitude != nil
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        !trimmedName.isEmpty && hasLocation
    }

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - Hvordan et sted og et utkast gjøres om til hverandre

extension SpotDraft {

    init(from spot: Spot) {
        self.init(name: spot.name,
                  category: spot.category,
                  tip: spot.tip,
                  rating: spot.rating,
                  priceLevel: spot.priceLevel,
                  latitude: spot.latitude,
                  longitude: spot.longitude,
                  address: spot.address,
                  photoData: spot.photoData)
    }

    init(suggestedCoordinate: CLLocationCoordinate2D?) {
        self.init(latitude: suggestedCoordinate?.latitude, longitude: suggestedCoordinate?.longitude)
    }
}

extension Spot {

    /// Lager stedet som skal lagres. Ved redigering beholdes ID, opprettelsesdato og besøk fra `existingSpot`.
    /// Gir `nil` hvis utkastet ikke er fullstendig ennå.
    init?(from draft: SpotDraft, basedOn existingSpot: Spot?) {
        guard draft.isValid, let latitude = draft.latitude, let longitude = draft.longitude else {
            return nil
        }

        self.init(id: existingSpot?.id ?? UUID(),
                  name: draft.trimmedName,
                  category: draft.category,
                  tip: draft.tip.trimmingCharacters(in: .whitespacesAndNewlines),
                  rating: draft.rating,
                  priceLevel: draft.priceLevel,
                  latitude: latitude,
                  longitude: longitude,
                  address: draft.address,
                  photoData: draft.photoData,
                  createdAt: existingSpot?.createdAt ?? .now,
                  visits: existingSpot?.visits ?? [])
    }
}
