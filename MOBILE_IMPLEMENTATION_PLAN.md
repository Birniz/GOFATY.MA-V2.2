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
