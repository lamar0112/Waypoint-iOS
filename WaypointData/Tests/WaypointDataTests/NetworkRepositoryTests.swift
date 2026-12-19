import Foundation
import CoreLocation
import Testing

import WaypointFoundation
@testable import WaypointData

// MARK: - Testdubletter

/// Teller hvor mange ganger en tjeneste faktisk ble spurt, så vi kan bevise at mellomlagringen virker.
/// En actor, fordi tjenestene kalles fra oppgaver som kjører samtidig.
private actor CallCounter {
    private(set) var count: Int = 0

    func increment() {
        count += 1
    }
}

/// Gir holdeplassene med den fjerneste først, og lar den nærmeste svare tregest,
/// så testen kan sjekke at repositoryet sorterer svarene selv.
private struct StubTransitService: TransitServiceProtocol {
    let callCounter: CallCounter

    func fetchNearbyStops(latitude: Double, longitude: Double, limit: Int) async throws -> [TransitStop] {
        await callCounter.increment()
        return [
            TransitStop(id: "far", name: "Far", distanceInMeters: 900, transportModes: [.bus]),
            TransitStop(id: "near", name: "Near", distanceInMeters: 100, transportModes: [.tram])
        ]
    }

    func fetchDepartures(forStopID stopID: String, limit: Int) async throws -> [Departure] {
        if stopID == "near" {
            try await Task.sleep(for: .milliseconds(50))
        }
        return []
    }
}

private struct StubWeatherService: WeatherServiceProtocol {
    let callCounter: CallCounter

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        await callCounter.increment()
        return WeatherSnapshot(temperatureCelsius: 3, windSpeedMetersPerSecond: 2, symbolCode: "cloudy")
    }
}

private struct StubPlaceSearchService: PlaceSearchServiceProtocol {
    let callCounter: CallCounter

    func searchPlaces(matching query: String, focusLatitude: Double?, focusLongitude: Double?) async throws -> [PlaceSuggestion] {
        await callCounter.increment()
        return []
    }
}

// MARK: - Tester

@MainActor
struct TransitRepositoryTests {

    @Test func stopsComeBackNearestFirstEvenWhenTheyFinishInAnotherOrder() async throws {
        let repository = TransitRepository(transitService: StubTransitService(callCounter: CallCounter()))

        let stopDepartures = try await repository.fetchStopDepartures(nearLatitude: 59.91, longitude: 10.75)

        #expect(stopDepartures.map(\.stop.id) == ["near", "far"])
    }

    @Test func askingTwiceWithinAMinuteOnlyCallsTheAPIOnce() async throws {
        let callCounter = CallCounter()
        let repository = TransitRepository(transitService: StubTransitService(callCounter: callCounter))

        _ = try await repository.fetchStopDepartures(nearLatitude: 59.91, longitude: 10.75)
        _ = try await repository.fetchStopDepartures(nearLatitude: 59.91, longitude: 10.75)

        #expect(await callCounter.count == 1)
    }
}

@MainActor
struct WeatherRepositoryTests {

    @Test func theSamePlaceIsOnlyFetchedOnceWhileTheCacheIsFresh() async throws {
        let callCounter = CallCounter()
        let repository = WeatherRepository(weatherService: StubWeatherService(callCounter: callCounter))

        _ = try await repository.fetchCurrentWeather(atLatitude: 59.9222, longitude: 10.7521)
        _ = try await repository.fetchCurrentWeather(atLatitude: 59.9222, longitude: 10.7521)
        _ = try await repository.fetchCurrentWeather(atLatitude: 60.3913, longitude: 5.3221)

        // To forskjellige steder gir to kall, selv om vi spurte tre ganger
        #expect(await callCounter.count == 2)
    }

    @Test func weatherCacheExpiresAfterThirtyMinutes() async throws {
        let callCounter = CallCounter()
        var now = Date(timeIntervalSince1970: 1_000)
        let repository = WeatherRepository(weatherService: StubWeatherService(callCounter: callCounter),
                                           now: { now })

        #expect(repository.cachedCurrentWeather(atLatitude: 59.9222, longitude: 10.7521) == nil)
        #expect(await callCounter.count == 0)

        let weather = try await repository.fetchCurrentWeather(atLatitude: 59.9222, longitude: 10.7521)
        now.addTimeInterval(30 * 60 - 1)
        #expect(repository.cachedCurrentWeather(atLatitude: 59.9222, longitude: 10.7521) == weather)
        #expect(repository.cachedCurrentWeather(atLatitude: 60.3913, longitude: 5.3221) == nil)
        #expect(await callCounter.count == 1)

        now.addTimeInterval(1)
        #expect(repository.cachedCurrentWeather(atLatitude: 59.9222, longitude: 10.7521) == nil)
        #expect(await callCounter.count == 1)
        _ = try await repository.fetchCurrentWeather(atLatitude: 59.9222, longitude: 10.7521)
        #expect(await callCounter.count == 2)
    }
}

@MainActor
struct PlaceSearchRepositoryTests {

    @Test func oneLetterDoesNotHitTheAPI() async throws {
        let callCounter = CallCounter()
        let repository = PlaceSearchRepository(placeSearchService: StubPlaceSearchService(callCounter: callCounter))

        let suggestions = try await repository.searchPlaces(matching: " m ", near: nil)

        #expect(suggestions.isEmpty)
        #expect(await callCounter.count == 0)
    }
}
