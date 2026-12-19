import CoreLocation
import Foundation
import Testing
@testable import WaypointFoundation

struct NearbyOutingTests {
    private let start = CLLocation(latitude: 59.91, longitude: 10.75)

    @Test func suggestsUpToThreeUnvisitedStopsInWalkingOrder() throws {
        let visited = makeSpot("Visited", latitude: 59.911, visits: [Visit()])
        let first = makeSpot("First", latitude: 59.913)
        let second = makeSpot("Second", latitude: 59.917)
        let third = makeSpot("Third", latitude: 59.922)
        let fourth = makeSpot("Fourth", latitude: 59.926)

        let stops = NearbyOuting.suggest(from: start, among: [third, fourth, visited, first, second])

        #expect(stops.map(\.spot.id) == [first.id, second.id, third.id])
        let firstDistance = try #require(stops.first?.distanceFromPreviousStop)
        let lastDistance = try #require(stops.last?.distanceFromPreviousStop)
        #expect(abs(firstDistance - start.distance(from: first.location)) < 0.001)
        #expect(abs(lastDistance - second.location.distance(from: third.location)) < 0.001)
    }

    @Test func stopsWhenTotalExceedsThreeKilometersEvenWithShortLegs() {
        let first = makeSpot("First", latitude: 59.920)
        let second = makeSpot("Second", latitude: 59.930)
        let third = makeSpot("Third", latitude: 59.940)

        #expect(NearbyOuting.suggest(from: start, among: [third, first, second]).map(\.spot.id)
            == [first.id, second.id])
    }

    @Test func walkRequiresARecentLocationWithUsefulAccuracy() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func location(age: TimeInterval, accuracy: CLLocationAccuracy) -> CLLocation {
            CLLocation(coordinate: start.coordinate, altitude: 0, horizontalAccuracy: accuracy,
                       verticalAccuracy: 0, timestamp: now.addingTimeInterval(-age))
        }

        #expect(NearbyOuting.canSuggest(from: location(age: 100, accuracy: 200), now: now))
        #expect(!NearbyOuting.canSuggest(from: location(age: 180, accuracy: 200), now: now))
        #expect(!NearbyOuting.canSuggest(from: location(age: 0, accuracy: 900), now: now))
    }

    @Test func leavesOutStopsBeyondTheWalkingBudget() {
        let first = makeSpot("First", latitude: 59.914)
        let tooFar = makeSpot("Too far", latitude: 59.947)

        #expect(NearbyOuting.suggest(from: start, among: [tooFar, first]).map(\.spot.id) == [first.id])
        #expect(NearbyOuting.suggest(from: start, among: [tooFar]).isEmpty)
    }
}

struct JournalEntryTests {
    @Test func mergesVisitsFromAllSpotsNewestFirst() {
        let first = Visit(date: Date(timeIntervalSince1970: 10), note: "First")
        let second = Visit(date: Date(timeIntervalSince1970: 20), note: "Second")
        let third = Visit(date: Date(timeIntervalSince1970: 30), note: "Third")
        let park = makeSpot("Park", latitude: 59.92, visits: [third, first])
        let cafe = makeSpot("Cafe", latitude: 59.93, visits: [second])
        let unvisited = makeSpot("Museum", latitude: 59.94)

        let entries = JournalEntry.entries(for: [cafe, unvisited, park])

        #expect(entries.map(\.id) == [third.id, second.id, first.id])
        #expect(entries.map(\.spot.id) == [park.id, cafe.id, park.id])
    }
}

private func makeSpot(_ name: String, latitude: Double, visits: [Visit] = []) -> Spot {
    Spot(name: name, category: .sight, latitude: latitude, longitude: 10.75, visits: visits)
}
