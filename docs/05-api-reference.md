# API reference

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

Base URL: `https://devsync-backend-eight.vercel.app`. All operations below except health require `Authorization: Bearer <Firebase ID token>` from an email-verified user. JSON request bodies. Never share a real token in documentation.

| Method / path | Body | Success |
|---|---|---|
| GET `/health` | none | 200 `{status: "ok", service: "DevSync Backend"}` |
| POST `/api/recommend` | `candidateProjects` array (max 130) | 200 recommendations, source, promptVersion, fallbackReason, cached |
| POST `/api/github/discover` | `skills` (max 20, each max 50 chars), `limit` 1–30 (default 20) | 200 source, cached, count, projects |
| POST `/api/growth` | `goal`, `schemaVersion` (1 or 2; default 1), optional `focusSkills` | 200 source, goal and plan fields |
| POST `/api/growth/graph/save` | `goal`, `plan`, `expectedRevision` (null for first save, otherwise current revision) | 200 `{ok:true}` |
| POST `/api/growth/graph/progress` | `revision`, `nodeId`, `index` (zero-based integer), `done` boolean | 200 `{ok:true}` |
| POST `/api/growth/graph/delete` | `revision` | 200 `{ok:true}` |
| POST `/api/requests` | `projectId` | 201 success, requestId, status pending |
| POST `/api/requests/:requestId/status` | `status`: accepted or declined | 200 success, requestId, status |
| POST `/api/notifications/request-event` | `requestId`, `event`: created/accepted/declined | 200 success and delivery or duplicate |

## Examples (illustrative payloads, not captured live responses)

```json
{"goal":"Mobile Development","schemaVersion":2,"focusSkills":["Testing"]}
```

```json
{"revision":"<current-revision>","nodeId":"flutter-testing","index":0,"done":true}
```

```json
{"projectId":"<native-project-id>"}
```

Graph save requires the complete validated plan, not a node subset. The response to generation contains the plan at the top level; a persisted document wraps it under `plan`. Read saved graphs, inboxes, projects and requests via rule-governed Firestore streams; there is no dedicated REST read endpoint for every collection.

## Status and errors
400 invalid input; 401 absent/invalid token; 403 unverified or forbidden; 404 missing resource/route; 409 state or revision conflict; 429 rate limit (Retry-After); 503 temporary unavailable/busy; 500 unexpected error. Errors use `error` or `message` depending on route. Not every endpoint returns every status.

## Process-local limits
Growth generation 2/min per UID; graph mutations share 30/min; recommendation 3/min; GitHub discovery 5/min; request routes share 10/min; notification event 10/min. Provider-specific limits also apply. Limits are not distributed across Vercel instances.

Sources: `devsync_backend/server.js`, `routes/*_routes.js`, `middleware/auth_middleware.js`, `middleware/rate_limit.js`.
