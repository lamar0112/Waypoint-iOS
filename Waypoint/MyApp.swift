import SwiftUI
import SwiftData
import CoreLocation

import WaypointFoundation
import WaypointNetworking
import WaypointData
import WaypointLocation
import WaypointSwiftUI

/// Sammensetningsroten: det ene stedet der de ekte implementasjonene lages og kobles sammen.
///
/// Tjenestene sendes inn i repositoriene, og repositoriene legges i SwiftUI-environment.
/// Alt under kjenner bare protokollene, og derfor kan previews bruke mocks i stedet.
/// Det skjer én gang, på appnivå, så alle vinduer deler de samme repositoriene.
@main struct MyApp: App {

    private let modelContainer: ModelContainer

    private let spotRepository: any SpotRepositoryProtocol
    private let placeSearchRepository: any PlaceSearchRepositoryProtocol
    private let transitRepository: any TransitRepositoryProtocol
    private let weatherRepository: any WeatherRepositoryProtocol
    private let userLocationRepository: any UserLocationRepositoryProtocol

    init() {
        do {
            modelContainer = try ModelContainer(for: SpotEntity.self, VisitEntity.self,
                                                migrationPlan: WaypointMigrationPlan.self)
        } catch let error {
            // Uten lagring kan appen ikke gjøre noe nyttig, så det ærligste er å stoppe med en tydelig feil
            fatalError("Klarte ikke å lage SwiftData-containeren: \(error)")
        }

        spotRepository = SpotRepository(modelContext: modelContainer.mainContext)
        placeSearchRepository = PlaceSearchRepository(placeSearchService: EnturPlaceSearchService())
        transitRepository = TransitRepository(transitService: EnturTransitService())
        weatherRepository = WeatherRepository(weatherService: MetWeatherService())
        userLocationRepository = UserLocationRepository(locationManager: CLLocationManager())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.spotRepository, spotRepository)
                .environment(\.placeSearchRepository, placeSearchRepository)
                .environment(\.transitRepository, transitRepository)
                .environment(\.weatherRepository, weatherRepository)
                .environment(\.userLocationRepository, userLocationRepository)
        }
    }
}
