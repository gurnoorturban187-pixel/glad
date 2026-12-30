import SwiftUI

struct FocusView: View {
    @EnvironmentObject private var appState: AppState
    @State private var minutes = 25
    @State private var secondsLeft = 1500
    @State private var isRunning = false
    @State private var timer: Timer?
    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Text("FOCUS SPACE").font(.caption.bold()).tracking(2).foregroundStyle(.mint)
                Text(String(format: "%02d:%02d", secondsLeft / 60, secondsLeft % 60)).font(.system(size: 52, weight: .bold, design: .rounded)).monospacedDigit()
                Stepper("Session: \(minutes) min", value: $minutes, in: 5...90, step: 5).disabled(isRunning)
                Button(isRunning ? "Pause" : "Start / Resume") { isRunning ? pause() : start() }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                Button("End session", role: .destructive) { pause(); secondsLeft = minutes * 60 }.disabled(!isRunning)
                Text("Optional by design. You can stop whenever you need to.").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
            }.padding().navigationTitle("Focus").onDisappear { pause() }
        }
    }
    private func start() {
        if secondsLeft == 1500 { secondsLeft = minutes * 60 }
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if secondsLeft > 0 { secondsLeft -= 1 }
            if secondsLeft == 0 { appState.completedFocusMinutes += minutes; pause() }
        }
    }
    private func pause() { timer?.invalidate(); timer = nil; isRunning = false }
}
