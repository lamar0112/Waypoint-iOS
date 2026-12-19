import SwiftUI
import MapKit

import WaypointFoundation
import WaypointMocks

/// Alt om ett sted: bilde, tips, innsjekking, hvordan man kommer dit kollektivt og tidligere besøk.
///
/// Visningen får en ID, ikke et `Spot`, og slår opp stedet i repositoryet.
/// Slik viser den alltid nyeste versjon, for eksempel rett etter at brukeren har redigert stedet.
struct SpotDetailView: View {

    let spotID: UUID
    var prefersWalking: Bool = false

    @Environment(\.spotRepository) private var spotRepository
    @Environment(\.weatherRepository) private var weatherRepository
    @Environment(\.userLocationRepository) private var userLocationRepository
    @Environment(\.dismiss) private var dismiss

    @State private var isShowingEditForm: Bool = false
    @State private var isShowingDeleteConfirmation: Bool = false
    @State private var checkInSpot: Spot?
    @State private var celebration: CheckInCelebration?
    @State private var errorMessage: String?

    private var spot: Spot? {
        spotRepository.spots.first { $0.id == spotID }
    }

    var body: some View {
        Group {
            if let spot {
                makeContentView(for: spot)
            } else {
                ContentUnavailableView("Spot Not Found",
                                       systemImage: "mappin.slash",
                                       description: Text("This spot may have been deleted."))
            }
        }
        .background(Color.paper)
        .navigationTitle(spot?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            makeToolbarContent()
        }
        .sheet(isPresented: $isShowingEditForm) {
            if let spot {
                SpotFormView(mode: .edit(spot))
            }
        }
        .sheet(item: $checkInSpot) { spot in
            CheckInSheet(spot: spot, onConfirm: didConfirmCheckIn)
        }
        .alert("Delete this spot?", isPresented: $isShowingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                didConfirmDeletion()
            }
            Button("Cancel", role: .cancel) {
                // no-op, varselet lukker seg selv
            }
        } message: {
            Text("The spot and all its check-ins will be removed. This can't be undone.")
        }
        .alert("Something went wrong", isPresented: isShowingError) {
            Button("OK", role: .cancel) {
                // no-op, varselet lukker seg selv
            }
        } message: {
            Text(errorMessage ?? "")
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(celebration: celebration)
                    .transition(.opacity)
            }
        }
        .sensoryFeedback(.success, trigger: celebration)
        .task(id: celebration) {
            await hideCelebrationAfterDelay()
        }
    }

    // MARK: - Visningsfunksjoner

    private func makeContentView(for spot: Spot) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                makeHeaderView(for: spot)

                CheckInCard(spot: spot) {
                    checkInSpot = spot
                }

                WeatherSection(latitude: spot.latitude, longitude: spot.longitude)

                if !spot.tip.isEmpty {
                    makeTipView(tip: spot.tip)
                }

                TransitSection(latitude: spot.latitude, longitude: spot.longitude)

                VisitHistorySection(spot: spot)

                makeMapView(for: spot)
            }
            .padding()
            // Holder innholdet lesbart i liggende modus i stedet for å strekke det over hele skjermen
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
    }

    private func makeHeaderView(for spot: Spot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let photoData = spot.photoData, let photo = UIImage(data: photoData) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.ink, lineWidth: ComicStyle.outlineWidth)
                    }
                    .accessibilityLabel("Photo of \(spot.name)")
            }

            AdaptiveStack(verticalAlignment: .top, spacing: 12) {
                CategoryIconView(category: spot.category, baseSize: 52)

                VStack(alignment: .leading, spacing: 4) {
                    Text(spot.name)
                        .font(.title.weight(.black))
                    Text("\(spot.category.title) · \(spot.priceLevel.title)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    RatingView(rating: spot.rating)
                }
            }

            if let address = spot.address {
                Label(address, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                didTapDirections(to: spot)
            } label: {
                Label(prefersWalking ? "Walking Directions in Apple Maps" : "Transit Directions in Apple Maps",
                      systemImage: prefersWalking ? "figure.walk" : "tram.fill")
            }
            .buttonStyle(.comic(.waypointBlue))
        }
    }

    /// Brukerens tips, vist som en snakkeboble, siden det er brukeren som «snakker» til andre reisende
    private func makeTipView(tip: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Insider Tip", systemImage: "lightbulb.fill")
                .font(.headline.weight(.heavy))
            Text(tip)
                .font(.body)
        }
        .foregroundStyle(Color.inkOnColor)
        .padding()
        // Plass til halen, så teksten aldri havner inni den
        .padding(.bottom, SpeechBubbleShape.tailHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.waypointYellow, in: SpeechBubbleShape())
        .overlay {
            SpeechBubbleShape()
                .stroke(Color.ink, lineWidth: ComicStyle.outlineWidth)
        }
        .background {
            SpeechBubbleShape()
                .fill(Color.ink)
                .offset(x: ComicStyle.shadowOffset, y: ComicStyle.shadowOffset)
        }
    }

    private func makeMapView(for spot: Spot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("On the Map", systemImage: "map.fill")
                .font(.title3.weight(.heavy))

            Map(initialPosition: .region(MKCoordinateRegion(center: spot.coordinate,
                                                            latitudinalMeters: 800,
                                                            longitudinalMeters: 800)),
                interactionModes: []) {
                Marker(spot.name, systemImage: spot.category.symbolName, coordinate: spot.coordinate)
                    .tint(spot.category.color)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityHidden(true)

            Text(spot.coordinateDescription)
                .font(.footnote.monospaced())
                .foregroundStyle(.secondary)
        }
        .comicCard()
    }

    @ToolbarContentBuilder
    private func makeToolbarContent() -> some ToolbarContent {
        if let spot {
            ToolbarItemGroup(placement: .primaryAction) {
                ShareLink(item: spot.shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }

                Button {
                    isShowingEditForm = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    isShowingDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }

    private var isShowingError: Binding<Bool> {
        Binding {
            errorMessage != nil
        } set: { isPresented in
            if !isPresented {
                errorMessage = nil
            }
        }
    }

    // MARK: - Metoder

    private func didConfirmCheckIn(note: String, photoData: Data?) -> String? {
        guard let spot else {
            return "This spot is no longer available."
        }

        // Brukeren kan ha flyttet seg eller endret tillatelsen mens arket var åpent.
        let availability: CheckInAvailability = CheckInRule.availability(
            at: spot,
            userLocation: userLocationRepository.currentLocation,
            authorizationStatus: userLocationRepository.authorizationStatus,
            accuracyAuthorization: userLocationRepository.accuracyAuthorization
        )
        switch availability {
        case .available:
            break
        case .tooFarAway(let distanceInMeters):
            return "You're \(DistanceFormatting.string(fromMeters: distanceInMeters)) away. Get within \(Int(CheckInRule.maximumDistanceInMeters)) m and try again."
        case .locating:
            return "Waypoint needs a fresh location. Wait a moment and try again."
        case .locationPermissionNeeded:
            return "Waypoint needs your location to know when you've arrived."
        case .locationDenied:
            return "Location is turned off for Waypoint. Turn it on in Settings to check in."
        case .preciseLocationNeeded:
            return "Turn on Precise Location for Waypoint in Settings and try again."
        case .locationAccuracyInsufficient:
            return "Your location isn't accurate enough yet. Wait for a better signal and try again."
        }

        // Bruk været detaljsiden allerede har hentet, så innsjekkingen også virker med tregt nett.
        let currentWeather = weatherRepository.cachedCurrentWeather(atLatitude: spot.latitude, longitude: spot.longitude)

        // Sammenlign nivå og merker før og etter, så feiringen kan si hva denne innsjekkingen låste opp
        let levelBeforeCheckIn: Int = ExplorerProgress(spots: spotRepository.spots).level
        let badgesBeforeCheckIn: Set<Badge> = unlockedBadges(for: spotRepository.spots)
        let earnedXP: Int = ExplorerProgress.xpForNextCheckIn(at: spot)

        do {
            try spotRepository.checkIn(atSpotWithID: spot.id, note: note, weather: currentWeather, photoData: photoData)

            let levelAfterCheckIn: Int = ExplorerProgress(spots: spotRepository.spots).level
            let badgesAfterCheckIn: Set<Badge> = unlockedBadges(for: spotRepository.spots)
            let newBadges: [Badge] = Badge.allCases.filter { badge in
                badgesAfterCheckIn.contains(badge) && !badgesBeforeCheckIn.contains(badge)
            }

            withAnimation {
                celebration = CheckInCelebration(earnedXP: earnedXP,
                                                 reachedLevel: levelAfterCheckIn > levelBeforeCheckIn ? levelAfterCheckIn : nil,
                                                 unlockedBadges: newBadges)
            }
            return nil
        } catch {
            return "Couldn't save your check-in. Your note and photo are still here. Try again."
        }
    }

    private func unlockedBadges(for spots: [Spot]) -> Set<Badge> {
        Set(Badge.allCases.filter { $0.isUnlocked(by: spots) })
    }

    private func hideCelebrationAfterDelay() async {
        guard celebration != nil else {
            return
        }

        // Litt lenger når det er et nytt klistremerke å lese om.
        // Forsvinner visningen, avbrytes oppgaven og `Task.sleep` kaster en feil, så da stopper vi bare.
        let showDuration: Duration = celebration?.unlockedBadges.isEmpty == false ? .seconds(3.2) : .seconds(2.2)
        do {
            try await Task.sleep(for: showDuration)
        } catch {
            return
        }

        withAnimation {
            celebration = nil
        }
    }

    private func didConfirmDeletion() {
        do {
            try spotRepository.deleteSpot(withID: spotID)
            ActionFeedback.didDeleteSpot()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Fra turforslaget gir Apple Kart en gangrute. Ellers åpnes kollektivveibeskrivelsen.
    private func didTapDirections(to spot: Spot) {
        let destination: MKMapItem = MKMapItem(location: spot.location, address: nil)
        destination.name = spot.name
        let mode = prefersWalking ? MKLaunchOptionsDirectionsModeWalking : MKLaunchOptionsDirectionsModeTransit
        destination.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: mode])
    }
}

#Preview {
    NavigationStack {
        SpotDetailView(spotID: MockData.spots[0].id)
    }
    .environment(\.spotRepository, MockSpotRepository())
    .environment(\.transitRepository, MockTransitRepository())
    .environment(\.weatherRepository, MockWeatherRepository())
    .environment(\.userLocationRepository, MockUserLocationRepository())
}
