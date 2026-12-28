# Gofaty Mobile (Flutter)

Shared source for four targets: Storefront Android/iOS and AdminPanel Android/iOS.

This is the **source foundation**, not yet a complete runnable Android/iOS Flutter project: platform runner folders are generated with Flutter on the Mac after the SDK is installed. Existing native Android apps remain untouched in `../gofaty-android/`.

## Generate platform folders locally

From this directory, with Flutter stable installed:

```bash
flutter create --platforms=android,ios --org ma.gofaty --project-name gofaty_mobile .
flutter pub get
flutter analyze
flutter test
```

Then use the two Dart entrypoints:

```bash
flutter run -t lib/main_store.dart
flutter run -t lib/main_admin.dart
```

For iOS, run on macOS with Xcode installed. No Apple account is needed for simulator-only development. Device/TestFlight/App Store signing is a later, separately approved step.

## Configuration

Set the API URL at build/run time; do not hardcode production secrets:

```bash
flutter run -t lib/main_store.dart --dart-define=GOFATY_API_BASE_URL=http://192.168.0.199:8001/
```

Release builds must use an HTTPS API URL. Local LAN URLs are development-only.

See root `MOBILE_ARCHITECTURE.md` and `MOBILE_IMPLEMENTATION_PLAN.md`.
