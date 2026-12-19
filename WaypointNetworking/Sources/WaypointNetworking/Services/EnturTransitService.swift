import Foundation

import WaypointFoundation

/// Finner holdeplasser nær en koordinat og de neste avgangene i sanntid.
public struct EnturTransitService: TransitServiceProtocol {

    private let httpClient: HTTPClient = HTTPClient(identificationHeaders: EnturAPI.identificationHeaders)

    public init() {
        // no-op
    }

    public func fetchNearbyStops(latitude: Double, longitude: Double, limit: Int) async throws -> [TransitStop] {
        guard let url = EnturAPI.nearbyStopsURL(latitude: latitude, longitude: longitude, limit: limit) else {
            throw NetworkError.invalidURL
        }

        let response: GeocoderResponse = try await httpClient.get(GeocoderResponse.self, from: url)

        return response.features.map(TransitStop.init(from:))
    }

    public func fetchDepartures(forStopID stopID: String, limit: Int) async throws -> [Departure] {
        guard let url = EnturAPI.journeyPlannerURL else {
            throw NetworkError.invalidURL
        }

        // Avgangstider ser ut som "2026-11-17T19:46:14+01:00", og det forstår `.iso8601`
        let decoder: JSONDecoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let query: DeparturesQuery = DeparturesQuery(stopID: stopID, numberOfDepartures: limit)
        let response: DeparturesResponse = try await httpClient.post(query,
                                                                     to: url,
                                                                     expecting: DeparturesResponse.self,
                                                                     decoder: decoder)

        let estimatedCalls: [DeparturesResponse.EstimatedCall] = response.data.stopPlace?.estimatedCalls ?? []

        return estimatedCalls.map(Departure.init(from:))
    }
}
