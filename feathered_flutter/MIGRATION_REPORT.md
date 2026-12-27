# FEATHERED – Kotlin Android to Flutter (iOS) Migration Report

> **Important Environment Disclosure:** This migration was authored inside a Linux Android-only build container that does **not** have `flutter`, `dart`, `pod`, or Xcode installed. Accordingly, `flutter analyze`, `flutter test`, `pod install`, `flutter build ios`, and `flutter build apk` have **not** been executed here. Run the included GitHub Actions workflows (`.github/workflows/flutter-ios.yml` / `flutter-android.yml`) or a local macOS Flutter/Xcode setup to perform the first compile and static analysis pass.

> **Original Kotlin Project Status:** Completely **unmodified** (`/app/`, `/build.gradle.kts`, `/settings.gradle.kts`, `/metadata.json`, `/debug.keystore`, and root `/.github/workflows/android-build.yml` were never edited).

---

## Deliverables Checklist

| # | Deliverable | Location | Status |
| --- | --- | --- | --- |
| 1 | Complete modular Flutter source code | `feathered_flutter/lib/` | ✅ Created |
| 2 | iOS project configuration | `feathered_flutter/ios/` (`Info.plist`, `AppDelegate.swift`, `Runner.entitlements`, `Podfile`, `Debug/Release.xcconfig`, `ExportOptions.plist.example`) | ✅ Created (bootstrap `Runner.xcodeproj`/`Assets.xcassets` once on macOS — automated in CI) |
| 3 | Android Flutter project configuration | `feathered_flutter/android/` | ✅ Created |
| 4 | API integration inventory | `feathered_flutter/API_INVENTORY.md` | ✅ Created |
| 5 | Migrated Kotlin features list | Section 1 below | ✅ Documented |
| 6 | Features needing follow-up / native wiring | Section 2 below | ✅ Documented |
| 7 | Required Flutter dependencies | `feathered_flutter/pubspec.yaml` | ✅ Created |
| 8 | Required iOS permissions | Section 3 below + `ios/Runner/Info.plist` | ✅ Configured |
| 9 | Firebase iOS configuration guide (FCM only) | Section 4 below | ✅ Documented |
| 10 | GitHub Actions workflow — Android | `feathered_flutter/.github/workflows/flutter-android.yml` | ✅ Created |
| 11 | GitHub Actions workflow — iOS | `feathered_flutter/.github/workflows/flutter-ios.yml` | ✅ Created |
| 12 | Signed IPA generation guide | Section 5 below | ✅ Documented |
| 13 | TestFlight upload guide | Section 6 below | ✅ Documented |

---

## 1. Existing Kotlin Features Migrated

- **Brand & Visual Design Parity**
  - Exact dark-navy and light color palettes via `FeatheredColors` `ThemeExtension` (`lib/core/theme/feathered_colors.dart`).
  - Exact bundled **`Inter`** typography weights (400, 500, 600, 700) loaded locally from `assets/fonts/`.
  - `FeatheredTopBar` (56dp gradient header, wordmark, MarketPoint / Search / Notifications buttons with `#E41E3F` badges, avatar or Log In pill).
  - `FeatheredBottomNav` (68dp bar, Home, MarketPoint, floating 56dp blue gradient POST button with clockwise loading ring, Message, Menu).
  - Deep navy **"Your Space" (`MenuOverlay`)** with hero profile card, completion percentage, 2-column grids, compact account rows, and logout action.
  - 12-point scalloped `VerifiedBadge` ported from `ic_verified_badge.xml`.
  - **3D animated `FacebookReactionDock`** using copied GIF/PNG reaction assets (`assets/reactions/`).
  - `FeatheredSplashScreen` using copied `ic_feathered_splash_logo.png`.
- **Backend & Storage Parity (Zero Backend Changes)**
  - Exact Cloudflare endpoints (`https://featheredsocial.site`) and media CDN (`https://media.featheredsocial.site`) preserved across all 17 service files.
  - Headers preserved: `Accept`, `Content-Type`, `x-user-id`, `Authorization: Bearer <token>`.
  - Conditional caching (`ETag` / `If-Modified-Since` / `304`) and `429 Retry-After` handling.
  - Secure session persistence (`FlutterSecureStorage` on iOS Keychain + `SharedPreferences` preserving legacy key names).
  - Media upload pipeline preserving 3-variant image bundles (`thumb` 320px/72%, `feed` 1080px/82%, `orig` 1600px/86%), avatars, covers, and 720p videos.
  - Contract nuances preserved: `PUT /api/group-posts?post_id=` resends all 12 job fields; `PATCH /api/products?id=` drops `id`/`media_url`/`media_urls`; `POST /api/posts` omits `video_url`/`thumb` on image posts.
