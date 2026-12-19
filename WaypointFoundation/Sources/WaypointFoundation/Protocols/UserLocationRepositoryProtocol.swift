import CoreLocation

/// Vet hvor brukeren er, og om vi har lov til å vite det.
public protocol UserLocationRepositoryProtocol: AnyObject {
    var currentLocation: CLLocation? { get }
    var currentHeading: CLHeading? { get }
    var authorizationStatus: CLAuthorizationStatus { get }
    var accuracyAuthorization: CLAccuracyAuthorization { get }

    func requestAuthorization()
}
