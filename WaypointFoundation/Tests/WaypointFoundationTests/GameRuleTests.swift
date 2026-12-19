import Testing
import CoreLocation

@testable import WaypointFoundation

struct ExplorerProgressTests {

    @Test func newUserStartsAtLevelOneWithNoXP() {
        let progress = ExplorerProgress(spots: [])

        #expect(progress.level == 1)
        #expect(progress.totalXP == 0)
        #expect(progress.xpNeededForNextLevel == 100)
    }

    @Test func firstVisitGivesMoreXPThanRepeatVisits() {
        let undiscoveredSpot = Spot(name: "Café", category: .food, latitude: 59.9, longitude: 10.7)
        let visitedTwiceSpot = Spot(name: "Café", category: .food, latitude: 59.9, longitude: 10.7,
                                    visits: [Visit(), Visit()])

        #expect(ExplorerProgress.xpEarned(at: undiscoveredSpot) == XPReward.savedSpot)
        #expect(ExplorerProgress.xpEarned(at: visitedTwiceSpot)
                == XPReward.savedSpot + XPReward.firstVisit + XPReward.repeatVisit)
    }

    @Test func hiddenGemsGiveBonusXPOnFirstCheckIn() {
        let hiddenGem = Spot(name: "Courtyard", category: .hiddenGem, latitude: 59.9, longitude: 10.7)

        #expect(ExplorerProgress.xpForNextCheckIn(at: hiddenGem) == XPReward.firstVisit + XPReward.hiddenGemBonus)
    }

    @Test func enoughXPLevelsTheUserUp() {
        /// 3 oppdagede matsteder = 3 * (10 + 50) = 180 XP, som er mer enn de 100 XP som trengs for nivå 2
        let spots: [Spot] = (0..<3).map { index in
            Spot(name: "Spot \(index)", category: .food, latitude: 59.9, longitude: 10.7, visits: [Visit()])
        }

        let progress = ExplorerProgress(spots: spots)

        #expect(progress.totalXP == 180)
        #expect(progress.level == 2)
        #expect(progress.xpIntoCurrentLevel == 80)
    }
}

struct BadgeTests {

    @Test func foodieOnlyCountsDiscoveredFoodSpots() {
        let spots: [Spot] = [
            Spot(name: "A", category: .food, latitude: 0, longitude: 0, visits: [Visit()]),
            Spot(name: "B", category: .food, latitude: 0, longitude: 0),
            Spot(name: "C", category: .sight, latitude: 0, longitude: 0, visits: [Visit()])
        ]

        #expect(Badge.foodie.currentValue(for: spots) == 1)
        #expect(Badge.foodie.isUnlocked(by: spots) == false)
        #expect(Badge.firstSteps.isUnlocked(by: spots))
    }

    /// Et besøk i dag på gitt klokkeslett, i samme tidssone som merkene bruker
    private func visit(atHour hour: Int) throws -> Visit {
        let date: Date = try #require(Calendar.current.date(bySettingHour: hour, minute: 15, second: 0, of: .now))
        return Visit(date: date)
    }

    @Test func nightOwlAndEarlyBirdLookAtTheTimeOfDay() throws {
        let lateSpot = [Spot(name: "Bar", category: .nightlife, latitude: 0, longitude: 0, visits: [try visit(atHour: 23)])]
        let earlySpot = [Spot(name: "Bakery", category: .food, latitude: 0, longitude: 0, visits: [try visit(atHour: 6)])]
        let lunchSpot = [Spot(name: "Café", category: .food, latitude: 0, longitude: 0, visits: [try visit(atHour: 12)])]

        #expect(Badge.nightOwl.isUnlocked(by: lateSpot))
        #expect(Badge.earlyBird.isUnlocked(by: earlySpot))
        #expect(Badge.nightOwl.isUnlocked(by: lunchSpot) == false)
        #expect(Badge.earlyBird.isUnlocked(by: lunchSpot) == false)
        #expect(Badge.nightOwl.isSecret && Badge.earlyBird.isSecret)
    }

    @Test func allRounderNeedsEveryCategoryDiscovered() {
        let oneOfEach: [Spot] = SpotCategory.allCases.map { category in
            Spot(name: category.rawValue, category: category, latitude: 0, longitude: 0, visits: [Visit()])
        }
        /// Lagret, men aldri besøkt, teller ikke
        let lastOneNotVisited: [Spot] = oneOfEach.dropLast() + [Spot(name: "Not yet", category: oneOfEach.last?.category ?? .food,
                                                                    latitude: 0, longitude: 0)]

        #expect(Badge.allRounder.isUnlocked(by: oneOfEach))
        #expect(Badge.allRounder.isUnlocked(by: lastOneNotVisited) == false)
    }

