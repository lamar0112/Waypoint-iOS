import SwiftUI

import WaypointFoundation
import WaypointMocks

struct JournalView: View {
    @Environment(\.spotRepository) private var spotRepository
    @State private var postcardEntry: JournalEntry?

    var body: some View {
        let entries = JournalEntry.entries(for: spotRepository.spots)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                makeCover(visitCount: entries.count)

                if entries.isEmpty {
                    ContentUnavailableView(
                        "No visits yet",
                        systemImage: "mappin.and.ellipse",
                        description: Text("Check in at a saved place to start your journal.")
                    )
                    .comicCard()
                } else {
                    ForEach(entries) { entry in
                        makeEntry(entry)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .background(Color.paper)
        .navigationTitle("Journal")
        .navigationDestination(for: UUID.self) { id in
            SpotDetailView(spotID: id)
        }
        .sheet(item: $postcardEntry) { entry in
            PostcardSheet(spot: entry.spot, visit: entry.visit)
        }
    }

    private func makeCover(visitCount: Int) -> some View {
        AdaptiveStack(verticalAlignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Travel Passport")
                    .font(.largeTitle.weight(.black))
                    .accessibilityAddTraits(.isHeader)
                Text(visitCount == 1 ? "1 recorded visit" : "\(visitCount) recorded visits")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "book.closed.fill")
                .font(.title.weight(.heavy))
                .frame(width: 64, height: 64)
                .background(.white.opacity(0.4), in: Circle())
                .overlay {
                    Circle().strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                }
                .rotationEffect(.degrees(10))
                .accessibilityHidden(true)
        }
        .foregroundStyle(Color.inkOnColor)
        .comicCard(fill: .waypointYellow)
    }

    private func makeEntry(_ entry: JournalEntry) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            AdaptiveStack(verticalAlignment: .center, spacing: 12) {
                CategoryIconView(category: entry.spot.category, baseSize: 46)
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spot.name)
                        .font(.title2.weight(.black))
                        .accessibilityAddTraits(.isHeader)
                    Text(entry.visit.date, format: .dateTime.day().month(.wide).year())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let data = entry.visit.photoData, let photo = UIImage(data: data) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: 10))
                    .accessibilityLabel("Photo from this visit")
            }

            if !entry.visit.note.isEmpty {
                Text(entry.visit.note)
                    .font(.body)
            }

            if let weather = entry.visit.weather {
                Label("\(weather.condition.title) · \(WeatherFormatting.temperature(weather.temperatureCelsius))",
                      systemImage: weather.symbolName)
                    .font(.subheadline)
            }

            AdaptiveStack(verticalAlignment: .center, spacing: 12) {
                NavigationLink(value: entry.spot.id) {
                    Label("Open Spot", systemImage: "mappin")
                        .frame(minHeight: 44, alignment: .leading)
                }

                Button {
                    postcardEntry = entry
                } label: {
                    Label("Make a Postcard", systemImage: "photo.on.rectangle.angled")
                        .frame(minHeight: 44, alignment: .leading)
                }
            }
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.bordered)
        }
        .comicCard()
    }
}

#Preview {
    NavigationStack {
        JournalView()
    }
    .environment(\.spotRepository, MockSpotRepository())
}
