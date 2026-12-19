/// Spillerens nivå og XP, regnet ut fra stedene brukeren har lagret og besøkt.
///
/// Ingenting her lagres. Fremgangen *regnes ut* fra stedene hver gang,
/// så stedene er den eneste kilden til sannhet og XP kan aldri komme i utakt.
nonisolated public struct ExplorerProgress: Sendable, Equatable {
    public let totalXP: Int
    public let level: Int
    /// XP tjent siden brukeren nådde nåværende nivå.
    public let xpIntoCurrentLevel: Int
    /// XP som trengs for å komme fra nåværende nivå til det neste.
    public let xpNeededForNextLevel: Int

    public init(spots: [Spot]) {
        let totalXP: Int = spots.reduce(0) { partialXP, spot in
            partialXP + Self.xpEarned(at: spot)
        }

        var level: Int = 1
        var remainingXP: Int = totalXP

        while remainingXP >= Self.xpRequiredToLeave(level: level) {
            remainingXP -= Self.xpRequiredToLeave(level: level)
            level += 1
        }

        self.totalXP = totalXP
        self.level = level
        self.xpIntoCurrentLevel = remainingXP
        self.xpNeededForNextLevel = Self.xpRequiredToLeave(level: level)
    }

    /// En verdi fra 0 til 1 som styrer nivåringen.
    public var fractionTowardsNextLevel: Double {
        Double(xpIntoCurrentLevel) / Double(xpNeededForNextLevel)
    }

    public var rankTitle: String {
        switch level {
        case 1:
            "Tourist"
        case 2:
            "Wanderer"
        case 3:
            "Explorer"
        case 4:
            "Pathfinder"
        case 5:
            "Trailblazer"
        default:
            "Legend"
        }
    }

    /// Hvert nivå krever litt mer XP enn det forrige: 100, 150, 200 ...
    public static func xpRequiredToLeave(level: Int) -> Int {
        100 + (level - 1) * 50
    }

    /// All XP ett sted har gitt brukeren så langt.
    public static func xpEarned(at spot: Spot) -> Int {
        var earnedXP: Int = XPReward.savedSpot

        guard spot.isDiscovered else {
            return earnedXP
        }

        earnedXP += XPReward.firstVisit
        earnedXP += (spot.visits.count - 1) * XPReward.repeatVisit

        if spot.category == .hiddenGem {
            earnedXP += XPReward.hiddenGemBonus
        }

        return earnedXP
    }

    /// XP brukeren får for sin *neste* innsjekking på et sted, vist på innsjekkingsknappen.
    public static func xpForNextCheckIn(at spot: Spot) -> Int {
        guard !spot.isDiscovered else {
            return XPReward.repeatVisit
        }

        if spot.category == .hiddenGem {
            return XPReward.firstVisit + XPReward.hiddenGemBonus
        }

        return XPReward.firstVisit
    }
}