    @Test func roadTripperMeasuresTheLongestDistanceBetweenSpots() {
        let oslo = Spot(name: "Oslo", category: .sight, latitude: 59.9139, longitude: 10.7522)
        let bergen = Spot(name: "Bergen", category: .sight, latitude: 60.3913, longitude: 5.3221)
        let alsoOslo = Spot(name: "Grünerløkka", category: .food, latitude: 59.9230, longitude: 10.7590)

        // Oslo til Bergen er omtrent 300 km i luftlinje
        #expect(Badge.roadTripper.isUnlocked(by: [oslo, alsoOslo, bergen]))
        #expect(Badge.roadTripper.currentValue(for: [oslo, bergen]) > 250)
        #expect(Badge.roadTripper.isUnlocked(by: [oslo, alsoOslo]) == false)
    }

    @Test func shutterbugAndSunseekerCountTheRightVisits() {
        let photo = Data([0xFF, 0xD8])
        let sunnyDay = WeatherSnapshot(temperatureCelsius: 21, windSpeedMetersPerSecond: 2, symbolCode: "clearsky_day")
        let clearNight = WeatherSnapshot(temperatureCelsius: 12, windSpeedMetersPerSecond: 2, symbolCode: "clearsky_night")

        let visits: [Visit] = [
            Visit(weather: sunnyDay, photoData: photo),
            Visit(weather: sunnyDay, photoData: photo),
            Visit(weather: clearNight, photoData: photo),
            Visit(weather: nil, photoData: nil)
        ]
        let spots = [Spot(name: "Beach", category: .nature, latitude: 0, longitude: 0, visits: visits)]

        #expect(Badge.shutterbug.currentValue(for: spots) == 3)
        #expect(Badge.shutterbug.isUnlocked(by: spots))
        // Den klare natten teller ikke som sol
        #expect(Badge.sunseeker.currentValue(for: spots) == 2)
        #expect(Badge.sunseeker.isUnlocked(by: spots) == false)
    }

    @Test func localLegendNeedsTenVisitsAtOneSpot() {
        let nineVisits = Spot(name: "Café", category: .food, latitude: 0, longitude: 0,
                              visits: Array(repeating: Visit(), count: 9))
        let tenVisits = Spot(name: "Café", category: .food, latitude: 0, longitude: 0,
                             visits: (0..<10).map { _ in Visit() })

        #expect(Badge.regular.isUnlocked(by: [nineVisits]))
        #expect(Badge.localLegend.isUnlocked(by: [nineVisits]) == false)
        #expect(Badge.localLegend.isUnlocked(by: [tenVisits]))
    }
}

struct CheckInRuleTests {

    private let operaHouse = Spot(name: "Opera", category: .sight, latitude: 59.9075, longitude: 10.7531)
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeLocation(latitude: Double,
                              age: TimeInterval = 0,
                              horizontalAccuracy: CLLocationAccuracy = 5) -> CLLocation {
        CLLocation(coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: operaHouse.longitude),
                   altitude: 0,
                   horizontalAccuracy: horizontalAccuracy,
                   verticalAccuracy: -1,
                   timestamp: now.addingTimeInterval(-age))
    }

    @Test func userCloseToSpotCanCheckIn() {
        let userLocation = makeLocation(latitude: 59.9076, age: 60, horizontalAccuracy: 50)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    now: now)

        #expect(availability == .available)
    }

    @Test func userFarAwayCannotCheckIn() {
        let userLocation = makeLocation(latitude: 59.9500)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    now: now)

        guard case .tooFarAway(let distanceInMeters) = availability else {
            Issue.record("Forventet tooFarAway, fikk \(availability)")
            return
        }
        #expect(distanceInMeters > CheckInRule.maximumDistanceInMeters)
    }

    @Test(arguments: [61.0, -1.0])
    func oldOrFutureLocationIsIgnored(age: TimeInterval) {
        let userLocation = makeLocation(latitude: operaHouse.latitude, age: age)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    now: now)

        #expect(availability == .locating)
    }

    @Test(arguments: [
        (-1.0, CheckInAvailability.locating),
        (Double.nan, .locating),
        (Double.infinity, .locating),
        (50.1, .locationAccuracyInsufficient)
    ])
    func checkInRejectsAnUnreliableLocation(horizontalAccuracy: Double, expected: CheckInAvailability) {
        let userLocation = makeLocation(latitude: operaHouse.latitude, horizontalAccuracy: horizontalAccuracy)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    now: now)

        #expect(availability == expected)
    }

    @Test func invalidCoordinatesAreIgnored() {
        let userLocation = makeLocation(latitude: 91)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    now: now)

        #expect(availability == .locating)
    }

    @Test func reducedAccuracyIsReportedEvenWithAPreviouslyAccurateLocation() {
        let userLocation = makeLocation(latitude: operaHouse.latitude)

        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: userLocation,
                                                    authorizationStatus: .authorizedAlways,
                                                    accuracyAuthorization: .reducedAccuracy,
                                                    now: now)

        #expect(availability == .preciseLocationNeeded)
    }

    @Test func deniedPermissionIsReportedBeforeDistance() {
        let availability = CheckInRule.availability(at: operaHouse,
                                                    userLocation: nil,
                                                    authorizationStatus: .denied,
                                                    now: now)

        #expect(availability == .locationDenied)
    }
}

