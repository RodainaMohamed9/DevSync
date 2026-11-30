# Security

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Trust boundaries
Firebase Auth is the identity authority. Backend verifies ID token with revocation checking and requires `email_verified`. The UID is not trusted from the request body. Firestore Rules independently enforce client access. Firebase Admin is privileged and must enforce authorization explicitly.

| Resource / operation | Control |
|---|---|
| Private user profile | Owner-only get; list/delete denied; protected privilege fields blocked |
| Public profile | Verified readers; verified owner publishes/removes own projection |
| Native project | Verified open-project read or owner read; owner writes; client delete denied |
| Request | Sender/receiver read; backend creates/reviews; receiver and project owner checks |
| Graph v2 | Verified owner reads; server mutations and revision checks |
| Notification | Verified recipient reads; client may only set read=true and readAt=server time |
| Device and saved data | Verified owner restrictions |
| Push processing record | Client access denied |
| Unmatched path | Deny by default |

## Threat model and residual risks
| Threat | Current control | Residual risk / test |
|---|---|---|
| Cross-account access | UID scoped rules, backend ownership | Direct negative tests pending |
| Duplicate request/event | Deterministic IDs and transactions | Concurrent real integration tests pending |
| Stale graph state | Revision and prerequisite checks | Concurrent update scenarios pending |
| Provider output errors | Structured validation and fallback | Semantic correctness not guaranteed |
| API abuse | Bounded JSON and process-local rate limits | Distributed rate limiting absent |
| Credential exposure | Server env variables, bearer tokens | Secret scan and rotation review pending |
| Push spoofing | Event caller/status validated | Delivery retry and token lifecycle tests pending |

CORS is permissive in current server; authentication is the actual access boundary, not CORS. Do not claim penetration testing or verified production rule parity. Firebase rules must be deployed separately from Git. Never store Gemini keys, service-account JSON, signing keys or bearer tokens in docs or source control. For findings, contact maintainers privately; see [security reporting](../SECURITY.md).

Sources: `devsync_app/firestore.rules`, `devsync_backend/middleware/auth_middleware.js`, `routes/request_routes.js`, `routes/growth_routes.js`, `routes/notification_routes.js`, `server.js`.
