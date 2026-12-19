import SwiftUI

/// Kjeglen som viser hvilken vei brukeren vender, som den i Apple Kart.
///
/// Den tegnes med en `Path`: spissen sitter nederst på midten (der brukeren er),
/// sidene går ut til hjørnene øverst, og toppkanten er en myk bue i stedet for en rett strek.
///
/// `nonisolated` fordi SwiftUI kan be en `Shape` om stien utenfor hovedaktøren,
/// og pakken ellers gjør alle typer til hovedaktøren som standard.
nonisolated struct HeadingConeShape: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Start i spissen, som skal sitte oppå brukerens prikk
        let tip = CGPoint(x: rect.midX, y: rect.maxY)
        path.move(to: tip)

        // De to øvre hjørnene ligger litt under toppen, så buen mellom dem kan bule opp til toppkanten
        let topLeftCorner = CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.15)
        let topRightCorner = CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.15)
        path.addLine(to: topLeftCorner)

        // Et kontrollpunkt over figuren drar streken ut til en bue som topper akkurat ved toppkanten
        let curveControlPoint = CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.15)
        path.addQuadCurve(to: topRightCorner, control: curveControlPoint)

        // Tilbake ned til spissen
        path.closeSubpath()

        return path
    }
}

/// Brukerens posisjon på kartet: en blå prikk på en hvit sirkel, med kompasskjegle når vi vet retningen.
struct UserLocationMarker: View {

    /// Hvor mye kjeglen skal dreies på skjermen. `nil` skjuler kjeglen, for eksempel når man står stille uten kompass.
    let coneRotation: Angle?

    private let dotSize: CGFloat = 16
    private let ringSize: CGFloat = 24
    private let coneSize: CGSize = CGSize(width: 64, height: 56)

    var body: some View {
        ZStack {
            if let coneRotation {
                HeadingConeShape()
                    .fill(
                        LinearGradient(colors: [Color.blue.opacity(0.55), Color.blue.opacity(0)],
                                       startPoint: .bottom,
                                       endPoint: .top)
                    )
                    .frame(width: coneSize.width, height: coneSize.height)
                    // Flytt kjeglen opp så spissen sitter midt på prikken
                    .offset(y: -coneSize.height / 2)
                    // Roterer rundt midten av ZStack-en, som er prikken, så kjeglen svinger rundt brukeren
                    .rotationEffect(coneRotation)
                    .animation(.easeOut(duration: 0.25), value: coneRotation)
            }

            Circle()
                .fill(.white)
                .frame(width: ringSize, height: ringSize)
                .shadow(color: .black.opacity(0.3), radius: 3, y: 1)

            Circle()
                .fill(Color.blue)
                .frame(width: dotSize, height: dotSize)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your location")
    }
}

#Preview {
    HStack(spacing: 60) {
        UserLocationMarker(coneRotation: .degrees(0))
        UserLocationMarker(coneRotation: .degrees(45))
        UserLocationMarker(coneRotation: nil)
    }
    .padding(60)
    .background(Color.paper)
}
