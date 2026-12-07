import Foundation

/// What happens at 40–40 in padel/tennis.
public enum DeuceRule: String, Codable, CaseIterable, Sendable {
    /// Win by two points (deuce → advantage → game).
    case advantage
    /// Next point after 40–40 wins the game.
    case goldenPoint
}

/// The rules a match is played under. Chosen in setup and then locked into the match.
public struct Ruleset: Codable, Equatable, Sendable {
    public var sport: Sport
    /// Who serves first (racket and rally sports only).
    public var firstServer: Side
    /// "No limit": the match never ends on its own. Points (and games for racket sports) keep counting
    /// until the players tap End. Sets, tiebreaks, game targets and periods are ignored.
    public var unlimited: Bool

    // MARK: Racket (padel, tennis)
    public var deuceRule: DeuceRule
    /// Games needed to win a set (win by 2).
    public var gamesPerSet: Int
    /// Sets needed to win the match: 1 = one set, 2 = best of 3, 3 = best of 5.
    public var setsToWin: Int
    /// Play a tiebreak when games reach `gamesPerSet`–`gamesPerSet`.
    public var tiebreakEnabled: Bool
    /// Points to win a tiebreak (win by 2).
    public var tiebreakPoints: Int

    // MARK: Rally (badminton)
    public var pointsPerGame: Int
    /// A game ends when someone reaches this many points, even without a 2-point lead.
    public var pointCap: Int
    /// Games needed to win the match: 1 = one game, 2 = best of 3.
    public var gamesToWin: Int

    // MARK: Count (basketball, football, other)
    /// Buttons offered on the live screen, e.g. [1, 2, 3] or [-1, 1, 3].
    public var pointButtons: [Int]
    /// First to this score wins. `nil` = no limit (end manually).
    public var target: Int?
    public var winByTwo: Bool
    /// Whether scores may go below zero. When false, minus buttons stop at 0.
    public var allowsNegative: Bool
    /// Number of periods (quarters, halves). Informational in v1.
    public var periods: Int
    public var periodName: String
    /// Name of a custom game (e.g. "Cornhole") for `.other`.
    public var customName: String?

    public init(
        sport: Sport,
        firstServer: Side = .a,
        unlimited: Bool = false,
        deuceRule: DeuceRule = .advantage,
        gamesPerSet: Int = 6,
        setsToWin: Int = 2,
        tiebreakEnabled: Bool = true,
        tiebreakPoints: Int = 7,
        pointsPerGame: Int = 21,
        pointCap: Int = 30,
        gamesToWin: Int = 2,
        pointButtons: [Int] = [1],
        target: Int? = nil,
        winByTwo: Bool = false,
        allowsNegative: Bool = false,
        periods: Int = 1,
        periodName: String = "Period",
        customName: String? = nil
    ) {
        self.sport = sport
        self.firstServer = firstServer
        self.unlimited = unlimited
        self.deuceRule = deuceRule
        self.gamesPerSet = gamesPerSet
        self.setsToWin = setsToWin
        self.tiebreakEnabled = tiebreakEnabled
        self.tiebreakPoints = tiebreakPoints
        self.pointsPerGame = pointsPerGame
        self.pointCap = pointCap
        self.gamesToWin = gamesToWin
        self.pointButtons = pointButtons
        self.target = target
        self.winByTwo = winByTwo
        self.allowsNegative = allowsNegative
        self.periods = periods
        self.periodName = periodName
        self.customName = customName
    }

    // Decoding tolerates rulesets saved before `unlimited` existed.
    private enum CodingKeys: String, CodingKey {
        case sport, firstServer, unlimited, deuceRule, gamesPerSet, setsToWin, tiebreakEnabled, tiebreakPoints
        case pointsPerGame, pointCap, gamesToWin, pointButtons, target, winByTwo, allowsNegative, periods
        case periodName, customName
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        sport = try c.decode(Sport.self, forKey: .sport)
        firstServer = try c.decode(Side.self, forKey: .firstServer)
        unlimited = try c.decodeIfPresent(Bool.self, forKey: .unlimited) ?? false
        deuceRule = try c.decode(DeuceRule.self, forKey: .deuceRule)
        gamesPerSet = try c.decode(Int.self, forKey: .gamesPerSet)
        setsToWin = try c.decode(Int.self, forKey: .setsToWin)
        tiebreakEnabled = try c.decode(Bool.self, forKey: .tiebreakEnabled)
        tiebreakPoints = try c.decode(Int.self, forKey: .tiebreakPoints)
        pointsPerGame = try c.decode(Int.self, forKey: .pointsPerGame)
        pointCap = try c.decode(Int.self, forKey: .pointCap)
        gamesToWin = try c.decode(Int.self, forKey: .gamesToWin)
        pointButtons = try c.decode([Int].self, forKey: .pointButtons)
        target = try c.decodeIfPresent(Int.self, forKey: .target)
        winByTwo = try c.decode(Bool.self, forKey: .winByTwo)
        allowsNegative = try c.decode(Bool.self, forKey: .allowsNegative)
        periods = try c.decode(Int.self, forKey: .periods)
        periodName = try c.decode(String.self, forKey: .periodName)
        customName = try c.decodeIfPresent(String.self, forKey: .customName)
    }

    /// Highest score a side can reach (points, and games in no-limit racket matches): 1000 for custom games, 100 otherwise.
    /// Scores can't go below the negative of this either.
    public var scoreLimit: Int { sport == .other ? 1000 : 100 }
    var limit: Int { scoreLimit }

    /// Default rules for each sport (what the setup screen starts with).
    public static func standard(for sport: Sport, firstServer: Side = .a) -> Ruleset {
        switch sport {
        case .padel:
            Ruleset(sport: sport, firstServer: firstServer, deuceRule: .goldenPoint, setsToWin: 2)
        case .tennis:
            Ruleset(sport: sport, firstServer: firstServer, deuceRule: .advantage, setsToWin: 2)
        case .badminton:
            Ruleset(sport: sport, firstServer: firstServer, pointsPerGame: 21, pointCap: 30, gamesToWin: 2)
        case .basketball:
            Ruleset(sport: sport, pointButtons: [1, 2, 3], periods: 4, periodName: "Quarter")
        case .football:
            Ruleset(sport: sport, pointButtons: [1], periods: 2, periodName: "Half")
        case .other:
            Ruleset(sport: sport, pointButtons: [-1, 1, 3], target: 21, winByTwo: false,
                    allowsNegative: false, customName: nil)
        }
    }
}
