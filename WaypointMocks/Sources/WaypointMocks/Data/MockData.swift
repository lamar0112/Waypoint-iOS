import Foundation

import WaypointFoundation

/// Realistiske eksempeldata til previews, plassert rundt i Oslo sentrum.
public enum MockData {

    public static let lightRain: WeatherSnapshot = WeatherSnapshot(temperatureCelsius: 6.4,
                                                                    windSpeedMetersPerSecond: 4.2,
                                                                    symbolCode: "lightrain",
                                                                    precipitationNextHourMillimeters: 0.6)

    public static let sunnyEvening: WeatherSnapshot = WeatherSnapshot(temperatureCelsius: 18.1,
                                                                       windSpeedMetersPerSecond: 1.5,
                                                                       symbolCode: "clearsky_day")

    public static let spots: [Spot] = [
        Spot(name: "Mathallen Oslo",
             category: .food,
             tip: "Go hungry and share small plates from different counters.",
             rating: 5,
             priceLevel: .moderate,
             latitude: 59.9222,
             longitude: 10.7521,
             address: "Vulkan 5, Oslo",
             createdAt: .now.addingTimeInterval(-86_400 * 6),
             visits: [
                Visit(date: .now.addingTimeInterval(-86_400 * 2), note: "The fish soup was unreal", weather: lightRain),
                Visit(date: .now.addingTimeInterval(-86_400 * 5), note: "")
             ]),
        Spot(name: "Opera House Roof",
             category: .sight,
             tip: "Walk all the way up at sunset, it's free and the view over the fjord is unbeatable.",
             rating: 5,
             priceLevel: .free,
             latitude: 59.9075,
             longitude: 10.7531,
             address: "Kirsten Flagstads plass 1, Oslo",
             createdAt: .now.addingTimeInterval(-86_400 * 4),
             visits: [Visit(date: .now.addingTimeInterval(-86_400), note: "Golden hour 🔥", weather: sunnyEvening)]),
        Spot(name: "Damstredet",
             category: .hiddenGem,
             tip: "Tiny wooden houses from the 1700s. Feels like a different century.",
             rating: 4,
             priceLevel: .free,
             latitude: 59.9215,
             longitude: 10.7486,
             address: "Damstredet, Oslo",
             createdAt: .now.addingTimeInterval(-86_400 * 3)),
        Spot(name: "Sognsvann Loop",
             category: .nature,
             tip: "Take the metro to the last stop. The loop around the lake is 3.3 km and flat.",
             rating: 4,
             priceLevel: .free,
             latitude: 59.9738,
             longitude: 10.7330,
             address: "Sognsvann, Oslo",
             createdAt: .now.addingTimeInterval(-86_400 * 2)),
        Spot(name: "Blå",
             category: .nightlife,
             tip: "Jazz on Sundays, riverside terrace in summer.",
             rating: 4,
             priceLevel: .budget,
             latitude: 59.9201,
             longitude: 10.7525,
             address: "Brenneriveien 9C, Oslo",
             createdAt: .now.addingTimeInterval(-86_400))
    ]

    public static let placeSuggestions: [PlaceSuggestion] = [
        PlaceSuggestion(id: "1", name: "Mathallen", locality: "Oslo", label: "Mathallen, Oslo",
                        latitude: 59.9222, longitude: 10.7521, pointOfInterestTags: ["poi", "food_court"]),
        PlaceSuggestion(id: "2", name: "Vigelandsparken", locality: "Oslo", label: "Vigelandsparken, Oslo",
                        latitude: 59.9270, longitude: 10.7009, pointOfInterestTags: ["poi", "park"]),
        PlaceSuggestion(id: "3", name: "Munch", locality: "Oslo", label: "Munch, Oslo",
                        latitude: 59.9058, longitude: 10.7553, pointOfInterestTags: ["poi", "museum"])
    ]

    public static var stopDepartures: [StopDepartures] {
        [
            StopDepartures(
                stop: TransitStop(id: "NSR:StopPlace:58366", name: "Jernbanetorget",
                                  distanceInMeters: 240, transportModes: [.bus, .tram, .metro]),
                departures: [
                    Departure(id: "a", lineCode: "19", destination: "Ljabru",
                              expectedDepartureTime: .now.addingTimeInterval(120), transportMode: .tram, isRealtime: true),
                    Departure(id: "b", lineCode: "3", destination: "Mortensrud",
                              expectedDepartureTime: .now.addingTimeInterval(300), transportMode: .metro, isRealtime: true),
                    Departure(id: "c", lineCode: "34", destination: "Ekeberg hageby",
                              expectedDepartureTime: .now.addingTimeInterval(660), transportMode: .bus, isRealtime: false)
                ]),
            StopDepartures(
                stop: TransitStop(id: "NSR:StopPlace:61444", name: "Storgata",
                                  distanceInMeters: 410, transportModes: [.tram, .bus]),
                departures: [
                    Departure(id: "d", lineCode: "17", destination: "Rikshospitalet",
                              expectedDepartureTime: .now.addingTimeInterval(60), transportMode: .tram, isRealtime: true)
                ])
        ]
    }
}
