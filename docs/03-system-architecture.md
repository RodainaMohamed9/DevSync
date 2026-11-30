# System architecture

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## System context
```mermaid
flowchart LR
  U[Flutter UI] --> C[Cubit and repositories]
  C --> A[Firebase Auth]
  C --> F[(Cloud Firestore)]
  C --> B[Express API]
  B --> V[Firebase Admin]
  V --> F
  B --> G[GitHub API]
  B --> M[Gemini API]
  V --> P[FCM]
  P --> U
  F --> U
```

## Responsibility boundaries
| Component | Responsibility |
|---|---|
| Flutter | Feature screens, Cubit state where used, repositories, local UI preferences, graph rendering |
| Firebase Auth | Sign-in and identity tokens |
| Firestore client | Rule-governed profile, projects, saved items, feedback and subscriptions |
| Express | Bearer verification, input validation, privileged request/graph mutations, AI and GitHub calls |
| Firebase Admin | Server-side document transactions and FCM delivery |
| GitHub | Public repository discovery and profile/repository information |
| Gemini | Candidate ranking and graph generation, with server-side output validation |

The API uses JSON, a 256 KB body limit and a public health route. Authenticated routes derive the UID from the verified token. Direct Firestore calls are governed by rules; Admin SDK bypasses rules, making backend checks essential.

## Client organization
`lib/core/` contains configuration, networking, theme, shared widgets and services. `lib/features/` groups auth, developers, explore, growth, home, main, notifications, onboarding, profile, projects, recommendations, requests, saved and splash. Existing `presention` directory spelling is retained. Not every feature has identical layers; do not infer a strict universal clean-architecture contract.

## Deployment view
Flutter Android or Chrome → HTTPS Vercel backend and Firebase services. GitHub and Gemini are external dependencies. The production backend is the default, with a compile-time `BACKEND_URL` override. No local PC is required for normal cloud operation once deployed and configured.

## Source anchors
`devsync_backend/server.js`, `devsync_app/lib/core/config/backend_config.dart`, `devsync_app/lib/core/network/api_client.dart`, `devsync_app/firestore.rules`.
