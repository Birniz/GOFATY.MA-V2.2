# Gofaty Flutter Workspace

This is the approved home for the shared Android/iOS mobile implementation.

- `apps/storefront`: customer shopping app.
- `apps/admin`: operational AdminPanel app.
- `packages/`: shared design system, API client, auth, models, localization and app configuration.

See the repository-root [Mobile Implementation Plan](../MOBILE_IMPLEMENTATION_PLAN.md) for scope, migration phases, backend gates, QA and release constraints.

**Current status: planning/foundation only.** Existing native Android modules under `../gofaty-android/` remain the current Android baseline. Do not remove or rewrite them until Flutter parity, security and device QA pass.

No generated Flutter source, iOS signing, store submission, deployment or paid service activation is implied. When implementation starts, install a stable Flutter SDK, record exact Flutter/Dart versions, run `flutter doctor`, generate both apps with Android and iOS platform folders, then add the shared packages. Never commit credentials or signing material.
