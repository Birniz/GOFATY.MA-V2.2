# Gofaty shared mobile architecture

**Decision locked: 2026-12-28.** One Flutter/Dart codebase will deliver four app targets: Gofaty Storefront on Android and iOS, and Gofaty AdminPanel on Android and iOS.

## Repository safety

- Existing native Android projects remain at `gofaty-android/` and are the known-good fallback.
- Flutter work is isolated under `mobile/` on branch `feature/flutter-mobile-foundation`.
- No native Android source is deleted or rewritten during migration.
- No cloud deployment, domain/VPS purchase, Apple signing purchase, or paid service is part of this phase.

## App targets

| Target | Package/bundle identity (proposed) | Audience |
|---|---|---|
| Storefront Android | `ma.gofaty.store` | Customers |
| Storefront iOS | `ma.gofaty.store` | Customers |
| Admin Android | `ma.gofaty.admin` | Authorized staff |
| Admin iOS | `ma.gofaty.admin` | Authorized staff |

The two app experiences share design tokens, API client, networking, localization, telemetry interfaces, and secure-storage abstractions. They have separate entrypoints and navigation trees. Admin routes are never exposed from the customer app.

## Architecture

- Presentation: feature-first Flutter screens and view models/controllers.
- Domain: typed entities and use cases for catalogue, cart, checkout, customer account, orders, admin dashboard, operations and staff access.
- Data: repository interfaces backed by a typed REST client.
- Core: environment configuration, error handling, localization (French/Arabic/English), RTL, theme, secure token storage, logging and connectivity.
- State: keep state management behind feature controllers/repositories; choose Riverpod when dependencies are introduced in the implementation phase.
- Navigation: separate storefront/admin routers; deep links validated against allowlisted routes.
- API: configurable base URL; development may use the user's LAN API. Release must require HTTPS and must never contain secrets.

## API integration contract

Initial existing endpoints documented by the native prototype:
- Storefront: `GET /api/products`, `GET /api/categories`, `GET /api/zones`, `POST /api/orders`, `POST /api/customer/login`, `GET /api/customer/me`, `GET /api/customer/account/orders`.
- Admin: `POST /api/admin/login`, `GET /api/admin/me`, `GET /api/admin/summary`, `GET /api/admin/orders`, `PATCH /api/admin/orders/{id}`.

Before public mobile release, backend must support short-lived access/refresh tokens and revocation. The prototype's cookie-session approach is not acceptable as the long-term mobile authentication contract. Admin role scopes, MFA, audit logs, rate limits, pagination, idempotent checkout and stable error envelopes are required.

## Security and privacy

- Tokens stored only in platform secure storage (Keychain / Android Keystore-backed storage).
- Never embed admin credentials, API secrets, Sent.dm keys, webhook secrets or signing credentials.
- Admin app requires role-aware authorization, session expiry, re-authentication for sensitive actions and audit visibility.
- Customer account deletion, privacy policy, consent, data minimization and secure logout are release gates.
- COD only until a separately approved payment integration exists.

## Localization and design

French-first; Arabic and English supported. Arabic must use RTL layout and locale-aware formatting. Currency is MAD / DH. Preserve Gofaty's green, cream and lime/orange accent identity, rounded components, accessible contrast, touch targets and responsive layouts for phones and tablets.

## Build/distribution

- Android debug/release builds can run on Linux CI.
- iOS simulator builds require macOS CI with Xcode; physical-device/TestFlight/App Store distribution requires Apple signing and the appropriate Apple developer account.
- CI must analyze, test, build Android artifacts and produce an unsigned iOS simulator build where supported.
- No store publishing or signing secrets until explicitly authorized.
