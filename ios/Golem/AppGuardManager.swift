import Foundation
import FamilyControls
import ManagedSettings
import Combine

/// User-selected, temporary app shielding. Requires Apple's Family Controls entitlement.
@MainActor
final class AppGuardManager: ObservableObject {
    @Published var selection = FamilyActivitySelection()
    @Published private(set) var isAuthorized = false
    @Published private(set) var isActive = false
    @Published private(set) var remainingSeconds = 0
    @Published var status = "Choose apps you want to pause during a focus session."

    private let store = ManagedSettingsStore()
    private var timer: Timer?
    var selectedAppCount: Int { selection.applicationTokens.count }

    init() {
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
            status = isAuthorized ? "Permission granted. You control when shielding starts and stops." : "Screen Time permission was not granted."
        } catch {
            status = "Screen Time permission unavailable: \(error.localizedDescription)"
        }
    }

    func start(minutes: Int) {
        guard isAuthorized else { status = "Grant Screen Time permission first."; return }
        guard !selection.applicationTokens.isEmpty else { status = "Choose at least one app first."; return }
        stop()
        store.shield.applications = selection.applicationTokens
        remainingSeconds = max(1, minutes) * 60
        isActive = true
        status = "App Guard is active. You can stop it any time."
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.remainingSeconds -= 1
                if self.remainingSeconds <= 0 { self.stop() }
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        store.clearAllSettings()
        isActive = false
        remainingSeconds = 0
        status = "App Guard is off. Your apps are available."
    }

    deinit { timer?.invalidate() }
}