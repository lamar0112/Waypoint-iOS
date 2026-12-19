import SwiftUI
import CoreLocation

import WaypointFoundation
import WaypointMocks

/// Hvordan listen med steder kan sorteres.
enum SpotSortOrder: String, CaseIterable, Identifiable {
    case newest
    case nearest
    case topRated
    case name

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .newest:
            "Newest"
        case .nearest:
            "Nearest"
        case .topRated:
            "Top Rated"
        case .name:
            "Name"
        }
    }

    var symbolName: String {
        switch self {
        case .newest:
            "clock"
        case .nearest:
            "location"
        case .topRated:
            "star"
        case .name:
            "textformat"
        }
    }
}

/// Alle brukerens steder i en liste med søk, sortering, kategorifilter og sveip for å slette.
///
/// En `List` passer her fordi vi vil ha listeutseendet og sveipehandlingene.
/// Detaljsiden er en `ScrollView` i stedet, siden den ikke er en liste med like rader.
struct SpotListView: View {

    @Environment(\.spotRepository) private var spotRepository
    @Environment(\.userLocationRepository) private var userLocationRepository

    @State private var searchText: String = ""
    @State private var sortOrder: SpotSortOrder = .newest
    @State private var categoryFilter: SpotCategory?
    @State private var visitFilter: SpotVisitFilter = .all
    @State private var isShowingNewSpotForm: Bool = false
    @State private var spotPendingDeletion: Spot?
    @State private var errorMessage: String?

    /// Stedene etter søk, filter og sortering. Regnes ut fra repositoryet hver gang,
    /// så listen aldri kan vise utdaterte data.
    private var visibleSpots: [Spot] {
        let matchingSpots: [Spot] = spotRepository.spots.filter { spot in
            let matchesSearch: Bool = searchText.isEmpty || spot.name.localizedCaseInsensitiveContains(searchText)
            let matchesCategory: Bool = categoryFilter == nil || spot.category == categoryFilter
            let matchesVisitStatus: Bool = visitFilter.includes(spot)
            return matchesSearch && matchesCategory && matchesVisitStatus
        }

        switch sortOrder {
        case .newest:
            return matchingSpots.sorted { $0.createdAt > $1.createdAt }
        case .nearest:
            guard let userLocation = userLocationRepository.currentLocation else {
                return matchingSpots
            }
            return matchingSpots.sorted {
                $0.location.distance(from: userLocation) < $1.location.distance(from: userLocation)
            }
        case .topRated:
            return matchingSpots.sorted { $0.rating > $1.rating }
        case .name:
            return matchingSpots.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        }
    }

    var body: some View {
        makeListView()
            .navigationTitle("My Spots")
            .navigationDestination(for: UUID.self) { spotID in
                SpotDetailView(spotID: spotID)
            }
            .searchable(text: $searchText, prompt: "Search your spots")
            .toolbar {
                makeToolbarContent()
            }
            .overlay {
                makeEmptyStateView()
            }
            .sheet(isPresented: $isShowingNewSpotForm) {
                SpotFormView(mode: .create(suggestedCoordinate: nil))
            }
            .alert("Delete this spot?", isPresented: isShowingDeleteConfirmation, presenting: spotPendingDeletion) { spot in
                Button("Delete", role: .destructive) {
                    didConfirmDeletion(of: spot)
                }
                Button("Cancel", role: .cancel) {
                    // no-op, varselet lukker seg selv
                }
            } message: { spot in
                Text("\"\(spot.name)\" and its \(spot.visits.count) check-ins will be removed. This can't be undone.")
            }
            .alert("Something went wrong", isPresented: isShowingError) {
                Button("OK", role: .cancel) {
                    // no-op, varselet lukker seg selv
                }
            } message: {
                Text(errorMessage ?? "")
            }
    }

    // MARK: - Visningsfunksjoner

