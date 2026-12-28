# Gofaty mobile implementation plan

**Approved scope:** shared Flutter Android/iOS architecture; both Storefront and AdminPanel. **No deployment or service purchases.**

## Phase 0 — Foundation (this branch)
- [x] Lock one shared Flutter codebase and four targets.
- [x] Inspect existing Android repository and API contract.
- [x] Preserve native Android apps as fallback.
- [x] Create isolated Flutter source foundation and architecture documents.
- [ ] Generate platform runners with Flutter SDK and validate on developer Mac.

## Phase 1 — Core platform
- Establish Flutter stable/Dart SDK version and Android/iOS deployment targets.
- Add typed API client, environment configuration, request IDs, retry policy and consistent error mapping.
- Add secure token storage abstraction, auth/session lifecycle and connectivity handling.
- Add French/Arabic/English localization, RTL tests, theme tokens and reusable UI components.
- Add unit/widget tests and CI analysis.

## Phase 2 — Storefront
- Home, campaign banner, categories, product search/filter, product details and multi-image gallery.
- Cart with quantity/stock validation and server-calculated totals.
- Delivery-zone selection using the 10 pilot zones and 19 DH fee / 180 DH minimum configured in local test data; always re-fetch and trust server values.
- COD checkout with idempotency key, confirmation, customer login/profile and order history/tracking.
- Newsletter opt-in and WhatsApp contact only where consent and backend controls exist.
- Offline-friendly catalogue cache; never queue an order silently while offline.

## Phase 3 — AdminPanel
- Secure staff login, session expiry, role/permission gates and dashboard.
- Orders list/detail, status updates and audit trail.
- Products/categories, stock, zones, drivers, partners and dispatch workflows according to backend permissions.
- Sensitive actions require confirmation and re-authentication where appropriate.
- Admin app remains distinct from customer app despite shared packages.

## Phase 4 — iOS and Android parity
- Build and test Storefront + AdminPanel on Android emulator/Pixel 8.
- Build and test both iOS apps on iPhone/iPad simulators.
- Verify keyboard, safe areas, permissions, back navigation, accessibility, Arabic RTL and small/large screens.
- Device QA for camera/photo upload only if that feature is in scope and permissions are explained.

## Phase 5 — Release readiness (not deployment)
- Security review, dependency/license review, API contract tests, crash-free smoke tests and accessibility pass.
- Privacy policy, account deletion, support contacts, app metadata, screenshots and store listing drafts.
- Android signed release and iOS signing/TestFlight are separate approvals; no credentials or distribution in this phase.
- Keep public orders disabled until backend production gates are passed.

## Acceptance gates
1. All four targets compile from the same Dart feature/domain/data packages.
2. Storefront cannot access admin screens or admin API scopes.
3. Admin authorization is enforced server-side; hidden UI is not treated as security.
4. No secrets in source, build logs, APK/IPA or app config.
5. API totals, stock, delivery fees and order validation are server-authoritative.
6. Both platforms pass unit/widget/integration smoke tests and manual device QA.
7. Existing native Android APK workflow remains intact until Flutter parity is demonstrated.

## Current known dependencies / blockers
- Existing API prototype uses session cookies; token-based mobile auth is backend work.
- Backend is local-test-only with SQLite; public orders disabled. Keep this state.
- Catalogue currently contains TEST products and blank product/category images.
- Production domain/API HTTPS host does not exist yet.
- iOS signing/distribution credentials have not been provided; simulator work does not require publishing.
# Gofaty Mobile Implementation Plan

**Status:** Architecture locked; implementation planning branch. **Decision:** Shared Flutter codebase for Android and iOS. **Apps:** Gofaty Storefront and Gofaty AdminPanel. **Branch:** `mobile/flutter-foundation`.

## 1. Locked decisions
- Two independently installable Flutter apps: Gofaty Store and Gofaty Admin.
- Shared Dart packages for design system, API client, auth primitives, models, localization, and app configuration.
- Android and iOS targets for both apps.
- Existing native Android modules and APK workflow remain untouched until Flutter parity and device QA pass.
- No deployment, service purchase, store submission, live order enablement, or paid vendor activation in this phase.
- Never embed API, Sent.dm, signing, or admin secrets in source or app binaries.

## 2. Repository baseline inspected
The repository root currently contains `.github/` and `gofaty-android/`. The Android folder has separate `storefront` and `adminpanel` Gradle modules, brand assets/docs, and `.github/workflows/build-apks.yml`. No Flutter or iOS project appeared in the inspected root and module listings. Preserve the existing Android workflow.

The reported backend health response identifies SQLite and `public_orders_enabled=false`; the reported catalogue still contains test products and blank image URLs. Mobile code must use configurable API environments and must not present test data as production content.

## 3. Target Flutter layout
```text
gofaty-flutter/
  apps/
    storefront/       # Flutter Android + iOS customer app
    admin/            # Flutter Android + iOS operations app
  packages/
    gofaty_design_system/
    gofaty_api_client/
    gofaty_auth/
    gofaty_models/
    gofaty_localization/
    gofaty_app_config/
  docs/
    API_CONTRACT_MATRIX.md
    RELEASE_AND_QA.md
```
This is the target layout, not a claim that application code is already implemented. Generate projects using the stable Flutter SDK selected at implementation start and pin the exact Flutter/Dart versions.

