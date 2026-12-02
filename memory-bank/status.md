# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin management console. Mock mode (`AppConfig.useMockData = true`) remains enabled by default for offline runs and paper screenshots.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` and `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based mock and Firebase implementations
- **Fonts & Assets**: Offline-bundled `PlusJakartaSans` (`assets/fonts/`), `assets/branding/logo.png`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`
- **Backend (Prepared)**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firestore.rules` (disabled while `useMockData = true`)

## Done
- **Original Phases 0–5**: Core scaffold, models, `BusinessRules`, mock + Firebase repositories, all 20 screens, unit/widget tests, docs.
- **Polish Phase 0 (Audit & Direction)**: Audited all 20 screens; extracted brand palette (`#07254E` navy, `#0D63C5` cobalt, `#2FB7E8` aqua) from `assets/branding/logo.png` and locked design direction.
- **Polish Phase 1 (Design System)**: Bundled `PlusJakartaSans` (400/500/600) in `assets/fonts/`, rebuilt `lib/core/theme.dart` (`AppColors`, `AppSpacing`, `AppRadius`, `AppTextStyles`, `WashNowTheme.lightTheme`), and built reusable widgets in `lib/features/shared/` (`AppCard`, `StatusChip`, `PrimaryButton`, `SecondaryButton`, `SectionHeader`, `EmptyState`, `LoadingSkeleton`, `SkeletonCardList`, `LaundryTicketDivider`, plus updated `MockGCashSheet`). Verified `flutter analyze` (0 issues) and `flutter test` (19/19 passed).

## Remaining (Polish Round on `polish-v2`)
- **Phase 2**: Logo & branding (`logo.png` integration + `flutter_launcher_icons` + app name "WashNow")
- **Phase 3**: Customer screens 1–12 polish
- **Phase 4**: Admin screens 13–20 polish
- **Phase 5**: Efficiency, correctness, lifecycle/rebuild/validation/PSGC/PDF audit + unit tests
- **Phase 6**: Remove demo mode (`lib/demo/`, `DEMO_MENU`) & update docs
- **Phase 7**: Final verification & screenshot retake checklist

## Known Issues
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` noting `minSdk 23`
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
