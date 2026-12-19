import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Loggen over alle innsjekkingene på et sted, nyeste først. Med bilder blir den en liten fotodagbok,
/// og hvert besøk kan deles som et postkort.
struct VisitHistorySection: View {

    let spot: Spot

    /// Besøket brukeren vil lage postkort av. Arket vises så lenge denne har en verdi.
    @State private var postcardVisit: Visit?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Your Visits", systemImage: "clock.arrow.circlepath")
                .font(.title3.weight(.heavy))

            if spot.visits.isEmpty {
                Text("No check-ins yet. Go there and check in to collect this spot!")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(spot.visits) { visit in
                    makeVisitRow(visit)
                }
            }
        }
        .comicCard()
        .sheet(item: $postcardVisit) { visit in
            PostcardSheet(spot: spot, visit: visit)
        }
    }

    private func makeVisitRow(_ visit: Visit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            makeVisitSummary(visit)

            if let photoData = visit.photoData, let photo = UIImage(data: photoData) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.ink, lineWidth: 2)
                    }
                    .accessibilityLabel("Photo from this visit")
            }

            Button {
                postcardVisit = visit
            } label: {
                Label("Make a Postcard", systemImage: "photo.on.rectangle.angled")
                    .font(.subheadline.weight(.semibold))
            }
            .accessibilityHint("Makes a postcard of this visit that you can share")
        }
    }

    private func makeVisitSummary(_ visit: Visit) -> some View {
        // Været flyttes under datoen ved de største tekststørrelsene
        AdaptiveStack(verticalAlignment: .top, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color.waypointGreen)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(visit.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline.weight(.semibold))
                    if !visit.note.isEmpty {
                        Text(visit.note)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)

            // Været fra innsjekkingen, så historikken husker hvordan dagen var
            if let weather = visit.weather {
                Label(WeatherFormatting.temperature(weather.temperatureCelsius), systemImage: weather.symbolName)
                    .symbolRenderingMode(.multicolor)
                    .font(.subheadline.weight(.semibold))
                    .accessibilityLabel("\(weather.condition.title), \(WeatherFormatting.temperature(weather.temperatureCelsius))")
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VisitHistorySection(spot: MockData.spots[0])
        .padding()
}
