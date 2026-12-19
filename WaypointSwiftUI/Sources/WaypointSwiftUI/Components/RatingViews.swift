import SwiftUI

/// Stjerner som bare kan leses, for eksempel i en listerad.
struct RatingView: View {

    let rating: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { starNumber in
                Image(systemName: starNumber <= rating ? "star.fill" : "star")
                    .foregroundStyle(starNumber <= rating ? Color.ratingStar : Color.secondary)
            }
        }
        .font(.caption)
        // Fem stjerner må få plass på én linje. VoiceOver leser vurderingen som tekst, så stjernene kan slutte å vokse her.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rating) out of 5 stars")
    }
}

/// Stjerner man kan trykke på i skjemaet. VoiceOver-brukere kan sveipe opp og ned for å endre vurderingen.
struct RatingPicker: View {

    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...5, id: \.self) { starNumber in
                Button {
                    rating = starNumber
                } label: {
                    Image(systemName: starNumber <= rating ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(starNumber <= rating ? Color.ratingStar : Color.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(.selection, trigger: rating)
        // Fem stjerner må få plass i en skjemarad. VoiceOver-brukere endrer vurderingen ved å sveipe, ikke ved å trykke.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating) out of 5 stars")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                rating = min(5, rating + 1)
            case .decrement:
                rating = max(1, rating - 1)
            @unknown default:
                break
            }
        }
    }
}

#Preview {
    @Previewable @State var rating: Int = 3

    VStack(spacing: 20) {
        RatingView(rating: rating)
        RatingPicker(rating: $rating)
    }
}
