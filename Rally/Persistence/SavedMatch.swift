import Foundation
import SwiftData
import RallyKit

/// A finished match stored on the device. Structured values are kept as JSON so the schema stays simple.
@Model
final class SavedMatch {
    @Attribute(.unique) var id: UUID
    var sportRaw: String
    var startedAt: Date
    var endedAt: Date
    var nameA: String
    var nameB: String
    var colorARaw: String
    var colorBRaw: String
    /// "a", "b" or nil for a draw.
    var winnerRaw: String?
    var headlineA: Int
    var headlineB: Int
    var breakdownData: Data
    var rulesetData: Data
    var customName: String?

    init(id: UUID = UUID(), sport: Sport, startedAt: Date, endedAt: Date, names: Pair<String>, colors: SideColors,
         result: MatchResult, ruleset: Ruleset) {
        self.id = id
        self.sportRaw = sport.rawValue
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.nameA = names.a
        self.nameB = names.b
        self.colorARaw = colors.a.rawValue
        self.colorBRaw = colors.b.rawValue
        self.winnerRaw = result.winner?.rawValue
        self.headlineA = result.headline.a
        self.headlineB = result.headline.b
        self.breakdownData = (try? JSONEncoder().encode(result.breakdown)) ?? Data()
        self.rulesetData = (try? JSONEncoder().encode(ruleset)) ?? Data()
        self.customName = ruleset.customName
    }

    var sport: Sport { Sport(rawValue: sportRaw) ?? .other }
    var winner: Side? { winnerRaw.flatMap(Side.init(rawValue:)) }
    var names: Pair<String> { Pair(a: nameA, b: nameB) }
    var headline: Pair<Int> { Pair(a: headlineA, b: headlineB) }
    var title: String { "\(nameA) vs \(nameB)" }
    var sportTitle: String {
        guard sport == .other else { return sport.displayName }
        let name = customName?.trimmingCharacters(in: .whitespaces) ?? ""
        return name.isEmpty ? "Game" : name
    }

    var colors: SideColors {
        let a = TeamColor(rawValue: colorARaw) ?? .sky
        let b = TeamColor(rawValue: colorBRaw) ?? .coral
        return a == b ? SideColors() : SideColors(a: a, b: b)
    }

    var breakdown: [Pair<Int>] {
        (try? JSONDecoder().decode([Pair<Int>].self, from: breakdownData)) ?? []
    }

    var ruleset: Ruleset {
        (try? JSONDecoder().decode(Ruleset.self, from: rulesetData)) ?? .standard(for: sport)
    }

    var duration: TimeInterval { endedAt.timeIntervalSince(startedAt) }
}
