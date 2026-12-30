import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Display name", text: $appState.displayName).textInputAutocapitalization(.words)
                }
                Section("Your progress") {
                    LabeledContent("Focus minutes", value: "\(appState.completedFocusMinutes)")
                    LabeledContent("Movement reps logged", value: "\(appState.totalReps)")
                    LabeledContent("Quests completed", value: "\(appState.completedQuests.count)")
                }
                Section("About Golem") {
                    Text("A private, local-first focus and movement companion. Progress is stored on this device.")
                    Text("No public profile, online matchmaking, or cloud account is connected in this starter.")
                }
            }.navigationTitle("Profile")
        }
    }
}