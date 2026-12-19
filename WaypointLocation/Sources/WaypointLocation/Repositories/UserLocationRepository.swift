import CoreLocation
import Observation

import WaypointFoundation

/// Pakker inn `CLLocationManager` og gir brukerens posisjon videre til SwiftUI.
///
/// Den bruker delegate-mønsteret: vi gir oss selv til location manager som `delegate`,
/// og den ringer oss tilbake hver gang posisjonen, retningen eller tillatelsen endrer seg.
/// Den ber bare om tillatelse «mens appen er i bruk», fordi appen aldri trenger posisjon i bakgrunnen.
@Observable
public final class UserLocationRepository: NSObject, UserLocationRepositoryProtocol {

    public private(set) var currentLocation: CLLocation?
    public private(set) var currentHeading: CLHeading?
    public private(set) var authorizationStatus: CLAuthorizationStatus
    public private(set) var accuracyAuthorization: CLAccuracyAuthorization

    @ObservationIgnored private let locationManager: CLLocationManager

    public init(locationManager: CLLocationManager) {
        self.locationManager = locationManager
        self.authorizationStatus = locationManager.authorizationStatus
        self.accuracyAuthorization = locationManager.accuracyAuthorization

        super.init()

        // Ti meter er nøyaktig nok for innsjekking, og sparer batteri sammenlignet med «best»
        locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        // Også en bruker som står stille trenger nye målinger for å kunne sjekke inn.
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.pausesLocationUpdatesAutomatically = false
        // Gi bare beskjed når brukeren snur seg minst 5 grader, så kompasskjeglen ikke tegnes på nytt for småskjelv
        locationManager.headingFilter = 5
        locationManager.delegate = self
    }

    public func requestAuthorization() {
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            startUpdates()
        default:
            // Brukeren sa nei. Det respekterer vi, og skjermen forklarer hvordan det kan slås på i Innstillinger.
            break
        }
    }

    private func startUpdates() {
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
    }
}

// MARK: - CLLocationManagerDelegate

extension UserLocationRepository: CLLocationManagerDelegate {

    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latestLocation = locations.last else {
            return
        }
        if let currentLocation, currentLocation.timestamp > latestLocation.timestamp {
            return
        }

        currentLocation = latestLocation
    }

    public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        currentHeading = newHeading
    }

    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if accuracyAuthorization != manager.accuracyAuthorization {
            accuracyAuthorization = manager.accuracyAuthorization
            currentLocation = nil
        }

        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            startUpdates()
        } else {
            manager.stopUpdatingLocation()
            manager.stopUpdatingHeading()
            currentLocation = nil
            currentHeading = nil
        }
    }

    public func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        // Feil som «posisjon ukjent» går over av seg selv. Location manager prøver igjen, så vi beholder siste kjente posisjon.
    }
}
