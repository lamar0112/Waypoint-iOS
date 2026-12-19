import Foundation
import SwiftData
import Testing

@testable import WaypointData

/// Beviser at en bruker som hadde den første versjonen av appen, ikke mister noe ved oppdatering.
///
/// Testen lager en ekte V1-database på disk (i minnet ville det ikke vært noe å migrere),
/// og åpner så den samme filen med V3-skjemaet og migreringsplanen, slik appen gjør ved oppstart.
@MainActor
struct MigrationTests {

    @Test func versionOneDataSurvivesMigrationToVersionThree() throws {
        let storeDirectory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: storeDirectory,
                                               withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: storeDirectory)
        }

        let storeURL = storeDirectory.appending(path: "Waypoint.store")
        let configuration = ModelConfiguration(url: storeURL)
        let spotID = UUID()
        let visitID = UUID()
        let createdAt = Date(timeIntervalSince1970: 1_700_000_000)
        let visitDate = createdAt.addingTimeInterval(3_600)

        // Egen blokk, så V1-containeren er borte før den samme filen åpnes med V3
        do {
            let oldSchema = Schema(versionedSchema: WaypointSchemaV1.self)
            let oldContainer = try ModelContainer(for: oldSchema,
                                                  configurations: [configuration])
            let oldSpot = WaypointSchemaV1.SpotEntity(id: spotID,
                                                      name: "Vigelandsparken",
                                                      categoryRawValue: "nature",
                                                      tip: "Go early",
                                                      rating: 5,
                                                      priceLevelRawValue: 2,
                                                      latitude: 59.9270,
                                                      longitude: 10.7005,
                                                      address: "Oslo",
                                                      photoData: nil,
                                                      createdAt: createdAt)
            let oldVisit = WaypointSchemaV1.VisitEntity(id: visitID,
                                                        date: visitDate,
                                                        note: "A good day")
            oldSpot.visits.append(oldVisit)
            oldContainer.mainContext.insert(oldSpot)
            try oldContainer.mainContext.save()
        }

        let currentSchema = Schema(versionedSchema: WaypointSchemaV3.self)
        let migratedContainer = try ModelContainer(for: currentSchema,
                                                   migrationPlan: WaypointMigrationPlan.self,
                                                   configurations: [configuration])
        let migratedSpots = try migratedContainer.mainContext.fetch(
            FetchDescriptor<WaypointSchemaV3.SpotEntity>()
        )
        let migratedSpot = try #require(migratedSpots.first)
        let migratedVisit = try #require(migratedSpot.visits.first)

        #expect(migratedSpot.id == spotID)
        #expect(migratedSpot.name == "Vigelandsparken")
        #expect(migratedSpot.tip == "Go early")
        #expect(migratedSpot.latitude == 59.9270)
        #expect(migratedVisit.id == visitID)
        #expect(migratedVisit.date == visitDate)
        #expect(migratedVisit.note == "A good day")
        #expect(migratedVisit.weatherTemperatureCelsius == nil)
        #expect(migratedVisit.photoData == nil)
    }
}
