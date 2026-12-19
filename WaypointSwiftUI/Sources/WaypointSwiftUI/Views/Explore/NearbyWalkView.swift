import SwiftUI
import MapKit

import WaypointFoundation

/// Startpunktet står stille. Nye, slettede og redigerte steder oppdaterer forslaget fra samme punkt.
struct NearbyWalkView: View {
    struct Request: Identifiable {
        let id = UUID()
        let start: CLLocation?
    }

    let start: CLLocation?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.spotRepository) private var spotRepository

    var body: some View {
        let stops = start.map { NearbyOuting.suggest(from: $0, among: spotRepository.spots) } ?? []
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if stops.isEmpty {
                        makeEmptyState()
                    } else {
                        makeCover()
                        makeOverviewMap(for: stops)
                        ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                            makeStopLink(stop, number: index + 1)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
            .background(Color.paper)
            .navigationTitle("Nearby Walk")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: UUID.self) { id in
                SpotDetailView(spotID: id, prefersWalking: true)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func makeCover() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Places to explore", systemImage: "figure.walk")
                .font(.title2.weight(.black))
                .accessibilityAddTraits(.isHeader)
            Text("Pick a stop. Distances are measured in a straight line.")
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(Color.inkOnColor)
        .comicCard(fill: .waypointBlue)
    }

    private func makeOverviewMap(for stops: [OutingStop]) -> some View {
        Map(initialPosition: .automatic, interactionModes: []) {
            ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                Annotation(stop.spot.name, coordinate: stop.spot.coordinate) {
                    Text(index + 1, format: .number)
                        .font(.subheadline.weight(.black))
                        .frame(width: 34, height: 34)
                        .foregroundStyle(Color.inkOnColor)
                        .background(stop.spot.category.color, in: Circle())
                        .overlay { Circle().strokeBorder(Color.inkOnColor, lineWidth: 2) }
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
        .frame(height: 178)
        .clipShape(.rect(cornerRadius: 14))
        .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(Color.ink, lineWidth: 2) }
        // Den samme informasjonen ligger som navigerbare lenker rett under kartet.
        .accessibilityHidden(true)
    }

    private func makeStopLink(_ stop: OutingStop, number: Int) -> some View {
        NavigationLink(value: stop.id) {
            AdaptiveStack(verticalAlignment: .center, spacing: 12) {
                Text(number, format: .number)
                    .font(.title3.weight(.black))
                    .padding(10)
                    .frame(minWidth: 44, minHeight: 44)
                    .foregroundStyle(Color.inkOnColor)
                    .background(stop.spot.category.color, in: Circle())
                    .overlay { Circle().strokeBorder(Color.inkOnColor, lineWidth: 2) }
                    .accessibilityLabel("Stop \(number)")

                VStack(alignment: .leading, spacing: 4) {
                    Text(stop.spot.name)
                        .font(.headline.weight(.heavy))

                    let distance = DistanceFormatting.string(fromMeters: stop.distanceFromPreviousStop)
                    Text(number == 1 ? "\(distance) from start" : "\(distance) from previous stop")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.primary)
            .comicCard()
        }
        .buttonStyle(.plain)
    }

    private func makeEmptyState() -> some View {
        ContentUnavailableView(
            start != nil ? "No nearby stops yet" : "A recent location is needed",
            systemImage: "figure.walk",
            description: Text(start != nil
                ? "Save an unvisited place nearby to start planning a walk."
                : "Wait for a clearer location or check location access in Settings. You can still open your saved places from My Spots.")
        )
        .comicCard()
    }
}
