import SwiftUI
import RallyKit

/// Setup for one sport: sides & colours, who serves first, and the sport's rules. Locked in at "Start match".
struct SetupView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @State private var setup: MatchSetup

    init(sport: Sport) {
        _setup = State(initialValue: MatchSetup(sport: sport))
    }

    private var sport: Sport { setup.sport }

    var body: some View {
        ZStack {
            GlowBackground(start: sport.startColor, end: sport.endColor)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    CircleIconButton(systemName: "chevron.left", gradient: sport.gradient, ink: sport.ink) { dismiss() }
                    hero
                    sidesCard
                    if sport.tracksServe { serveSection }
                    SportOptions(setup: $setup)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .readableWidth()
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Start match") { router.startMatch(setup) }
                .buttonStyle(PillButtonStyle(kind: .filled(sport.gradient, ink: sport.ink)))
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .readableWidth()
                // Solid backing so the scrolling content doesn't show through behind the button.
                .background(alignment: .top) {
                    Theme.base
                        .ignoresSafeArea(edges: .bottom)
                        .overlay(alignment: .top) {
                            LinearGradient(colors: [Theme.base.opacity(0), Theme.base], startPoint: .top, endPoint: .bottom)
                                .frame(height: 24)
                                .offset(y: -24)
                        }
                }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var hero: some View {
        HStack(spacing: 14) {
            SportBadge(sport: sport, size: 56)
            if sport == .other {
                GameNameTitle(name: Binding(get: { setup.ruleset.customName ?? "" },
                                            set: { setup.ruleset.customName = $0 }))
            } else {
                Text(sport.displayName).font(.display(26)).foregroundStyle(Theme.text)
                Spacer()
            }
        }
        .padding(18)
        .glassCard(radius: 28)
    }

    private var sidesCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: 4)
            sideRow(.a, name: $setup.nameA, placeholder: sport.defaultSideNames.a)
            Divider().overlay(Color.white.opacity(0.08)).padding(.horizontal, 18)
            sideRow(.b, name: $setup.nameB, placeholder: sport.defaultSideNames.b)
            Color.clear.frame(height: 4)
        }
        .glassCard(radius: 24)
    }

    private func sideRow(_ side: Side, name: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            NameField(text: name, placeholder: placeholder, color: setup.colors[side].color,
                      accessibilityName: side == .a ? "First side name" : "Second side name")
            ColorSwatches(side: side, colors: $setup.colors)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    private var serveSection: some View {
        GradientSegmented(
            title: "Who serves first?",
            options: [(Side.a, setup.names.a), (Side.b, setup.names.b)],
            selection: $setup.ruleset.firstServer,
            gradient: sport.gradient,
            ink: sport.ink
        )
    }
}

/// A name input that looks editable: filled box, colour dot, and a pencil. Empty = default name (e.g. "Team 1").
private struct NameField: View {
    @Binding var text: String
    let placeholder: String
    let color: Color
    let accessibilityName: String
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 14, height: 14)
            TextField(accessibilityName, text: $text, prompt: Text(placeholder).foregroundStyle(Theme.text.opacity(0.55)))
                .font(.display(17, .medium))
                .foregroundStyle(Theme.text)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($focused)
            Image(systemName: focused ? "checkmark.circle.fill" : "pencil")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(focused ? color : Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(Color.white.opacity(focused ? 0.10 : 0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(focused ? color : Theme.glassStroke, lineWidth: 1))
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .accessibilityHint("Double tap to rename. Leave empty to use \(placeholder).")
    }
}

/// A titled category ("FORMAT", "PERIODS") that groups related controls.
private struct OptionGroup<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: title)
            content
        }
    }
}

/// The custom game's name, shown as the screen title with a pencil so it's clearly editable.
private struct GameNameTitle: View {
    @Binding var name: String
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            TextField("Game name", text: $name, prompt: Text("Game").foregroundStyle(Theme.text))
                .font(.display(26))
                .foregroundStyle(Theme.text)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .focused($focused)
            Image(systemName: focused ? "checkmark.circle.fill" : "pencil")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(focused ? Sport.other.startColor : Theme.muted)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .accessibilityHint("Double tap to rename the game")
    }
}

/// The rule controls that differ per sport.
private struct SportOptions: View {
    @Binding var setup: MatchSetup
    @State private var customEntry = ""
    @State private var isAddingCustom = false
    @State private var customError: String?
    @State private var targetError: String?
    @FocusState private var customFieldFocused: Bool

