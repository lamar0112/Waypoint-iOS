/// Snakker med et API for stedssøk.
///
/// Tjenester er verdityper uten tilstand som bare vet hvordan man henter og dekoder.
/// De er `Sendable`, så repositories kan kalle dem fra oppgaver som kjører samtidig.
nonisolated public protocol PlaceSearchServiceProtocol: Sendable {
    func searchPlaces(matching query: String,
                      focusLatitude: Double?,
                      focusLongitude: Double?) async throws -> [PlaceSuggestion]
}
