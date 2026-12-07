# Teen Service Project (TSP) — Flutter Web + Firebase Platform

An AI-assisted youth service management, guided monthly reflection, and micro-learning platform designed for **youth and young adults (ages 16–24)** and their **Supervisors/Mentors**. Built with a single **Flutter (Material 3)** codebase targeting **Firebase Hosting (Web)** in Phase 1 and ready for **iOS & Android** compilation in Phase 2.

---

## Architecture & Project Structure

```text
tsp_platform/
├── firebase.json                   # Firebase Hosting (build/web SPA) + rules config
├── firestore.rules                 # Role-based Firestore rules (member, supervisor, admin)
├── firestore.indexes.json          # Composite Firestore query indexes
├── storage.rules                   # Cloud Storage security rules for Snapshots & assets
├── pubspec.yaml                    # Flutter + Firebase dependencies
├── web/                            # Flutter Web shell (index.html, manifest.json)
├── test/widget_test.dart           # Smoke test for Auth Gate & Demo Mode
└── lib/
    ├── firebase_options.dart       # Placeholder config (replace via flutterfire configure)
    ├── main.dart                   # App entrypoint with safe Firebase init
    ├── core/
    │   ├── router/app_router.dart  # go_router routes + auth/demo guard
    │   ├── state/app_state.dart    # ChangeNotifier + InheritedNotifier state container
    │   ├── theme/app_theme.dart    # Material 3 Light/Dark themes for ages 16–24
    │   └── widgets/                # AdaptiveScaffold, TspCard, StatusPill, ProgressRing
    ├── models/                     # Immutable Dart models (fromFirestore / toFirestore)
    ├── services/                   # AuthService, FirestoreService, StorageService, AiCopilotService, SeedData
    └── features/
        ├── auth/                   # Auth Gate + Instant Demo Mode launcher
        ├── home/                   # Home Hub, Up Next cards, Updates feed, Profile & MFA drawer
        ├── placements/             # Filterable Placements directory + tabbed detail view
        ├── timelogs/               # Interactive period time sheet, Copy Previous Weekday, live rollups
        ├── reflections/            # 6-step Monthly Reflection (MSR) + Pathways Tracker + Sign-off
        ├── learning/               # Track catalog, interactive lesson viewer, quiz, one-click Time Log sync
        └── copilot/                # Slide-over Gemini AI Copilot (gemini-4-hydrogen + Demo Mode fallback)
```

---

## Instant Demo Mode (Zero Setup Required)

The app includes a built-in **Demo Mode** populated with realistic TSP data so you can preview and test every screen immediately in Chrome before configuring Firebase:

1. Ensure Flutter SDK is installed and on your `PATH`.
2. From this directory, run:
   ```bash
   flutter pub get
   flutter analyze
   flutter run -d chrome
   ```
3. On the launch screen, click **Launch Demo as Youth Member (16–24)** or **Launch Demo as Supervisor / Mentor**.
4. Use the **Member / Supervisor** switcher in the top app bar at any time to test approvals, AI briefs, and member workflows.

---

## Connecting Your Live Firebase Project (`flutterfire configure`)

### 1. Create & Enable Firebase Services
In the [Firebase Console](https://console.firebase.google.com/):
1. Create a new Firebase project (or select an existing one).
2. **Authentication**: Enable **Email/Password** (and optionally Google Sign-In + Multi-Factor Authentication).
3. **Cloud Firestore**: Create a Firestore database in production mode.
4. **Cloud Storage**: Enable Cloud Storage for Firebase (`snapshots/` and `learning_assets/`).
5. **Firebase AI Logic (Gemini)**: Enable **Firebase AI Logic** in the console (Gemini Developer API or Vertex AI backend) so `gemini-4-hydrogen` calls succeed via `firebase_ai`.

### 2. Generate `lib/firebase_options.dart`
Install the Firebase CLI and FlutterFire CLI, then run `flutterfire configure`:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli

# Inside tsp_platform/
flutterfire configure --platforms=web,ios,android
```

> **Note:** After `flutterfire configure` overwrites `lib/firebase_options.dart`, add `static const bool isConfigured = true;` inside `DefaultFirebaseOptions` (or update `lib/main.dart` / `lib/services/*` to remove the `isConfigured` check) so the app initializes your live Firebase credentials on startup.

### 3. Deploy Firestore & Storage Security Rules
```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

### 4. Set Role Custom Claims (`member`, `supervisor`, `admin`)
The provided `firestore.rules` and `storage.rules` read `request.auth.token.role`. Set claims via a Cloud Function or Firebase Admin SDK script:
```js
await admin.auth().setCustomUserClaims(uid, { role: 'supervisor' }); // 'member' | 'supervisor' | 'admin'
```

### 5. Build & Deploy Flutter Web to Firebase Hosting
```bash
flutter build web --release
firebase deploy --only hosting
```

---

## Verification Commands
```bash
flutter pub get
flutter analyze
flutter test
```
