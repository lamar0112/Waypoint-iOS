/// Nøkler for de få små innstillingene som lagres med `@AppStorage`.
///
/// `@AppStorage` lagrer en enkel verdi i `UserDefaults` og tegner visningene som leser den på nytt når den endres.
/// Den er ment for små innstillinger som «har brukeren sett velkomsten?», ikke for brukerens steder,
/// som ligger i SwiftData. Samlet her så en skrivefeil i en nøkkel ikke kan lage en ny, separat innstilling.
enum AppStorageKeys {
    static let hasSeenWelcome: String = "hasSeenWelcome"
}
