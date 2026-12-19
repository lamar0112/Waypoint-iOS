import SwiftUI

// MARK: - Kort

/// Pakker innhold inn i et tegneseriekort: et fylt avrundet rektangel, en tykk blekkontur og en hard skygge.
struct ComicCardModifier: ViewModifier {
    let fill: Color
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let cardShape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: cardShape)
            .overlay {
                cardShape.strokeBorder(Color.ink, lineWidth: ComicStyle.outlineWidth)
            }
            .background {
                cardShape
                    .fill(Color.ink)
                    .offset(x: ComicStyle.shadowOffset, y: ComicStyle.shadowOffset)
            }
    }
}

extension View {
    func comicCard(fill: Color = .cardSurface, cornerRadius: CGFloat = ComicStyle.cornerRadius) -> some View {
        modifier(ComicCardModifier(fill: fill, cornerRadius: cornerRadius))
    }
}
