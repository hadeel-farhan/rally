import SwiftUI
import RallyKit

/// The sport's icon: the Figma glyph for padel, badminton and football, an SF Symbol for the rest.
/// Tint it with `.foregroundStyle(...)`.
struct SportGlyph: View {
    let sport: Sport
    var size: CGFloat = 24

    var body: some View {
        Group {
            if let asset = sport.assetName {
                Image(asset)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: sport.symbolName)
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.semibold)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
