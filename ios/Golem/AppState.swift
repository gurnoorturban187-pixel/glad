import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var completedFocusMinutes = 0
    @Published var totalReps = 0
    func addReps(_ reps: Int) { totalReps += max(0, reps) }
}
