import Foundation
import SwiftData
import Testing

import WaypointFoundation
@testable import WaypointData

/// Tester hele syklusen med opprette, lese, oppdatere og slette mot en ekte SwiftData-database.
///
/// Databasen ligger bare i minnet, så hver test starter tom og ingenting skrives til disk.
/// «Lese tilbake» bruker et *nytt* repository på samme container. Det beviser at dataene ble lagret
/// og ikke bare ligger i arrayen til det første repositoryet.
@MainActor
struct SpotRepositoryTests {

    private let modelContainer: ModelContainer

    init() throws {
        let inMemoryConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: SpotEntity.self, VisitEntity.self,
                                            migrationPlan: WaypointMigrationPlan.self,
                                            configurations: inMemoryConfiguration)
    }

    private func makeRepository() -> SpotRepository {
        SpotRepository(modelContext: modelContainer.mainContext)
    }

    private func makeSpot(named name: String, createdAt: Date = .now) -> Spot {
        Spot(name: name, category: .food, rating: 4, latitude: 59.92, longitude: 10.75, createdAt: createdAt)
    }

    @Test func createdSpotsAreSavedAndListedNewestFirst() throws {
        let repository = makeRepository()
        try repository.createSpot(makeSpot(named: "Older", createdAt: .now.addingTimeInterval(-60)))
        try repository.createSpot(makeSpot(named: "Newer"))

        let freshRepository = makeRepository()
        try freshRepository.fetchSpots()

        #expect(freshRepository.spots.map(\.name) == ["Newer", "Older"])
    }

    @Test func updatingASpotChangesWhatIsStored() throws {
        let repository = makeRepository()
        var spot = makeSpot(named: "Mathallen")
        try repository.createSpot(spot)

        spot.name = "Mathallen Oslo"
        spot.rating = 5
        try repository.updateSpot(spot)

        let freshRepository = makeRepository()
        try freshRepository.fetchSpots()
        let storedSpot = try #require(freshRepository.spots.first)
        #expect(storedSpot.name == "Mathallen Oslo")
        #expect(storedSpot.rating == 5)
    }

    @Test func updatingASpotThatDoesNotExistThrows() {
        let repository = makeRepository()

        #expect(throws: PersistenceError.spotNotFound) {
            try repository.updateSpot(makeSpot(named: "Ghost"))
        }
    }

    @Test func checkInSavesTheVisitWithItsWeather() throws {
        let repository = makeRepository()
        let spot = makeSpot(named: "Opera roof")
        try repository.createSpot(spot)
        let drizzle = WeatherSnapshot(temperatureCelsius: 7, windSpeedMetersPerSecond: 3, symbolCode: "lightrain")

        try repository.checkIn(atSpotWithID: spot.id, note: "  Windy but worth it  ", weather: drizzle, photoData: nil)

        let freshRepository = makeRepository()
        try freshRepository.fetchSpots()
        let visit = try #require(freshRepository.spots.first?.visits.first)
        #expect(visit.weather == drizzle)
        // Mellomrom først og sist fjernes før lagring
        #expect(visit.note == "Windy but worth it")
    }

    @Test func checkInSavesItsPhoto() throws {
        let repository = makeRepository()
        let spot = makeSpot(named: "Vigelandsparken")
        try repository.createSpot(spot)
        let photo = Data([0xFF, 0xD8, 0xFF, 0xE0])

        try repository.checkIn(atSpotWithID: spot.id, note: "", weather: nil, photoData: photo)
        try repository.checkIn(atSpotWithID: spot.id, note: "", weather: nil, photoData: nil)

        let freshRepository = makeRepository()
        try freshRepository.fetchSpots()
        let visits = try #require(freshRepository.spots.first?.visits)
        // Ett besøk med bilde og ett uten: bildet hører til sin egen innsjekking, ikke til stedet
        #expect(visits.compactMap(\.photoData) == [photo])
        #expect(freshRepository.spots.first?.photoData == nil)
    }

    @Test func failedCheckInLeavesNoPendingVisit() throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let storeURL = directory.appending(path: "Waypoint.store")
        let schema = Schema(versionedSchema: WaypointSchemaV3.self)
        let spot = makeSpot(named: "Opera roof")
        do {
            let container = try ModelContainer(for: schema, configurations: [ModelConfiguration(url: storeURL)])
            let repository = SpotRepository(modelContext: container.mainContext)
            try repository.createSpot(spot)
        }

        let readOnlyConfiguration = ModelConfiguration(url: storeURL, allowsSave: false)
        let container = try ModelContainer(for: schema, configurations: [readOnlyConfiguration])
        let context = container.mainContext
        let repository = SpotRepository(modelContext: context)
        try repository.fetchSpots()

        #expect(throws: (any Error).self) {
            try repository.checkIn(atSpotWithID: spot.id, note: "Draft", weather: nil, photoData: nil)
        }

        let hasPendingChanges = context.hasChanges
        let visits = try context.fetch(FetchDescriptor<VisitEntity>())
        #expect(!hasPendingChanges)
        #expect(visits.isEmpty)
        try repository.fetchSpots()
        #expect(repository.spots.first?.visits.isEmpty == true)
    }

    @Test func deletingASpotAlsoDeletesItsVisits() throws {
        let repository = makeRepository()
        let spot = makeSpot(named: "Sognsvann")
        try repository.createSpot(spot)
        try repository.checkIn(atSpotWithID: spot.id, note: "", weather: nil, photoData: nil)
        try repository.checkIn(atSpotWithID: spot.id, note: "", weather: nil, photoData: nil)

        try repository.deleteSpot(withID: spot.id)

        /// Cascade-regelen for sletting skal ikke etterlate noen foreldreløse besøk
        let remainingVisits = try modelContainer.mainContext.fetchCount(FetchDescriptor<VisitEntity>())
        #expect(repository.spots.isEmpty)
        #expect(remainingVisits == 0)
    }
}
