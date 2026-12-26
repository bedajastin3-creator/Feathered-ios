# Finalizing Xcode Project & iOS Assets on macOS

Because this migration was authored inside a Linux container without Xcode or `flutter`, the binary Xcode project (`Runner.xcodeproj`, `Runner.xcworkspace`, `Main.storyboard`, `LaunchScreen.storyboard`, and `Assets.xcassets`) should be generated once on macOS (the provided GitHub Actions workflow `.github/workflows/flutter-ios.yml` automates this step when `Runner.xcodeproj` is missing).

## Local macOS Setup

1. Back up the pre-configured Feathered iOS files in this folder:
   - `ios/Runner/Info.plist`
   - `ios/Runner/AppDelegate.swift`
   - `ios/Runner/Runner.entitlements`
   - `ios/Podfile`
   - `ios/Flutter/Debug.xcconfig`
   - `ios/Flutter/Release.xcconfig`

2. Generate the missing Xcode wrapper files from the `feathered_flutter/` root:
   ```bash
   flutter create --platforms=ios --org co.feathered.ap --project-name feathered_social .
   ```
   > Verify the bundle identifier in Xcode (`Runner` target → General → Identity → Bundle Identifier) is **`co.feathered.ap.dglnyy`**.

3. Restore the backed-up Feathered files listed in Step 1 (so you keep the exact permissions, background modes, entitlements, and Podfile flags).

4. Add Firebase iOS config (FCM push notifications ONLY — do NOT add Firebase Auth/Firestore/Storage):
   - Download `GoogleService-Info.plist` from Firebase Console for project `featheredsocial` (iOS bundle ID `co.feathered.ap.dglnyy`).
   - Drag it into Xcode under `Runner/Runner/` with **Copy items if needed** checked.

5. Populate `AppIcon.appiconset` using `assets/images/app_icon.png` (1024×1024 PNG with alpha removed for App Store compliance) or add `flutter_launcher_icons`.

6. Enable Capabilities in Xcode (`Runner` target → Signing & Capabilities):
   - **Push Notifications**
   - **Background Modes**: `Audio, AirPlay, and Picture in Picture`, `Background fetch`, `Remote notifications`
   - Attach `ios/Runner/Runner.entitlements` under Build Settings → Code Signing Entitlements.

7. Install CocoaPods and verify:
   ```bash
   flutter pub get
   cd ios && pod install --repo-update && cd ..
   flutter analyze
   flutter build ios --simulator --no-codesign
   ```