/// En stand-in for posisjons-repositoryet i testene under. Her er det bare posisjonen som betyr noe.
@MainActor
private final class StubUserLocationRepository: UserLocationRepositoryProtocol {
    let currentLocation: CLLocation?
    let currentHeading: CLHeading? = nil
    let authorizationStatus: CLAuthorizationStatus = .authorizedAlways
    let accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy

    init(currentLocation: CLLocation?) {
        self.currentLocation = currentLocation
    }

    func requestAuthorization() {
        // no-op
    }
}

@MainActor
struct FacingDirectionTests {

    private func makeLocation(course: Double) -> CLLocation {
        CLLocation(coordinate: CLLocationCoordinate2D(latitude: 59.91, longitude: 10.75),
                   altitude: 0,
                   horizontalAccuracy: 5,
                   verticalAccuracy: 5,
                   course: course,
                   speed: 1.5,
                   timestamp: .now)
    }

    @Test func movingWithoutCompassUsesTheCourse() {
        let repository = StubUserLocationRepository(currentLocation: makeLocation(course: 90))

        #expect(repository.facingDirectionInDegrees == 90)
    }

    @Test func standingStillWithoutCompassHidesTheCone() {
        /// CoreLocation melder negativ kurs når det ikke er noen bevegelse
        let repository = StubUserLocationRepository(currentLocation: makeLocation(course: -1))

        #expect(repository.facingDirectionInDegrees == nil)
    }
}

struct WeatherConditionTests {

    @Test func symbolCodesBecomeConditions() {
        #expect(WeatherCondition(symbolCode: "clearsky_day") == .clear)
        #expect(WeatherCondition(symbolCode: "partlycloudy_night") == .partlyCloudy)
        #expect(WeatherCondition(symbolCode: "lightrainshowers_day") == .lightRain)
        #expect(WeatherCondition(symbolCode: "heavysnow") == .snow)
        // Torden slår regn når en kode har begge
        #expect(WeatherCondition(symbolCode: "rainandthunder") == .thunder)
    }

    @Test func checkingInInTheRainUnlocksRainOrShine() {
        let rainyVisit = Visit(weather: WeatherSnapshot(temperatureCelsius: 6, windSpeedMetersPerSecond: 4, symbolCode: "rain"))
        let sunnyVisit = Visit(weather: WeatherSnapshot(temperatureCelsius: 20, windSpeedMetersPerSecond: 1, symbolCode: "clearsky_day"))

        let sunnySpots = [Spot(name: "Beach", category: .nature, latitude: 0, longitude: 0, visits: [sunnyVisit])]
        let rainySpots = [Spot(name: "Beach", category: .nature, latitude: 0, longitude: 0, visits: [sunnyVisit, rainyVisit])]

        #expect(Badge.rainOrShine.isUnlocked(by: sunnySpots) == false)
        #expect(Badge.rainOrShine.isUnlocked(by: rainySpots))
    }
}

struct SpotCategoryTests {

    @Test func pointOfInterestTagsSuggestACategory() {
        #expect(SpotCategory.suggested(forPointOfInterestTags: ["poi", "food_court"]) == .food)
        #expect(SpotCategory.suggested(forPointOfInterestTags: ["poi", "museum"]) == .sight)
        #expect(SpotCategory.suggested(forPointOfInterestTags: ["onstreetBus"]) == nil)
    }
}
