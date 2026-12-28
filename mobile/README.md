# Gofaty Mobile — shared Flutter monorepo

This workspace contains one shared Dart package and two independent Flutter applications:

- `apps/storefront` — package/bundle ID `ma.gofaty.store` (Android + iOS)
- `apps/admin` — package/bundle ID `ma.gofaty.admin` (Android + iOS)
- shared package at the workspace root — theme, app shell, configuration and reusable features.

The two apps can be installed side-by-side and share code without sharing app identity or navigation access. Existing native Android apps remain untouched in `../gofaty-android/`.

## Generate platform folders locally

With Flutter stable installed, generate Android/iOS runner folders into each app. Generate in a temporary directory and copy only platform folders so the app's path dependency manifest is preserved:

```bash
cd mobile

flutter pub get
flutter analyze
flutter test

cd apps/storefront
flutter create --platforms=android,ios --org ma.gofaty --project-name store /tmp/gofaty-store-runner
cp -R /tmp/gofaty-store-runner/android .
cp -R /tmp/gofaty-store-runner/ios .
flutter pub get
flutter run

cd ../admin
flutter create --platforms=android,ios --org ma.gofaty --project-name admin /tmp/gofaty-admin-runner
cp -R /tmp/gofaty-admin-runner/android .
cp -R /tmp/gofaty-admin-runner/ios .
flutter pub get
flutter run
```

Use Xcode on macOS for iOS simulator/device development. No Apple account is needed for simulator-only development. Physical-device/TestFlight/App Store signing is a later, separately approved step.

## API configuration

Set the API URL at run time; do not hardcode production secrets. The shared package reads `GOFATY_API_BASE_URL`:

```bash
flutter run --dart-define=GOFATY_API_BASE_URL=http://192.168.0.199:8001/
```

Release builds must use an HTTPS API URL. LAN URLs are development-only.

## CI

`.github/workflows/flutter-mobile-ci.yml` analyzes/tests the shared package, builds both Android debug APKs, and builds both unsigned iOS simulator apps. It does not sign, publish or deploy anything.

See root `MOBILE_ARCHITECTURE.md` and `MOBILE_IMPLEMENTATION_PLAN.md`.
