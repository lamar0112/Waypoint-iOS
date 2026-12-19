import SwiftUI
import MapKit

import WaypointFoundation
import WaypointMocks

/// Kartstilene brukeren kan bytte mellom. Satellitt er nyttig for å finne natursteder og stier.
enum MapStyleOption: String, CaseIterable, Identifiable {
    case standard
    case hybrid
    case satellite

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .standard:
            "Standard"
        case .hybrid:
            "Hybrid"
        case .satellite:
            "Satellite"
        }
    }

    var symbolName: String {
        switch self {
        case .standard:
            "map"
        case .hybrid:
            "map.fill"
        case .satellite:
            "globe.europe.africa.fill"
        }
    }

    /// Apples egne interessepunkter er skjult, så det er brukerens steder som synes.
    ///
    /// Standardkartet er flatt med vilje: det er det første som vises, og 3D-terreng
    /// (`elevation: .realistic`) mer enn doblet oppstartstiden (cirka 6 s → 2,6 s i simulatoren).
    /// Hybrid og satellitt beholder 3D, fordi brukeren velger dem når de vil ha flere detaljer.
    var mapStyle: MapStyle {
        switch self {
        case .standard:
            .standard(emphasis: .muted, pointsOfInterest: .excludingAll)
        case .hybrid:
            .hybrid(elevation: .realistic, pointsOfInterest: .excludingAll)
        case .satellite:
            .imagery(elevation: .realistic)
        }
    }
}

/// Hva kartet viser akkurat nå: midten og hvor høyt over bakken kameraet er.
///
/// En vanlig klasse og ikke `@Observable`, med vilje: den endres mange ganger i sekundet mens kartet beveger seg,
/// og ingen visning trenger å tegnes på nytt av det. Verdiene leses først når brukeren trykker «Add Spot Here».
final class VisibleMapArea {
    var centerCoordinate: CLLocationCoordinate2D?
    var cameraDistanceInMeters: Double = .infinity
}

/// Hjemskjermen: alle brukerens steder på et kart, som en spillverden man kan gå ut og utforske.
struct ExploreMapView: View {

    @Environment(\.spotRepository) private var spotRepository
    @Environment(\.userLocationRepository) private var userLocationRepository
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var selectedSpotID: UUID?
    @State private var mapStyleOption: MapStyleOption = .standard
    @State private var detailLevel: AnnotationDetailLevel = .full
    /// Hvor mye selve kartet er rotert fra nord. Kompasskjeglen må trekke fra dette,
    /// ellers peker den feil vei så snart brukeren roterer kartet.
    @State private var cameraHeadingInDegrees: Double = 0
    /// Hva kartet viser akkurat nå. Brukes som posisjon for «Add Spot Here»
    @State private var visibleMapArea: VisibleMapArea = VisibleMapArea()
    @State private var isShowingNewSpotForm: Bool = false
    @State private var nearbyWalk: NearbyWalkView.Request?
    @AppStorage(AppStorageKeys.hasSeenWelcome) private var hasSeenWelcome: Bool = false

