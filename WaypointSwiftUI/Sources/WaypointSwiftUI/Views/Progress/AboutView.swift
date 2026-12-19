import SwiftUI

/// «About Waypoint»: versjon, hvor dataene kommer fra og hvordan brukerens data behandles.
///
/// Lisensene til Entur og MET ber apper om å kreditere dem, og en kort, ærlig personverntekst
/// er det folk forventer å finne i en ekte app.
struct AboutView: View {

    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppStorageKeys.hasSeenWelcome) private var hasSeenWelcome: Bool = false

    private let enturURL: URL? = URL(string: "https://developer.entur.org")
    private let metURL: URL? = URL(string: "https://api.met.no")
    private let weatherLicenseURL: URL? = URL(string: "https://creativecommons.org/licenses/by/4.0/")

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("A travel passport for the places you want to visit and the memories you bring home.")
                    LabeledContent("Version", value: appVersion)
                }

                Section {
                    if let enturURL {
                        Link(destination: enturURL) {
                            Label("Place search and public transport: Entur (NLOD)", systemImage: "tram.fill")
                        }
                    }
                    if let metURL {
                        Link(destination: metURL) {
                            Label("Weather: MET Norway (CC BY 4.0)", systemImage: "cloud.sun.fill")
                        }
                    }
                    if let weatherLicenseURL {
                        Link("Weather data license (CC BY 4.0)", destination: weatherLicenseURL)
                    }
                    Label("Maps: Apple Maps", systemImage: "map.fill")
                } header: {
                    Text("Data Sources")
                }

                Section {
                    Text("Waypoint stores your places, visits and photos locally. Sharing a postcard sends the details shown in its preview, including any note or photo. Entur receives your search text and, when available, an approximate position to rank results. Entur and MET Norway receive saved spot coordinates for departures and weather. Waypoint does not record where you move.")
                } header: {
                    Text("Privacy")
                }

                Section {
                    Button {
                        didTapShowWelcomeAgain()
                    } label: {
                        Label("Show Welcome Again", systemImage: "sparkles")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("About Waypoint")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    /// Lukker arket, og RootView viser velkomsten igjen fordi den lagrede verdien endret seg
    private func didTapShowWelcomeAgain() {
        dismiss()
        hasSeenWelcome = false
    }
}

#Preview {
    AboutView()
}
