/// Finner ut hvordan man kommer seg til et sted med kollektivtransport.
public protocol TransitRepositoryProtocol: AnyObject {
    func fetchStopDepartures(nearLatitude latitude: Double, longitude: Double) async throws -> [StopDepartures]
}
