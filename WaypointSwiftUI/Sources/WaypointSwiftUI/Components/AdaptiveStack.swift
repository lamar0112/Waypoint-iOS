import SwiftUI

/// Legger innholdet side om side, og stabler det oppå hverandre når brukeren velger
/// en av de største tekststørrelsene for tilgjengelighet.
///
/// Ved de størrelsene er det rett og slett ikke plass til flere ting ved siden av hverandre på en telefon,
/// og å klemme dem sammen gjør at ord brytes midt i eller at innhold skyves ut av skjermen.
/// `AnyLayout` lar oss bytte mellom de to oppsettene uten å bygge visningene inni på nytt.
struct AdaptiveStack<Content: View>: View {

    private let horizontalAlignment: HorizontalAlignment
    private let verticalAlignment: VerticalAlignment
    private let spacing: CGFloat?
    private let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(horizontalAlignment: HorizontalAlignment = .leading,
         verticalAlignment: VerticalAlignment = .center,
         spacing: CGFloat? = nil,
         @ViewBuilder content: () -> Content) {
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        let layout: AnyLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: horizontalAlignment, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: verticalAlignment, spacing: spacing))

        layout {
            content
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        AdaptiveStack(spacing: 12) {
            Image(systemName: "star.fill")
            Text("Side by side")
        }

        AdaptiveStack(spacing: 12) {
            Image(systemName: "star.fill")
            Text("Stacked at the largest text sizes")
        }
        .dynamicTypeSize(.accessibility3)
    }
}
