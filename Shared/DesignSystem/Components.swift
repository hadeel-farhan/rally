import SwiftUI
import RallyKit

/// Large rounded pill button. `.filled` uses a gradient, `.glass` a translucent surface.
struct PillButtonStyle: ButtonStyle {
    enum Kind { case filled(LinearGradient, ink: Color), glass, white }
    var kind: Kind = .glass
    var height: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.display(17, .semibold))
            .frame(maxWidth: .infinity, minHeight: height)
            .foregroundStyle(foreground)
            .background(background)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isGlass ? Theme.glassStroke : .clear, lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }

    private var isGlass: Bool { if case .glass = kind { true } else { false } }

    private var foreground: Color {
        switch kind {
        case .filled(_, let ink): ink
        case .glass: Theme.text
        case .white: Theme.ink
        }
    }

    @ViewBuilder private var background: some View {
        switch kind {
        case .filled(let gradient, _): gradient
        case .glass: Color.white.opacity(0.07)
        case .white: Color.white
        }
    }
}

/// Round icon button (back, close…) filled with a gradient.
struct CircleIconButton: View {
    var systemName: String
    var gradient: LinearGradient = Theme.brandGradient
    var ink: Color = .white
    var size: CGFloat = 40
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(ink)
                .frame(width: size, height: size)
                .background(gradient, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(systemName == "chevron.left" ? "Back" : systemName))
    }
}

/// Sport icon on a circle. `filled` = sport gradient behind an ink icon.
struct SportBadge: View {
    var sport: Sport
    var size: CGFloat = 44
    var filled = true

    var body: some View {
        Image(systemName: sport.symbolName)
            .font(.system(size: size * 0.48, weight: .semibold))
            .foregroundStyle(filled ? sport.ink : sport.startColor)
            .frame(width: size, height: size)
            .background {
                if filled { Circle().fill(sport.gradient) } else { Circle().fill(Color.white.opacity(0.28)) }
            }
            .accessibilityHidden(true)
    }
}
