# Architecture Decision: Shared Flutter Mobile Apps

- **Decision:** Accepted and locked.
- **Scope:** Gofaty Storefront and Gofaty AdminPanel on Android and iOS.
- **Implementation:** Two independently installable Flutter app targets sharing internal Dart packages.
- **Native fallback:** Existing Kotlin Android modules remain untouched until Flutter parity is proven.

## Rationale
Separate app targets preserve customer/admin trust boundaries, app identity, permissions, navigation and release cadence. Shared packages avoid duplicating design tokens, networking, localization, API models and common infrastructure. A single combined app with a role switch is not the target because customer and admin experiences have different security and distribution requirements.

## Security
Admin authentication and authorization must be enforced by the backend. Client route guards and hidden controls are usability measures only. Store tokens in platform secure storage. Never embed admin credentials, service keys or messaging secrets in either app.

## Platform policy
Each app is built for Android and iOS from shared Dart feature source. Platform-specific permissions, signing, deep links and store metadata remain platform-specific.

## Migration policy
Do not delete, rename or destabilize `gofaty-android/storefront`, `gofaty-android/adminpanel` or the existing native APK workflow during the initial Flutter foundation. Replace the native delivery path only after equivalent functionality and device QA pass and the owner explicitly approves cutover.
