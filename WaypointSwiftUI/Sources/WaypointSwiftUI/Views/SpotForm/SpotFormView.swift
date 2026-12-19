import SwiftUI
import MapKit
import PhotosUI

import WaypointFoundation
import WaypointMocks

/// Om skjemaet lager et nytt sted eller redigerer et eksisterende.
enum SpotFormMode {
    case create(suggestedCoordinate: CLLocationCoordinate2D?)
    case edit(Spot)
}

/// Ett skjema for både å lage og redigere steder.
///
/// Posisjonen kan komme fra tre steder: et stedssøk (Entur), brukerens nåværende posisjon
/// eller en nål sluppet på kartet. Det gjør det enkelt både på stedet og når man planlegger en tur hjemmefra.
struct SpotFormView: View {

    let mode: SpotFormMode

    @Environment(\.dismiss) private var dismiss
    @Environment(\.spotRepository) private var spotRepository
    @Environment(\.userLocationRepository) private var userLocationRepository
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var draft: SpotDraft
    /// Hvordan skjemaet så ut da det åpnet, brukt til å oppdage endringer som ikke er lagret
    private let originalDraft: SpotDraft

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var loadedPhotoItem: PhotosPickerItem?
    @State private var isShowingPlaceSearch: Bool = false
    @State private var isShowingLocationPicker: Bool = false
    @State private var isShowingDiscardConfirmation: Bool = false
    @State private var errorMessage: String?

    init(mode: SpotFormMode) {
        self.mode = mode

        let initialDraft: SpotDraft
        switch mode {
        case .create(let suggestedCoordinate):
            initialDraft = SpotDraft(suggestedCoordinate: suggestedCoordinate)
        case .edit(let spot):
            initialDraft = SpotDraft(from: spot)
        }

        self.originalDraft = initialDraft
        self._draft = State(initialValue: initialDraft)
    }

    private var existingSpot: Spot? {
        if case .edit(let spot) = mode {
            return spot
        }
        return nil
    }

    private var hasUnsavedChanges: Bool {
        draft != originalDraft || isLoadingPhoto
    }

    private var isLoadingPhoto: Bool {
        selectedPhotoItem != loadedPhotoItem
    }

    var body: some View {
        NavigationStack {
            Form {
                makeLocationSection()
                makeDetailsSection()
                makeTipSection()
                makePhotoSection()
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle(existingSpot == nil ? "New Spot" : "Edit Spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                makeToolbarContent()
            }
            .sheet(isPresented: $isShowingPlaceSearch) {
                PlaceSearchView { suggestion in
                    didSelectSuggestion(suggestion)
                }
            }
            .sheet(isPresented: $isShowingLocationPicker) {
                LocationPickerView(initialCoordinate: draft.coordinate) { pickedCoordinate in
                    didPickOnMap(pickedCoordinate)
                }
            }
            .task(id: selectedPhotoItem) {
                await didPickPhoto(selectedPhotoItem)
            }
            .alert("Something went wrong", isPresented: isShowingError) {
                Button("OK", role: .cancel) {
                    // no-op, varselet lukker seg selv
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
        // Hindrer at et utilsiktet sveip nedover kaster bort det brukeren har skrevet
        .interactiveDismissDisabled(hasUnsavedChanges)
    }

    // MARK: - Seksjoner

    private func makeLocationSection() -> some View {
        Section {
            if let coordinate = draft.coordinate {
                Map(initialPosition: .region(MKCoordinateRegion(center: coordinate,
                                                                latitudinalMeters: 600,
                                                                longitudinalMeters: 600)),
                    interactionModes: []) {
                    Marker(draft.trimmedName.isEmpty ? "New Spot" : draft.trimmedName,
                           systemImage: draft.category.symbolName,
                           coordinate: coordinate)
                        .tint(draft.category.color)
                }
                .frame(height: 160)
                .listRowInsets(EdgeInsets())
                // Ny identitet når koordinaten endres, så forhåndsvisningen sentrerer seg på den nye posisjonen
                .id("\(coordinate.latitude),\(coordinate.longitude)")
                .accessibilityHidden(true)

                Label(draft.address ?? String(format: "%.4f°, %.4f°", coordinate.latitude, coordinate.longitude),
                      systemImage: "mappin.and.ellipse")
            }

            Button {
                isShowingPlaceSearch = true
            } label: {
                Label("Search for a Place", systemImage: "magnifyingglass")
            }

            Button {
                didTapUseCurrentLocation()
            } label: {
                Label("Use My Current Location", systemImage: "location.fill")
            }

            Button {
                isShowingLocationPicker = true
            } label: {
                Label("Choose on Map", systemImage: "map")
            }
        } header: {
            Text("Where is it?")
        } footer: {
            Text("Search finds restaurants, sights, addresses and stops all over Norway.")
        }
    }

    private func makeDetailsSection() -> some View {
        Section("About the Spot") {
            TextField("Name", text: $draft.name)
                .textInputAutocapitalization(.words)

            Picker("Category", selection: $draft.category) {
                ForEach(SpotCategory.allCases) { category in
                    // Ved de største tekststørrelsene skyver ikonet navnet ut av raden («Foo…rink»),
                    // så der vises bare navnet
                    if dynamicTypeSize.isAccessibilitySize {
                        Text(category.title)
                            .tag(category)
                    } else {
                        Label(category.title, systemImage: category.symbolName)
                            .tag(category)
                    }
                }
            }

            Picker("Price", selection: $draft.priceLevel) {
                ForEach(PriceLevel.allCases) { priceLevel in
                    Text(priceLevel.title)
                        .tag(priceLevel)
                }
            }

            LabeledContent("Rating") {
                RatingPicker(rating: $draft.rating)
            }
        }
    }

    private func makeTipSection() -> some View {
        Section {
            TextField("What should others know?", text: $draft.tip, axis: .vertical)
                .lineLimit(3...8)
        } header: {
            Text("Your Tip for Others")
        } footer: {
            Text("Your tip is included when you share this spot as a guide.")
        }
    }

    private func makePhotoSection() -> some View {
        Section("Photo") {
            if let photoData = draft.photoData, let photo = UIImage(data: photoData) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .listRowInsets(EdgeInsets())
                    .accessibilityLabel("Selected photo")
            }

            // Regnes ut før label-closuren, fordi PhotosPicker kan bygge etiketten sin utenfor hovedaktøren
            let photoButtonTitle: String = draft.photoData == nil ? "Add Photo" : "Change Photo"

            // PhotosPicker kjører utenfor appen vår, så brukeren deler bare bildet de velger,
            // og vi trenger aldri å be om tilgang til hele bildebiblioteket
            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                Label(photoButtonTitle, systemImage: "photo")
            }
            if isLoadingPhoto {
                ProgressView("Loading photo…")
            }

            if draft.photoData != nil {
                Button(role: .destructive) {
                    draft.photoData = nil
                    selectedPhotoItem = nil
                    loadedPhotoItem = nil
                } label: {
                    Label("Remove Photo", systemImage: "trash")
                }
            }
        }
    }

    @ToolbarContentBuilder
    private func makeToolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
                didTapCancel()
            }
            .confirmationDialog("Discard your changes?", isPresented: $isShowingDiscardConfirmation) {
                Button("Discard Changes", role: .destructive) {
                    dismiss()
                }
                Button("Keep Editing", role: .cancel) {
                    // no-op, dialogen lukker seg selv
                }
            }
        }

