# Golem — iOS starter

A SwiftUI starter for a healthy focus-and-movement companion.

## Current implementation
- SwiftUI app shell with Today, Focus, and Movement tabs.
- Optional focus timer with pause and stop controls.
- Manual rep logging.
- Vision body-pose rep estimation foundation for squats and push-ups.
- AVFoundation camera-to-Vision bridge and a live squat-estimate screen.

## Xcode setup
1. Create an iOS App project named **Golem** in Xcode (SwiftUI interface, Swift language).
2. Add all Swift files from `ios/Golem/` to the app target.
3. Set the deployment target to iOS 17 or later.
4. Add this key to the app target's Info tab / Info.plist:
   - `Privacy - Camera Usage Description` (`NSCameraUsageDescription`): "Camera is used locally to estimate exercise repetitions."
5. Run on a physical iPhone; camera capture is not available in the iOS Simulator in the same way as on-device use.

## Important limitations
- The repository currently contains source files, not a generated `.xcodeproj`; create the Xcode project using the steps above.
- Pose thresholds and camera orientation need validation across devices, lighting, camera placement, and body positions. Counts are estimates, not coaching or medical guidance.
- The current Movement screen links to a squat counter. Push-up counting exists in the engine but is not yet exposed in the UI.
- FamilyControls / Screen Time, server-backed accounts and duels, subscriptions, notifications, and production data persistence are not implemented yet.
- Build and test on a real device before treating this as a working app.

## Privacy and safety
Pose processing is performed on-device by Vision in this starter; no image upload or cloud processing is implemented. Camera access is optional. Movement is optional too: no punishment, forced exercise, or streak penalties. Keep a clear space, use comfortable movement, and stop if anything feels wrong.

Do not commit signing credentials, API keys, personal information, or service secrets.
