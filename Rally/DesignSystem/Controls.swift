import SwiftUI
import RallyKit

/// Small uppercase label above a group of controls.
struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.body(11, .bold))
            .tracking(0.8)
            .foregroundStyle(Theme.muted)
    }
}

/// Glass segmented control whose selected pill uses a gradient (the sport colour).
struct GradientSegmented<Value: Hashable>: View {
    var title: String?
    let options: [(value: Value, label: String)]
    @Binding var selection: Value
    var gradient: LinearGradient = Theme.brandGradient
    var ink: Color = .white

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title { SectionLabel(text: title) }
            HStack(spacing: 4) {
                ForEach(options.indices, id: \.self) { index in
                    segment(options[index])
                }
            }
            .padding(4)
            .glassCard(radius: 24)
        }
    }

    private func segment(_ option: (value: Value, label: String)) -> some View {
        let isOn = option.value == selection
        return Button {
            selection = option.value
        } label: {
            Text(option.label)
                .font(.body(13, isOn ? .bold : .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundStyle(isOn ? ink : Theme.muted)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background {
                    if isOn { Capsule().fill(gradient) }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// The six team colours. A colour taken by the other side is dimmed, crossed out and disabled.
struct ColorSwatches: View {
    let side: Side
    @Binding var colors: SideColors

    var body: some View {
        HStack(spacing: 4) {
            ForEach(TeamColor.allCases) { color in
                swatch(color)
            }
        }
    }

    private func swatch(_ color: TeamColor) -> some View {
        let isSelected = colors[side] == color
        let isAvailable = colors.isAvailable(color, for: side)
        return Button {
            colors.pick(color, for: side)
        } label: {
            ZStack {
                Circle().fill(color.color).frame(width: 18, height: 18)
                if isSelected {
                    Circle().stroke(Color.white, lineWidth: 2).frame(width: 26, height: 26)
                }
                if !isAvailable {
                    Circle().fill(Theme.base.opacity(0.72)).frame(width: 26, height: 26)
                    Rectangle().fill(Color.white.opacity(0.8)).frame(width: 14, height: 1.8).rotationEffect(.degrees(-45))
                }
            }
            .frame(width: 28, height: 28)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!isAvailable)
        .accessibilityLabel(color.displayName)
        .accessibilityValue(isSelected ? "Selected" : (isAvailable ? "" : "Used by the other side"))
    }
}

/// A glass row with a label and a trailing control.
struct SettingRow<Trailing: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.display(16, .medium)).foregroundStyle(Theme.text)
                if let subtitle {
                    Text(subtitle).font(.body(12)).foregroundStyle(Theme.muted)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassCard(radius: 20)
    }
}
