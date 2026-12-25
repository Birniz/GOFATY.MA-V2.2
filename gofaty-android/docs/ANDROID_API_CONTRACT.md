# Android API contract — Phase 69 first integration

## Storefront endpoints used
- `GET /api/products`
- `GET /api/categories`
- `GET /api/zones`
- `POST /api/orders` (COD checkout; backend validates zone, stock, phone, basket and totals)
- `POST /api/customer/login`
- `GET /api/customer/me`
- `GET /api/customer/account/orders`

## Admin endpoints used
- `POST /api/admin/login`
- `GET /api/admin/me`
- `GET /api/admin/summary`
- `GET /api/admin/orders`
- `PATCH /api/admin/orders/{id}`

## Required backend work before public launch
1. Introduce mobile access/refresh tokens and revoke endpoints. Existing API uses Starlette session cookies; current apps hold cookies in memory only.
2. Add pagination, rate limits, idempotency keys for checkout, request IDs and consistent API error envelopes.
3. Move database from SQLite to PostgreSQL with Alembic migrations and test the existing dataset import.
4. Move images to object storage and return absolute HTTPS media URLs.
5. Enforce admin role scopes and MFA; add audit logs for mobile admin changes.
6. Keep Sent.dm credentials server-side. Never ship provider keys in either APK.
7. Add app version policy, privacy policy URL, account deletion workflow and consent controls before store submission.

The present apps intentionally do not offer direct payment-card handling. Checkout is cash on delivery only, matching the current backend contract.
