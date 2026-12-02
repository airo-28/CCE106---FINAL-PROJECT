# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking and order tracking alongside an admin management console. Customers can register with Philippine geographic addresses (PSGC), book pickup/delivery orders in a 3-step wizard, pay via Cash or mock GCash, and track live order stages. Admins can manage orders, walk-ins, weighed-weight price recalculation, delivery schedules, services, customers, and PDF sales reports.

## Tech Stack
- **Flutter / Dart**: Flutter 3.47.7 (per `docs/README.md`; `TODO: confirm with me` via `flutter --version`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based mock and Firebase implementations
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`
- **Backend / Cloud**: Offline mock repositories active (`AppConfig.useMockData = true`); `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, and `firestore.rules` prepared

## Done
- Domain models (`AppUser`, `Address`, `LaundryService`, `LaundryOrder`), `BusinessRules`, `Validators`, `Formatters`, `SeedData`
- PSGC address lookup (`PSGCService`) with `shared_preferences` caching and offline `assets/psgc/cotabato_snapshot.json` fallback
- Customer screens: splash, login/register, home, 3-step booking, mock GCash sheet, Lottie confirmation, tracking, history, profile
- Admin screens: responsive `AdminShell`, dashboard charts, orders + walk-ins, order details/weight update, schedule, customers, services CRUD, PDF sales report
- Floating `DemoMenuOverlay` (`AppConfig.demoMenuEnabled`) and unit/widget tests in `test/`
- Firebase repository classes (`FirebaseAuthRepository`, `FirebaseOrdersRepository`, `FirebaseServicesRepository`, `FirebaseCustomersRepository`) and `firestore.rules`

## In Progress
- Firebase wiring: `lib/firebase_options.dart`, `android/app/google-services.json`, and `Firebase.initializeApp()` in `lib/main.dart` are not yet added (`AppConfig.useMockData = true`)
- `TODO: confirm with me`: Whether FCM push notifications (`firebase_messaging` is in `pubspec.yaml` with no Dart usage yet) are still planned

## Next Steps
- Run FlutterFire setup (`docs/FIREBASE_SETUP.md`), initialize Firebase in `lib/main.dart`, deploy `firestore.rules`, and set `AppConfig.useMockData = false`
- Configure release signing in `android/app/build.gradle.kts` (currently uses debug signing)
- `TODO: confirm with me`: Verify `flutter analyze` and `flutter test` locally (cannot execute `flutter` in this sandbox) and decide whether to remove `.flutter-plugins-dependencies 2`

## Known Bugs
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` stating `minSdk 23` (check Firebase plugin compatibility)
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
- `TODO: confirm with me`: Any runtime UI or emulator bugs not observable from static code review
