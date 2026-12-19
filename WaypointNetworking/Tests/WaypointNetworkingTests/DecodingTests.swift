import Foundation
import Testing

import WaypointFoundation
@testable import WaypointNetworking

/// Disse testene dekoder ekte svar lagret fra Entur, så en endring i API-et viser seg her
/// i stedet for som en forvirrende feil i appen.
struct DecodingTests {

    private func loadFixture(named fixtureName: String) throws -> Data {
        let url = try #require(Bundle.module.url(forResource: fixtureName,
                                                 withExtension: "json",
                                                 subdirectory: "Fixtures"))
        return try Data(contentsOf: url)
    }

    @Test func placeSearchDecodesIntoSuggestionsWithCategories() throws {
        let data = try loadFixture(named: "autocomplete")

        let response = try JSONDecoder().decode(GeocoderResponse.self, from: data)
        let suggestions = response.features.compactMap(PlaceSuggestion.init(from:))

        let mathallen = try #require(suggestions.first)
        #expect(mathallen.name == "Mathallen")
        #expect(mathallen.locality == "Oslo")
        #expect(mathallen.suggestedCategory == .food)
        // GeoJSON er [lengdegrad, breddegrad], så dette sjekker at vi ikke har byttet dem om
        #expect(mathallen.latitude > 59 && mathallen.latitude < 60)
        #expect(mathallen.longitude > 10 && mathallen.longitude < 11)
    }

    @Test func nearbyStopsDecodeWithDistanceInMeters() throws {
        let data = try loadFixture(named: "nearby_stops")

        let response = try JSONDecoder().decode(GeocoderResponse.self, from: data)
        let stops = response.features.map(TransitStop.init(from:))

        let nearestStop = try #require(stops.first)
        #expect(nearestStop.id.hasPrefix("NSR:StopPlace:"))
        #expect(nearestStop.distanceInMeters < 1000)
        #expect(!nearestStop.transportModes.isEmpty)
    }

    @Test func departuresDecodeWithISO8601Dates() throws {
        let data = try loadFixture(named: "departures")
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let response = try decoder.decode(DeparturesResponse.self, from: data)
        let departures = (response.data.stopPlace?.estimatedCalls ?? []).map(Departure.init(from:))

        #expect(departures.count == 3)
        #expect(departures.allSatisfy { !$0.lineCode.isEmpty })
        #expect(departures.allSatisfy { $0.transportMode != .unknown })
    }

    @Test func unknownStopGivesNoDeparturesInsteadOfAnError() throws {
        let data = try loadFixture(named: "departures_unknown_stop")

        let response = try JSONDecoder().decode(DeparturesResponse.self, from: data)

        #expect(response.data.stopPlace == nil)
    }

    @Test func graphQLErrorsRejectEvenAPartialDepartureResponse() {
        let data = Data("""
        {"data":{"stopPlace":null},"errors":[{"message":"Unable to resolve stop place"}]}
        """.utf8)

        #expect(throws: NetworkError.invalidResponse) {
            try JSONDecoder().decode(DeparturesResponse.self, from: data)
        }
    }

    @Test(arguments: ["{}", #"{"data":{}}"#, #"{"data":null}"#])
    func missingGraphQLDataIsNotAnUnknownStop(json: String) {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(DeparturesResponse.self, from: Data(json.utf8))
        }
    }

    @Test func weatherForecastDecodesIntoTheCurrentWeather() throws {
        let data = try loadFixture(named: "locationforecast")

        let response = try JSONDecoder().decode(LocationForecastResponse.self, from: data)
        let currentWeather = try #require(WeatherSnapshot(from: response))

        #expect(currentWeather.temperatureCelsius > -50 && currentWeather.temperatureCelsius < 50)
        #expect(currentWeather.windSpeedMetersPerSecond >= 0)
        #expect(!currentWeather.symbolCode.isEmpty)
    }

    @Test func coordinatesAreRoundedToFourDecimalsForMet() throws {
        let url = try #require(MetAPI.locationForecastURL(latitude: 59.922212345, longitude: 10.752198765))

        #expect(url.absoluteString.contains("lat=59.9222"))
        #expect(url.absoluteString.contains("lon=10.7522"))
    }

    @Test func stopCategoriesBecomeUniqueTransportModes() {
        let modes = TransportMode.modes(fromStopCategories: ["onstreetBus", "onstreetTram", "onstreetBus", "metroStation"])

        #expect(modes == [.bus, .tram, .metro])
    }
}
