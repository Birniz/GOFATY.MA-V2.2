# GOFATY.MA V2.2 — Final Release Gate

Updated: 2026-12-27

This document is the release-control record for the current V2.2 pilot. It separates verified configuration from items that still require device or production validation.

## Confirmed pilot delivery configuration

The following ten selected pilot zones were written to the local SQLite `zones` table and appeared in the user's verification output as active, with a 19 MAD delivery fee and 180 MAD minimum basket:

| Zone | Delivery fee (MAD) | Minimum basket (MAD) | Active |
|---|---:|---:|---:|
| 2 Mars | 19 | 180 | Yes |
| Inara | 19 | 180 | Yes |
| Bouskoura | 19 | 180 | Yes |
| Aïn Sebaâ | 19 | 180 | Yes |
| Roches Noires | 19 | 180 | Yes |
| Hay Mohammadi | 19 | 180 | Yes |
| Mohammedia | 19 | 180 | Yes |
| Bounazel | 19 | 180 | Yes |
| Bourgogne | 19 | 180 | Yes |
| C.I.L | 19 | 180 | Yes |

The user's subsequent database output also showed three additional active legacy/test rows. They were not changed:

| Existing row | Delivery fee (MAD) | Minimum basket (MAD) | Active |
|---|---:|---:|---:|
| BRZ | 15 | 50 | Yes |
| Casablanca — zone test 2 | 20 | 120 | Yes |
| Zone pilote à confirmer | 15 | 100 | Yes |

**Current total shown by the supplied database output: 13 active rows.** Do not describe the database as having only ten active zones unless the three legacy/test rows are deliberately deactivated after explicit approval.

## Current repository scope

The connected repository `Birniz/GOFATY.MA-V2.2` currently contains the two native Android modules and the GitHub Actions APK build workflow. It does not contain the FastAPI backend, customer website source, SQLite database, or local runtime configuration. Those remain on the user's Mac.

The Android modules are configured for:
- Debug API: `http://192.168.0.199:8001/`
- Release API placeholder: `https://api.gofaty.ma/`
- Version name: `2.2.1`, version code: `221`

The production API host is not yet confirmed as deployed. Do not install a release build for public use until the HTTPS API hostname is live and verified.

## Release blockers — must pass before public launch

- [ ] Confirm the Mac backend reports healthy status and the intended database path.
- [ ] Verify `/api/zones` returns all currently active rows with the correct fees and minimum baskets.
- [ ] Verify `/api/products` and `/api/categories` return the intended production catalogue, not test fixtures.
- [ ] Verify Storefront zone selection and delivery-fee calculation against the API.
- [ ] Verify the 180 MAD minimum basket for each of the ten selected pilot zones.
- [ ] Test COD checkout with valid/invalid Moroccan phone numbers, missing address, inactive/unknown zone, stock shortage, duplicate submission, and totals recomputed server-side.
- [ ] Confirm a test order appears in AdminPanel and can be dispatched and tracked.
- [ ] Test Pixel 8 on the current debug APKs against the Mac LAN API at `192.168.0.199:8001`.
- [ ] Confirm the AdminPanel working flows remain intact; do not replace or bypass the existing web AdminPanel.
- [ ] Confirm database backup restore procedure and integrity check.
- [ ] Set production admin password and secret key; remove development fallback values.
- [ ] Configure HTTPS, public API domain, production database, automated backups, monitoring, and migration/rollback plan.
- [ ] Keep Sent.dm disabled until credentials are configured server-side, sender and templates are approved, webhook is HTTPS-reachable, and customer opt-in is implemented and tested.
- [ ] Treat newsletter as subscriber capture only until a verified bulk-email provider and sender domain are configured.
- [ ] Complete privacy policy, account deletion, consent, accessibility, and app-store requirements before public distribution.

## Safe release policy

- Local health response currently identifies the service as `LOCAL TEST ONLY` and `public_orders_enabled: false`. Preserve that setting until all checkout and operational tests pass.
- Never put Sent.dm credentials, admin passwords, signing secrets, or production API secrets in Android source or APKs.
- Do not modify the three legacy/test zone rows without explicit approval.
- Do not claim production readiness based solely on a successful APK build. APK compilation, API integration, physical-device QA, and production deployment are separate gates.

## APK build

Run the repository workflow **GOFATY V2.2 - Clean APK Build** from GitHub Actions. It builds and uploads:
- `Gofaty-Storefront-APK`
- `Gofaty-AdminPanel-APK`

A successful workflow confirms build artifacts were produced; it does not prove Pixel 8 runtime behavior or production API availability.
