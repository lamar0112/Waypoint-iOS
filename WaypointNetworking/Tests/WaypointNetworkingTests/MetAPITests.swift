import Foundation
import Testing

@testable import WaypointNetworking

/// Sjekker det MET krever av hver forespørsel, uten å gå på nettet.
struct MetAPITests {

    @Test func identifiesTheAppWithNameAndVersionOnly() throws {
        let userAgent: String = try #require(MetAPI.identificationHeaders["User-Agent"])

        #expect(userAgent.hasPrefix("Waypoint/1.0"))
        // Eksamen er anonym, så User-Agent skal ikke inneholde noen e-postadresse
        #expect(!userAgent.contains("@"))
    }
}
