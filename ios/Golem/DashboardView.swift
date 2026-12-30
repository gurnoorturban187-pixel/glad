import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("GOLEM").font(.caption.bold()).tracking(3).foregroundStyle(.mint)
                Text("Build your rhythm.").font(.largeTitle.bold())
                Text("Small, consistent steps beat all-or-nothing days.").foregroundStyle(.secondary)
                HStack {
                    metric("Focus minutes", "\(appState.completedFocusMinutes)")
                    metric("Reps logged", "\(appState.totalReps)")
                }
                Spacer()
                Text("Rest days count too.").font(.footnote).foregroundStyle(.secondary)
            }.padding().navigationTitle("Today")
        }
    }
    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading) { Text(value).font(.title.bold()); Text(title).font(.caption).foregroundStyle(.secondary) }
            .frame(maxWidth: .infinity, alignment: .leading).padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
    }
}
