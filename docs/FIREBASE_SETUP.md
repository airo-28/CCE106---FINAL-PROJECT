# WashNow — Firebase Setup & Integration Guide

This guide describes how to connect WashNow to a live Google Firebase project.

> **Note**: `lib/firebase_options.dart` and `android/app/google-services.json` are excluded from git (`.gitignore`) and must be generated locally with `flutterfire configure`.

---

## 1. Firebase Architecture Overview

| Component | Technology | Purpose |
| :--- | :--- | :--- |
| **Authentication** | Firebase Authentication | Email/Password auth (`customer`, `cashier`, `admin`) |
| **Database** | Cloud Firestore | Offline persistence enabled; stores `users`, `orders`, `services`, `settings` |
| **Security Rules** | `firestore.rules` | Enforces role-based access control (RBAC) |
| **Indexes** | `firestore.indexes.json` | Composite index for `watchCustomerOrders` (`customerId` + `createdAt`) |

*(Note: `firebase_messaging` / FCM push notifications are not enabled in this project.)*

---

## 2. Regenerating Firebase Config (`flutterfire configure`)

### Step 1: Install Firebase CLI and FlutterFire CLI
```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

### Step 2: Configure Firebase in the Project Root
From the workspace root directory:

```bash
flutterfire configure \
  --platforms=android \
  --android-package-name=com.dclaundry.washnow
```

Select your Firebase project when prompted. This generates:
1. `android/app/google-services.json`
2. `lib/firebase_options.dart`

---

## 3. Deploying Firestore Rules & Indexes

Deploy `firestore.rules` and `firestore.indexes.json` using the Firebase CLI:

```bash
firebase deploy --only firestore
```

*(Alternatively, copy the contents of `firestore.rules` into the Firebase Console → Firestore Database → Rules tab and publish.)*

---

## 4. Offline Persistence

`lib/main.dart` initializes Firebase before `runApp()` and enables Firestore offline persistence:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```
