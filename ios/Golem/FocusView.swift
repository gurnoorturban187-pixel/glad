import SwiftUI

struct FocusView: View {
    @EnvironmentObject private var appState: AppState
    @State private var minutes = 25
    @State private var secondsLeft = 25 * 60
    @State private var isRunning = false
    @State private var timer: Timer?

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Text("FOCUS SPACE").font(.caption.bold()).tracking(2).foregroundStyle(.mint)
                Text(String(format: "%02d:%02d", secondsLeft / 60, secondsLeft % 60))
                    .font(.system(size: 52, weight: .bold, design: .rounded)).monospacedDigit()
                Stepper("Session: \(minutes) min", value: $minutes, in: 5...90, step: 5)
                    .disabled(isRunning)
                Button(isRunning ? "Pause" : "Start / Resume") {
                    isRunning ? pause() : start()
                }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                Button("End session", role: .destructive) { endSession() }.disabled(!isRunning && secondsLeft == minutes * 60)
                VStack(spacing: 4) {
                    Text("Time Vault").font(.headline)
                    Text("\(appState.completedFocusMinutes) minutes completed in total")
                        .font(.caption).foregroundStyle(.secondary)
                }.padding().frame(maxWidth: .infinity).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                Text("Optional by design. You can pause or stop whenever you need to.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
            }.padding().navigationTitle("Focus")
            .onChange(of: minutes) { _, newValue in if !isRunning { secondsLeft = newValue * 60 } }
            .onDisappear { pause() }
        }
    }

    private func start() {
        if secondsLeft <= 0 { secondsLeft = minutes * 60 }
        if !isRunning {
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if secondsLeft > 0 { secondsLeft -= 1 }
                if secondsLeft == 0 { completeSession() }
            }
        }
    }

    private func completeSession() {
        pause()
        appState.completedFocusMinutes += minutes
        if minutes >= 10 { appState.completeQuest("focus10") }
        secondsLeft = minutes * 60
    }

    private func endSession() {
        pause()
        secondsLeft = minutes * 60
    }

    private func pause() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }
}