/// En forenklet værtype, oversatt fra de mange symbolkodene til MET.
///
/// MET har koder som «lightrainshowersandthunder_day». Vi trenger bare å vite omtrent hva det er,
/// så rekkefølgen på sjekkene under betyr noe: det mest dramatiske været vinner.
nonisolated public enum WeatherCondition: Sendable, Equatable, CaseIterable {
    case clear
    case fair
    case partlyCloudy
    case cloudy
    case fog
    case lightRain
    case rain
    case heavyRain
    case sleet
    case snow
    case thunder

    public init(symbolCode: String) {
        // Fjern tiden på døgnet, så «clearsky_day» blir «clearsky»
        let baseCode: String = symbolCode.components(separatedBy: "_").first ?? symbolCode

        if baseCode.contains("thunder") {
            self = .thunder
        } else if baseCode.contains("sleet") {
            self = .sleet
        } else if baseCode.contains("snow") {
            self = .snow
        } else if baseCode.contains("heavyrain") {
            self = .heavyRain
        } else if baseCode.contains("lightrain") {
            self = .lightRain
        } else if baseCode.contains("rain") {
            self = .rain
        } else if baseCode == "fog" {
            self = .fog
        } else if baseCode == "partlycloudy" {
            self = .partlyCloudy
        } else if baseCode == "fair" {
            self = .fair
        } else if baseCode == "clearsky" {
            self = .clear
        } else {
            self = .cloudy
        }
    }

    public var title: String {
        switch self {
        case .clear:
            "Clear sky"
        case .fair:
            "Fair"
        case .partlyCloudy:
            "Partly cloudy"
        case .cloudy:
            "Cloudy"
        case .fog:
            "Fog"
        case .lightRain:
            "Light rain"
        case .rain:
            "Rain"
        case .heavyRain:
            "Heavy rain"
        case .sleet:
            "Sleet"
        case .snow:
            "Snow"
        case .thunder:
            "Thunder"
        }
    }

    /// Vær de fleste ville holdt seg inne i. Sjekker man inn likevel, får man merket «Rain or Shine».
    public var isRoughWeather: Bool {
        switch self {
        case .lightRain, .rain, .heavyRain, .sleet, .snow, .thunder:
            true
        case .clear, .fair, .partlyCloudy, .cloudy, .fog:
            false
        }
    }
}
