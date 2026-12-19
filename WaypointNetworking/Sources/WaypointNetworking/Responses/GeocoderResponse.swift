import WaypointFoundation

/// GeoJSON-formatet Enturs geocoder svarer med, både for stedssøk og holdeplasser i nærheten.
///
/// Vi tar bare med feltene vi bruker. `JSONDecoder` hopper over resten.
struct GeocoderResponse: Decodable, Sendable {
    let features: [Feature]

    struct Feature: Decodable, Sendable {
        let geometry: Geometry
        let properties: Properties
    }

    struct Geometry: Decodable, Sendable {
        /// GeoJSON lagrer koordinater som `[lengdegrad, breddegrad]`, altså motsatt av det man skulle tro.
        let coordinates: [Double]
    }

    struct Properties: Decodable, Sendable {
        let id: String
        let name: String
        let label: String?
        let locality: String?
        /// Kilometer fra punktet vi spurte om. Finnes bare ved omvendt oppslag (reverse).
        let distance: Double?
        /// Merkelapper som `["poi", "restaurant"]` eller `["onstreetBus", "metroStation"]`.
        let category: [String]?
    }
}

// MARK: - Hvordan et svar gjør seg selv om til domenemodeller

extension GeocoderResponse.Feature {

    var latitude: Double? {
        geometry.coordinates.count == 2 ? geometry.coordinates[1] : nil
    }

    var longitude: Double? {
        geometry.coordinates.count == 2 ? geometry.coordinates[0] : nil
    }
}

extension PlaceSuggestion {

    /// Gir `nil` for treff uten brukbar koordinat, så de kan hoppes over med `compactMap`.
    init?(from feature: GeocoderResponse.Feature) {
        guard let latitude = feature.latitude, let longitude = feature.longitude else {
            return nil
        }

        self.init(id: feature.properties.id,
                  name: feature.properties.name,
                  locality: feature.properties.locality,
                  label: feature.properties.label ?? feature.properties.name,
                  latitude: latitude,
                  longitude: longitude,
                  pointOfInterestTags: feature.properties.category ?? [])
    }
}

extension TransitStop {

    init(from feature: GeocoderResponse.Feature) {
        let distanceInKilometers: Double = feature.properties.distance ?? 0

        self.init(id: feature.properties.id,
                  name: feature.properties.name,
                  distanceInMeters: distanceInKilometers * 1000,
                  transportModes: TransportMode.modes(fromStopCategories: feature.properties.category ?? []))
    }
}

extension TransportMode {

    /// Entur beskriver holdeplasser med kategorier som «onstreetBus» eller «railStation».
    /// Vi gjør dem om til en liste med unike transportformer, i samme rekkefølge som de kom.
    static func modes(fromStopCategories stopCategories: [String]) -> [TransportMode] {
        var modes: [TransportMode] = []

        for stopCategory in stopCategories {
            let mode: TransportMode
            switch stopCategory {
            case "onstreetBus", "busStation":
                mode = .bus
            case "onstreetTram", "tramStation":
                mode = .tram
            case "metroStation":
                mode = .metro
            case "railStation":
                mode = .rail
            case "ferryStop", "ferryPort", "harbourPort":
                mode = .water
            case "airport":
                mode = .air
            case "coachStation":
                mode = .coach
            default:
                continue
            }

            if !modes.contains(mode) {
                modes.append(mode)
            }
        }

        return modes
    }
}
