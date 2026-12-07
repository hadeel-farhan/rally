import Foundation

/// The two sides of a match. Side A is listed first everywhere.
public enum Side: String, Codable, CaseIterable, Sendable {
    case a, b

    public var other: Side { self == .a ? .b : .a }
}

/// How a sport is scored. Drives which engine and which live screen is used.
public enum ScoringKind: String, Codable, Sendable {
    /// 0/15/30/40 points → games → sets (padel, tennis)
    case racket
    /// Every rally is a point, first to N, win by 2, with a cap (badminton)
    case rally
    /// Free-running count with point buttons (basketball, football, custom)
    case count
}

/// The six sports Rally supports. Pure data, so it is shared by iOS, watchOS and tests.
public enum Sport: String, Codable, CaseIterable, Identifiable, Sendable {
    case padel, tennis, badminton, basketball, football, other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .padel: "Padel"
        case .tennis: "Tennis"
        case .badminton: "Badminton"
        case .basketball: "Basketball"
        case .football: "Football"
        case .other: "Other"
        }
    }

    /// Short rule line shown on the sport tiles.
    public var ruleSummary: String {
        switch self {
        case .padel: "Golden point"
        case .tennis: "Advantage"
        case .badminton: "Rally to 21"
        case .basketball: "+1 · +2 · +3"
        case .football: "Goals"
        case .other: "Your rules"
        }
    }

    public var scoringKind: ScoringKind {
        switch self {
        case .padel, .tennis: .racket
        case .badminton: .rally
        case .basketball, .football, .other: .count
        }
    }

    /// Whether the app tracks who is serving.
    public var tracksServe: Bool { scoringKind != .count }

    /// Gradient stops (hex) for the sport's brand colour, as in the Figma prototype.
    public var gradientHex: (start: String, end: String) {
        switch self {
        case .padel: ("#C6F36B", "#6DDB8C")
        case .tennis: ("#FFE36B", "#FFB23F")
        case .badminton: ("#5FD7FF", "#4A7DFF")
        case .basketball: ("#FF9A4D", "#FF5A5A")
        case .football: ("#4CF0C8", "#15A6A6")
        case .other: ("#FF7AD0", "#A35CFF")
        }
    }

    /// Colour for text/icons drawn on top of the sport gradient.
    public var inkHex: String { "#0B0D12" }

    /// Placeholder side names used when the user doesn't enter any.
    public var defaultSideNames: (a: String, b: String) {
        switch self {
        case .padel: ("Ali & Sara", "Omar & Lina")
        case .tennis: ("Hadeel", "Rami")
        case .badminton: ("Noor", "Yousef")
        case .basketball: ("Hawks", "Lions")
        case .football: ("Falcons", "Eagles")
        case .other: ("Blue", "Red")
        }
    }
}
