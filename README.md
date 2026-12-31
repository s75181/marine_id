# MarineID — Complete Flutter Project

Marine Species Identification & Sighting Record Management (CSM3114 / SDG 14)

Student: Thiru Vaithini (S75181)

## What is included

- Full dark UI (navy / silver / black)
- All 14 screens (Splash, Login, Register, Home, Catalogue, Detail, AI Identify, AI Result, Add/Edit/Detail Sighting, My Sightings, Profile, Settings)
- Provider: Auth, Species, Identification, Sighting, Theme
- Firebase Auth + Firestore + Storage integration
- 45 Malaysian marine species JSON + one-tap import
- Real TFLite inference pipeline (MobileNetV2-style) — **you must supply the trained `.tflite` file**
- Camera, gallery, GPS, photo upload
- firestore.rules + storage.rules

## Not included (you must add)

1. **Firebase credentials**
   - `android/app/google-services.json`
   - Real values in `../Downloads/MarineID_Flutter_Project/MarineID_Complete/lib/firebase_options.dart` via `flutterfire configure`

2. **Trained TFLite model**
   - Place at `assets/models/marine_species.tflite`
   - Labels already in `../Downloads/MarineID_Flutter_Project/MarineID_Complete/assets/models/labels.txt` (29 classes)
   - See `assets/models/README_MODEL.md`
   - Without the model the app does **not** fake predictions

3. **App icon / launcher mipmaps** (Android Studio / Flutter default icons will be generated)

## Open in Android Studio

1. Extract this ZIP.
2. Open the `MarineID_Complete` folder in Android Studio (or VS Code with Flutter).
3. If the Android Gradle wrapper is incomplete, from the project root run:
   ```bash
   flutter create . --project-name marine_id --org com.marineid
   ```
   This regenerates platform folders **without deleting** your `../Downloads/MarineID_Flutter_Project/MarineID_Complete/lib` and `assets/` if prompted carefully. Prefer:
   ```bash
   flutter pub get
   ```
   and let Android Studio sync Gradle. Package name in this project is `com.marineid.app`.

4. Firebase:
   - Create project in Firebase Console
   - Add Android app package: `com.marineid.app`
   - Download `google-services.json` → `android/app/google-services.json`
   - Enable **Email/Password** Auth
   - Create **Firestore** (production or test mode, then apply rules)
   - Create **Storage**
   - Run:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```

5. Publish rules from `firestore.rules` and `storage.rules`.

6. Run:
   ```bash
   flutter pub get
   flutter run
   ```

7. Register → Settings → **Import Species Catalogue** → lock species write rules (`allow create: if false`).

## TFLite

Train MobileNetV2 (224×224, 29 classes matching `labels.txt`), export to TFLite, copy to `assets/models/marine_species.tflite`, then add to `pubspec.yaml` assets:

```yaml
    - assets/models/marine_species.tflite
```

## Important honesty note

This project was **assembled as source code** for you to open and configure. It was **not** compiled or device-tested in this environment (no Flutter SDK available on the generator machine). Expect to resolve Gradle/SDK paths and Firebase config on your machine.
