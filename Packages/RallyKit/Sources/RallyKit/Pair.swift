import Foundation

/// A value for each side of a match (scores, games, names…), addressable by `Side`.
public struct Pair<Value: Codable & Equatable & Sendable>: Codable, Equatable, Sendable {
    public var a: Value
    public var b: Value

    public init(a: Value, b: Value) {
        self.a = a
        self.b = b
    }

    public init(repeating value: Value) {
        self.a = value
        self.b = value
    }

    public subscript(side: Side) -> Value {
        get { side == .a ? a : b }
        set {
            switch side {
            case .a: a = newValue
            case .b: b = newValue
            }
        }
    }
}

extension Pair: CustomStringConvertible {
    public var description: String { "\(a)–\(b)" }
}
