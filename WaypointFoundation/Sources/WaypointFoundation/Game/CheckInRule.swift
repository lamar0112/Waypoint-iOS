import CoreLocation

/// Den viktigste spillregelen: du må faktisk *være der* for å sjekke inn.
nonisolated public enum CheckInRule {

    /// Hvor nær, i meter, brukeren må være et sted for å sjekke inn.
    public static let maximumDistanceInMeters: Double = 150

    public static let maximumLocationAge: TimeInterval = 60
    public static let maximumHorizontalAccuracy: CLLocationAccuracy = 50

    public static func availability(at spot: Spot,
                                    userLocation: CLLocation?,
                                    authorizationStatus: CLAuthorizationStatus,
                                    accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy,
                                    now: Date = .now) -> CheckInAvailability {
        switch authorizationStatus {
        case .notDetermined:
            return .locationPermissionNeeded
        case .denied, .restricted:
            return .locationDenied
        default:
            break
        }

        guard accuracyAuthorization == .fullAccuracy else {
            return .preciseLocationNeeded
        }

        // En gammel eller ugyldig måling kan plassere brukeren ved et sted de allerede har forlatt.
        guard let userLocation,
              (0...maximumLocationAge).contains(now.timeIntervalSince(userLocation.timestamp)),
              CLLocationCoordinate2DIsValid(userLocation.coordinate),
              userLocation.horizontalAccuracy.isFinite,
              userLocation.horizontalAccuracy >= 0 else {
            return .locating
        }

        guard userLocation.horizontalAccuracy <= maximumHorizontalAccuracy else {
            return .locationAccuracyInsufficient
        }

        let distanceInMeters: Double = userLocation.distance(from: spot.location)

        guard distanceInMeters <= maximumDistanceInMeters else {
            return .tooFarAway(distanceInMeters: distanceInMeters)
        }

        return .available
    }
}
