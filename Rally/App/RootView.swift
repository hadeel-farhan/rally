import SwiftUI
import RallyKit

struct RootView: View {
    @State private var router = AppRouter()

    var body: some View {
        ZStack(alignment: .bottom) {
            switch router.tab {
            case .play:
                NavigationStack(path: $router.playPath) {
                    SelectSportView()
                        .navigationDestination(for: PlayRoute.self) { route in
                            switch route {
                            case .setup(let sport): SetupView(sport: sport)
                            }
                        }
                }
            case .history:
                NavigationStack {
                    HistoryView()
                }
            }

            if router.playPath.isEmpty {
                FloatingTabBar(selection: $router.tab)
                    .padding(.bottom, 8)
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: router.playPath.isEmpty)
        .environment(router)
        .onAppear { router.checkForUnfinishedMatch() }
        .alert(resumeTitle, isPresented: resumeBinding) {
            Button("Resume") { router.resumePending() }
            Button("Discard", role: .destructive) { router.discardPending() }
        } message: {
            Text(resumeMessage)
        }
        .fullScreenCover(item: $router.liveSession) { session in
            LiveMatchView(session: session)
                .environment(router)
        }
    }
}

extension RootView {
    fileprivate var resumeBinding: Binding<Bool> {
        Binding(get: { router.pendingResume != nil }, set: { _ in }) // the buttons clear it
    }

    fileprivate var resumeTitle: String {
        guard let s = router.pendingResume else { return "" }
        return "Resume your \(s.setup.title.lowercased()) match?"
    }

    fileprivate var resumeMessage: String {
        guard let s = router.pendingResume else { return "" }
        let names = s.setup.names
        let state = s.match.state
        return "\(names.a) \(state.pointLabel(for: .a)) – \(state.pointLabel(for: .b)) \(names.b). It was still in progress when Rally closed."
    }
}

/// Floating glass tab bar from the prototype (Settings joins in Milestone 4).
struct FloatingTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 10) {
            item(.play, symbol: "play.fill", label: "Play")
            item(.history, symbol: "list.bullet", label: "History")
        }
        .padding(8)
        .background(Color(hex: "#1B1E26").opacity(0.9), in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Theme.glassStroke, lineWidth: 1))
    }

    private func item(_ tab: AppTab, symbol: String, label: String) -> some View {
        let isOn = selection == tab
        return Button { selection = tab } label: {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isOn ? .white : Theme.text.opacity(0.55))
                .frame(width: 48, height: 48)
                .background { if isOn { Circle().fill(Theme.brandGradient) } }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview { RootView().modelContainer(for: SavedMatch.self, inMemory: true) }
