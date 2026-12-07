import Foundation

/// The palette a side can pick from. Two sides may never share a colour.
public enum TeamColor: String, Codable, CaseIterable, Identifiable, Sendable {
    case lime, sky, coral, violet, amber, pink

    public var id: String { rawValue }

    public var hex: String {
        switch self {
        case .lime: "#C6F36B"
        case .sky: "#5FD7FF"
        case .coral: "#FF6B6B"
        case .violet: "#A07CFF"
        case .amber: "#FFB23F"
        case .pink: "#FF7AD0"
        }
    }

    public var displayName: String { rawValue.capitalized }
}

/// Colour assignment for both sides, enforcing the "no shared colour" rule.
public struct SideColors: Codable, Equatable, Sendable {
    public private(set) var a: TeamColor
    public private(set) var b: TeamColor

    /// Defaults match the prototype: sky vs coral.
    public init(a: TeamColor = .sky, b: TeamColor = .coral) {
        precondition(a != b, "Sides must have different colours")
        self.a = a
        self.b = b
    }

    public subscript(side: Side) -> TeamColor { side == .a ? a : b }

    /// A colour is available to `side` unless the other side already uses it.
    public func isAvailable(_ color: TeamColor, for side: Side) -> Bool {
        self[side.other] != color
    }

    /// Picks a colour for a side. Returns false (and changes nothing) if the other side has it.
    @discardableResult
    public mutating func pick(_ color: TeamColor, for side: Side) -> Bool {
        guard isAvailable(color, for: side) else { return false }
        switch side {
        case .a: a = color
        case .b: b = color
        }
        return true
    }
}
