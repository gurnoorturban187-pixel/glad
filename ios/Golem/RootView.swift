import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DashboardView().tabItem { Label("Today", systemImage: "square.grid.2x2.fill") }
            FocusView().tabItem { Label("Focus", systemImage: "timer") }
            WorkoutView().tabItem { Label("Move", systemImage: "figure.strengthtraining.traditional") }
            NavigationStack {
                List {
                    NavigationLink("App Guard", destination: AppGuardView())
                    NavigationLink("Quests", destination: QuestView())
                    NavigationLink("Friendly duels", destination: DuelView())
                    NavigationLink("Profile", destination: ProfileView())
                }.navigationTitle("More")
            }.tabItem { Label("More", systemImage: "ellipsis.circle") }
        }.tint(.mint)
    }
}