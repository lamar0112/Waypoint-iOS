import SwiftUI

import WaypointFoundation
import WaypointMocks

/// «Progress»-fanen: nivå, XP, statistikk og en klistremerkebok med merker.
///
/// Alt her regnes ut fra stedene i repositoryet. Ingenting lagres for seg.
/// Fanen het først «Explorer», men det lignet for mye på kartfanen «Explore» rett ved siden av
/// (og på klistremerket Explorer), så den er oppkalt etter det den viser i stedet.
struct ExplorerProgressView: View {

    @Environment(\.spotRepository) private var spotRepository
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isShowingAbout: Bool = false

    private var progress: ExplorerProgress {
        ExplorerProgress(spots: spotRepository.spots)
    }

    private var totalCheckIns: Int {
        spotRepository.spots.reduce(0) { checkInCount, spot in
            checkInCount + spot.visits.count
        }
    }

    private var discoveredSpotCount: Int {
        spotRepository.spots.filter(\.isDiscovered).count
    }

    /// Én kolonne ved de største tekststørrelsene, ellers så mange som får plass
    private var badgeColumns: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            [GridItem(.flexible())]
        } else {
            [GridItem(.adaptive(minimum: 150), spacing: 16)]
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                LevelCard(progress: progress)

                makeStatsView()

                Text("Sticker Book")
                    .font(.title2.weight(.black))

                LazyVGrid(columns: badgeColumns, spacing: 20) {
                    ForEach(Badge.allCases) { badge in
                        BadgeStickerView(badge: badge, spots: spotRepository.spots)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Color.paper)
        .navigationTitle("Progress")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isShowingAbout = true
                } label: {
                    Label("About Waypoint", systemImage: "info.circle")
                }
            }
        }
        .sheet(isPresented: $isShowingAbout) {
            AboutView()
        }
    }

    private func makeStatsView() -> some View {
        // Side om side vanligvis, stablet når teksten er veldig stor
        AdaptiveStack(spacing: 12) {
            makeStatTile(value: spotRepository.spots.count, title: "Spots", symbolName: "mappin.and.ellipse")
            makeStatTile(value: discoveredSpotCount, title: "Visited", symbolName: "checkmark.seal.fill")
            makeStatTile(value: totalCheckIns, title: "Check-ins", symbolName: "flag.checkered")
        }
    }

    private func makeStatTile(value: Int, title: String, symbolName: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbolName)
                .font(.title3)
                .accessibilityHidden(true)
            Text("\(value)")
                .font(.title.weight(.black))
                .monospacedDigit()
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .comicCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        ExplorerProgressView()
    }
    .environment(\.spotRepository, MockSpotRepository())
}
