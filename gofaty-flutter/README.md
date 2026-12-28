# Gofaty Flutter workspace

Shared Flutter implementation for the customer Storefront and AdminPanel on Android and iOS.

## App targets
- `apps/storefront` — customer catalogue, category filtering, product details and local cart.
- `apps/admin` — operations dashboard foundation.
- `packages/gofaty_core` — shared theme and API client.

## API configuration (required)
No production API hostname is configured because the Gofaty domain/VPS has not been purchased or deployed. Never point a release build at a placeholder hostname.

Pass the backend base URL at build/run time:
```sh
# Android emulator -> host Mac backend
flutter run --dart-define=GOFATY_API_BASE_URL=http://10.0.2.2:8001/

# iOS simulator -> backend running on the same Mac
flutter run --dart-define=GOFATY_API_BASE_URL=http://127.0.0.1:8001/

# Physical Android device -> Mac LAN address (same Wi-Fi; local test only)
flutter run --dart-define=GOFATY_API_BASE_URL=http://<MAC_LAN_IP>:8001/
```
Replace the LAN address if the Mac address changes. Local HTTP is for development only; production must use HTTPS.

## Current release boundaries
- Storefront catalogue and category reads are connected to the API client.
- Search, category filtering, product detail, add-to-cart and quantity editing run in the app.
- Cart is in-memory and resets when the app process is restarted.
- Checkout remains disabled while backend health reports `public_orders_enabled=false`.
- Product photos display only when the API returns absolute HTTPS/HTTP image URLs; existing test catalogue records may have no images.
- Customer login, order history/tracking, persistent cart and production checkout are not yet implemented.
- Admin dashboard currently calls protected summary/orders endpoints but has no mobile login/session flow. Do not expose it publicly until secure mobile authentication is implemented and verified.

## Local checks
Run `flutter pub get`, `flutter analyze`, and `flutter test` separately in the core package and each app. CI builds debug Android APKs and unsigned iOS simulator apps; those are development artifacts, not store-ready releases.
# Gofaty Flutter Workspace

This is the approved home for the shared Android/iOS mobile implementation.

- `apps/storefront`: customer shopping app.
- `apps/admin`: operational AdminPanel app.
- `packages/`: shared design system, API client, auth, models, localization and app configuration.

See the repository-root [Mobile Implementation Plan](../MOBILE_IMPLEMENTATION_PLAN.md) for scope, migration phases, backend gates, QA and release constraints.

**Current status: planning/foundation only.** Existing native Android modules under `../gofaty-android/` remain the current Android baseline. Do not remove or rewrite them until Flutter parity, security and device QA pass.

No generated Flutter source, iOS signing, store submission, deployment or paid service activation is implied. When implementation starts, install a stable Flutter SDK, record exact Flutter/Dart versions, run `flutter doctor`, generate both apps with Android and iOS platform folders, then add the shared packages. Never commit credentials or signing material.
