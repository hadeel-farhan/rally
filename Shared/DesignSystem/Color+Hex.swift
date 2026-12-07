import SwiftUI

extension Color {
    /// Creates a colour from "#RRGGBB" or "RRGGBB". Invalid input falls back to magenta so it is easy to spot.
    init(hex: String, opacity: Double = 1) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt64(cleaned, radix: 16) else {
            self = Color(red: 1, green: 0, blue: 1, opacity: opacity)
            return
        }
        self = Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension Character {
    /// ASCII 0–9 only (excludes other numeral systems and fractions like "½").
    var isWholeNumberDigit: Bool { ("0"..."9").contains(self) }
}
