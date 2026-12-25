# Gofaty Android — Phase 69

Two separate native Android applications in one Android Studio workspace:

- `storefront`: customer shopping app (catalogue, categories, basket, cash-on-delivery checkout, account login, order lookup entry point).
- `adminpanel`: private operations app (admin login, summary dashboard, order list, status updates).

## Open and run

1. Install Android Studio (current stable) and Android SDK 35.
2. Open this folder in Android Studio; allow Gradle sync and install the Android SDK components it requests.
3. Configure the production API host in each module's `build.gradle.kts` as `GOFATY_API_BASE_URL`.
4. Run `storefront` or `adminpanel` on a Pixel 10 emulator/device.

Default API URL is `https://api.gofaty.ma/`. It is a placeholder until the domain, VPS and production backend are configured. The apps will show a connection error until a reachable API exists.

## Important deployment boundary

This is native Android source, not an APK and not a deployed service. The current Phase 67 backend is FastAPI + SQLite and explicitly reports local-test-only mode. Before live orders, Phase 69 must complete PostgreSQL migration, production secrets, HTTPS, object storage, backups, monitoring, and API hardening. No cloud account, domain, or payment credentials are embedded here.

Admin authentication currently matches the existing backend's `/api/admin/login` cookie-session API. Customer authentication matches `/api/customer/login`. The backend needs a production API adapter and token-based mobile authentication before a public release; cookie sessions are retained in-memory for this first integration prototype.

## Design

Brand: Gofaty.ma. French-first with French/Arabic/English language selection scaffold, Moroccan dirham (DH), and RTL-ready direction for Arabic. Keep the Admin app separate from the customer app. Both use HTTPS only.