    private var sport: Sport { setup.sport }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            switch sport {
            case .padel, .tennis:
                OptionGroup(title: "Format") {
                    noLimitRow("No point limit")
                    if !setup.ruleset.unlimited {
                        segmented([(1, "1 set"), (2, "Best of 3"), (3, "Best of 5")], $setup.ruleset.setsToWin)
                        SettingRow(title: "Tiebreak at 6–6") {
                            Toggle("Tiebreak", isOn: $setup.ruleset.tiebreakEnabled).labelsHidden().tint(sport.startColor)
                        }
                    }
                }
                OptionGroup(title: "At 40–40") {
                    segmented([(DeuceRule.advantage, "Advantage"),
                               (DeuceRule.goldenPoint, sport == .padel ? "Golden point" : "No-ad")],
                              $setup.ruleset.deuceRule)
                }
            case .badminton:
                OptionGroup(title: "Format") {
                    noLimitRow("No point limit")
                    if !setup.ruleset.unlimited {
                        segmented([(11, "To 11"), (15, "To 15"), (21, "To 21")], pointsPerGameBinding)
                        segmented([(1, "1 game"), (2, "Best of 3")], $setup.ruleset.gamesToWin)
                    }
                }
            case .basketball:
                OptionGroup(title: "Periods") {
                    noLimitRow("No periods")
                    if !setup.ruleset.unlimited {
                        segmented([(4, "4 quarters"), (2, "2 halves")], periodsBinding)
                    }
                }
            case .football:
                EmptyView()
            case .other:
                OptionGroup(title: "Format") {
                    noLimitRow("No point limit")
                    if !setup.ruleset.unlimited { targetStepper }
                }
                pointButtonsEditor
                SettingRow(title: "Negative score") {
                    Toggle("Negative score", isOn: $setup.ruleset.allowsNegative).labelsHidden().tint(sport.startColor)
                }
            }
        }
    }

    private func noLimitRow(_ title: String) -> some View {
        SettingRow(title: title) {
            Toggle(title, isOn: unlimitedBinding).labelsHidden().tint(sport.startColor)
        }
    }

    /// "No limit" / "No periods" = the match only ends when you tap End.
    private var unlimitedBinding: Binding<Bool> {
        Binding(
            get: { setup.ruleset.unlimited },
            set: { on in
                setup.ruleset.unlimited = on
                switch sport {
                case .basketball:
                    setup.ruleset.periods = on ? 1 : 4
                    setup.ruleset.periodName = "Quarter"
                case .other:
                    setup.ruleset.target = on ? nil : (setup.ruleset.target ?? 21)
                default:
                    break
                }
            }
        )
    }

    private func segmented<V: Hashable>(_ options: [(V, String)], _ binding: Binding<V>) -> some View {
        GradientSegmented(title: nil, options: options.map { (value: $0.0, label: $0.1) }, selection: binding,
                          gradient: sport.gradient, ink: sport.ink)
    }

    /// Badminton cap: 21 → 30, 15 → 21, 11 → 15.
    private var pointsPerGameBinding: Binding<Int> {
        Binding(
            get: { setup.ruleset.pointsPerGame },
            set: { points in
                setup.ruleset.pointsPerGame = points
                setup.ruleset.pointCap = points == 21 ? 30 : (points == 15 ? 21 : 15)
            }
        )
    }

    private var periodsBinding: Binding<Int> {
        Binding(
            get: { setup.ruleset.periods },
            set: { periods in
                setup.ruleset.periods = periods
                setup.ruleset.periodName = periods == 4 ? "Quarter" : "Half"
            }
        )
    }

    // MARK: Custom game ("Other")

    private static let presets = [-1, 1, 2, 3, 5]
    private static let maxButtons = 6

    @ViewBuilder private var targetStepper: some View {
        let target = setup.ruleset.target ?? 21
        VStack(spacing: 6) {
            Text("Points to win").font(.display(15, .medium)).foregroundStyle(Theme.muted)
            HStack(spacing: 26) {
                stepButton("minus", label: "Lower target") {
                    setup.ruleset.target = max(1, target - 1)
                    targetError = nil
                }
                Text("\(target)")
                    .font(.score(60))
                    .monospacedDigit()
                    .foregroundStyle(Theme.text)
                    .frame(minWidth: 90)
                    .contentTransition(.numericText())
                    .accessibilityLabel("\(target) points to win")
                stepButton("plus", label: "Raise target") {
                    if target < setup.ruleset.scoreLimit {
                        setup.ruleset.target = target + 1
                        targetError = nil
                    } else {
                        targetError = "Limit reached: the maximum is \(setup.ruleset.scoreLimit)."
                    }
                }
            }
            if let targetError {
                Text(targetError).font(.body(12, .semibold)).foregroundStyle(Theme.danger)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassCard(radius: 24)
    }

    private var pointButtonsEditor: some View {
        let buttons = setup.ruleset.pointButtons
        let customValues = buttons.filter { !Self.presets.contains($0) }
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Point buttons")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 8)], spacing: 8) {
                ForEach(Self.presets + customValues, id: \.self) { value in
                    chip(value, isCustom: !Self.presets.contains(value))
                }
                Button {
                    isAddingCustom.toggle()
                    customFieldFocused = isAddingCustom
                } label: {
                    Image(systemName: isAddingCustom ? "xmark" : "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(Color.white.opacity(0.06)))
                        .overlay(Capsule().stroke(Theme.glassStroke, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isAddingCustom ? "Cancel custom button" : "Add a custom point button")
            }

            if isAddingCustom {
                HStack(spacing: 8) {
                    TextField("Points", text: $customEntry, prompt: Text("e.g. 10 or -5"))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                        .font(.display(17, .medium))
                        .foregroundStyle(Theme.text)
                        .focused($customFieldFocused)
                        .submitLabel(.done)
                        .onSubmit(addCustom)
                        // Whole numbers only: an optional minus sign and up to two digits.
                        .onChange(of: customEntry) { _, newValue in
                            let cleaned = Self.wholeNumberInput(newValue)
                            if cleaned != newValue { customEntry = cleaned }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 46)
                        .glassCard(radius: 16)
                    Button("Add", action: addCustom)
                        .font(.display(16))
                        .foregroundStyle(sport.ink)
                        .padding(.horizontal, 20)
                        .frame(height: 46)
                        .background(sport.gradient, in: Capsule())
                        .buttonStyle(.plain)
                }
            }

            if let customError {
                Text(customError).font(.body(12, .semibold)).foregroundStyle(Theme.danger)
            }
        }
    }

    private func chip(_ value: Int, isCustom: Bool) -> some View {
        let isOn = setup.ruleset.pointButtons.contains(value)
        return Button {
            toggleButton(value)
        } label: {
            Text(value > 0 ? "+\(value)" : "−\(abs(value))")
                .font(.display(18))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? sport.ink : Theme.muted)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background { if isOn { Capsule().fill(sport.gradient) } else { Capsule().fill(Color.white.opacity(0.06)) } }
                .overlay(Capsule().stroke(isOn ? .clear : Theme.glassStroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(value > 0 ? "Plus \(value)" : "Minus \(abs(value))")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func toggleButton(_ value: Int) {
        customError = nil
        var buttons = setup.ruleset.pointButtons
        if let index = buttons.firstIndex(of: value) {
            buttons.remove(at: index)
            guard buttons.contains(where: { $0 > 0 }) else {
                customError = "Keep at least one button that adds points."
                return
            }
        } else {
            guard buttons.count < Self.maxButtons else {
                customError = "Up to \(Self.maxButtons) buttons fit on the live screen."
                return
            }
            buttons.append(value)
        }
        setup.ruleset.pointButtons = buttons.sorted()
    }

    /// Keeps only a leading minus and digits (max two), e.g. "-5", "12". Drops decimals, spaces and letters.
    static func wholeNumberInput(_ text: String) -> String {
        let normalized = text.replacingOccurrences(of: "−", with: "-")
        let isNegative = normalized.hasPrefix("-")
        let digits = String(normalized.filter(\.isWholeNumberDigit).prefix(2))
        return (isNegative ? "-" : "") + digits
    }

    private func addCustom() {
        let text = customEntry.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "−", with: "-")
            .replacingOccurrences(of: "+", with: "")
        guard let value = Int(text), value != 0, (-99...99).contains(value) else {
            customError = "Enter a whole number from −99 to 99."
            return
        }
        guard !setup.ruleset.pointButtons.contains(value) else {
            customError = "That button is already on."
            return
        }
        toggleButton(value)
        if customError == nil {
            customEntry = ""
            isAddingCustom = false
            customFieldFocused = false
        }
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(sport.ink)
                .frame(width: 48, height: 48)
                .background(sport.gradient, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

}

#Preview {
    NavigationStack { SetupView(sport: .padel) }
        .environment(AppRouter())
}
