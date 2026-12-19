/// Om brukeren kan sjekke inn på et sted akkurat nå, og hvis ikke, hvorfor.
nonisolated public enum CheckInAvailability: Equatable, Sendable {
    case available
    case tooFarAway(distanceInMeters: Double)
    case locating
    case locationPermissionNeeded
    case locationDenied
    case preciseLocationNeeded
    case locationAccuracyInsufficient
}
