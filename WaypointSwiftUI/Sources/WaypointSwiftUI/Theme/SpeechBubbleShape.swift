import SwiftUI

/// En tegneserie-snakkeboble: en avrundet boks med en liten hale nede til venstre.
///
/// Den tegnes som én sammenhengende `Path` (samme teknikk som kompasskjeglen),
/// så konturen går jevnt rundt både boksen og halen, uten en strek tvers over halen.
/// `nonisolated` fordi SwiftUI kan be en `Shape` om stien utenfor hovedaktøren.
nonisolated struct SpeechBubbleShape: Shape {

    static let tailHeight: CGFloat = 16

    var cornerRadius: CGFloat = 20
    var tailWidth: CGFloat = 24

    func path(in rect: CGRect) -> Path {
        // Boksen gir plass til halen under seg
        let box = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - Self.tailHeight)
        let tailLeftX: CGFloat = box.minX + cornerRadius + 12
        let tailRightX: CGFloat = tailLeftX + tailWidth

        var path = Path()

        // Toppkanten, fra rett etter hjørnet øverst til venstre
        path.move(to: CGPoint(x: box.minX + cornerRadius, y: box.minY))
        path.addLine(to: CGPoint(x: box.maxX - cornerRadius, y: box.minY))
        // Y-aksen i SwiftUI peker nedover, så `clockwise: false` tegner et hjørne som ser ut til å gå med klokka
        path.addArc(center: CGPoint(x: box.maxX - cornerRadius, y: box.minY + cornerRadius),
                    radius: cornerRadius, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)

        // Høyre kant og hjørnet nede til høyre
        path.addLine(to: CGPoint(x: box.maxX, y: box.maxY - cornerRadius))
        path.addArc(center: CGPoint(x: box.maxX - cornerRadius, y: box.maxY - cornerRadius),
                    radius: cornerRadius, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)

        // Bunnkanten mot venstre, med en omvei ned i halen
        path.addLine(to: CGPoint(x: tailRightX, y: box.maxY))
        path.addLine(to: CGPoint(x: tailLeftX - 4, y: rect.maxY))
        path.addLine(to: CGPoint(x: tailLeftX, y: box.maxY))
        path.addLine(to: CGPoint(x: box.minX + cornerRadius, y: box.maxY))

        // Hjørnet nede til venstre, venstre kant og hjørnet oppe til venstre tilbake til start
        path.addArc(center: CGPoint(x: box.minX + cornerRadius, y: box.maxY - cornerRadius),
                    radius: cornerRadius, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addLine(to: CGPoint(x: box.minX, y: box.minY + cornerRadius))
        path.addArc(center: CGPoint(x: box.minX + cornerRadius, y: box.minY + cornerRadius),
                    radius: cornerRadius, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)

        path.closeSubpath()
        return path
    }
}

#Preview {
    Text("Order the fish soup at the counter in the back!")
        .padding()
        .padding(.bottom, SpeechBubbleShape.tailHeight)
        .background(Color.waypointYellow, in: SpeechBubbleShape())
        .overlay {
            SpeechBubbleShape().stroke(Color.ink, lineWidth: ComicStyle.outlineWidth)
        }
        .padding()
}
