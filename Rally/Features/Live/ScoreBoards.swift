import SwiftUI
import RallyKit

/// Padel / tennis: games strip + two tappable point zones.
struct RacketBoard: View {
    let session: MatchSession

    var body: some View {
        let s = session.state
        VStack(spacing: 12) {
            GamesStrip(session: session)
            AdaptiveSides {
                ForEach([Side.a, Side.b], id: \.self) { side in
                    SideScoreZone(side: side, name: session.names[side], value: s.pointLabel(for: side),
                                  color: session.colors[side].color, isServing: s.server == side,
                                  action: { session.score(side) })
                }
            }
        }
    }
}

/// Badminton: same layout, every rally is a point.
struct RallyBoard: View {
    let session: MatchSession

    var body: some View {
        let s = session.state
        VStack(spacing: 12) {
            if !s.ruleset.unlimited && s.ruleset.gamesToWin > 1 { GamesStrip(session: session) }
            AdaptiveSides {
                ForEach([Side.a, Side.b], id: \.self) { side in
                    SideScoreZone(side: side, name: session.names[side], value: "\(s.points[side])",
                                  color: session.colors[side].color, isServing: s.server == side,
                                  action: { session.score(side) })
                }
            }
        }
    }
}

/// Glass strip above the zones: sets/games and a rule moment badge (deuce, golden point, tiebreak).
struct GamesStrip: View {
    let session: MatchSession

    var body: some View {
        let s = session.state
        let isRacket = session.sport.scoringKind == .racket
        HStack(spacing: 12) {
            if let badge {
                Text(badge)
                    .font(.body(11, .bold))
                    .tracking(0.6)
                    .foregroundStyle(session.sport.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(session.sport.gradient, in: Capsule())
            } else {
                Text("GAMES").font(.body(11, .bold)).foregroundStyle(Theme.muted)
            }
            Spacer()
            if isRacket && !s.ruleset.unlimited && s.ruleset.setsToWin > 1 {
                HStack(spacing: 6) {
                    Text("SETS").font(.body(11, .bold)).foregroundStyle(Theme.muted)
                    Text("\(s.setsWon.a)–\(s.setsWon.b)").font(.display(18)).foregroundStyle(Theme.text)
                }
            }
            ForEach([Side.a, Side.b], id: \.self) { side in
                HStack(spacing: 6) {
                    Circle().fill(session.colors[side].color).frame(width: 10, height: 10)
                    Text("\(s.games[side])").font(.display(22)).monospacedDigit().foregroundStyle(Theme.text)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .glassCard(radius: 22)
        .accessibilityElement(children: .combine)
    }

    private var badge: String? {
        let s = session.state
        if s.isTiebreak { return "TIEBREAK" }
        if s.isGoldenPoint { return "GOLDEN POINT" }
        if s.isDeuce { return "DEUCE" }
        return nil
    }
}

/// Score header for count sports: names and big numbers in team colours.
struct CountScoreboard: View {
    let session: MatchSession
    var numberSize: CGFloat = 84
    var showsDash = false

    var body: some View {
        HStack(spacing: 0) {
            column(.a)
            if showsDash {
                Text("–").font(.display(48, .medium)).foregroundStyle(Theme.muted)
            } else {
                Rectangle().fill(Theme.glassStroke).frame(width: 1, height: 80)
            }
            column(.b)
        }
        .padding(.vertical, 14)
        .glassCard(radius: 26)
    }

    private func column(_ side: Side) -> some View {
        VStack(spacing: 0) {
            Text(session.names[side]).font(.display(20, .semibold, relativeTo: .title3)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.6)
            Text("\(session.state.points[side])")
                .font(.score(numberSize))
                .monospacedDigit()
                .foregroundStyle(session.colors[side].color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Basketball: scoreboard + a column of point buttons per team.
struct ButtonsBoard: View {
    let session: MatchSession

    var body: some View {
        let buttons = session.setup.ruleset.pointButtons.filter { $0 > 0 }
        VStack(spacing: 12) {
            CountScoreboard(session: session)
            if session.setup.ruleset.periods > 1 { PeriodBar(session: session) }
            HStack(spacing: 10) {
                ForEach([Side.a, Side.b], id: \.self) { side in
                    VStack(spacing: 10) {
                        ForEach(buttons, id: \.self) { amount in
                            PointButton(label: "+\(amount)", color: session.colors[side].color) {
                                session.score(side, amount: amount)
                            }
                            .accessibilityLabel("\(amount) points for \(session.names[side])")
                        }
                    }
                }
            }
        }
    }
}

/// Football: scoreboard + one big Goal button per team.
struct GoalBoard: View {
    let session: MatchSession

    var body: some View {
        VStack(spacing: 12) {
            CountScoreboard(session: session, numberSize: 100, showsDash: true)
            if session.setup.ruleset.periods > 1 { PeriodBar(session: session) }
            HStack(spacing: 10) {
                ForEach([Side.a, Side.b], id: \.self) { side in
                    let color = session.colors[side].color
                    Button {
                        session.score(side)
                    } label: {
                        VStack(spacing: 10) {
                            SportGlyph(sport: .football, size: 44)
                            Text("Goal").font(.score(30))
                            Text(session.names[side]).font(.body(13, .medium)).opacity(0.75)
                        }
                        .foregroundStyle(color)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(color.opacity(0.85), lineWidth: 1.5))
                        .contentShape(RoundedRectangle(cornerRadius: 30))
                    }
                    .buttonStyle(ScorePressStyle())
                    .accessibilityLabel("Goal for \(session.names[side])")
                }
            }
        }
    }
}

/// Custom game: a zone per side with that game's point buttons along the bottom.
struct CustomBoard: View {
    let session: MatchSession

    var body: some View {
        AdaptiveSides {
            ForEach([Side.a, Side.b], id: \.self) { side in
                let color = session.colors[side].color
                SideScoreZone(side: side, name: session.names[side], value: "\(session.state.points[side])", color: color,
                              tappable: false, numberSize: 110, action: {}, footer: {
                    HStack(spacing: 10) {
                        ForEach(session.setup.ruleset.pointButtons, id: \.self) { amount in
                            PointButton(label: amount > 0 ? "+\(amount)" : "−\(abs(amount))", color: color,
                                        fontSize: 24, filled: true) {
                                session.score(side, amount: amount)
                            }
                            .frame(height: 50)
                            .accessibilityLabel("\(amount > 0 ? "Add" : "Remove") \(abs(amount)) for \(session.names[side])")
                        }
                    }
                })
            }
        }
    }
}
