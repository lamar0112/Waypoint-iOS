import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Hver fane har sin egen navigasjonsstabel, så brukeren beholder plassen sin ved fanebytte.
///
/// Fanelinjen og verktøylinjene er vanlige systemkomponenter, så de får Liquid Glass
/// og oppfører seg som resten av iOS. Tegneseriestilen ligger i innholdet.
public struct RootView: View {

    @Environment(\.spotRepository) private var spotRepository

    @AppStorage(AppStorageKeys.hasSeenWelcome) private var hasSeenWelcome: Bool = false
    @State private var loadErrorMessage: String?

    public init() {
        // no-op
    }

    public var body: some View {
        TabView {
            Tab("Explore", systemImage: "map.fill") {
                NavigationStack {
                    ExploreMapView()
                }
            }

            Tab("My Spots", systemImage: "mappin.and.ellipse") {
                NavigationStack {
                    SpotListView()
                }
            }

            Tab("Journal", systemImage: "book.closed.fill") {
                NavigationStack {
                    JournalView()
                }
            }

            Tab("Progress", systemImage: "trophy.fill") {
                NavigationStack {
                    ExplorerProgressView()
                }
            }
        }
        // Fanelinjen i Liquid Glass krymper når man scroller nedover og gir innholdet mer plass, som i Apples egne apper
        .tabBarMinimizeBehavior(.onScrollDown)
        // Avrundede systemfonter gir tegneseriefølelsen og skalerer fortsatt med Dynamic Type
        .fontDesign(.rounded)
        // Velkomsten dekker hele appen første gang. Den lukker seg selv ved å lagre `hasSeenWelcome`.
        .fullScreenCover(isPresented: isShowingWelcome) {
            WelcomeView()
                .fontDesign(.rounded)
        }
        .task {
            didLaunch()
        }
        .alert("Couldn't Load Your Spots", isPresented: isShowingLoadError) {
            Button("Try Again") {
                didLaunch()
            }
            Button("OK", role: .cancel) {
                // no-op, varselet lukker seg selv
            }
        } message: {
            Text(loadErrorMessage ?? "")
        }
    }

    private var isShowingWelcome: Binding<Bool> {
        Binding {
            !hasSeenWelcome
        } set: { isPresented in
            if !isPresented {
                hasSeenWelcome = true
            }
        }
    }

    private var isShowingLoadError: Binding<Bool> {
        Binding {
            loadErrorMessage != nil
        } set: { isPresented in
            if !isPresented {
                loadErrorMessage = nil
            }
        }
    }

    private func didLaunch() {
        do {
            try spotRepository.fetchSpots()
        } catch {
            loadErrorMessage = error.localizedDescription
        }
    }
}

#Preview {
    RootView()
        .environment(\.spotRepository, MockSpotRepository())
        .environment(\.placeSearchRepository, MockPlaceSearchRepository())
        .environment(\.transitRepository, MockTransitRepository())
        .environment(\.weatherRepository, MockWeatherRepository())
        .environment(\.userLocationRepository, MockUserLocationRepository())
}
