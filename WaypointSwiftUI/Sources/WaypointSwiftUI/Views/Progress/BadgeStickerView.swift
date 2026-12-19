import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Et merke tegnet som et reiseklistremerke: fargerikt og litt skjevt når det er låst opp,
/// en grå stiplet ring med fremgang når det fortsatt er låst.
struct BadgeStickerView: View {

    let badge: Badge
    let spots: [Spot]

    @ScaledMetric(relativeTo: .title) private var stickerSize: CGFloat = 76

    private var isUnlocked: Bool {
        badge.isUnlocked(by: spots)
    }

    /// Et hemmelig merke skjuler hva det er til brukeren snubler over det
    private var isHidden: Bool {
        badge.isSecret && !isUnlocked
    }

    private var title: String {
        isHidden ? "???" : badge.title
    }

    private var requirement: String {
        isHidden ? "Secret sticker. Keep exploring!" : badge.requirement
    }

    /// Viser aldri mer enn målet, for eksempel «5/5» i stedet for «7/5»
    private var progressText: String {
        "\(min(badge.currentValue(for: spots), badge.goal))/\(badge.goal)\(badge.progressUnit)"
    }

    /// En liten, fast skjevhet per merke, så klistremerkeboken ser håndlaget ut, men lik hver gang
    private var tiltAngle: Angle {
        let tiltsInDegrees: [Double] = [-6, 4, -3, 5, -5, 3, -4]
        let badgeIndex: Int = Badge.allCases.firstIndex(of: badge) ?? 0
        return .degrees(tiltsInDegrees[badgeIndex % tiltsInDegrees.count])
    }

    var body: some View {
        VStack(spacing: 10) {
            makeStickerView()

            Text(title)
                .font(.headline.weight(.heavy))
                .multilineTextAlignment(.center)

            Text(requirement)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if !isUnlocked && !isHidden {
                Text(progressText)
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        if isHidden {
            return "Secret sticker, locked. Keep exploring to find it."
        }

        return "\(badge.title). \(badge.requirement). \(isUnlocked ? "Unlocked" : "Locked, \(progressText)")"
    }

    @ViewBuilder
    private func makeStickerView() -> some View {
        let sticker = Image(systemName: isHidden ? "questionmark" : badge.symbolName)
            .font(.system(size: stickerSize * 0.4, weight: .bold))
            .frame(width: stickerSize, height: stickerSize)

        if isUnlocked {
            sticker
                .foregroundStyle(Color.inkOnColor)
                .background(badge.color, in: Circle())
                .overlay {
                    Circle().strokeBorder(Color.ink, lineWidth: 3)
                }
                .background {
                    Circle()
                        .fill(Color.ink)
                        .offset(x: 3, y: 3)
                }
                .rotationEffect(tiltAngle)
        } else {
            sticker
                .foregroundStyle(.secondary)
                .overlay {
                    Circle().strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                }
        }
    }
}

#Preview {
    HStack {
        BadgeStickerView(badge: .firstSteps, spots: MockData.spots)
        BadgeStickerView(badge: .roadTripper, spots: MockData.spots)
        BadgeStickerView(badge: .nightOwl, spots: MockData.spots)
    }
    .padding()
}
