import SwiftUI

/// Felles mål for tegneserieutseendet: tykke konturer og en hel skygge som er forskjøvet, ikke uskarp.
enum ComicStyle {
    static let outlineWidth: CGFloat = 2.5
    static let shadowOffset: CGFloat = 4
    static let cornerRadius: CGFloat = 20
}
