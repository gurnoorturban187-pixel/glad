import SwiftUI
import FamilyControls

struct AppGuardView: View {
    @StateObject private var guardManager = AppGuardManager()
    @State private var showingPicker = false
    @State private var minutes = 25

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "shield.lefthalf.filled").font(.system(size: 48)).foregroundStyle(.mint)
            Text("Your focus, your choice").font(.title2.bold())
            Text(guardManager.status).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button("Allow Screen Time access") { Task { await guardManager.requestAuthorization() } }
                .buttonStyle(.bordered)
            Button("Choose apps") { showingPicker = true }
                .buttonStyle(.bordered).disabled(!guardManager.isAuthorized)
            Text("\(guardManager.selectedAppCount) apps selected").font(.caption).foregroundStyle(.secondary)
            Stepper("Guard duration: \(minutes) min", value: $minutes, in: 5...120, step: 5)
                .disabled(guardManager.isActive)
            if guardManager.isActive {
                Text(String(format: "%02d:%02d", guardManager.remainingSeconds / 60, guardManager.remainingSeconds % 60))
                    .font(.system(size: 42, weight: .bold, design: .rounded)).monospacedDigit()
                Button("Stop App Guard now", role: .destructive) { guardManager.stop() }.buttonStyle(.borderedProminent)
            } else {
                Button("Start App Guard") { guardManager.start(minutes: minutes) }
                    .buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                    .disabled(!guardManager.isAuthorized || guardManager.selectedAppCount == 0)
            }
            Text("Optional and temporary. You can stop it at any time. No exercise or other task is required to unlock apps.")
                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
        }
        .padding().navigationTitle("App Guard")
        .familyActivityPicker(isPresented: $showingPicker, selection: $guardManager.selection)
        .onDisappear { guardManager.stop() }
    }
}