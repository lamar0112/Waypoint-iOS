import CoreLocation

/// Radaren finner det nærmeste stedet brukeren ikke har sjekket inn på ennå, og sier hvor det ligger.
///
/// Idéen er hentet fra «Nearby» i Pokémon GO: du ser ikke alt på en gang, bare hva som er nærmest
/// og om du går riktig vei. Dette er ren logikk uten SwiftUI, så den kan testes uten simulator.
nonisolated public enum SpotRadar {

    /// Det nærmeste stedet som ikke er besøkt, eller `nil` hvis alle stedene er besøkt.
    public static func nearestUndiscoveredSpot(to userLocation: CLLocation, among spots: [Spot]) -> RadarTarget? {
        spots
            .filter { !$0.isDiscovered }
            .map { spot in
                RadarTarget(spot: spot,
                            distanceInMeters: userLocation.distance(from: spot.location),
                            bearingInDegrees: bearingInDegrees(from: userLocation.coordinate, to: spot.coordinate))
            }
            .min { $0.distanceInMeters < $1.distanceInMeters }
    }

    /// Retningen man må gå i fra ett punkt for å komme til et annet, i grader fra nord (0 = nord, 90 = øst).
    ///
    /// Core Location kan måle avstand, men ikke retning mellom to punkter, så her brukes den vanlige
    /// formelen for startretning langs en storsirkel (Veness, u.å.). Vinklene må være i radianer.
    public static func bearingInDegrees(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) -> Double {
        let startLatitude: Double = start.latitude * .pi / 180
        let endLatitude: Double = end.latitude * .pi / 180
        let longitudeDifference: Double = (end.longitude - start.longitude) * .pi / 180

        let y: Double = sin(longitudeDifference) * cos(endLatitude)
        let x: Double = cos(startLatitude) * sin(endLatitude)
            - sin(startLatitude) * cos(endLatitude) * cos(longitudeDifference)

        // atan2 gir svar fra -180 til 180 grader. Vi gjør det om til 0–360, som et kompass.
        let degrees: Double = atan2(y, x) * 180 / .pi
        return (degrees + 360).truncatingRemainder(dividingBy: 360)
    }
}

/// Det radaren peker på: et sted, hvor langt unna det er og i hvilken retning.
nonisolated public struct RadarTarget: Sendable, Equatable {
    public let spot: Spot
    public let distanceInMeters: Double
    /// Retningen fra brukeren til stedet i grader fra nord.
    public let bearingInDegrees: Double

    /// Offentlig, så previews i SwiftUI-pakken kan lage et mål uten å regne ut posisjoner
    public init(spot: Spot, distanceInMeters: Double, bearingInDegrees: Double) {
        self.spot = spot
        self.distanceInMeters = distanceInMeters
        self.bearingInDegrees = bearingInDegrees
    }

    public var warmth: RadarWarmth {
        RadarWarmth(distanceInMeters: distanceInMeters)
    }

    public var compassDirection: CompassDirection {
        CompassDirection(bearingInDegrees: bearingInDegrees)
    }
}

/// «Varmere/kaldere», som i gjemsel: jo nærmere, jo varmere.
nonisolated public enum RadarWarmth: Sendable, Equatable {
    /// Nær nok til å sjekke inn
    case hot
    case warm
    case cool
    case cold

    public init(distanceInMeters: Double) {
        switch distanceInMeters {
        case ...CheckInRule.maximumDistanceInMeters:
            self = .hot
        case ..<500:
            self = .warm
        case ..<2_000:
            self = .cool
        default:
            self = .cold
        }
    }
}

/// De åtte kompassretningene. Brukes i teksten til VoiceOver, der en pil på skjermen ikke hjelper.
nonisolated public enum CompassDirection: CaseIterable, Sendable {
    case north
    case northEast
    case east
    case southEast
    case south
    case southWest
    case west
    case northWest

    /// Hver retning dekker 45 grader. Nord går fra 337,5 til 22,5 grader, derfor legger vi til 22,5 før vi deler.
    public init(bearingInDegrees: Double) {
        let normalizedBearing: Double = (bearingInDegrees.truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)
        let sectorIndex: Int = Int((normalizedBearing + 22.5) / 45) % Self.allCases.count
        self = Self.allCases[sectorIndex]
    }

    public var title: String {
        switch self {
        case .north:
            "north"
        case .northEast:
            "north-east"
        case .east:
            "east"
        case .southEast:
            "south-east"
        case .south:
            "south"
        case .southWest:
            "south-west"
        case .west:
            "west"
        case .northWest:
            "north-west"
        }
    }
}
