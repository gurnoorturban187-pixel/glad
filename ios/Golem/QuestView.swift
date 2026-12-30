import SwiftUI

struct QuestView: View {
    @EnvironmentObject private var appState: AppState
    private let quests: [(String, String, String)] = [
        ("focus10", "A little focus", "Complete a 10-minute focus session."),
        ("move5", "Move if you feel like it", "Log any comfortable movement set."),
        ("reflect", "Check in", "Take a moment to notice how your day is going.")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Daily quests") {
                    ForEach(quests, id: \.0) { quest in
                        HStack(spacing: 12) {
                            Image(systemName: appState.completedQuests.contains(quest.0) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(appState.completedQuests.contains(quest.0) ? .mint : .secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(quest.1).font(.headline)
                                Text(quest.2).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !appState.completedQuests.contains(quest.0) {
                                Button("Done") { appState.completeQuest(quest.0) }.buttonStyle(.bordered)
                            }
                        }.padding(.vertical, 5)
                    }
                }
                Section {
                    Text("Quests are gentle suggestions, not obligations. Skipping a day never removes progress.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }.navigationTitle("Quests")
        }
    }
}