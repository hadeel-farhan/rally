import SwiftUI

/// Near-black base with two soft colour glows (top-left and bottom-right), as in the prototype.
struct GlowBackground: View {
    var start: Color = Theme.brandStart
    var end: Color = Theme.brandEnd

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Theme.base
                RadialGradient(colors: [start.opacity(0.30), .clear], center: UnitPoint(x: 0.05, y: 0.0),
                               startRadius: 0, endRadius: geo.size.width * 0.95)
                RadialGradient(colors: [end.opacity(0.22), .clear], center: UnitPoint(x: 1.0, y: 0.8),
                               startRadius: 0, endRadius: geo.size.width * 0.85)
            }
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// Frosted glass card used for most panels.
    func glassCard(radius: CGFloat = Theme.radiusCard, opacity: Double = 0.06) -> some View {
        self
            .background(Color.white.opacity(opacity), in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Theme.glassStroke, lineWidth: 1))
    }
}

extension View {
    /// Keeps forms and lists at a comfortable width on iPad and in landscape, centred.
    func readableWidth(_ maxWidth: CGFloat = 640, alignment: Alignment = .leading) -> some View {
        frame(maxWidth: maxWidth, alignment: alignment)
            .frame(maxWidth: .infinity)
    }
}

/// Lays out two sides stacked on a portrait phone, and side by side when there's more width than height
/// (iPad, landscape).
struct AdaptiveSides<Content: View>: View {
    var spacing: CGFloat = 12
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > geo.size.height * 0.95 {
                HStack(spacing: spacing) { content }
            } else {
                VStack(spacing: spacing) { content }
            }
        }
    }
}
