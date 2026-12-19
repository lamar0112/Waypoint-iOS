import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Et lite kort nederst på kartet som peker mot det nærmeste stedet brukeren ikke har besøkt ennå.
///
/// Pilen peker dit stedet ligger *på skjermen*. Derfor trekkes kartets egen rotasjon fra,
/// samme triks som for kompasskjeglen. Trykk på kortet for å åpne stedet.
struct RadarCard: View {

    let target: RadarTarget
    /// Hvor mange grader kartet er rotert bort fra nord
    let mapHeadingInDegrees: Double
    let onSelect: () -> Void

    @ScaledMetric(relativeTo: .title2) private var arrowSize: CGFloat = 44

    private var distanceText: String {
        DistanceFormatting.string(fromMeters: target.distanceInMeters)
    }

    var body: some View {
        Button {
            onSelect()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "location.north.fill")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.inkOnColor)
                    .rotationEffect(.degrees(target.bearingInDegrees - mapHeadingInDegrees))
                    .frame(width: arrowSize, height: arrowSize)
                    .background(target.warmth.color, in: Circle())
                    .overlay {
                        Circle().strokeBorder(Color.ink, lineWidth: 2)
                    }
                    // Pilen glir rundt når kartet roteres, i stedet for å hoppe
                    .animation(.easeOut(duration: 0.2), value: target.bearingInDegrees - mapHeadingInDegrees)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Nearest New Spot")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text(target.spot.name)
                        .font(.headline.weight(.heavy))
                    Text("\(distanceText) · \(target.warmth.title)")
                        .font(.subheadline.weight(.semibold))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .comicCard()
        }
        .buttonStyle(.plain)
        // En liten vibrasjon i det øyeblikket brukeren kommer nær nok til å sjekke inn
        .sensoryFeedback(.success, trigger: target.warmth == .hot) { _, isHot in
            isHot
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nearest new spot: \(target.spot.name), \(distanceText) to the \(target.compassDirection.title). \(target.warmth.title).")
        .accessibilityHint("Opens the spot")
    }
}

#Preview {
    RadarCard(target: RadarTarget(spot: MockData.spots[0], distanceInMeters: 320, bearingInDegrees: 40),
              mapHeadingInDegrees: 0) {
        // no-op
    }
    .padding()
}
