/// Været et sted i ett øyeblikk, slik en værtjeneste melder det.
///
/// Det vises på detaljsiden og lagres med hver innsjekking,
/// så besøkshistorikken husker hvordan været var.
nonisolated public struct WeatherSnapshot: Hashable, Sendable {
    public let temperatureCelsius: Double
    public let windSpeedMetersPerSecond: Double
    /// En værsymbolkode fra MET, for eksempel «partlycloudy_day» eller «lightrain»
    public let symbolCode: String
    /// Forventet regn eller snø den neste timen. `nil` når varselet ikke sier noe.
    public let precipitationNextHourMillimeters: Double?

    public init(temperatureCelsius: Double,
                windSpeedMetersPerSecond: Double,
                symbolCode: String,
                precipitationNextHourMillimeters: Double? = nil) {
        self.temperatureCelsius = temperatureCelsius
        self.windSpeedMetersPerSecond = windSpeedMetersPerSecond
        self.symbolCode = symbolCode
        self.precipitationNextHourMillimeters = precipitationNextHourMillimeters
    }

    public var condition: WeatherCondition {
        WeatherCondition(symbolCode: symbolCode)
    }

    /// MET legger til «_night» i symbolkoden når sola er nede, så vi kan vise en måne i stedet for en sol
    public var isNight: Bool {
        symbolCode.hasSuffix("_night")
    }
}
