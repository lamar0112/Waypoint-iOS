import Foundation

/// Feil fra kontakt med eksterne API-er, skrevet slik at de kan vises rett til brukeren.
nonisolated public enum NetworkError: LocalizedError, Equatable, Sendable {
    case invalidURL
    case offline
    case timedOut
    case invalidResponse
    case badStatusCode(Int)
    case decodingFailed
    case requestFailed

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            "The request could not be created."
        case .offline:
            "You seem to be offline. Check your connection and try again."
        case .timedOut:
            "The server took too long to answer. Try again in a moment."
        case .invalidResponse, .decodingFailed:
            "The server sent something unexpected. Try again later."
        case .badStatusCode(let statusCode):
            "The server answered with an error (\(statusCode)). Try again later."
        case .requestFailed:
            "Something went wrong while loading. Try again."
        }
    }
}
