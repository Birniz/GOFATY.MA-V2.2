# Mobile Release and QA Checklist

## Build and source
- [ ] Flutter/Dart SDK versions pinned and recorded.
- [ ] Formatting, static analysis, unit tests and widget tests pass.
- [ ] Android debug builds generated for both apps.
- [ ] iOS simulator builds generated for both apps.
- [ ] Existing native Android APK workflow remains green during migration.
- [ ] No secrets, signing keys, or production credentials in repository/artifacts.

## Functional QA — Storefront
- [ ] Location/zone selection and delivery fee/minimum display.
- [ ] Catalogue, categories, search, product detail and image fallback.
- [ ] Cart totals and quantity validation.
- [ ] Checkout unavailable state when public orders are disabled.
- [ ] No false order confirmation; verified COD flow only after backend approval.
- [ ] Account, order history, status timeline and support.

## Functional QA — Admin
- [ ] Authentication, logout, expiry and secure token storage.
- [ ] Roles/permissions verified server-side for every privileged action.
- [ ] Orders, dispatch, products, categories, zones, drivers and partners tested against verified contracts.
- [ ] Financial actions require confirmation and audit evidence.
- [ ] Unauthorized API requests are rejected by backend tests.

## Platform QA
- [ ] Pixel 8 physical-device test for each Android app.
- [ ] iOS simulator test for Storefront and AdminPanel.
- [ ] iPhone/iPad safe areas, keyboard, lifecycle, deep links and permissions.
- [ ] Arabic RTL, French and English layouts.
- [ ] Accessibility contrast, scalable text and touch targets.
- [ ] Offline, timeout, server error and empty states.

## Release readiness (not authorization to publish)
- [ ] Privacy policy/data inventory and store declarations reviewed.
- [ ] App identifiers, icons, screenshots and metadata approved.
- [ ] Apple signing and developer-account prerequisites available before TestFlight/archive distribution.
- [ ] Android signing configured through secure CI secrets before release signing.
- [ ] HTTPS production API and backend security review complete.
- [ ] Production catalogue, images, zones and order policies approved.
- [ ] Backup/restore and incident/rollback procedures tested.
- [ ] Owner explicitly approves publishing; no automatic submission.
