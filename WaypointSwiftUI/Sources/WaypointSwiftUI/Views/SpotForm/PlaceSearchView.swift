import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Søker i Entur etter et ekte sted å lagre, for eksempel «Mathallen» eller «Vigelandsparken».
struct PlaceSearchView: View {

    let onSelect: (PlaceSuggestion) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.placeSearchRepository) private var placeSearchRepository
    @Environment(\.userLocationRepository) private var userLocationRepository

    @State private var searchText: String = ""
    @State private var searchState: LoadingState<[PlaceSuggestion]> = .idle
    @State private var retryCount: Int = 0

    /// Vent så lenge etter siste tastetrykk før vi søker, så vi ikke sender én forespørsel per bokstav
    private let typingPause: Duration = .milliseconds(350)

    var body: some View {
        NavigationStack {
            List {
                if case .loaded(let suggestions) = searchState {
                    ForEach(suggestions) { suggestion in
                        makeSuggestionRow(suggestion)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .overlay {
                makeStateOverlay()
            }
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Restaurant, sight, address…")
            .navigationTitle("Find a Place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            // `.task(id:)` avbryter forrige oppgave hver gang teksten endres.
            // Sammen med den korte pausen under gir det «søk når brukeren slutter å skrive».
            .task(id: "\(searchText)#\(retryCount)") {
                await didChangeSearch()
            }
        }
    }

    // MARK: - Visningsfunksjoner

    private func makeSuggestionRow(_ suggestion: PlaceSuggestion) -> some View {
        Button {
            didSelect(suggestion)
        } label: {
            HStack(spacing: 12) {
                if let suggestedCategory = suggestion.suggestedCategory {
                    CategoryIconView(category: suggestedCategory, baseSize: 36)
                } else {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(suggestion.name)
                        .font(.headline)
                    Text(suggestion.label)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .tint(.primary)
        .listRowBackground(Color.cardSurface)
    }

    @ViewBuilder
    private func makeStateOverlay() -> some View {
        switch searchState {
        case .idle:
            ContentUnavailableView("Find a Place",
                                   systemImage: "magnifyingglass",
                                   description: Text("Search restaurants, sights, addresses and stops all over Norway."))
        case .loading:
            ProgressView("Searching…")
        case .loaded(let suggestions) where suggestions.isEmpty:
            ContentUnavailableView.search(text: searchText)
        case .loaded:
            EmptyView()
        case .failed(let message):
            ContentUnavailableView {
                Label("Search Failed", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") {
                    retryCount += 1
                }
                .buttonStyle(.comic())
                .frame(maxWidth: 240)
            }
        }
    }

    // MARK: - Metoder

    private func didChangeSearch() async {
        guard searchText.trimmingCharacters(in: .whitespaces).count >= 2 else {
            searchState = .idle
            return
        }

        // Skriver brukeren igjen, avbrytes denne oppgaven og pausen kaster en feil, så vi søker aldri etter et halvt ord
        do {
            try await Task.sleep(for: typingPause)
        } catch {
            return
        }

        searchState = .loading

        do {
            let suggestions: [PlaceSuggestion] = try await placeSearchRepository.searchPlaces(
                matching: searchText,
                near: userLocationRepository.currentLocation
            )
            searchState = .loaded(suggestions)
        } catch is CancellationError {
            // Et nyere søk har tatt over for dette
        } catch {
            searchState = .failed(message: error.localizedDescription)
        }
    }

    private func didSelect(_ suggestion: PlaceSuggestion) {
        onSelect(suggestion)
        dismiss()
    }
}

#Preview {
    PlaceSearchView { _ in
        // no-op
    }
    .environment(\.placeSearchRepository, MockPlaceSearchRepository())
    .environment(\.userLocationRepository, MockUserLocationRepository())
}
