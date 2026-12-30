import SwiftUI

private struct GolemQuest: Identifiable {
    let id: String
    let title: String
    let detail: String
}

struct QuestView: View {
    @EnvironmentObject private var appState: AppState
    private let quests = [
        GolemQuest(id: "focus10", title: "A little focus", detail: "Complete a 10-minute focus session."),
        GolemQuest(id: "move5", title: "Move if you feel like it", detail: "Log any comfortable movement set."),
        GolemQuest(id: "reflect", title: "Check in", detail: "Take a moment to notice how your day is going.")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Gentle quests") {
                    ForEach(quests) { quest in
                        HStack(spacing: 12) {
                            Image(systemName: appState.completedQuests.contains(quest.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(appState.completedQuests.contains(quest.id) ? .mint : .secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(quest.title).font(.headline)
                                Text(quest.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !appState.completedQuests.contains(quest.id) {
                                Button("Done") { appState.completeQuest(quest.id) }.buttonStyle(.bordered)
                            }
                        }.padding(.vertical, 5)
                    }
                }
                Section {
                    Text("Quests are suggestions, not obligations. Skipping a day never removes progress.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }.navigationTitle("Quests")
        }
    }
}