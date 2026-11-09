---
name: release-apk
description: >-
  Use when building a signed APK for the Itqan app for testing or distribution.
  Guides the agent through version bumping, prerequisite validation, static analysis,
  building split APKs, and registering the release in the app_releases table.
---

# Release APK Build

Follow this workflow to generate signed APKs for testing or distribution:

1. **Version Bump**:
   - Update `version:` in `pubspec.yaml` (e.g., `1.0.0+1` -> `1.0.0+2`).

2. **Validate Prerequisites**:
   - Ensure `android/key.properties` and keystore file exist locally (not in git).
   - Ensure `env.json` contains valid production Supabase credentials.

3. **Static Analysis & Tests**:
   - `flutter analyze`
   - `flutter test`

4. **Build APK**:
   - Execute:
     ```bash
     flutter build apk --release --split-per-abi --dart-define-from-file=env.json
     ```

5. **Release Distribution**:
   - Locate generated APKs in `build/app/outputs/flutter-apk/`:
     - `app-arm64-v8a-release.apk` (modern Android devices)
     - `app-armeabi-v7a-release.apk` (older devices)
   - Register release in `app_releases` table if pushing an update to users.
