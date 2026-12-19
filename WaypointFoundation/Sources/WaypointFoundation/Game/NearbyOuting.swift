import CoreLocation
import Foundation

/// Foreslår en kort tur mellom steder brukeren allerede har lagret.
nonisolated public enum NearbyOuting {
    /// Luftlinjen er et grovt anslag, men et gammelt punkt eller flere hundre meter feil kan endre første stopp.
    public static func canSuggest(from location: CLLocation, now: Date = .now) -> Bool {
        CLLocationCoordinate2DIsValid(location.coordinate)
            && (0...120).contains(now.timeIntervalSince(location.timestamp))
            && (0...300).contains(location.horizontalAccuracy)
    }

    public static func suggest(from start: CLLocation, among spots: [Spot]) -> [OutingStop] {
        var candidates = spots.filter { !$0.isDiscovered }
        var stops: [OutingStop] = []
        var origin = start
        var remainingDistance: CLLocationDistance = 3_000

        // Velg nærmeste neste sted. En grense per etappe hindrer at ett fjernt sted dominerer turen.
        // Core Location måler i luftlinje. Brukeren kan åpne gangveien til et stopp i Apple Kart.
        while stops.count < 3 {
            let nearest = candidates.enumerated().map { index, spot in
                (index: index, stop: OutingStop(spot: spot, distanceFromPreviousStop: origin.distance(from: spot.location)))
            }.min { first, second in
                if first.stop.distanceFromPreviousStop == second.stop.distanceFromPreviousStop {
                    return first.stop.id.uuidString < second.stop.id.uuidString
                }
                return first.stop.distanceFromPreviousStop < second.stop.distanceFromPreviousStop
            }

            guard let nearest,
                  nearest.stop.distanceFromPreviousStop <= min(1_500, remainingDistance) else {
                break
            }

            stops.append(nearest.stop)
            candidates.remove(at: nearest.index)
            origin = nearest.stop.spot.location
            remainingDistance -= nearest.stop.distanceFromPreviousStop
        }

        return stops
    }
}

nonisolated public struct OutingStop: Identifiable, Sendable {
    public var id: UUID { spot.id }

    public let spot: Spot
    public let distanceFromPreviousStop: CLLocationDistance
}
