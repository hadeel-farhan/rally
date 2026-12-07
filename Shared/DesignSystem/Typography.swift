import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Outfit for headings and numbers, Plus Jakarta Sans for body text.
/// Falls back to the system font if the bundled fonts failed to register.
enum RallyFont {
    static let display = "Outfit"
    static let body = "Plus Jakarta Sans"

    static func isAvailable(_ family: String) -> Bool {
        #if canImport(UIKit)
        return !UIFont.fontNames(forFamilyName: family).isEmpty
        #else
        return false
        #endif
    }
}

extension Font {
    /// Headings, scores and buttons.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold, relativeTo style: Font.TextStyle = .body) -> Font {
        guard RallyFont.isAvailable(RallyFont.display) else {
            return .system(size: size, weight: weight, design: .rounded)
        }
        return .custom(RallyFont.display, size: size, relativeTo: style).weight(weight)
    }

    /// Body copy, labels and captions.
    static func body(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        guard RallyFont.isAvailable(RallyFont.body) else {
            return .system(size: size, weight: weight)
        }
        return .custom(RallyFont.body, size: size, relativeTo: style).weight(weight)
    }
}

extension Font {
    /// Big score numbers. Fixed size (not scaled by Dynamic Type) because the layout sizes them to fit the space.
    static func score(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        guard RallyFont.isAvailable(RallyFont.display) else {
            return .system(size: size, weight: weight, design: .rounded)
        }
        return .custom(RallyFont.display, fixedSize: size).weight(weight)
    }
}
