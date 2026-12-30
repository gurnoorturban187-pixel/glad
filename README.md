# Golem — iOS focus & movement starter

Golem is a SwiftUI starter for a healthy focus-and-movement companion. It is local-first and intentionally avoids punishment mechanics.

## Included
- Today dashboard with locally persisted focus and movement totals.
- Focus timer with pause and stop controls.
- Manual rep logging and Vision-based squat / push-up rep estimation using the camera.
- App Guard using Apple's FamilyControls and ManagedSettings APIs, with an explicit app picker, timed shielding, and a visible stop control.
- Optional quest checklist, a local simulated 3-round practice challenge, and an editable local profile.
- No account, cloud backend, public leaderboard, or live matchmaking is configured.

## Xcode setup
1. In Xcode, create an iOS App project named **Golem** using SwiftUI and Swift.
2. Add every Swift file from `ios/Golem/` to the app target.
3. Set the deployment target to iOS 17 or later.
4. Add `NSCameraUsageDescription`: "Camera is used locally to estimate exercise repetitions."
5. For App Guard, add the **Family Controls** capability / entitlement to the app target. Apple must approve the entitlement for the signed app. Without it, App Guard cannot be used.
6. Build and test on a physical iPhone. Camera and Screen Time flows need on-device testing.

## Important implementation notes
- This repository contains source files, not a generated `.xcodeproj`. Xcode project creation and signing are still required.
- App Guard requires the Family Controls entitlement and the user's individual authorization. It only shields apps the user selects, starts for a temporary duration, and exposes a stop action. The view clears its shields when it disappears. Do not use this as a parental-control bypass or conceal its operation.
- Apple's Screen Time APIs may behave differently across OS versions and entitlement configurations. Test authorization, app selection, expiry, app switching, and force-quit/relaunch behavior. For reliable scheduled expiry even if the process is suspended, add and test a DeviceActivity monitor extension; this starter's in-process timer is not sufficient for that production guarantee.
- Vision rep estimates are approximate. Validate camera orientation, pose thresholds, lighting, and device placement. They are not coaching or medical guidance.
- Focus and progress persistence use UserDefaults on this device. No iCloud sync or server backup exists.
- Duels are a local UI simulation, not real multiplayer. Quests are manually checked off and do not yet infer completion from other screens.
- ActivityKit, push notifications, StoreKit subscriptions, Supabase, remote profiles, and live matchmaking are not wired up.

## Privacy and safety
Camera access is optional and pose processing is performed on-device in this starter; no image upload is implemented. Progress and display name are stored locally. App Guard is optional and user-controlled. Movement is optional too: no punishment, forced exercise, unlock requirement, or streak penalties. Keep a clear space, use comfortable movement, and stop if anything feels wrong.

Never commit signing credentials, API keys, personal information, or service secrets.