- **Core Screens & Flows (`lib/screens/`)**
  - Authentication (`AuthScreen`: Login, Signup, Forgot Password, Reset Password).
  - Home Feed (`FeedScreen`: composer, stories tray, pull-to-refresh, upload progress banner, sponsored feed ads, polymorphic `PostCard`, animated & reality backgrounds, `CommentsSheet`, `CreatePostModal`).
  - Reels / Video Feed (`ReelsScreen`).
  - Messaging (`MessagesScreen`, `ChatWindowScreen` with edit/delete/read receipts, 45s presence heartbeat, 8s incoming call polling, `CallScreen` with Cloudflare signaling UI).
  - Notifications (`NotificationsScreen` with mark-read, mark-all-read, delete).
  - Profiles (`ProfileScreen` with cover/avatar, verified badge, follow/unfollow, user posts).
  - Stories (`StoryFeedScreen` with viewer/reactions/comments/replies).
  - MarketPoint (`MarketplaceScreen` + OpenStreetMap Nominatim location lookup).
  - Groups (`GroupsScreen`), Events (`EventsScreen`), F-Music (`MusicSystemScreen` + `GlobalAudioPlayer` via `just_audio`), Ads Manager (`AdsManagerScreen`), Analytics Dashboard (`AnalyticsDashboardScreen` via `fl_chart`).
  - Search (`SearchScreen`), Hashtags (`HashtagScreen`), and Utility screens (`SavedPostsScreen`, `DiscoverPeopleScreen`, `BirthdaysScreen`, `MemoriesScreen`, `SettingsScreen`, `HelpSupportScreen`, `TermsOfServiceScreen`).
- **Push Notifications (FCM Only)**
  - `FcmService` requests OS permissions, fetches FCM token, and registers via `POST https://featheredsocial.site/api/devices` with `stable_device_id`.

---

## 2. Features Requiring Follow-Up / Native Wiring

1. **Live WebRTC Media Tracks (`CallScreen`)**: Cloudflare signaling (`create`, `signal`, `poll`, `incoming`) and call UI controls are wired, but live peer-to-peer audio/video tracks require adding `flutter_webrtc` plus STUN/TURN configuration and testing on physical iOS hardware (CallKit optional for background VoIP ringing).
2. **Rich Creation/Edit Modals**: Full multi-field parity forms for `EditPostModal`, `CreateEventModal`, `CreateStoryModal`, `CreateProductModal`, `CreateGroupModal`, `UploadSongModal`, and rich chat voice-note/file attachment UI should be expanded on top of the existing API services (all backend service methods are already implemented).
3. **Xcode Binary Wrapper & App Icon Set**: `Runner.xcodeproj`, `Runner.xcworkspace`, storyboards, and `Assets.xcassets/AppIcon.appiconset` (1024×1024 RGB PNG without alpha) must be generated once on macOS (automated inside `.github/workflows/flutter-ios.yml`).
4. **Native iOS Pod Compilation & First `flutter analyze`**: Packages with native iOS bindings (`flutter_image_compress`, `video_compress`, `just_audio`, `record`, `firebase_messaging`, `flutter_local_notifications`, `flutter_secure_storage`) must be resolved via `pod install` and verified on macOS/Xcode.
5. **Minor Dart Import / Type Review**: Because `dart`/`flutter` are not installed in this container, check `flutter analyze` output on the first CI run for any version-specific API changes across `fl_chart`, `just_audio`, `record`, or `flutter_local_notifications`.
6. **Android Release Signing**: `android/app/build.gradle` defaults `release` signing to `debug` so CI builds succeed out of the box; configure a proper upload keystore via `key.properties` or CI secrets before Play Store submission.

---

## 3. Required iOS Permissions (`ios/Runner/Info.plist`)

| Key | Purpose |
| --- | --- |
| `NSCameraUsageDescription` | Capture photos/videos for posts, stories, profile pictures, and video calls. |
| `NSPhotoLibraryUsageDescription` | Select photos/videos for posts, stories, chat messages, and MarketPoint listings. |
| `NSPhotoLibraryAddUsageDescription` | Save downloaded photos/videos to the Photos library. |
| `NSMicrophoneUsageDescription` | Record video audio, chat voice notes, and voice/video calls. |
| `UIBackgroundModes` | `audio` (F-Music background playback), `fetch`, `remote-notification` (FCM). |
| `aps-environment` (`Runner.entitlements`) | APNs push notification entitlement (development/production). |
| `ITSAppUsesNonExemptEncryption` | `false` (uses standard OS HTTPS/TLS only). |

---

## 4. Firebase iOS Configuration (FCM Push Notifications ONLY)

> Firebase is used **strictly** for push notification delivery (`firebase_core` + `firebase_messaging`). Authentication, database, and media storage remain on **Cloudflare**.

