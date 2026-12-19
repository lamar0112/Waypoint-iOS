import Foundation
import CoreLocation

/// Prestasjoner brukeren låser opp ved å lagre og besøke steder.
///
/// Som `ExplorerProgress` regnes merkene ut fra stedene i stedet for å lagres,
/// så å slette et sted kan også låse et merke igjen. Dataene forteller alltid sannheten.
///
/// Rekkefølgen på casene er rekkefølgen i klistremerkeboken: de enkle først, de hemmelige sist.
nonisolated public enum Badge: String, CaseIterable, Identifiable, Sendable {
    case firstSteps
    case bootsOnTheGround
    case collector
    case explorer
    case foodie
    case gemHunter
    case regular
    case localLegend
    case rainOrShine
    case sunseeker
    case allRounder
    case shutterbug
    case roadTripper
    case earlyBird
    case nightOwl

    public var id: Self {
        self
    }

    public var title: String {
        switch self {
        case .firstSteps:
            "First Steps"
        case .bootsOnTheGround:
            "Boots on the Ground"
        case .collector:
            "Collector"
        case .explorer:
            "Explorer"
        case .foodie:
            "Foodie"
        case .gemHunter:
            "Gem Hunter"
        case .regular:
            "Regular"
        case .localLegend:
            "Local Legend"
        case .rainOrShine:
            "Rain or Shine"
        case .sunseeker:
            "Sunseeker"
        case .allRounder:
            "All-Rounder"
        case .shutterbug:
            "Shutterbug"
        case .roadTripper:
            "Road Tripper"
        case .earlyBird:
            "Early Bird"
        case .nightOwl:
            "Night Owl"
        }
    }

    public var requirement: String {
        switch self {
        case .firstSteps:
            "Save your first spot"
        case .bootsOnTheGround:
            "Check in at a spot for the first time"
        case .collector:
            "Save \(goal) spots"
        case .explorer:
            "Check in \(goal) times"
        case .foodie:
            "Discover \(goal) food & drink spots"
        case .gemHunter:
            "Discover \(goal) hidden gems"
        case .regular:
            "Check in at the same spot \(goal) times"
        case .localLegend:
            "Check in at the same spot \(goal) times"
        case .rainOrShine:
            "Check in while it's raining or snowing"
        case .sunseeker:
            "Check in under a clear sky \(goal) times"
        case .allRounder:
            "Discover a spot in every category"
        case .shutterbug:
            "Add a photo to \(goal) check-ins"
        case .roadTripper:
            "Save two spots at least \(goal) km apart"
        case .earlyBird:
            "Check in before 7 in the morning"
        case .nightOwl:
            "Check in after 10 at night"
        }
    }

    /// Hemmelige merker vises som «???» til de er låst opp, så det fortsatt er noe å oppdage.
    public var isSecret: Bool {
        switch self {
        case .earlyBird, .nightOwl:
            true
        default:
            false
        }
    }

    /// Tallet brukeren må nå for å låse opp merket.
    public var goal: Int {
        switch self {
        case .firstSteps, .bootsOnTheGround, .rainOrShine, .earlyBird, .nightOwl:
            1
        case .collector, .explorer, .localLegend:
            10
        case .foodie:
            5
        case .gemHunter, .regular, .sunseeker, .shutterbug:
            3
        case .allRounder:
            SpotCategory.allCases.count
        case .roadTripper:
            100
        }
    }

    /// Hva fremgangen telles i, vist etter tallene, for eksempel «57/100 km».
    public var progressUnit: String {
        self == .roadTripper ? " km" : ""
    }

    /// Hvor langt brukeren har kommet mot `goal`.
    public func currentValue(for spots: [Spot]) -> Int {
        let visits: [Visit] = spots.flatMap(\.visits)

        switch self {
        case .firstSteps, .collector:
            return spots.count
        case .bootsOnTheGround, .explorer:
            return visits.count
        case .foodie:
            return spots.filter { $0.category == .food && $0.isDiscovered }.count
        case .gemHunter:
            return spots.filter { $0.category == .hiddenGem && $0.isDiscovered }.count
        case .regular, .localLegend:
            return spots.map(\.visits.count).max() ?? 0
        case .rainOrShine:
            // Bruker været som er lagret på hver innsjekking, så det eksterne API-et mater rett inn i spillet
            return visits.filter { $0.weather?.condition.isRoughWeather == true }.count
        case .sunseeker:
            return visits.filter(Self.isUnderClearSky).count
        case .allRounder:
            // Et `Set` tar med hver kategori én gang, uansett hvor mange steder som har den
            return Set(spots.filter(\.isDiscovered).map(\.category)).count
        case .shutterbug:
            return visits.filter { $0.photoData != nil }.count
        case .roadTripper:
            return Int(Self.longestDistanceInMeters(between: spots) / 1000)
        case .earlyBird:
            return visits.filter { (4..<7).contains(Self.hour(of: $0)) }.count
        case .nightOwl:
            return visits.filter { Self.hour(of: $0) >= 22 || Self.hour(of: $0) < 4 }.count
        }
    }

    public func isUnlocked(by spots: [Spot]) -> Bool {
        currentValue(for: spots) >= goal
    }

    // MARK: - Hjelpere

    /// Timen på døgnet (0–23) i brukerens egen tidssone
    private static func hour(of visit: Visit) -> Int {
        Calendar.current.component(.hour, from: visit.date)
    }

    /// Klart eller lettskyet vær i dagslys. En stjerneklar natt er fin, men det er ikke sol.
    private static func isUnderClearSky(_ visit: Visit) -> Bool {
        guard let weather = visit.weather, !weather.isNight else {
            return false
        }

        return weather.condition == .clear || weather.condition == .fair
    }

    /// Den lengste avstanden mellom to lagrede steder. Core Location måler langs jordoverflaten.
    /// Alle par sammenlignes, og det går helt fint for de få hundre stedene én person lagrer.
    static func longestDistanceInMeters(between spots: [Spot]) -> Double {
        var longestDistance: Double = 0

        for (index, spot) in spots.enumerated() {
            for otherSpot in spots.dropFirst(index + 1) {
                longestDistance = max(longestDistance, spot.location.distance(from: otherSpot.location))
            }
        }

        return longestDistance
    }
}
