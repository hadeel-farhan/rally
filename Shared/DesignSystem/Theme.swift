import SwiftUI
import RallyKit

/// Design tokens from the Figma "Prototype v3" page.
enum Theme {
    // Neutrals
    static let base = Color(hex: "#0A0C10")
    static let panel = Color(hex: "#151820")
    static let text = Color(hex: "#F5F6F8")
    static let muted = Color(hex: "#9AA0AE")
    static let ink = Color(hex: "#0B0D12")
    static let danger = Color(hex: "#FF6B6B")

    // Brand gradient (violet → indigo)
    static let brandStart = Color(hex: "#A07CFF")
    static let brandEnd = Color(hex: "#5B6CFF")
    static var brandGradient: LinearGradient {
        LinearGradient(colors: [brandStart, brandEnd], startPoint: .leading, endPoint: .trailing)
    }

    // Glass surfaces
    static let glassFill = Color.white.opacity(0.06)
    static let glassStroke = Color.white.opacity(0.10)

    // Radii
    static let radiusCard: CGFloat = 24
    static let radiusPill: CGFloat = 30
}

extension Sport {
    var startColor: Color { Color(hex: gradientHex.start) }
    var endColor: Color { Color(hex: gradientHex.end) }
    var ink: Color { Color(hex: inkHex) }

    var gradient: LinearGradient {
        LinearGradient(colors: [startColor, endColor], startPoint: .leading, endPoint: .trailing)
    }

    /// Custom icon from the Figma file (asset catalog), if there is one.
    var assetName: String? {
        switch self {
        case .padel: "sport-padel"
        case .badminton: "sport-badminton"
        case .football: "sport-football"
        case .tennis, .basketball, .other: nil
        }
    }

    /// SF Symbol fallback for sports without a custom icon.
    var symbolName: String {
        switch self {
        case .padel: "tennis.racket"
        case .tennis: "tennisball.fill"
        case .badminton: "figure.badminton"
        case .basketball: "basketball.fill"
        case .football: "soccerball"
        case .other: "gamecontroller.fill"
        }
    }
}

extension TeamColor {
    var color: Color { Color(hex: hex) }
}
