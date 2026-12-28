# API Contract Matrix

**Status:** Template; must be populated from the backend OpenAPI schema and verified source before feature integration.

| Feature | HTTP method | Path | Request/response schema | Auth required | Required role/permission | Error cases | Verified by/test |
|---|---|---|---|---|---|---|---|
| Health | GET | `/api/health` | Capture exact schema | No (verify) | N/A | Capture | Pending fresh schema capture |
| Products read | GET | `/api/products` | Capture exact schema | Verify | Verify | Capture | Previously reported responding; re-verify |
| Categories read | GET | `/api/categories` | Capture exact schema | Verify | Verify | Capture | Previously reported responding; re-verify |
| Zones read | GET | `/api/zones` | Capture exact schema | Verify | Verify | Capture | Previously reported responding; re-verify |
| Customer authentication | TBD | TBD | TBD | TBD | Customer | TBD | Not yet verified |
| Cart/checkout/order create | TBD | TBD | TBD | TBD | Customer | Must include orders-disabled response | Not yet verified |
| Customer order history/detail | TBD | TBD | TBD | TBD | Customer / ownership check | TBD | Not yet verified |
| Admin authentication/session | TBD | TBD | TBD | TBD | Admin | TBD | Not yet verified |
| Admin order operations/dispatch | TBD | TBD | TBD | TBD | Explicit server-side permissions | TBD | Not yet verified |
| Product/category mutations | TBD | TBD | TBD | TBD | Explicit server-side permissions | TBD | Not yet verified |
| Zones/drivers/partners/finance | TBD | TBD | TBD | TBD | Explicit server-side permissions | TBD | Not yet verified |
| Notifications/webhooks | TBD | TBD | TBD | TBD | Service auth/consent | TBD | Not ready for live use |

## Capture rules
- Use the current backend OpenAPI document and source; do not infer paths from UI labels.
- Record exact JSON fields, nullability, pagination, status enums, validation and error bodies.
- Confirm authorization in backend code, not only in OpenAPI.
- Add automated contract tests for each verified operation.
- Do not place tokens, customer PII, or secrets in this document.
- Keep order creation disabled while backend health reports public orders disabled.