## 4. Storefront scope
1. Branded launch, onboarding, delivery location selection.
2. Home with campaign banner, categories, curated selections, product cards.
3. Catalogue, category filters, search, product detail and image gallery.
4. Cart, quantity editing, delivery fee/minimum-order display and validation.
5. Checkout and Cash on Delivery only where verified backend policy permits.
6. Account, order history/detail/status timeline, support/contact.
7. Push notifications only after provider, consent, and backend contract are approved.
8. French, Arabic (RTL), English and MAD currency formatting.

## 5. Admin scope
1. Secure sign-in, session expiry, logout and permission-aware routing.
2. Dashboard and operational summaries.
3. Orders, details, authorized status transitions and dispatch assignment.
4. Product and category management.
5. Delivery zones, fees and minimum-order controls.
6. Drivers, partner shops and dispatch workflows.
7. COD reconciliation and partner settlement only where audited, permission-protected APIs exist.
8. Confirmation UX for destructive and financial actions; phone and tablet layouts.

Client-side hidden buttons are not authorization. The backend must enforce every privileged action and role.

## 6. Shared engineering standards
- State: Riverpod, feature-scoped providers.
- Navigation: go_router; guarded admin routes.
- Networking: Dio behind typed repositories/API client; centralized timeout, cancellation, request IDs and error mapping.
- Models: immutable/serializable types; validate API payloads at boundaries.
- Storage: platform secure storage for session tokens; preferences only for non-sensitive settings.
- Localization: gen-l10n for French, Arabic/RTL and English; no hard-coded UI strings.
- Design system: Gofaty brand tokens, accessible contrast/touch targets, consistent loading/empty/error states and image placeholders.
- Tests: unit, widget and integration tests for critical customer/admin journeys.
- Config: compile-time API base URL per environment. Local dev may use LAN HTTP; release builds must require HTTPS and reject cleartext.
- Privacy: minimize customer data; redact PII and never log credentials or secrets.

## 7. Backend contract gate
Before implementing each feature, build `gofaty-flutter/docs/API_CONTRACT_MATRIX.md` from live OpenAPI and verified backend source. Record method/path, schemas, auth/role, errors and test evidence. Health, products, categories and zones were previously reported responding. Do not assume login, checkout, order tracking, product mutation, dispatch, finance or notification endpoints until verified. Never simulate a successful order.

Current blockers to live use: backend is local-test-only; public orders disabled; products reported as test data with blank image URLs; legacy/test zone rows remained active in the last report; production secrets and HTTPS were not confirmed; Sent.dm credentials/templates/webhook are not ready. Show an honest unavailable state when order submission is disabled.

## 8. Phased delivery and exit criteria
**Phase 0 — Baseline/API audit:** capture app IDs/versions/config/assets and build evidence; inspect OpenAPI/auth/roles; keep native APK workflow green. Exit: reviewed contract matrix and unchanged native build passes.

**Phase 1 — Flutter foundation:** generate two app shells and shared packages; establish lint/format, routing, environments, localization, design tokens and test conventions. Exit: both apps launch on Android emulator and iOS simulator; CI format/analyze/tests pass.

**Phase 2 — Shared platform/API:** typed API client, safe auth/session storage, error handling, localization, connectivity and redacted logging. Mock fixtures must be visibly demo-only. Exit: verified read calls pass against local backend; no secrets in source/binaries.

**Phase 3 — Storefront:** home/catalogue/product/cart/account/order flows; checkout only after endpoint, validation, zone fee/minimum and order-disabled behavior are verified. Exit: customer journey tests pass with approved data and no fake order confirmation.

**Phase 4 — Admin:** secure auth, role-aware dashboard and operational modules one by one after API/permission verification. Exit: server rejects unauthorized actions; critical workflows pass integration tests.

**Phase 5 — Platform parity:** Android phones/tablets and iPhone/iPad simulator layouts; deep links, keyboard, safe areas, permissions, accessibility, RTL, offline/error and lifecycle. Exit: parity checklist passes for both apps.

**Phase 6 — Release engineering only:** Android debug APKs for QA; signed bundle only after secure signing setup. iOS simulator artifacts; archive/TestFlight pipeline only after Apple signing/account prerequisites. Add versioning, changelog, privacy/store metadata and rollback checklist. Exit: reproducible CI artifacts and QA sign-off. No store publishing in this phase.

## 9. CI strategy
Keep `.github/workflows/build-apks.yml` unchanged. Add a separate Flutter workflow for format, analyze, unit/widget tests and Android builds. Use macOS runners for iOS simulator builds; signing/distribution remain disabled until explicitly authorized and configured. Never commit build outputs or expose secrets in logs.

## 10. Device QA matrix
| App | Android | iOS |
|---|---|---|
| Storefront | Pixel 8 + emulator | iPhone simulator, physical iPhone when available |
| AdminPanel | Pixel 8 + tablet/emulator | iPhone and iPad simulators, physical devices when available |

Record OS, commit, build number, API environment, test role, test cases and pass/fail evidence. A green CI build is not device QA.

## 11. No-spend/no-deploy boundary
No Apple Developer membership, Google Play registration, hosting, domains, VPS, notification vendor, analytics/crash subscription or messaging service is purchased or activated. No backend deployment, DB mutation, public order enablement, WhatsApp send or app-store submission is authorized.

## 12. Immediate next implementation sequence
1. Baseline native app IDs/config and preserve APK workflow.
2. Export/inspect backend OpenAPI and complete API contract matrix.
3. Generate Flutter workspace and two app shells on this branch.
4. Add shared design/config/localization/API packages.
5. Implement Storefront read-only catalogue, then cart/checkout after backend gate.
6. Implement Admin auth and role-aware dashboard, then verified operations.
7. Add cross-platform CI and device QA evidence.
