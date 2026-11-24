# WashNow — Firebase Setup & Production Integration Guide

This guide describes how to connect the WashNow Flutter application to a live Google Firebase project.

> **Note**: By default, `AppConfig.useMockData = true` in `lib/core/config.dart`. This ensures the application runs completely offline with pre-seeded realistic sample data for local testing and dissertation defense screenshots without requiring active cloud credentials.

---

## 1. Firebase Architecture Overview

When `AppConfig.useMockData = false`, WashNow delegates data persistence and user session state to Firebase:

| Component | Technology | Purpose |
| :--- | :--- | :--- |
| **Authentication** | Firebase Authentication | Email/Password auth with custom user role storage |
| **Database** | Cloud Firestore | Offline persistence enabled; stores `users`, `orders`, `services`, `settings` |
| **Notifications** | Firebase Cloud Messaging (FCM) | Pushes real-time order status transition notifications to customers |
| **Security Rules** | `firestore.rules` | Enforces role-based access control (RBAC) |

---

## 2. Step-by-Step Configuration with FlutterFire CLI

### Step 1: Install Firebase CLI and FlutterFire CLI
```bash
# Install Firebase CLI via npm (or curl standalone binary)
npm install -g firebase-tools

# Login to your Google account
firebase login

# Activate FlutterFire CLI globally
dart pub global activate flutterfire_cli
```

### Step 2: Configure Firebase in WashNow Project
From the project root directory:

```bash
cd "/Users/airo/Desktop/CCE106 - FINAL PROJECT"

# Run automated FlutterFire configuration
flutterfire configure \
  --project=washnow-dc-laundry \
  --platforms=android \
  --android-package-name=com.dclaundry.washnow
```

This command will:
1. Register the Android application with your Firebase project.
2. Download and place `google-services.json` into `android/app/`.
3. Generate `lib/firebase_options.dart` with platform credentials.

---

## 3. Deploying Firestore Security Rules

Deploy the included `firestore.rules` file to your Firebase console:

```bash
firebase deploy --only firestore:rules
```

The rules enforce:
- **Customers**: Can only read and create their own orders (`customerId == request.auth.uid`).
- **Admins**: Granted full read, write, and status transition permissions across all documents.
- **Services & Settings**: Publicly readable, admin-writeable.

---

## 4. Enabling Firestore Offline Persistence

In `lib/main.dart` or during Firebase initialization:

```dart
// Cloud Firestore on Android automatically caches documents locally.
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

---

## 5. Switching from Mock Mode to Live Firebase

To toggle live Firebase mode:
1. Open `lib/core/config.dart`.
2. Change:
   ```dart
   static bool useMockData = false;
   ```
3. In `lib/main.dart`, uncomment:
   ```dart
   WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```
4. Restart the app using `flutter run`.
