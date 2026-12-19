import Foundation

/// Feil ved lagring eller lasting av brukerens egne data.
nonisolated public enum PersistenceError: LocalizedError, Equatable, Sendable {
    case spotNotFound

    public var errorDescription: String? {
        switch self {
        case .spotNotFound:
            "This spot no longer exists. It may have been deleted."
        }
    }
}
