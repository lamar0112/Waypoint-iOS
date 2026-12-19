import CoreLocation
import Observation

import WaypointFoundation

/// Later som brukeren står ved Oslo S og har gitt tillatelse til posisjon.
@Observable
public final class MockUserLocationRepository: UserLocationRepositoryProtocol {

    public private(set) var currentLocation: CLLocation?
    public private(set) var currentHeading: CLHeading?
    public private(set) var authorizationStatus: CLAuthorizationStatus
    public let accuracyAuthorization: CLAccuracyAuthorization

    public init(currentLocation: CLLocation? = CLLocation(latitude: 59.9111, longitude: 10.7528),
                authorizationStatus: CLAuthorizationStatus = .authorizedWhenInUse,
                accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy) {
        self.currentLocation = currentLocation
        self.authorizationStatus = authorizationStatus
        self.accuracyAuthorization = accuracyAuthorization
    }

    public func requestAuthorization() {
        // no-op
    }
}
