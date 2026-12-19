import Foundation
import Testing

import WaypointFoundation

struct StopDeparturesTests {

    @Test func onlyDeparturesAfterTheDisplayTimeRemainVisible() {
        let now = Date(timeIntervalSince1970: 1_000)
        let stop = TransitStop(id: "stop", name: "Station", distanceInMeters: 100, transportModes: [.bus])
        let departures = [-30, 0, 30].map { seconds in
            Departure(id: String(seconds),
                      lineCode: "37",
                      destination: "Station",
                      expectedDepartureTime: now.addingTimeInterval(Double(seconds)),
                      transportMode: .bus,
                      isRealtime: true)
        }
        let stopDepartures = StopDepartures(stop: stop, departures: departures)

        #expect(stopDepartures.upcomingDepartures(at: now).map(\.id) == ["30"])
    }
}
