# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin management console. Mock mode (`AppConfig.useMockData = true`) remains enabled by default for offline runs and paper screenshots.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` and `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based mock and Firebase implementations
- **Fonts & Assets**: Offline-bundled `PlusJakartaSans` (`assets/fonts/`), `assets/branding/logo.png`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`, dev `flutter_launcher_icons`
- **Backend (Prepared)**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firestore.rules` (disabled while `useMockData = true`)

## Done
- **Original Phases 0–5**: Core scaffold, models, `BusinessRules`, mock + Firebase repositories, all 20 screens, unit/widget tests, docs.
- **Polish Phase 0–1 (Design System)**: Brand palette extracted from `logo.png`, offline `PlusJakartaSans` bundled, `lib/core/theme.dart` rebuilt, shared UI widgets in `lib/features/shared/`.
- **Polish Phase 2 (Logo & Branding)**: Added `WashNowLogo` (`lib/features/shared/washnow_logo.dart`) with graceful missing-asset fallback; wired `assets/branding/logo.png` onto Loading, Login, Register header, Customer Home header, and Admin Drawer/Rail headers; generated Android adaptive launcher icons via `flutter_launcher_icons`; set Android app display name to `WashNow`. Verified `flutter analyze` (0 issues) and `flutter test` (20/20 passed).

## Remaining (Polish Round on `polish-v2`)
- **Phase 3**: Customer screens 1–12 polish
- **Phase 4**: Admin screens 13–20 polish
- **Phase 5**: Efficiency, correctness, lifecycle/rebuild/validation/PSGC/PDF audit + unit tests
- **Phase 6**: Remove demo mode (`lib/demo/`, `DEMO_MENU`) & update docs
- **Phase 7**: Final verification & screenshot retake checklist

## Known Issues
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` noting `minSdk 23`
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
