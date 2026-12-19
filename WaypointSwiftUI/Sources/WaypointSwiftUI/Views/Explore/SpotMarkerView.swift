import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Hvor mye detalj kartmarkørene viser, ut fra hvor høyt over bakken kameraet er.
enum AnnotationDetailLevel {
    case dot
    case full

    /// Under denne høyden, i meter, viser vi hele markører
    private static let fullDetailMaximumDistance: Double = 15_000

    init(cameraDistance: Double) {
        self = cameraDistance < Self.fullDetailMaximumDistance ? .full : .dot
    }
}

/// En tegneseriemarkør for et sted. Krymper til en prikk når man zoomer ut, og vokser litt når den er valgt.
struct SpotMarkerView: View {

    let spot: Spot
    let detailLevel: AnnotationDetailLevel
    let isSelected: Bool

    var body: some View {
        let isFullDetail: Bool = detailLevel == .full
        let markerSize: CGFloat = isFullDetail ? 40 : 16

        Image(systemName: spot.category.symbolName)
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(Color.inkOnColor)
            .opacity(isFullDetail ? 1 : 0)
            .frame(width: markerSize, height: markerSize)
            .background(spot.category.color, in: Circle())
            // Alltid mørk kant på kartet, så markørene synes både på lyst kart og satellittkart
            .overlay {
                Circle().strokeBorder(Color.inkOnColor, lineWidth: isFullDetail ? 2.5 : 2)
            }
            .overlay(alignment: .topTrailing) {
                if spot.isDiscovered && isFullDetail {
                    Image(systemName: "checkmark.circle.fill")
                        // Fast størrelse, som resten av markøren: kartmarkører markerer et punkt på kartet
                        // og må ikke vokse med tekststørrelsen, ellers dekker de hverandre
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.waypointGreen)
                        .background(Circle().fill(.white))
                        .offset(x: 5, y: -5)
                }
            }
            .scaleEffect(isSelected ? 1.3 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
            .animation(.easeInOut(duration: 0.2), value: isFullDetail)
            .accessibilityLabel("\(spot.name), \(spot.category.title)\(spot.isDiscovered ? ", visited" : "")")
    }
}

#Preview {
    HStack(spacing: 24) {
        SpotMarkerView(spot: MockData.spots[0], detailLevel: .full, isSelected: false)
        SpotMarkerView(spot: MockData.spots[2], detailLevel: .full, isSelected: true)
        SpotMarkerView(spot: MockData.spots[3], detailLevel: .dot, isSelected: false)
    }
    .padding()
}
