import Foundation

enum DistanceFormatting {

    /// «350 m» eller «1,2 km», etter brukerens språk, region og enheter.
    static func string(fromMeters meters: Double) -> String {
        Measurement(value: meters, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road))
    }
}

enum WeatherFormatting {

    /// «6°», rundet til hele grader og vist i enheten brukerens region foretrekker
    static func temperature(_ celsius: Double) -> String {
        Measurement(value: celsius, unit: UnitTemperature.celsius)
            .formatted(.measurement(width: .narrow, numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    /// «4 m/s», enheten norske værvarsler bruker
    static func windSpeed(_ metersPerSecond: Double) -> String {
        Measurement(value: metersPerSecond, unit: UnitSpeed.metersPerSecond)
            .formatted(.measurement(width: .abbreviated,
                                    usage: .asProvided,
                                    numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    /// «0,6 mm»
    static func precipitation(_ millimeters: Double) -> String {
        Measurement(value: millimeters, unit: UnitLength.millimeters)
            .formatted(.measurement(width: .abbreviated,
                                    usage: .asProvided,
                                    numberFormatStyle: .number.precision(.fractionLength(1))))
    }
}

enum DepartureFormatting {

    /// «Now», «4 min» eller «14:05» for avganger mer enn en time unna.
    static func string(for departureTime: Date, relativeTo now: Date) -> String {
        let minutesUntilDeparture: Int = Int(departureTime.timeIntervalSince(now) / 60)

        if minutesUntilDeparture <= 0 {
            return "Now"
        } else if minutesUntilDeparture < 60 {
            return "\(minutesUntilDeparture) min"
        } else {
            return departureTime.formatted(date: .omitted, time: .shortened)
        }
    }
}