        ToolbarItem(placement: .confirmationAction) {
            Button("Save") {
                didTapSave()
            }
            .disabled(!draft.isValid || isLoadingPhoto)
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

    private func didSelectSuggestion(_ suggestion: PlaceSuggestion) {
        draft.latitude = suggestion.latitude
        draft.longitude = suggestion.longitude
        draft.address = suggestion.label

        if draft.trimmedName.isEmpty {
            draft.name = suggestion.name
        }

        // Gjett kategori bare for nye steder, og overskriv aldri det brukeren valgte ved redigering
        if existingSpot == nil, let suggestedCategory = suggestion.suggestedCategory {
            draft.category = suggestedCategory
        }
    }

    private func didTapUseCurrentLocation() {
        guard let currentLocation = userLocationRepository.currentLocation else {
            switch userLocationRepository.authorizationStatus {
            case .notDetermined:
                // Å spørre her, i det øyeblikket det trengs, gjør det tydelig hvorfor vi vil ha posisjonen.
                // iOS viser sitt eget spørsmål, så vi legger ikke et varsel oppå det.
                userLocationRepository.requestAuthorization()
            case .denied, .restricted:
                errorMessage = "Location is turned off for Waypoint. Turn it on in Settings, or search for the place instead."
            default:
                errorMessage = "Waypoint is still finding your location. Try again in a moment, or search for the place instead."
            }
            return
        }

        draft.latitude = currentLocation.coordinate.latitude
        draft.longitude = currentLocation.coordinate.longitude
        draft.address = nil
    }

    private func didPickOnMap(_ pickedCoordinate: CLLocationCoordinate2D) {
        draft.latitude = pickedCoordinate.latitude
        draft.longitude = pickedCoordinate.longitude
        draft.address = nil
    }

    private func didPickPhoto(_ photoItem: PhotosPickerItem?) async {
        guard let photoItem, photoItem != loadedPhotoItem else {
            return
        }

        let compressedImageData = try? await PhotoProcessing.loadCompressedJPEGData(from: photoItem)
        guard !Task.isCancelled, selectedPhotoItem == photoItem else {
            return
        }
        if let compressedImageData {
            draft.photoData = compressedImageData
            loadedPhotoItem = photoItem
        } else {
            selectedPhotoItem = loadedPhotoItem
            errorMessage = "That photo couldn't be loaded. Try another one."
        }
    }

    private func didTapCancel() {
        if hasUnsavedChanges {
            isShowingDiscardConfirmation = true
        } else {
            dismiss()
        }
    }

    private func didTapSave() {
        guard !isLoadingPhoto, let spotToSave = Spot(from: draft, basedOn: existingSpot) else {
            return
        }

        do {
            switch mode {
            case .create:
                try spotRepository.createSpot(spotToSave)
            case .edit:
                try spotRepository.updateSpot(spotToSave)
            }
            ActionFeedback.didSaveSpot()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("New") {
    SpotFormView(mode: .create(suggestedCoordinate: nil))
        .environment(\.spotRepository, MockSpotRepository())
        .environment(\.placeSearchRepository, MockPlaceSearchRepository())
        .environment(\.userLocationRepository, MockUserLocationRepository())
}

#Preview("Edit") {
    SpotFormView(mode: .edit(MockData.spots[0]))
        .environment(\.spotRepository, MockSpotRepository())
        .environment(\.userLocationRepository, MockUserLocationRepository())
}
