import SwiftUI
import SwiftData
import RallyKit

/// Saved matches, newest first, with a sport filter. Swipe left to delete.
struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedMatch.endedAt, order: .reverse) private var matches: [SavedMatch]
    @State private var filter: Sport?

    private var filtered: [SavedMatch] {
        guard let filter else { return matches }
        return matches.filter { $0.sport == filter }
    }

    private struct HistorySection: Identifiable {
        let title: String
        let items: [SavedMatch]
        var id: String { title }
    }

    private var sections: [HistorySection] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        let all = [
            HistorySection(title: "This week", items: filtered.filter { $0.endedAt >= weekAgo }),
            HistorySection(title: "Earlier", items: filtered.filter { $0.endedAt < weekAgo })
        ]
        return all.filter { !$0.items.isEmpty }
    }

    var body: some View {
        ZStack {
            GlowBackground()
            List {
                Section {
                    Text("History")
                        .font(.display(32))
                        .foregroundStyle(Theme.text)
                    filterBar
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))

                if filtered.isEmpty {
                    emptyState
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                ForEach(sections) { section in
                    Section {
                        ForEach(section.items) { match in
                            NavigationLink(value: match) {
                                HistoryRow(match: match)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                            .swipeActions {
                                Button(role: .destructive) { delete(match) } label: { Label("Delete", systemImage: "trash") }
                            }
                        }
                    } header: {
                        SectionLabel(text: section.title)
                    }
                }

                Color.clear.frame(height: 90)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .frame(maxWidth: 700)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: SavedMatch.self) { match in
            MatchDetailView(match: match)
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button { filter = nil } label: {
                    Text("All")
                        .font(.body(13, .semibold))
                        .foregroundStyle(filter == nil ? .white : Theme.muted)
                        .padding(.horizontal, 16)
                        .frame(height: 34)
                        .background {
                            if filter == nil { Capsule().fill(Theme.brandGradient) } else { Capsule().fill(Color.white.opacity(0.06)) }
                        }
                }
                .buttonStyle(.plain)
                ForEach(Sport.allCases) { sport in
                    Button { filter = (filter == sport ? nil : sport) } label: {
                        SportBadge(sport: sport, size: 34)
                            .overlay(Circle().stroke(Color.white, lineWidth: filter == sport ? 2 : 0))
                            .opacity(filter == nil || filter == sport ? 1 : 0.45)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Show \(sport.displayName)")
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 36))
                .foregroundStyle(Theme.muted)
            Text(filter == nil ? "No saved matches yet" : "No \(filter!.displayName.lowercased()) matches yet")
                .font(.display(18))
                .foregroundStyle(Theme.text)
            Text("Finish a match and tap Save match. It will show up here.")
                .font(.body(13))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func delete(_ match: SavedMatch) {
        modelContext.delete(match)
        try? modelContext.save()
    }
}

struct HistoryRow: View {
    let match: SavedMatch

    var body: some View {
        HStack(spacing: 12) {
            SportBadge(sport: match.sport, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(match.title)
                    .font(.display(15, .medium))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                Text("\(match.sportTitle) · \(match.endedAt.formatted(.relative(presentation: .named)))")
                    .font(.body(12))
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 8)
            HStack(spacing: 2) {
                Text("\(match.headlineA)").foregroundStyle(match.colors.a.color)
                Text("–").foregroundStyle(Theme.muted)
                Text("\(match.headlineB)").foregroundStyle(match.colors.b.color)
            }
            .font(.display(20))
            .monospacedDigit()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassCard(radius: 22, opacity: 0.05)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}
