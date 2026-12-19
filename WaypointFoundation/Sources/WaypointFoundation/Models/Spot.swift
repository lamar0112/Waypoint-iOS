import Foundation
import CoreLocation

/// Et sted brukeren har lagret, for eksempel en restaurant, et utsiktspunkt eller en skjult perle.
///
/// `Spot` er domenemodellen i appen. Det er en enkel verditype som alle lagene kan sende rundt,
/// og den vet ingenting om hvordan den lagres (se `SpotEntity` i `WaypointData`)
/// eller hvilket API som hjalp brukeren å finne den.
nonisolated public struct Spot: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var category: SpotCategory
    /// Brukerens egne råd til andre reisende, for eksempel «Bestill fiskesuppen, dropp desserten».
    public var tip: String
    /// Brukerens vurdering fra 1 til 5 stjerner.
    public var rating: Int
    public var priceLevel: PriceLevel
    public var latitude: Double
    public var longitude: Double
    /// Et område eller en adresse folk kan lese, for eksempel «Vigelandsparken, Oslo».
    public var address: String?
    /// JPEG-data for et valgfritt bilde av stedet.
    public var photoData: Data?
    public let createdAt: Date
    /// Alle innsjekkingene på stedet, nyeste først.
    public var visits: [Visit]

    public init(id: UUID = UUID(),
                name: String,
                category: SpotCategory,
                tip: String = "",
                rating: Int = 3,
                priceLevel: PriceLevel = .moderate,
                latitude: Double,
                longitude: Double,
                address: String? = nil,
                photoData: Data? = nil,
                createdAt: Date = .now,
                visits: [Visit] = []) {
        self.id = id
        self.name = name
        self.category = category
        self.tip = tip
        self.rating = rating
        self.priceLevel = priceLevel
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.photoData = photoData
        self.createdAt = createdAt
        self.visits = visits
    }
}

nonisolated public extension Spot {

    /// Et sted regnes som oppdaget når brukeren har sjekket inn der minst én gang.
    var isDiscovered: Bool {
        !visits.isEmpty
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
