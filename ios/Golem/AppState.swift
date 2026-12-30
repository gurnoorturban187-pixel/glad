import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var completedFocusMinutes: Int { didSet { save() } }
    @Published var totalReps: Int { didSet { save() } }
    @Published var completedQuests: Set<String> { didSet { save() } }
    @Published var displayName: String { didSet { save() } }

    private let defaults = UserDefaults.standard

    init() {
        completedFocusMinutes = defaults.integer(forKey: "golem.focusMinutes")
        totalReps = defaults.integer(forKey: "golem.totalReps")
        completedQuests = Set(defaults.stringArray(forKey: "golem.completedQuests") ?? [])
        displayName = defaults.string(forKey: "golem.displayName") ?? "Player"
    }

    func addReps(_ reps: Int) { totalReps += max(0, reps) }
    func completeQuest(_ id: String) { completedQuests.insert(id) }

    private func save() {
        defaults.set(completedFocusMinutes, forKey: "golem.focusMinutes")
        defaults.set(totalReps, forKey: "golem.totalReps")
        defaults.set(Array(completedQuests), forKey: "golem.completedQuests")
        defaults.set(displayName, forKey: "golem.displayName")
    }
}