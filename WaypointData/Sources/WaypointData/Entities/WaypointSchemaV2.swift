import Foundation
import SwiftData

/// Versjon 2: hvert besøk kan nå huske hvordan været var da brukeren sjekket inn.
///
/// Den eneste endringen fra V1 er fire nye *valgfrie* felt på `VisitEntity`.
/// Besøk lagret før oppdateringen får bare `nil`, og derfor holder en lettvektsmigrering.
///
/// Fryst, som V1: telefoner som ikke har oppdatert ennå, har fortsatt akkurat dette på disken.
/// Gjeldende versjon er `WaypointSchemaV3`.
public enum WaypointSchemaV2: VersionedSchema {

    public static let versionIdentifier: Schema.Version = Schema.Version(2, 0, 0)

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

        // MARK: Nytt i V2

        /// Været ved innsjekking. Alt er valgfritt: gamle besøk og innsjekkinger uten nett har ikke vær.
        public var weatherTemperatureCelsius: Double?
        public var weatherWindSpeedMetersPerSecond: Double?
        public var weatherSymbolCode: String?
        public var weatherPrecipitationNextHourMillimeters: Double?

        public init(id: UUID = UUID(),
                    date: Date = .now,
                    note: String,
                    weatherTemperatureCelsius: Double? = nil,
                    weatherWindSpeedMetersPerSecond: Double? = nil,
                    weatherSymbolCode: String? = nil,
                    weatherPrecipitationNextHourMillimeters: Double? = nil) {
            self.id = id
            self.date = date
            self.note = note
            self.weatherTemperatureCelsius = weatherTemperatureCelsius
            self.weatherWindSpeedMetersPerSecond = weatherWindSpeedMetersPerSecond
            self.weatherSymbolCode = weatherSymbolCode
            self.weatherPrecipitationNextHourMillimeters = weatherPrecipitationNextHourMillimeters
        }
    }
}
