import Testing
import CoreLocation

@testable import WaypointFoundation

struct SpotRadarTests {

    private let osloS = CLLocation(latitude: 59.9111, longitude: 10.7528)

    @Test func bearingPointsTheRightWay() {
        let origin = CLLocationCoordinate2D(latitude: 0, longitude: 0)

        // Rett nord, øst og sør langs ekvator og nullmeridianen
        #expect(abs(SpotRadar.bearingInDegrees(from: origin, to: .init(latitude: 1, longitude: 0)) - 0) < 0.01)
        #expect(abs(SpotRadar.bearingInDegrees(from: origin, to: .init(latitude: 0, longitude: 1)) - 90) < 0.01)
        #expect(abs(SpotRadar.bearingInDegrees(from: origin, to: .init(latitude: -1, longitude: 0)) - 180) < 0.01)
    }

    @Test func radarPicksTheNearestSpotNotYetVisited() throws {
        let visitedAndClosest = Spot(name: "Operaen", category: .sight, latitude: 59.9075, longitude: 10.7531,
                                     visits: [Visit()])
        let nearNew = Spot(name: "Mathallen", category: .food, latitude: 59.9222, longitude: 10.7521)
        let farNew = Spot(name: "Sognsvann", category: .nature, latitude: 59.9726, longitude: 10.7280)

        let target = try #require(SpotRadar.nearestUndiscoveredSpot(to: osloS, among: [farNew, visitedAndClosest, nearNew]))

        #expect(target.spot.name == "Mathallen")
        // Mathallen ligger nord for Oslo S
        #expect(target.compassDirection == .north)
        #expect(target.warmth == .cold || target.warmth == .cool)
    }

    @Test func radarIsQuietWhenEverythingIsVisited() {
        let visited = Spot(name: "Operaen", category: .sight, latitude: 59.9075, longitude: 10.7531, visits: [Visit()])

        #expect(SpotRadar.nearestUndiscoveredSpot(to: osloS, among: [visited]) == nil)
        #expect(SpotRadar.nearestUndiscoveredSpot(to: osloS, among: []) == nil)
    }

    @Test func warmthFollowsTheDistance() {
        #expect(RadarWarmth(distanceInMeters: 40) == .hot)
        #expect(RadarWarmth(distanceInMeters: CheckInRule.maximumDistanceInMeters) == .hot)
        #expect(RadarWarmth(distanceInMeters: 300) == .warm)
        #expect(RadarWarmth(distanceInMeters: 1_500) == .cool)
        #expect(RadarWarmth(distanceInMeters: 8_000) == .cold)
    }

    @Test func compassDirectionsWrapAroundNorth() {
        #expect(CompassDirection(bearingInDegrees: 350) == .north)
        #expect(CompassDirection(bearingInDegrees: 10) == .north)
        #expect(CompassDirection(bearingInDegrees: 50) == .northEast)
        #expect(CompassDirection(bearingInDegrees: 225) == .southWest)
        #expect(CompassDirection(bearingInDegrees: -90) == .west)
    }
}
