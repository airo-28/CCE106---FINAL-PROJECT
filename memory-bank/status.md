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
- **Polish Phase 0–2**: Brand palette & tokens (`theme.dart`), shared widgets (`features/shared/`), offline `PlusJakartaSans`, `WashNowLogo` + Android adaptive icons + `"WashNow"` label.
- **Polish Phase 3 (Customer Screens 1–12)**: Added `BookingStepHeader` and subtle 220ms fade/slide route transitions (`routes.dart`); rebuilt Login, Register, Home, Select Service, Pickup & Delivery, Checkout & Payment, Order Confirmation, Order Tracking (with aqua progress bar), Order History (active/past/empty/error states), and Profile using shared design-system widgets, loading skeletons, and `EmptyState`. Verified `flutter analyze` (0 issues) and `flutter test` (20/20 passed).

## Remaining (Polish Round on `polish-v2`)
- **Phase 4**: Admin screens 13–20 polish
- **Phase 5**: Efficiency, correctness, lifecycle/rebuild/validation/PSGC/PDF audit + unit tests
- **Phase 6**: Remove demo mode (`lib/demo/`, `DEMO_MENU`) & update docs
- **Phase 7**: Final verification & screenshot retake checklist

## Known Issues
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` noting `minSdk 23`
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
