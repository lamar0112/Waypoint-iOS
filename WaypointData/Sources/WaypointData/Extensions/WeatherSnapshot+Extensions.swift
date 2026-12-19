import WaypointFoundation

extension WeatherSnapshot {
    /// Besøk fra før V2, eller fra en innsjekking uten nett, har ikke vær, så da gir denne `nil`
    init?(from visitEntity: VisitEntity) {
        guard let temperatureCelsius = visitEntity.weatherTemperatureCelsius,
              let windSpeedMetersPerSecond = visitEntity.weatherWindSpeedMetersPerSecond,
              let symbolCode = visitEntity.weatherSymbolCode else {
            return nil
        }

        self.init(temperatureCelsius: temperatureCelsius,
                  windSpeedMetersPerSecond: windSpeedMetersPerSecond,
                  symbolCode: symbolCode,
                  precipitationNextHourMillimeters: visitEntity.weatherPrecipitationNextHourMillimeters)
    }
}
