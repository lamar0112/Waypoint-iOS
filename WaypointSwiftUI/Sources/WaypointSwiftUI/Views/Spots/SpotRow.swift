import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Ett sted i listen: kategoriikon, navn, vurdering, pris, avstand og et «Visited»-stempel.
struct SpotRow: View {

    let spot: Spot
    /// `nil` når vi ikke vet hvor brukeren er
    let distanceInMeters: Double?

    var body: some View {
        // Ved de største tekststørrelsene er det ikke plass side om side, så raden stables i stedet
        AdaptiveStack(spacing: 12) {
            CategoryIconView(category: spot.category)

            VStack(alignment: .leading, spacing: 4) {
                Text(spot.name)
                    .font(.headline)

                HStack(spacing: 6) {
                    RatingView(rating: spot.rating)
                    Text(spot.priceLevel.shortLabel)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                if let distanceInMeters {
                    Label(DistanceFormatting.string(fromMeters: distanceInMeters), systemImage: "location.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            if spot.isDiscovered {
                VisitedStamp()
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Et lite, skjevt klistremerke som markerer steder brukeren har sjekket inn på.
struct VisitedStamp: View {
    var body: some View {
        Label("Visited", systemImage: "checkmark.seal.fill")
            .font(.caption2.weight(.heavy))
            .foregroundStyle(Color.inkOnColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.waypointGreen, in: Capsule())
            .overlay {
                Capsule().strokeBorder(Color.ink, lineWidth: 1.5)
            }
            .rotationEffect(.degrees(-6))
    }
}

#Preview {
    List {
        ForEach(MockData.spots) { spot in
            SpotRow(spot: spot, distanceInMeters: 850)
        }
    }
}
