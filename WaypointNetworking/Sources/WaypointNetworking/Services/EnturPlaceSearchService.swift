import Foundation

import WaypointFoundation

/// Søker i Enturs geocoder etter restauranter, severdigheter, adresser og holdeplasser i hele Norge.
public struct EnturPlaceSearchService: PlaceSearchServiceProtocol {

    private let httpClient: HTTPClient = HTTPClient(identificationHeaders: EnturAPI.identificationHeaders)

    public init() {
        // no-op
    }

    public func searchPlaces(matching query: String,
                             focusLatitude: Double?,
                             focusLongitude: Double?) async throws -> [PlaceSuggestion] {
        guard let url = EnturAPI.autocompleteURL(query: query,
                                                 focusLatitude: focusLatitude,
                                                 focusLongitude: focusLongitude) else {
            throw NetworkError.invalidURL
        }

        let response: GeocoderResponse = try await httpClient.get(GeocoderResponse.self, from: url)

        return response.features.compactMap(PlaceSuggestion.init(from:))
    }
}
