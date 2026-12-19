import SwiftUI

import WaypointFoundation

/// Viser brukerens rang, nivå og hvor nær neste nivå de er.
struct LevelCard: View {

    let progress: ExplorerProgress

    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 96

    private var xpLeftToNextLevel: Int {
        progress.xpNeededForNextLevel - progress.xpIntoCurrentLevel
    }

    var body: some View {
        AdaptiveStack(spacing: 20) {
            makeLevelRingView()

            VStack(alignment: .leading, spacing: 6) {
                Text(progress.rankTitle)
                    .font(.title.weight(.black))
                Text("Level \(progress.level) · \(progress.totalXP) XP")
                    .font(.subheadline.weight(.semibold))
                Text("\(xpLeftToNextLevel) XP to level \(progress.level + 1)")
                    .font(.footnote)
            }
        }
        .foregroundStyle(Color.inkOnColor)
        .comicCard(fill: .waypointOrange)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(progress.rankTitle), level \(progress.level), \(progress.totalXP) XP. \(xpLeftToNextLevel) XP to the next level.")
    }

    private func makeLevelRingView() -> some View {
        ZStack {
            Circle()
                .stroke(Color.inkOnColor.opacity(0.2), lineWidth: 10)

            Circle()
                .trim(from: 0, to: progress.fractionTowardsNextLevel)
                .stroke(Color.inkOnColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                // Start ringen klokka 12 i stedet for klokka 3
                .rotationEffect(.degrees(-90))

            VStack(spacing: 0) {
                Text("LVL")
                    .font(.caption2.weight(.heavy))
                Text("\(progress.level)")
                    .font(.largeTitle.weight(.black))
            }
        }
        .frame(width: ringSize, height: ringSize)
        .animation(.spring, value: progress.fractionTowardsNextLevel)
    }
}

#Preview {
    LevelCard(progress: ExplorerProgress(spots: []))
        .padding()
}
