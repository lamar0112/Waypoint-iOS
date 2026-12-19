import SwiftUI

import WaypointFoundation
import WaypointMocks

/// «Getting There»: de nærmeste holdeplassene og de neste avgangene i sanntid fra Entur.
///
/// Seksjonen eier sin egen lastetilstand, så resten av detaljsiden virker fint
/// selv når nettet er tregt eller borte.
struct TransitSection: View {

    let latitude: Double
    let longitude: Double

    @Environment(\.transitRepository) private var transitRepository
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var loadingState: LoadingState<[StopDepartures]> = .idle
    @State private var reloadCount: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Getting There", systemImage: "tram.fill")
                .font(.title3.weight(.heavy))

            makeContentView()

            Text("Data made available by Entur")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .comicCard()
        // Starter på nytt når posisjonen endres, eller brukeren ber om en ny lasting.
        .task(id: "\(latitude),\(longitude)#\(reloadCount)") {
            await loadStopDepartures()
        }
    }

    // MARK: - Visningsfunksjoner

    @ViewBuilder
    private func makeContentView() -> some View {
        switch loadingState {
        case .idle, .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text("Finding stops nearby…")
                    .foregroundStyle(.secondary)
            }

        case .loaded(let stopDepartures):
            if stopDepartures.isEmpty {
                Label("No public transport within 1 km. Time for a walk!", systemImage: "figure.walk")
                    .foregroundStyle(.secondary)
            } else {
                // Klokken oppdaterer nedtellingen og fjerner passerte avganger uten et nettverkskall.
                TimelineView(.periodic(from: .now, by: 15)) { timeline in
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(stopDepartures) { stopDeparture in
                            makeStopView(stopDeparture, now: timeline.date)
                        }
                    }
                }
            }

            Button("Refresh Departures", systemImage: "arrow.clockwise") {
                reloadCount += 1
            }
            .buttonStyle(.comic())

        case .failed(let message):
            VStack(alignment: .leading, spacing: 8) {
                Label(message, systemImage: "wifi.exclamationmark")
                    .foregroundStyle(.secondary)
                Button("Try Again") {
                    reloadCount += 1
                }
                .buttonStyle(.comic())
            }
        }
    }

    private func makeStopView(_ stopDeparture: StopDepartures, now: Date) -> some View {
        let upcomingDepartures: [Departure] = stopDeparture.upcomingDepartures(at: now)

        return VStack(alignment: .leading, spacing: 8) {
            AdaptiveStack(verticalAlignment: .firstTextBaseline, spacing: 4) {
                Text(stopDeparture.stop.name)
                    .font(.headline)
                Spacer(minLength: 0)
                Text(DistanceFormatting.string(fromMeters: stopDeparture.stop.distanceInMeters))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if upcomingDepartures.isEmpty {
                Text(stopDeparture.departures.isEmpty
                     ? "No upcoming departures listed"
                     : "The listed departures have passed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ForEach(upcomingDepartures) { departure in
                makeDepartureRow(departure, now: now)
            }
        }
    }

    @ViewBuilder
    private func makeDepartureRow(_ departure: Departure, now: Date) -> some View {
        let timeText: String = DepartureFormatting.string(for: departure.expectedDepartureTime, relativeTo: now)

        Group {
            if dynamicTypeSize.isAccessibilitySize {
                // To linjer ved veldig stor tekst: linje og tid øverst, hele destinasjonen under,
                // så destinasjonen aldri kuttes og «2 min» aldri brytes i to
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        makeLineBadge(for: departure)
                        Spacer(minLength: 4)
                        makeTimeView(timeText: timeText, isRealtime: departure.isRealtime)
                    }
                    Text(departure.destination)
                        .font(.subheadline)
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: departure.transportMode.symbolName)
                        .foregroundStyle(departure.transportMode.color)

                    makeLineBadge(for: departure)

                    Text(departure.destination)
                        .font(.subheadline)
                        .lineLimit(2)

                    Spacer(minLength: 4)

                    makeTimeView(timeText: timeText, isRealtime: departure.isRealtime)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(departure.transportMode.title) \(departure.lineCode) to \(departure.destination), \(timeText)")
    }

    private func makeLineBadge(for departure: Departure) -> some View {
        Text(departure.lineCode)
            .font(.caption.weight(.heavy))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(departure.transportMode.color, in: RoundedRectangle(cornerRadius: 6))
    }

    private func makeTimeView(timeText: String, isRealtime: Bool) -> some View {
        HStack(spacing: 6) {
            Text(timeText)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                // «12 min» skal holde seg på én linje
                .fixedSize()

            if isRealtime {
                // Den grønne prikken betyr at tiden er i sanntid, ikke bare fra rutetabellen
                Circle()
                    .fill(Color.waypointGreen)
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)
            }
        }
    }

    // MARK: - Metoder

    private func loadStopDepartures() async {
        loadingState = .loading

        do {
            let stopDepartures: [StopDepartures] = try await transitRepository.fetchStopDepartures(nearLatitude: latitude,
                                                                                                    longitude: longitude)
            try Task.checkCancellation()
            loadingState = .loaded(stopDepartures)
        } catch is CancellationError {
            // Brukeren forlot skjermen, så det er ingenting å vise
        } catch {
            loadingState = .failed(message: error.localizedDescription)
        }
    }
}

#Preview("Loaded") {
    TransitSection(latitude: 59.91, longitude: 10.75)
        .padding()
        .environment(\.transitRepository, MockTransitRepository())
}

#Preview("Offline") {
    TransitSection(latitude: 59.91, longitude: 10.75)
        .padding()
        .environment(\.transitRepository, MockTransitRepository(shouldFail: true))
}
