import Foundation

/// Samler besøk fra flere steder. Journalen følger SwiftData gjennom stedene og trenger ingen egen lagring.
nonisolated public struct JournalEntry: Identifiable, Sendable {
    public var id: UUID { visit.id }

    public let spot: Spot
    public let visit: Visit

    public static func entries(for spots: [Spot]) -> [JournalEntry] {
        spots.flatMap { spot in
            spot.visits.map { JournalEntry(spot: spot, visit: $0) }
        }.sorted { first, second in
            if first.visit.date == second.visit.date {
                return first.id.uuidString < second.id.uuidString
            }
            return first.visit.date > second.visit.date
        }
    }
}
