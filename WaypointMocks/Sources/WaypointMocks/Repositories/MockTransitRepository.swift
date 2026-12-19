import Foundation

import WaypointFoundation

/// Gir eksempelavganger, eller en feil hvis `shouldFail` er satt, så begge tilstandene kan vises i preview.
public final class MockTransitRepository: TransitRepositoryProtocol {

    private let shouldFail: Bool

    public init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }

    public func fetchStopDepartures(nearLatitude latitude: Double, longitude: Double) async throws -> [StopDepartures] {
        try await Task.sleep(for: .milliseconds(500))

        guard !shouldFail else {
            throw NetworkError.offline
        }

        return MockData.stopDepartures
    }
}
