import Foundation

import WaypointFoundation

/// Delene av MET sitt «compact»-varsel som vi bruker. Hele svaret har rundt 85 tidspunkter,
/// men det første er «nå», og det er alt vi trenger.
struct LocationForecastResponse: Decodable, Sendable {
    let properties: Properties

    struct Properties: Decodable, Sendable {
        let timeseries: [TimeStep]
    }

    struct TimeStep: Decodable, Sendable {
        let data: StepData
    }

    struct StepData: Decodable, Sendable {
        let instant: Instant
        let nextHour: Period?
        let nextSixHours: Period?

        /// Nøklene til MET har et tall etter understreken, så vi gir dem lesbare navn
        enum CodingKeys: String, CodingKey {
            case instant
            case nextHour = "next_1_hours"
            case nextSixHours = "next_6_hours"
        }
    }

    struct Instant: Decodable, Sendable {
        let details: InstantDetails
    }

    struct InstantDetails: Decodable, Sendable {
        let airTemperature: Double
        let windSpeed: Double

        enum CodingKeys: String, CodingKey {
            case airTemperature = "air_temperature"
            case windSpeed = "wind_speed"
        }
    }

    struct Period: Decodable, Sendable {
        let summary: Summary
        let details: PeriodDetails?
    }

    struct Summary: Decodable, Sendable {
        let symbolCode: String

        enum CodingKeys: String, CodingKey {
            case symbolCode = "symbol_code"
        }
    }

    struct PeriodDetails: Decodable, Sendable {
        let precipitationAmount: Double?

        enum CodingKeys: String, CodingKey {
            case precipitationAmount = "precipitation_amount"
        }
    }
}

extension WeatherSnapshot {

    /// Gjør det første tidspunktet («nå») om til et øyeblikksbilde. Gir `nil` hvis varselet er tomt.
    init?(from response: LocationForecastResponse) {
        guard let now = response.properties.timeseries.first else {
            return nil
        }

        // Symbolet for neste time beskriver været best. Noen tidspunkter har bare symbolet for seks timer.
        let symbolCode: String = now.data.nextHour?.summary.symbolCode
            ?? now.data.nextSixHours?.summary.symbolCode
            ?? "cloudy"

        self.init(temperatureCelsius: now.data.instant.details.airTemperature,
                  windSpeedMetersPerSecond: now.data.instant.details.windSpeed,
                  symbolCode: symbolCode,
                  precipitationNextHourMillimeters: now.data.nextHour?.details?.precipitationAmount)
    }
}
