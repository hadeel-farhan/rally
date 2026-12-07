import Foundation
import RallyKit

/// Everything chosen on the setup screen. Locked into the match when it starts.
struct MatchSetup: Equatable, Codable {
    var sport: Sport
    var nameA: String = ""
    var nameB: String = ""
    var colors = SideColors()
    var ruleset: Ruleset

    init(sport: Sport) {
        self.sport = sport
        self.ruleset = .standard(for: sport)
    }

    /// Rebuilds a setup from a saved match (Rematch).
    init(saved: SavedMatch) {
        self.sport = saved.sport
        self.nameA = saved.nameA
        self.nameB = saved.nameB
        self.colors = saved.colors
        self.ruleset = saved.ruleset
    }

    /// Names with defaults filled in for empty fields.
    var names: Pair<String> {
        let defaults = sport.defaultSideNames
        let a = nameA.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = nameB.trimmingCharacters(in: .whitespacesAndNewlines)
        return Pair(a: a.isEmpty ? defaults.a : a, b: b.isEmpty ? defaults.b : b)
    }

    /// Title shown in the live screen header.
    var title: String {
        if sport == .other {
            let custom = ruleset.customName?.trimmingCharacters(in: .whitespaces) ?? ""
            return custom.isEmpty ? "Game" : custom
        }
        return sport.displayName
    }

    /// One-line summary of the rules, shown under the title.
    var ruleLine: String {
        let r = ruleset
        if r.unlimited {
            return sport.scoringKind == .racket
                ? "No limit · \(r.deuceRule == .goldenPoint ? "Golden point" : "Advantage")"
                : "No limit"
        }
        switch sport.scoringKind {
        case .racket:
            let deuce = r.deuceRule == .goldenPoint ? "Golden point" : "Advantage"
            let format: String
            switch r.setsToWin {
            case 1: format = "1 set"
            case 3: format = "Best of 5"
            default: format = "Best of 3"
            }
            return "\(deuce) · \(format)"
        case .rally:
            let games = r.gamesToWin == 1 ? "1 game" : "Best of \(r.gamesToWin * 2 - 1)"
            return "Rally to \(r.pointsPerGame) · win by 2 · \(games)"
        case .count:
            if let target = r.target {
                return "First to \(target)" + (r.winByTwo ? " · win by 2" : "")
            }
            return sport == .football ? "Goals · draws allowed" : "No limit · end when you're done"
        }
    }
}