1. Open the [Firebase Console](https://console.firebase.google.com/) and select project **`featheredsocial`** (project number `1852910597`).
2. Go to **Project Settings → Your apps → Add app → iOS**.
3. Enter the exact bundle ID: **`co.feathered.ap.dglnyy`** (App nickname: `Feathered iOS`).
4. Download **`GoogleService-Info.plist`**:
   - **Local macOS**: Drag it into Xcode under `Runner/Runner/` with *Copy items if needed* enabled.
   - **GitHub Actions CI**: Base64-encode it (`base64 -i GoogleService-Info.plist | pbcopy`) and save it as repository secret **`GOOGLE_SERVICE_INFO_PLIST_BASE64`**.
5. Upload your **APNs Authentication Key (`.p8`)**:
   - In [Apple Developer Portal](https://developer.apple.com/account/resources/authkeys/list), create a key with **Apple Push Notifications service (APNs)** enabled.
   - Download the `.p8` file and note the **Key ID** and **Team ID**.
   - In Firebase Console → **Project Settings → Cloud Messaging → Apple app configuration**, upload the `.p8` key with your Key ID and Team ID.
6. Confirm **Push Notifications** and **Remote notifications** background mode are enabled under Xcode → *Signing & Capabilities*.

---

## 5. Generating a Signed IPA

### Option A — Local macOS / Xcode
1. Ensure you have an active Apple Developer Program membership and an App Store Distribution certificate + provisioning profile for `co.feathered.ap.dglnyy`.
2. Copy `ios/ExportOptions.plist.example` to `ios/ExportOptions.plist` and fill in your `teamID` and `provisioningProfiles` name (do **not** commit `ios/ExportOptions.plist`).
3. Run:
   ```bash
   flutter pub get
   cd ios && pod install --repo-update && cd ..
   flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
   ```
4. The signed IPA is generated at `build/ios/ipa/Feathered.ipa`.

### Option B — GitHub Actions CI (`flutter-ios.yml`)
The workflow is already placed at both `.github/workflows/flutter-ios.yml` (runs automatically when this repo is pushed to GitHub) and `feathered_flutter/.github/workflows/flutter-ios.yml` (if you split `feathered_flutter/` into its own repository).

- **Without signing secrets (or on Pull Requests):** automatically builds an arm64 release bundle and uploads **`feathered-ios-unsigned-ipa`** (`Feathered-unsigned.ipa`).
- **With Apple signing secrets configured:** automatically exports a signed `.ipa` and uploads **`feathered-ios-signed-ipa`** (supports `app-store-connect`, `ad-hoc`, or `development` via `workflow_dispatch`).

Add these GitHub Repository Secrets (**Settings → Secrets and variables → Actions**) to enable signed `.ipa` builds:
- `IOS_BUILD_CERTIFICATE_BASE64` — base64-encoded `.p12` Apple Distribution certificate
- `IOS_P12_PASSWORD` — password for the `.p12` file
- `IOS_PROVISIONING_PROFILE_BASE64` — base64-encoded `.mobileprovision` App Store/Ad Hoc profile
- `IOS_PROVISIONING_PROFILE_NAME` — exact profile name string
- `IOS_KEYCHAIN_PASSWORD` — temporary keychain password
- `APPLE_TEAM_ID` — 10-character Apple Team ID
- `GOOGLE_SERVICE_INFO_PLIST_BASE64` — base64-encoded `GoogleService-Info.plist` (optional, FCM push only)

---

## 6. Uploading to TestFlight

### Prerequisites in App Store Connect
1. Open [App Store Connect](https://appstoreconnect.apple.com/) → **Apps → + New App**.
2. Select **iOS**, Name: `Feathered`, Bundle ID: **`co.feathered.ap.dglnyy`**, SKU: `feathered-ios-001`.
3. Every TestFlight upload must increment the build number (`version: 1.0.0+<build>` in `pubspec.yaml`).

### Option A — Automated via GitHub Actions
1. In App Store Connect → **Users and Access → Integrations → App Store Connect API**, generate a key with **App Manager** role.
2. Add three additional GitHub Secrets:
   - `ASC_API_KEY_ID` — Key ID
   - `ASC_API_ISSUER_ID` — Issuer ID
   - `ASC_API_KEY_P8_BASE64` — base64-encoded `AuthKey_<KEY_ID>.p8`
3. Trigger **Feathered Flutter iOS Build (IPA)** with **`export_method = app-store-connect`** and **`upload_testflight = true`**. (Signing activates automatically when the Apple signing secrets are configured.)

### Option B — Manual Upload (Transporter / `xcrun altool`)
- **Transporter app** (macOS App Store): Drag `build/ios/ipa/Feathered.ipa` into Transporter and click **Deliver**.
- **CLI**:
  ```bash
  xcrun altool --upload-app --type ios --file build/ios/ipa/Feathered.ipa \
    --apiKey "$ASC_API_KEY_ID" --apiIssuer "$ASC_API_ISSUER_ID"
  ```
- Wait ~10–30 minutes for Apple processing, then assign testers under **App Store Connect → TestFlight**.
