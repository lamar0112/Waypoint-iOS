import Testing

@testable import WaypointFoundation

/// Filteret er en ren regel i Foundation, så det kan testes uten visninger og uten database.
struct SpotVisitFilterTests {

    @Test func filtersSpotsByWhetherTheyHaveAVisit() {
        let visited = Spot(name: "Operaen", category: .sight, latitude: 59.9075, longitude: 10.7531,
                           visits: [Visit()])
        let notVisited = Spot(name: "Mathallen", category: .food, latitude: 59.9222, longitude: 10.7521)

        #expect(SpotVisitFilter.all.includes(visited))
        #expect(SpotVisitFilter.all.includes(notVisited))
        #expect(SpotVisitFilter.visited.includes(visited))
        #expect(!SpotVisitFilter.visited.includes(notVisited))
        #expect(!SpotVisitFilter.notVisited.includes(visited))
        #expect(SpotVisitFilter.notVisited.includes(notVisited))
    }
}