    private func makeListView() -> some View {
        List {
            ForEach(visibleSpots) { spot in
                NavigationLink(value: spot.id) {
                    SpotRow(spot: spot, distanceInMeters: distance(to: spot))
                }
                .listRowBackground(Color.cardSurface)
                .swipeActions(edge: .trailing) {
                    // Ikke `role: .destructive`: den rollen fjerner raden med en gang,
                    // før brukeren har bekreftet i varselet
                    Button {
                        didSwipeToDelete(spot)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .tint(.red)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.paper)
    }

    @ToolbarContentBuilder
    private func makeToolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button {
                didTapAddSpot()
            } label: {
                Label("New Spot", systemImage: "plus")
            }
        }

        ToolbarItem(placement: .secondaryAction) {
            Menu {
                Picker("Sort By", selection: $sortOrder) {
                    ForEach(SpotSortOrder.allCases) { option in
                        Label(option.title, systemImage: option.symbolName)
                            .tag(option)
                    }
                }

                Picker("Category", selection: $categoryFilter) {
                    Text("All Categories")
                        .tag(SpotCategory?.none)
                    ForEach(SpotCategory.allCases) { category in
                        Label(category.title, systemImage: category.symbolName)
                            .tag(SpotCategory?.some(category))
                    }
                }

                Picker("Visit Status", selection: $visitFilter) {
                    ForEach(SpotVisitFilter.allCases) { option in
                        Label(option.title, systemImage: option.symbolName)
                            .tag(option)
                    }
                }
            } label: {
                Label("Sort and Filter", systemImage: "line.3.horizontal.decrease.circle")
            }
        }

        // Deler alle stedene som en tekstguide. Skjult til det finnes noe å dele.
        if !spotRepository.spots.isEmpty {
            ToolbarItem(placement: .secondaryAction) {
                ShareLink(item: Spot.guideText(for: spotRepository.spots)) {
                    Label("Share My Guide", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    @ViewBuilder
    private func makeEmptyStateView() -> some View {
        if spotRepository.spots.isEmpty {
            ContentUnavailableView {
                Label("No Spots Yet", systemImage: "map")
            } description: {
                Text("Save the restaurants, sights and hidden gems you love. Then go there and check in to earn XP.")
            } actions: {
                Button("Add Your First Spot") {
                    didTapAddSpot()
                }
                .buttonStyle(.comic())
                .frame(maxWidth: 320)
            }
        } else if visibleSpots.isEmpty {
            ContentUnavailableView {
                Label("No Matching Spots", systemImage: "line.3.horizontal.decrease.circle")
            } description: {
                Text(searchText.isEmpty
                     ? "Try changing the visit status or category filter."
                     : "No saved spot matches \(searchText). Try another search or clear the filters.")
            } actions: {
                Button("Clear Search and Filters", action: didTapClearFilters)
                    .buttonStyle(.comic())
                    .frame(maxWidth: 280)
            }
        }
    }

    // MARK: - Bindinger

    private var isShowingDeleteConfirmation: Binding<Bool> {
        Binding {
            spotPendingDeletion != nil
        } set: { isPresented in
            if !isPresented {
                spotPendingDeletion = nil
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

    private func distance(to spot: Spot) -> Double? {
        userLocationRepository.currentLocation?.distance(from: spot.location)
    }

    private func didTapAddSpot() {
        isShowingNewSpotForm = true
    }

    private func didTapClearFilters() {
        searchText = ""
        categoryFilter = nil
        visitFilter = .all
    }

    private func didSwipeToDelete(_ spot: Spot) {
        spotPendingDeletion = spot
    }

    private func didConfirmDeletion(of spot: Spot) {
        do {
            try spotRepository.deleteSpot(withID: spot.id)
            ActionFeedback.didDeleteSpot()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("With Spots") {
    NavigationStack {
        SpotListView()
    }
    .environment(\.spotRepository, MockSpotRepository())
    .environment(\.userLocationRepository, MockUserLocationRepository())
}

#Preview("Empty") {
    NavigationStack {
        SpotListView()
    }
    .environment(\.spotRepository, MockSpotRepository(spots: []))
    .environment(\.userLocationRepository, MockUserLocationRepository())
}
