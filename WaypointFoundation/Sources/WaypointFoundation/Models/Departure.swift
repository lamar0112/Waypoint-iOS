import Foundation

/// Én kommende avgang fra en holdeplass.
nonisolated public struct Departure: Identifiable, Hashable, Sendable {
    public let id: String
    /// Linjenummeret, for eksempel «19».
    public let lineCode: String
    public let destination: String
    public let expectedDepartureTime: Date
    public let transportMode: TransportMode
    /// `true` når tiden kommer fra sanntidssporing og ikke fra rutetabellen.
    public let isRealtime: Bool

    public init(id: String,
                lineCode: String,
                destination: String,
                expectedDepartureTime: Date,
                transportMode: TransportMode,
                isRealtime: Bool) {
        self.id = id
        self.lineCode = lineCode
        self.destination = destination
        self.expectedDepartureTime = expectedDepartureTime
        self.transportMode = transportMode
        self.isRealtime = isRealtime
    }
}
