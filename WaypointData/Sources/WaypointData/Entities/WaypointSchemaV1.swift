import Foundation
import SwiftData

/// Første versjon av alt Waypoint lagrer på telefonen.
///
/// Modellene ligger i et `VersionedSchema` fra første dag, så en senere versjon kan legge til eller endre
/// felt med en migreringsplan i stedet for å miste brukerens steder.
///
/// Denne versjonen er fryst: den må aldri endres, fordi telefoner som allerede har V1-data
/// trenger den for å beskrive nøyaktig hva som ligger på disken. Endringer legges i en ny versjon (se `WaypointSchemaV2`).
public enum WaypointSchemaV1: VersionedSchema {

    public static let versionIdentifier: Schema.Version = Schema.Version(1, 0, 0)

    public static var models: [any PersistentModel.Type] {
        [SpotEntity.self, VisitEntity.self]
    }

    @Model
    public final class SpotEntity {

        @Attribute(.unique)
        public var id: UUID

        public var name: String
        /// Lagres som råverdien til `SpotCategory`, fordi SwiftData lagrer enkle typer best
        public var categoryRawValue: String
        public var tip: String
        public var rating: Int
        /// Lagres som råverdien til `PriceLevel`
        public var priceLevelRawValue: Int
        public var latitude: Double
        public var longitude: Double
        public var address: String?

        /// Bilder er store, så SwiftData legger dem i en egen fil ved siden av databasen i stedet for inni den
        @Attribute(.externalStorage)
        public var photoData: Data?

        public var createdAt: Date

        /// Et sted har mange besøk. Slettes stedet, slettes besøkene også.
        @Relationship(deleteRule: .cascade, inverse: \VisitEntity.spot)
        public var visits: [VisitEntity] = []

        public init(id: UUID,
                    name: String,
                    categoryRawValue: String,
                    tip: String,
                    rating: Int,
                    priceLevelRawValue: Int,
                    latitude: Double,
                    longitude: Double,
                    address: String?,
                    photoData: Data?,
                    createdAt: Date) {
            self.id = id
            self.name = name
            self.categoryRawValue = categoryRawValue
            self.tip = tip
            self.rating = rating
            self.priceLevelRawValue = priceLevelRawValue
            self.latitude = latitude
            self.longitude = longitude
            self.address = address
            self.photoData = photoData
            self.createdAt = createdAt
        }
    }

    @Model
    public final class VisitEntity {

        @Attribute(.unique)
        public var id: UUID

        public var date: Date
        public var note: String
        public var spot: SpotEntity?

        public init(id: UUID = UUID(), date: Date = .now, note: String) {
            self.id = id
            self.date = date
            self.note = note
        }
    }
}
