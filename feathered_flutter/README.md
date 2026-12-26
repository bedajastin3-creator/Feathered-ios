# Feathered (Flutter – iOS & Android)

Faithful Flutter migration of the native Kotlin Android **FEATHERED** social networking app (`co.feathered.ap.dglnyy`), preserving the exact visual design system, dark/light themes, `Inter` typography, 3D reaction dock, and Cloudflare backend (`https://featheredsocial.site`).

The original Kotlin Android project at the workspace root is untouched.

## Project Structure

- `lib/core/` — API config, HTTP client (ETag/304 + `Authorization` + `x-user-id`), secure session manager, exact Feathered theme/colors/typography, utilities
- `lib/models/` — Strongly typed models for users, posts, stories, comments, messages, calls, notifications, groups, marketplace, events, ads, analytics, and music
- `lib/services/` — 17 services matching the exact Kotlin Cloudflare API contract (plus FCM-only push registration via `POST /api/devices`)
- `lib/state/` — `AppController` and `AudioPlayerController`
- `lib/widgets/` — `FeatheredTopBar`, `FeatheredBottomNav`, `MenuOverlay` ("Your Space"), `FacebookReactionDock`, `PostCard`, `CommentsSheet`, `CreatePostModal`, `GlobalAudioPlayer`, `FeatheredAvatar`/`VerifiedBadge`, splash & empty states
- `lib/screens/` — All Feathered screens (Auth, Feed, Reels, Messages, Chat, Call, Notifications, Profile, Stories, MarketPoint, Groups, Events, F-Music, Ads Manager, Analytics, Search, Hashtags, Saved, Discover, Birthdays, Memories, Settings, Help, Terms)
- `assets/` — Copied `Inter` `.ttf` fonts, app icon & splash logo, 3D reaction GIFs/PNGs
- `ios/` — `Info.plist`, `AppDelegate.swift`, `Runner.entitlements`, `Podfile`, xcconfigs, `ExportOptions.plist.example` (see `ios/README_IOS_ASSETS.md`)
- `android/` — Flutter Android Gradle wrapper & manifest preserving `co.feathered.ap.dglnyy`
- `.github/workflows/` — `flutter-ios.yml` (macOS + signed IPA + TestFlight) and `flutter-android.yml` (APK + AAB)

## Documentation

- [`API_INVENTORY.md`](./API_INVENTORY.md) — Complete Cloudflare backend endpoint inventory
- [`MIGRATION_REPORT.md`](./MIGRATION_REPORT.md) — Deliverables checklist, migrated features, follow-up items, Firebase iOS FCM-only setup, signed IPA & TestFlight guides

## Quick Start (macOS with Flutter & Xcode)

```bash
cd feathered_flutter
# One-time: see ios/README_IOS_ASSETS.md to generate Runner.xcodeproj / Assets.xcassets
flutter pub get
cd ios && pod install --repo-update && cd ..
flutter analyze
flutter run
```

> Note: This project was generated inside a Linux Android-only environment without `flutter`, `dart`, or Xcode installed. Run `flutter analyze` and builds on macOS or via `.github/workflows/flutter-ios.yml` / `flutter-android.yml`.
