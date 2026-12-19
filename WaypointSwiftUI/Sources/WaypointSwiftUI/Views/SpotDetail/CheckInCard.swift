import SwiftUI
import UIKit

import WaypointFoundation
import WaypointMocks

/// Spilldelen av detaljsiden: du kan bare sjekke inn når du faktisk er på stedet.
///
/// Selve regelen ligger i `CheckInRule` i WaypointFoundation. Denne visningen bestemmer bare hvordan hvert svar ser ut.
struct CheckInCard: View {

    let spot: Spot
    let onCheckIn: () -> Void

    @Environment(\.userLocationRepository) private var userLocationRepository

    private var availability: CheckInAvailability {
        CheckInRule.availability(at: spot,
                                 userLocation: userLocationRepository.currentLocation,
                                 authorizationStatus: userLocationRepository.authorizationStatus,
                                 accuracyAuthorization: userLocationRepository.accuracyAuthorization)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AdaptiveStack(spacing: 8) {
                Label("Check In", systemImage: "flag.checkered")
                    .font(.title3.weight(.heavy))
                Spacer(minLength: 0)
                if spot.isDiscovered {
                    VisitedStamp()
                }
            }

            // Målingen kan bli for gammel selv om repositoriet ikke har fått en ny posisjon.
            TimelineView(.periodic(from: .now, by: 5)) { _ in
                VStack(alignment: .leading, spacing: 12) {
                    makeAvailabilityView()
                }
            }
        }
        .comicCard()
    }

    @ViewBuilder
    private func makeAvailabilityView() -> some View {
        switch availability {
        case .available:
            Text("You're here! Check in to log your visit.")
            Button {
                onCheckIn()
            } label: {
                Label("Check In  +\(ExplorerProgress.xpForNextCheckIn(at: spot)) XP", systemImage: "star.fill")
            }
            .buttonStyle(.comic(.waypointGreen))

        case .tooFarAway(let distanceInMeters):
            Text("You're \(DistanceFormatting.string(fromMeters: distanceInMeters)) away. Get within \(Int(CheckInRule.maximumDistanceInMeters)) m to check in and earn \(ExplorerProgress.xpForNextCheckIn(at: spot)) XP.")
                .foregroundStyle(.secondary)

        case .locating:
            HStack(spacing: 8) {
                ProgressView()
                Text("Finding your location…")
                    .foregroundStyle(.secondary)
            }

        case .locationPermissionNeeded:
            Text("Waypoint needs your location to know when you've arrived.")
                .foregroundStyle(.secondary)
            Button("Allow Location") {
                userLocationRepository.requestAuthorization()
            }
            .buttonStyle(.comic())

        case .locationDenied:
            Text("Location is turned off for Waypoint. Turn it on in Settings to check in.")
                .foregroundStyle(.secondary)
            makeSettingsLink()

        case .preciseLocationNeeded:
            Text("Turn on Precise Location for Waypoint in Settings to check in.")
                .foregroundStyle(.secondary)
            makeSettingsLink()

        case .locationAccuracyInsufficient:
            Label("Your location isn't accurate enough yet. Wait for a better signal to check in.",
                  systemImage: "location.slash")
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func makeSettingsLink() -> some View {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            Link(destination: settingsURL) {
                Label("Open Settings", systemImage: "gear")
            }
            .buttonStyle(.comic())
        }
    }
}

#Preview("Too far away") {
    CheckInCard(spot: MockData.spots[3]) {
        // no-op
    }
    .padding()
    .environment(\.userLocationRepository, MockUserLocationRepository())
}

#Preview("At the spot") {
    CheckInCard(spot: MockData.spots[1]) {
        // no-op
    }
    .padding()
    .environment(\.userLocationRepository,
                 MockUserLocationRepository(currentLocation: MockData.spots[1].location))
}
