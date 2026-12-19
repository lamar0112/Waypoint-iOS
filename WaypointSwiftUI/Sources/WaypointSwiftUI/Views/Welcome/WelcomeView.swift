import SwiftUI
import CoreLocation

import WaypointFoundation
import WaypointMocks

/// En kort velkomst første gang appen åpnes: hva Waypoint er, regelen for innsjekking,
/// og hvorfor appen vil vite hvor brukeren er, *før* iOS spør om tillatelse.
///
/// Den kan hoppes over når som helst, og kan vises igjen fra «About Waypoint».
struct WelcomeView: View {

    @Environment(\.userLocationRepository) private var userLocationRepository

    @AppStorage(AppStorageKeys.hasSeenWelcome) private var hasSeenWelcome: Bool = false
    @State private var currentPage: WelcomePage = .collect

    var body: some View {
        NavigationStack {
            TabView(selection: $currentPage) {
                ForEach(WelcomePage.allCases) { page in
                    makePageView(for: page)
                        .tag(page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .background(Color.paper)
            .safeAreaInset(edge: .bottom) {
                makeBottomButton()
            }
            .toolbar {
                // Å hoppe over forlater velkomsten uten å fullføre, så det er avbryt-handlingen (cancellationAction)
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") {
                        didFinishWelcome()
                    }
                }
            }
        }
    }

    // MARK: - Visningsfunksjoner

    private func makePageView(for page: WelcomePage) -> some View {
        // En ScrollView, så teksten alltid har plass til å vokse med stor tekst og i liggende modus
        ScrollView {
            VStack(spacing: 28) {
                makeIllustration(for: page)
                    .padding(.top, 24)

                VStack(spacing: 12) {
                    Text(page.title)
                        .font(.largeTitle.weight(.black))
                    Text(page.message)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)

                if page == .gettingThere {
                    makeLocationPermissionView()
                }
            }
            .padding(.horizontal, 24)
            // Gir plass over sideprikkene
            .padding(.bottom, 48)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        // Utenfor forelesningene: når siden er kortere enn skjermen, sentrerer dette den loddrett
        // i stedet for å la den ligge øverst. Med veldig stor tekst scroller den som vanlig.
        .defaultScrollAnchor(.center, for: .alignment)
        // Ingen strikkeffekt når alt allerede får plass
        .scrollBounceBehavior(.basedOnSize)
    }

    /// Store tegneserieikoner for hver side. Bare pynt, så VoiceOver hopper over dem.
    @ViewBuilder
    private func makeIllustration(for page: WelcomePage) -> some View {
        switch page {
        case .collect:
            HStack(spacing: -14) {
                CategoryIconView(category: .food, baseSize: 76)
                    .rotationEffect(.degrees(-8))
                CategoryIconView(category: .sight, baseSize: 92)
                    .zIndex(1)
                CategoryIconView(category: .hiddenGem, baseSize: 76)
                    .rotationEffect(.degrees(8))
            }

        case .checkIn:
            Image(systemName: "flag.checkered")
                .font(.system(size: 54, weight: .bold))
                .foregroundStyle(Color.inkOnColor)
                .frame(width: 120, height: 120)
                .background(Color.waypointGreen, in: Circle())
                .overlay {
                    Circle().strokeBorder(Color.ink, lineWidth: 3)
                }
                .overlay(alignment: .bottomTrailing) {
                    Text("+\(XPReward.firstVisit) XP")
                        .font(.headline.weight(.black))
                        .foregroundStyle(Color.inkOnColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.waypointYellow, in: Capsule())
                        .overlay {
                            Capsule().strokeBorder(Color.ink, lineWidth: 2)
                        }
                        .rotationEffect(.degrees(-10))
                        .offset(x: 30, y: 6)
                }
                .accessibilityHidden(true)

        case .gettingThere:
            HStack(spacing: 20) {
                Image(systemName: "tram.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 96, height: 96)
                    .background(TransportMode.tram.color, in: Circle())
                    .overlay {
                        Circle().strokeBorder(Color.ink, lineWidth: 3)
                    }
                // En himmelblå sirkel, fordi den hvite skyen alene nesten forsvinner mot papirbakgrunnen
                Image(systemName: "cloud.sun.fill")
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 48))
                    .frame(width: 96, height: 96)
                    .background(Color.waypointBlue, in: Circle())
                    .overlay {
                        Circle().strokeBorder(Color.ink, lineWidth: 3)
                    }
            }
            .accessibilityHidden(true)
        }
    }

    /// Viser det som passer for hvor brukeren er i tillatelsesflyten
    @ViewBuilder
    private func makeLocationPermissionView() -> some View {
        switch userLocationRepository.authorizationStatus {
        case .notDetermined:
            Button {
                userLocationRepository.requestAuthorization()
            } label: {
                Label("Allow Location", systemImage: "location.fill")
            }
            .buttonStyle(.comic(.waypointBlue))
            .frame(maxWidth: 320)

        case .denied, .restricted:
            Label("Location is off. You can turn it on in Settings whenever you like.", systemImage: "location.slash")
                .font(.subheadline)
                .foregroundStyle(.secondary)

        default:
            // Bare haken er grønn. Grønn tekst på papirbakgrunnen ville vært for svak å lese (cirka 2:1).
            Label {
                Text("Location is on")
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.waypointGreen)
            }
            .font(.headline)
        }
    }

    private func makeBottomButton() -> some View {
        Button {
            didTapNext()
        } label: {
            Text(currentPage.next == nil ? "Start Exploring" : "Next")
        }
        .buttonStyle(.comic())
        .frame(maxWidth: 400)
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }

    // MARK: - Metoder

    private func didTapNext() {
        guard let nextPage = currentPage.next else {
            didFinishWelcome()
            return
        }

        withAnimation {
            currentPage = nextPage
        }
    }

    /// Å lagre `true` får RootView til å lukke velkomsten, siden coveret leser den samme lagrede verdien
    private func didFinishWelcome() {
        hasSeenWelcome = true
    }
}

#Preview {
    WelcomeView()
        .environment(\.userLocationRepository, MockUserLocationRepository(authorizationStatus: .notDetermined))
}
