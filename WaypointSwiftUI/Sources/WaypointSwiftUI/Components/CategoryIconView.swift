import SwiftUI

import WaypointFoundation

/// Et rundt tegneserieikon for en stedskategori. Det vokser med Dynamic Type som teksten ved siden av.
struct CategoryIconView: View {

    let category: SpotCategory
    var baseSize: CGFloat = 44

    /// Starter på 1 og skalerer med brukerens tekststørrelse, så ikonet aldri ser bitte lite ut ved siden av stor tekst
    @ScaledMetric(relativeTo: .body) private var dynamicTypeScale: CGFloat = 1

    /// Ikonet er pynt (VoiceOver leser kategorien som tekst), så det kan vokse, men ikke uten grense.
    /// Ved de største tekststørrelsene ville det ellers tatt halve skjermen.
    private let maximumScale: CGFloat = 1.6

    var body: some View {
        let iconSize: CGFloat = baseSize * min(dynamicTypeScale, maximumScale)

        Image(systemName: category.symbolName)
            .font(.system(size: iconSize * 0.45, weight: .bold))
            .foregroundStyle(Color.inkOnColor)
            .frame(width: iconSize, height: iconSize)
            .background(category.color, in: Circle())
            .overlay {
                Circle().strokeBorder(Color.ink, lineWidth: 2)
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        ForEach(SpotCategory.allCases) { category in
            CategoryIconView(category: category)
        }
    }
    .padding()
}
