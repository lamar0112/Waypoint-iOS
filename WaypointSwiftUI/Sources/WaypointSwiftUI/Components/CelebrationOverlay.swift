import SwiftUI

import WaypointFoundation

/// Hva som skjedde da brukeren sjekket inn, brukt til å vise feiringen.
struct CheckInCelebration: Identifiable, Equatable {
    let id: UUID = UUID()
    let earnedXP: Int
    /// Settes når innsjekkingen løftet brukeren opp et nivå
    let reachedLevel: Int?
    /// Klistremerker denne innsjekkingen låste opp, for eksempel «Rain or Shine» for å sjekke inn i øsregn
    let unlockedBadges: [Badge]
}

/// «+50 XP»-boblen etter en innsjekking, med stjerner som spruter ut bak.
/// Med Reduser bevegelse slått på toner den bare inn, uten stjernesprut og sprett.
struct CelebrationOverlay: View {

    let celebration: CheckInCelebration

    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled
    @State private var hasAppeared: Bool = false

    private let numberOfStars: Int = 10
    private let burstRadius: CGFloat = 150

    var body: some View {
        ZStack {
            if !isReduceMotionEnabled {
                makeStarBurstView()
            }

            makeMessageCardView()
        }
        .padding()
        .onAppear {
            didAppear()
        }
    }

    // MARK: - Visningsfunksjoner

    private func makeStarBurstView() -> some View {
        ForEach(0..<numberOfStars, id: \.self) { starIndex in
            let angle: Angle = .degrees(Double(starIndex) / Double(numberOfStars) * 360)

            Image(systemName: "star.fill")
                .font(.title)
                .foregroundStyle(starIndex.isMultiple(of: 2) ? Color.waypointOrange : Color.waypointYellow)
                .offset(x: hasAppeared ? cos(angle.radians) * burstRadius : 0,
                        y: hasAppeared ? sin(angle.radians) * burstRadius : 0)
                .opacity(hasAppeared ? 0 : 1)
                .animation(.easeOut(duration: 0.9), value: hasAppeared)
                .accessibilityHidden(true)
        }
    }

    private func makeMessageCardView() -> some View {
        VStack(spacing: 6) {
            Text("Checked in!")
                .font(.largeTitle.weight(.black))
            Text("+\(celebration.earnedXP) XP")
                .font(.title.weight(.heavy))
            if let reachedLevel = celebration.reachedLevel {
                Text("Level up! You're now level \(reachedLevel)")
                    .font(.headline)
            }
            ForEach(celebration.unlockedBadges) { badge in
                Label("New sticker: \(badge.title)", systemImage: badge.symbolName)
                    .font(.headline)
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.inkOnColor)
        .padding(28)
        .background(Color.waypointYellow, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.ink, lineWidth: 3)
        }
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.ink)
                .offset(x: 5, y: 5)
        }
        .rotationEffect(.degrees(hasAppeared && !isReduceMotionEnabled ? -3 : 0))
        .scaleEffect(hasAppeared || isReduceMotionEnabled ? 1 : 0.4)
        .opacity(hasAppeared ? 1 : 0)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Metoder

    private func didAppear() {
        let appearAnimation: Animation = isReduceMotionEnabled
            ? .easeOut(duration: 0.2)
            : .spring(response: 0.45, dampingFraction: 0.55)

        withAnimation(appearAnimation) {
            hasAppeared = true
        }

        let stickerNames: String = celebration.unlockedBadges.map(\.title).joined(separator: ", ")
        let stickerAnnouncement: String = stickerNames.isEmpty ? "" : " New sticker: \(stickerNames)."
        AccessibilityNotification.Announcement("Checked in. Plus \(celebration.earnedXP) XP.\(stickerAnnouncement)").post()
    }
}

#Preview {
    CelebrationOverlay(celebration: CheckInCelebration(earnedXP: 75, reachedLevel: 2, unlockedBadges: [.rainOrShine]))
}
