import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Viser METs korttidsvarsel for stedet.
///
/// Som kollektivseksjonen eier den sin egen lastetilstand, så en treg eller feilet forespørsel aldri stopper resten av skjermen.
struct WeatherSection: View {

    let latitude: Double
    let longitude: Double

    @Environment(\.weatherRepository) private var weatherRepository

    @State private var loadingState: LoadingState<WeatherSnapshot> = .idle
    /// Når denne endres, starter `.task` under på nytt. Det er slik «Try Again» virker
    @State private var reloadCount: Int = 0

    @ScaledMetric(relativeTo: .largeTitle) private var weatherIconSize: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Weather Forecast", systemImage: "cloud.sun.fill")
                .font(.title3.weight(.heavy))

            makeContentView()

            Text("Forecast from MET Norway · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .comicCard()
        // Starter på nytt når posisjonen endres (for eksempel etter at stedet er redigert) og ved «Try Again»
        .task(id: "\(latitude),\(longitude)#\(reloadCount)") {
            await loadWeather()
        }
    }

    // MARK: - Visningsfunksjoner

    @ViewBuilder
    private func makeContentView() -> some View {
        switch loadingState {
        case .idle, .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text("Checking the weather…")
                    .foregroundStyle(.secondary)
            }

        case .loaded(let weather):
            makeWeatherView(weather)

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

    private func makeWeatherView(_ weather: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            AdaptiveStack(spacing: 12) {
                Image(systemName: weather.symbolName)
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: weatherIconSize))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(WeatherFormatting.temperature(weather.temperatureCelsius))
                        .font(.largeTitle.weight(.black))
                    Text(weather.condition.title)
                        .font(.headline)
                }
            }

            AdaptiveStack(spacing: 16) {
                Label(WeatherFormatting.windSpeed(weather.windSpeedMetersPerSecond), systemImage: "wind")

                if let precipitation = weather.precipitationNextHourMillimeters, precipitation > 0 {
                    Label("\(WeatherFormatting.precipitation(precipitation)) next hour", systemImage: "drop.fill")
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)

            if weather.condition.isRoughWeather {
                // Et lite dytt som knytter været til spillet
                Label("Rough weather is forecast. A check-in can earn the Rain or Shine sticker.", systemImage: "umbrella.fill")
                    .font(.subheadline)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Metoder

    private func loadWeather() async {
        loadingState = .loading

        do {
            let currentWeather: WeatherSnapshot = try await weatherRepository.fetchCurrentWeather(atLatitude: latitude,
                                                                                                longitude: longitude)
            loadingState = .loaded(currentWeather)
        } catch is CancellationError {
            // Brukeren forlot skjermen, så det er ingenting å vise
        } catch {
            loadingState = .failed(message: error.localizedDescription)
        }
    }
}

#Preview("Loaded") {
    WeatherSection(latitude: 59.92, longitude: 10.75)
        .padding()
        .environment(\.weatherRepository, MockWeatherRepository())
}

#Preview("Offline") {
    WeatherSection(latitude: 59.92, longitude: 10.75)
        .padding()
        .environment(\.weatherRepository, MockWeatherRepository(shouldFail: true))
}