    var body: some View {
        makeMapView()
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                makeToolbarContent()
            }
            .safeAreaInset(edge: .bottom) {
                // Ved de største tekststørrelsene i liggende modus er bunnfeltet høyere enn plassen over fanelinjen.
                // Da kan det rulles, i stedet for at tekst blir kuttet og knappen havner bak fanelinjen.
                ViewThatFits(in: .vertical) {
                    makeBottomBarView()

                    ScrollView {
                        makeBottomBarView()
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .sheet(isPresented: isShowingSelectedSpot) {
                makeSelectedSpotSheet()
            }
            .sheet(isPresented: $isShowingNewSpotForm) {
                SpotFormView(mode: .create(suggestedCoordinate: suggestedCoordinateForNewSpot))
            }
            .sheet(item: $nearbyWalk) { request in
                NearbyWalkView(start: request.start)
            }
            .onAppear {
                startLocationIfWelcomeIsDone()
            }
            .onChange(of: hasSeenWelcome) {
                startLocationIfWelcomeIsDone()
            }
    }

    // MARK: - Visningsfunksjoner

    private func makeMapView() -> some View {
        Map(position: $cameraPosition, selection: $selectedSpotID) {
            makeUserLocationAnnotation()

            ForEach(spotRepository.spots) { spot in
                Annotation(spot.name, coordinate: spot.coordinate) {
                    SpotMarkerView(spot: spot,
                                   detailLevel: detailLevel,
                                   isSelected: selectedSpotID == spot.id)
                }
                .annotationTitles(detailLevel == .full ? .automatic : .hidden)
                .tag(spot.id)
            }
        }
        .mapStyle(mapStyleOption.mapStyle)
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
        // Mens kartet beveger seg: hold markørenes detaljnivå, kompasskjeglen og midten til «Add Spot Here» i takt med kameraet.
        // Midten ble først lagret i et eget `.onMapCameraChange(frequency: .onEnd)`, men verdien var borte når knappen
        // ble trykket (sjekket med logging i simulatoren). Derfor skjer alt her.
        .onMapCameraChange(frequency: .continuous) { cameraContext in
            didChangeCamera(cameraContext)
        }
    }

    /// Vår egen brukermarkør i stedet for systemets, så vi kan tegne kompasskjeglen fra forelesning 20
    @MapContentBuilder
    private func makeUserLocationAnnotation() -> some MapContent {
        if let userLocation = userLocationRepository.currentLocation {
            Annotation("", coordinate: userLocation.coordinate, anchor: .center) {
                UserLocationMarker(coneRotation: headingConeRotation)
            }
        }
    }

    /// Retningen brukeren vender, dreid så den stemmer med hvordan kartet er rotert på skjermen
    private var headingConeRotation: Angle? {
        guard let facingDirectionInDegrees = userLocationRepository.facingDirectionInDegrees else {
            return nil
        }

        return .degrees(facingDirectionInDegrees - cameraHeadingInDegrees)
    }

    @ToolbarContentBuilder
    private func makeToolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Picker("Map Style", selection: $mapStyleOption) {
                    ForEach(MapStyleOption.allCases) { option in
                        Label(option.title, systemImage: option.symbolName)
                            .tag(option)
                    }
                }
            } label: {
                Label("Map Style", systemImage: "square.3.layers.3d")
            }
        }
    }

    /// Det nærmeste stedet brukeren ikke har besøkt ennå. `nil` uten posisjon, eller når alt er besøkt.
    private var radarTarget: RadarTarget? {
        guard let userLocation = userLocationRepository.currentLocation else {
            return nil
        }

        return SpotRadar.nearestUndiscoveredSpot(to: userLocation, among: spotRepository.spots)
    }

    /// Hvor et nytt sted fra kartet skal ligge til å begynne med.
    ///
    /// Når kartet viser et lite område, mener brukeren midten av det de ser på. Viser kartet en hel landsdel,
    /// er midten bare et tilfeldig punkt (uten posisjon havnet det midt i Sverige), så da bruker vi posisjonen.
    /// Uten posisjon gir dette `nil`, og skjemaet ber brukeren søke eller velge på kartet.
    private var suggestedCoordinateForNewSpot: CLLocationCoordinate2D? {
        if let centerCoordinate = visibleMapArea.centerCoordinate,
           visibleMapArea.cameraDistanceInMeters < maximumCameraDistanceForMapCenter {
            return centerCoordinate
        }

        return userLocationRepository.currentLocation?.coordinate
    }

    /// Omtrent en hel by på skjermen. Samme grense som når markørene krymper til prikker.
    private let maximumCameraDistanceForMapCenter: Double = 15_000

    private func makeBottomBarView() -> some View {
        VStack(spacing: 12) {
            if let radarTarget {
                RadarCard(target: radarTarget, mapHeadingInDegrees: cameraHeadingInDegrees) {
                    selectedSpotID = radarTarget.spot.id
                }
            }

            if spotRepository.spots.isEmpty {
                makeEmptyMapHint()
            } else {
                Button(action: didTapNearbyWalk) {
                    Label("Nearby Walk", systemImage: "figure.walk")
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 32)
                }
                .buttonStyle(.borderedProminent)
                .tint(.waypointBlue)
                .foregroundStyle(Color.inkOnColor)
            }

            Button {
                isShowingNewSpotForm = true
            } label: {
                // Ved de største tekststørrelsene får ikke den lange teksten plass på én linje i liggende modus,
                // og da blir den kuttet. Den korte betyr det samme, siden skjemaet har søk øverst.
                ViewThatFits(in: .horizontal) {
                    Label(spotRepository.spots.isEmpty ? "Search or Add a Spot" : "Add Spot Here",
                          systemImage: spotRepository.spots.isEmpty ? "magnifyingglass" : "plus")
                    Label("Add Spot", systemImage: "plus")
                }
            }
            .buttonStyle(.comic())
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
        // Gir knappen en fornuftig bredde i liggende modus
        .frame(maxWidth: 500)
    }

    /// Hjelpeteksten når kartet er tomt.
    ///
    /// Ved tilgjengelighetsstørrelsene er teksten høyere enn plassen over knappen, særlig i liggende modus.
    /// Da får den en fast høyde og kan rulles inne i kortet i stedet for å bli kuttet,
    /// så alt kan leses og knappen under alltid er synlig.
    @ViewBuilder
    private func makeEmptyMapHint() -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            ScrollView {
                emptyMapHintText
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(height: verticalSizeClass == .compact ? 80 : 200)
            .comicCard()
        } else {
            emptyMapHintText
                .comicCard()
        }
    }

    private var emptyMapHintText: some View {
        Text("Save a place you want to visit. When you get there, check in to add it to your travel journal.")
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func makeSelectedSpotSheet() -> some View {
        if let selectedSpotID {
            NavigationStack {
                SpotDetailView(spotID: selectedSpotID)
                    // Ny identitet for hvert sted. Ellers gjenbruker SwiftUI visningen, og vær og avganger
                    // fra forrige sted blir stående når brukeren trykker på en annen markør mens arket er oppe.
                    .id(selectedSpotID)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button {
                                self.selectedSpotID = nil
                            } label: {
                                Label("Close", systemImage: "xmark")
                            }
                        }
                    }
            }
            .presentationDetents([.medium, .large])
            // Kartet bak kan fortsatt brukes mens arket er halvveis oppe
            .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
    }

    // MARK: - Bindinger

    private var isShowingSelectedSpot: Binding<Bool> {
        Binding {
            selectedSpotID != nil
        } set: { isPresented in
            if !isPresented {
                selectedSpotID = nil
            }
        }
    }

    // MARK: - Metoder

    private func didTapNearbyWalk() {
        let start = userLocationRepository.currentLocation
        let reliableStart = start.flatMap { NearbyOuting.canSuggest(from: $0) ? $0 : nil }
        nearbyWalk = NearbyWalkView.Request(start: reliableStart)
    }

    /// Kartet er bygget rundt posisjon, så det er her vi spør om den. Men ikke mens velkomsten
    /// fortsatt vises: brukeren skal lese *hvorfor* før iOS spør, og det forklarer velkomsten.
    /// Er tillatelsen allerede gitt, starter dette bare posisjonsoppdateringene.
    private func startLocationIfWelcomeIsDone() {
        guard hasSeenWelcome else {
            return
        }

        userLocationRepository.requestAuthorization()
    }

    /// Kalles mange ganger i sekundet mens kartet beveger seg, så vi endrer bare tilstand når noe faktisk har endret seg.
    /// Hver tilstandsendring tegner visningen på nytt, og å tegne på nytt for ingenting ville fått kartet til å hakke.
    private func didChangeCamera(_ cameraContext: MapCameraUpdateContext) {
        // En vanlig klasse, så dette tegner ikke visningen på nytt
        visibleMapArea.centerCoordinate = cameraContext.region.center
        visibleMapArea.cameraDistanceInMeters = cameraContext.camera.distance

        let newDetailLevel: AnnotationDetailLevel = AnnotationDetailLevel(cameraDistance: cameraContext.camera.distance)
        if newDetailLevel != detailLevel {
            detailLevel = newDetailLevel
        }

        // Overse rotasjoner under én grad
        let newCameraHeading: Double = cameraContext.camera.heading
        if abs(newCameraHeading - cameraHeadingInDegrees) >= 1 {
            cameraHeadingInDegrees = newCameraHeading
        }
    }
}

#Preview {
    NavigationStack {
        ExploreMapView()
    }
    .environment(\.spotRepository, MockSpotRepository())
    .environment(\.transitRepository, MockTransitRepository())
    .environment(\.weatherRepository, MockWeatherRepository())
    .environment(\.userLocationRepository, MockUserLocationRepository())
}
