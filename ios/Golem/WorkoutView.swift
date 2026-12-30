import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject private var appState: AppState
    @State private var reps = 5

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 52)).foregroundStyle(.mint)
                Text("Move at your own pace").font(.title2.bold())
                Text("Log a comfortable set, or skip today. No streak penalties.")
                    .foregroundStyle(.secondary).multilineTextAlignment(.center)
                Stepper("Reps: \(reps)", value: $reps, in: 1...100)
                Button("Log set") {
                    appState.addReps(reps)
                    appState.completeQuest("move5")
                }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                Text("Total logged: \(appState.totalReps)")
                NavigationLink { PoseWorkoutView(exercise: .squat) } label: {
                    Label("Live squat rep estimate", systemImage: "camera")
                }.buttonStyle(.bordered)
                NavigationLink { PoseWorkoutView(exercise: .pushUp) } label: {
                    Label("Live push-up rep estimate", systemImage: "camera")
                }.buttonStyle(.bordered)
                Spacer()
            }.padding().navigationTitle("Movement")
        }
    }
}