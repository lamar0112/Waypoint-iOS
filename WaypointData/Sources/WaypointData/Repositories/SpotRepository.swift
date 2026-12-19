import Foundation
import SwiftData
import Observation

import WaypointFoundation

/// Eier brukerens steder og holder SwiftData og listen i minnet i takt.
///
/// Det er en klasse (en referansetype) fordi hele appen må dele *én* instans:
/// en endring på detaljsiden skal vises på kartet og i listen med en gang.
/// `spots` er `private(set)`, så den eneste måten å endre den på er gjennom metodene under.
@Observable
public final class SpotRepository: SpotRepositoryProtocol {

    @ObservationIgnored private let modelContext: ModelContext

    public private(set) var spots: [Spot] = []

    public init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    public func fetchSpots() throws {
        let newestFirst: FetchDescriptor<SpotEntity> = FetchDescriptor<SpotEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        spots = try modelContext.fetch(newestFirst).map(Spot.init(from:))
    }

    public func createSpot(_ spot: Spot) throws {
        modelContext.insert(SpotEntity(from: spot))
        try saveChanges()

        spots.insert(spot, at: 0)
    }

    public func updateSpot(_ spot: Spot) throws {
        let spotEntity: SpotEntity = try fetchSpotEntity(withID: spot.id)
        spotEntity.update(from: spot)
        try saveChanges()

        replaceSpotInList(with: Spot(from: spotEntity))
    }

    public func deleteSpot(withID spotID: UUID) throws {
        let spotEntity: SpotEntity = try fetchSpotEntity(withID: spotID)
        // Cascade-regelen på `visits` sletter besøkene til stedet også
        modelContext.delete(spotEntity)
        try saveChanges()

        spots.removeAll { $0.id == spotID }
    }

    public func checkIn(atSpotWithID spotID: UUID, note: String, weather: WeatherSnapshot?, photoData: Data?) throws {
        let spotEntity: SpotEntity = try fetchSpotEntity(withID: spotID)

        let visitEntity: VisitEntity = VisitEntity(
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            weatherTemperatureCelsius: weather?.temperatureCelsius,
            weatherWindSpeedMetersPerSecond: weather?.windSpeedMetersPerSecond,
            weatherSymbolCode: weather?.symbolCode,
            weatherPrecipitationNextHourMillimeters: weather?.precipitationNextHourMillimeters,
            photoData: photoData
        )
        modelContext.insert(visitEntity)
        spotEntity.visits.append(visitEntity)
        try saveChanges()

        replaceSpotInList(with: Spot(from: spotEntity))
    }

    // MARK: - Privat

    private func saveChanges() throws {
        do {
            try modelContext.save()
        } catch {
            // En feilet endring skal ikke bli med neste gang vi lagrer.
            modelContext.rollback()
            throw error
        }
    }

    private func fetchSpotEntity(withID spotID: UUID) throws -> SpotEntity {
        var matchingSpot: FetchDescriptor<SpotEntity> = FetchDescriptor<SpotEntity>(
            predicate: #Predicate { $0.id == spotID }
        )
        matchingSpot.fetchLimit = 1

        guard let spotEntity = try modelContext.fetch(matchingSpot).first else {
            throw PersistenceError.spotNotFound
        }

        return spotEntity
    }

    private func replaceSpotInList(with updatedSpot: Spot) {
        guard let index = spots.firstIndex(where: { $0.id == updatedSpot.id }) else {
            return
        }

        spots[index] = updatedSpot
    }
}
