import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Et tegneserie-postkort fra én innsjekking: bildet, stedet, datoen, været og notatet.
///
/// Visningen tegnes om til et bilde i `PostcardSheet`, og bildet er det som deles.
/// Kortet har derfor fast bredde og fast tekststørrelse, så bildet blir likt uansett
/// hvilken tekststørrelse brukeren har valgt på telefonen.
struct PostcardView: View {

    let spot: Spot
    let visit: Visit

    static let width: CGFloat = 360

    /// Bildet fra innsjekkingen, ellers stedets eget bilde
    private var photo: UIImage? {
        if let photoData = visit.photoData ?? spot.photoData {
            return UIImage(data: photoData)
        }
        return nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            makePhotoArea()

            VStack(alignment: .leading, spacing: 10) {
                Label(spot.category.title, systemImage: spot.category.symbolName)
                    .font(.caption.weight(.heavy))
                    .textCase(.uppercase)
                    .foregroundStyle(Color.inkOnColor.opacity(0.7))

                Text(spot.name)
                    .font(.title.weight(.black))
                    .foregroundStyle(Color.inkOnColor)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label(visit.date.formatted(date: .long, time: .omitted), systemImage: "calendar")
                    if let weather = visit.weather {
                        Label(WeatherFormatting.temperature(weather.temperatureCelsius), systemImage: weather.symbolName)
                            .symbolRenderingMode(.multicolor)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.inkOnColor)

                if !visit.note.isEmpty {
                    makeNoteBubble()
                }

                HStack {
                    Text("Waypoint")
                        .font(.headline.weight(.black))
                    Spacer()
                    Image(systemName: "mappin.and.ellipse")
                    Text(spot.address ?? spot.coordinateDescription)
                        .lineLimit(1)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.inkOnColor.opacity(0.7))
                .padding(.top, 4)
            }
            .padding(16)
        }
        .frame(width: Self.width)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.inkOnColor, lineWidth: 3)
        }
        // Den harde tegneserieskyggen, som på resten av kortene i appen
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.inkOnColor)
                .offset(x: 6, y: 6)
        }
        .padding(20)
        .background(Color(red: 1.0, green: 0.97, blue: 0.90))
        .fontDesign(.rounded)
        // Fast tekststørrelse, se forklaringen øverst
        .dynamicTypeSize(.large)
    }

    private func makePhotoArea() -> some View {
        ZStack {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
            } else {
                // Uten bilde blir kategoriikonet motivet, på kategoriens farge
                spot.category.color
                Image(systemName: spot.category.symbolName)
                    .font(.system(size: 96, weight: .bold))
                    .foregroundStyle(Color.inkOnColor)
            }
        }
        .frame(width: Self.width, height: 240)
        .clipped()
        .overlay(alignment: .topTrailing) {
            Text("I was here!")
                .font(.headline.weight(.black))
                .foregroundStyle(Color.inkOnColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.waypointYellow, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(Color.inkOnColor, lineWidth: 2)
                }
                .rotationEffect(.degrees(8))
                .padding(14)
        }
    }

    private func makeNoteBubble() -> some View {
        Text(visit.note)
            .font(.subheadline)
            .foregroundStyle(Color.inkOnColor)
            .padding(12)
            // Plass til halen, så teksten aldri havner inni den
            .padding(.bottom, SpeechBubbleShape.tailHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.waypointYellow, in: SpeechBubbleShape(cornerRadius: 14))
            .overlay {
                SpeechBubbleShape(cornerRadius: 14)
                    .stroke(Color.inkOnColor, lineWidth: 2)
            }
    }
}

#Preview {
    PostcardView(spot: MockData.spots[0], visit: MockData.spots[0].visits.first ?? Visit(note: "The fish soup was worth the trip"))
}
