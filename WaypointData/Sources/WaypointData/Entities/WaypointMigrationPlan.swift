import SwiftData

/// Hvordan lagrede data flyttes mellom skjemaversjoner.
///
/// Når appen starter, ser SwiftData hvilken versjon som ligger på disken, og kjører stegene som trengs
/// for å komme opp til den nyeste. Slik beholder brukere som oppdaterer appen alle stedene og besøkene sine.
/// En telefon som fortsatt har V1, kjører begge stegene etter hverandre: V1 til V2, så V2 til V3.
public enum WaypointMigrationPlan: SchemaMigrationPlan {

    public static var schemas: [any VersionedSchema.Type] {
        [WaypointSchemaV1.self, WaypointSchemaV2.self, WaypointSchemaV3.self]
    }

    public static var stages: [MigrationStage] {
        [migrateV1toV2, migrateV2toV3]
    }

    /// V2 legger bare til valgfrie felt, så SwiftData klarer migreringen på egen hånd (lightweight).
    /// Et eget steg trengs bare når eksisterende data må gjøres om, for eksempel hvis notater skulle flyttes inn i mapper.
    static let migrateV1toV2: MigrationStage = MigrationStage.lightweight(
        fromVersion: WaypointSchemaV1.self,
        toVersion: WaypointSchemaV2.self
    )

    /// V3 legger til ett valgfritt bilde på hvert besøk. Gamle besøk har bare ikke bilde, så lightweight holder igjen.
    static let migrateV2toV3: MigrationStage = MigrationStage.lightweight(
        fromVersion: WaypointSchemaV2.self,
        toVersion: WaypointSchemaV3.self
    )
}
