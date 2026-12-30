import SwiftUI

struct DuelView: View {
    @State private var challengeStarted = false
    @State private var playerScore = 0
    @State private var botScore = 0
    @State private var finished = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Image(systemName: "bolt.horizontal.circle").font(.system(size: 48)).foregroundStyle(.mint)
                Text("Friendly challenge").font(.title2.bold())
                Text("A light, simulated challenge. No live matchmaking or leaderboards yet.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                HStack { scoreCard("You", playerScore); scoreCard("Practice bot", botScore) }
                if !challengeStarted {
                    Button("Start a 3-round challenge") {
                        challengeStarted = true; playerScore = 0; botScore = 0; finished = false
                    }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                } else if !finished {
                    Text("Round \(playerScore + botScore + 1) of 3").font(.headline)
                    HStack {
                        Button("I completed a round") { playerScore += 1; checkFinished() }
                            .buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                        Button("Bot round") { botScore += 1; checkFinished() }.buttonStyle(.bordered)
                    }
                } else {
                    Text("Challenge complete — nice work showing up.").font(.headline)
                    Button("Play again") { challengeStarted = false }.buttonStyle(.bordered)
                }
                Text("Keep it comfortable. You can stop or skip whenever you want.")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
            }.padding().navigationTitle("Duels")
        }
    }

    private func scoreCard(_ title: String, _ score: Int) -> some View {
        VStack { Text("\(score)").font(.largeTitle.bold()); Text(title).font(.caption).foregroundStyle(.secondary) }
            .frame(maxWidth: .infinity).padding().background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
    }
    private func checkFinished() { if playerScore + botScore >= 3 { finished = true } }
}