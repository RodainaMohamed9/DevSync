<div align="center">

<img src="./docs/devsync-hero.svg" width="100%" alt="DevSync — connected developer collaboration network" />

# DevSync

### Find your next project. Find your people. Build what's next.

**An AI-powered developer collaboration and personalized growth platform.**

Discover meaningful opportunities, understand your skill gaps, connect with compatible developers, and turn a learning goal into an actionable roadmap — in one connected workspace.

![Flutter](https://img.shields.io/badge/Flutter-11182A?style=for-the-badge&logo=flutter&logoColor=38BDF8)
![Dart](https://img.shields.io/badge/Dart-11182A?style=for-the-badge&logo=dart&logoColor=38BDF8)
![Node.js](https://img.shields.io/badge/Node.js-11182A?style=for-the-badge&logo=nodedotjs&logoColor=86EFAC)
![Firebase](https://img.shields.io/badge/Firebase-11182A?style=for-the-badge&logo=firebase&logoColor=FBBF24)
![Gemini](https://img.shields.io/badge/Gemini_AI-11182A?style=for-the-badge&logo=googlegemini&logoColor=A5B4FC)

![Status](https://img.shields.io/badge/status-release_candidate-6366F1?style=flat-square)
![Tests](https://img.shields.io/badge/recorded_tests-42%2F42_passed-16A34A?style=flat-square)
![Coverage](https://img.shields.io/badge/measured_line_coverage-74.01%25-16A34A?style=flat-square)
![Analysis](https://img.shields.io/badge/analysis-0_errors_%7C_0_warnings-16A34A?style=flat-square)

[Product](#the-product) · [Features](#the-devsync-experience) · [Intelligence](#the-intelligence-engine) · [Growth Studio](#growth-studio) · [Architecture](#system-architecture) · [Setup](#getting-started) · [Quality](#engineering-quality)

</div>

---

## The product

Developers often face three disconnected challenges: finding relevant projects, finding the right collaborators, and knowing what to learn next. Browsing repositories alone does not explain whether an opportunity fits a developer's skills or how to close the gap.

DevSync connects those decisions into a single experience. It combines real project discovery, explainable recommendations, skill-based developer matching, collaboration requests and personalized learning paths.

> **Discover with intent. Match with context. Collaborate with confidence. Grow with direction.**

**Built for** computer science students, early-career developers, open-source contributors, and project owners looking for collaborators.

<img src="./docs/devsync-journey.svg" width="100%" alt="Discover, match, connect and build — the DevSync journey" />

## The DevSync experience

| 01 · Discover | 02 · Match |
| --- | --- |
| Explore native DevSync projects and public GitHub opportunities through one discovery interface. Search, filter, inspect requirements and save projects worth revisiting. | Receive personalized project recommendations with compatibility scores and reasons. Discover developers through shared and additional skills. |
| **03 · Collaborate** | **04 · Grow** |
| Publish and manage projects, send collaboration requests, review incoming requests, and follow responses through a persistent notification center. | Understand your project readiness, identify missing skills, generate an adaptive skill graph, complete objectives, and explore real GitHub repositories for practice. |

### Feature inventory

| Module | Implemented experience |
| --- | --- |
| Identity & onboarding | Animated splash, first-launch onboarding, email/password authentication, Google and GitHub sign-in, password reset, email verification and profile completion |
| Developer profile | Editable skills, experience level, biography, GitHub connection, repository information, linked accounts and discoverability preferences |
| Home | Personalized dashboard, recommended projects, developer matches, collaboration activity, growth progress preview and notification bell |
| Unified discovery | Native and GitHub project sources, source-aware filtering, normalized discovery models and duplicate repository handling |
| Project management | Create, edit, view, close and reopen owned projects; describe requirements, difficulty and contribution type |
| Personal recommendations | Gemini-assisted ranking, deterministic fallback, explanations, matching and missing skills, recommendation feedback |
| Developer matching | Skill-set similarity, shared skills and additional skills; discoverable public profiles |
| Project readiness | Deterministic skill coverage, missing-skill analysis and handoff to Growth Studio |
| Growth Studio | Personalized dependency graph, interactive roadmap, prerequisite-gated objectives, saved progress, replacement, deletion and real repository practice resources |
| Collaboration | Incoming and sent requests, pending/accepted/declined states, ownership validation and duplicate prevention |
| Notification center | Persistent inbox, unread badge, all/unread filters, mark-read actions, request-tab navigation and separate FCM delivery |
| Saved workspace | Save and remove native or GitHub projects for later exploration |
| Visual system | Consistent brand, custom intro animations, centralized theme tokens, light/dark modes and lazy-loaded navigation tabs |

**Two project sources, different purposes:** native DevSync projects support collaboration requests. Public GitHub repositories are external discovery and learning opportunities; DevSync does not claim to submit contributions or grant repository membership.

---

## The intelligence engine

DevSync uses three distinct matching mechanisms. A compatibility score is not a probability of acceptance, a proof of expertise, or a measured AI accuracy metric.

### 1. Hybrid project recommendations

The recommendation pipeline combines deterministic ranking and AI-assisted reasoning rather than depending on an LLM for every decision.

```mermaid
flowchart TD
    U[Verified developer profile] --> N[Normalize skills and experience]
    P[Native projects and GitHub opportunities] --> D[Validate and deduplicate candidates]
    N --> S[Deterministic shortlist]
    D --> S
    S --> C{Cached AI result?}
    C -->|Yes| R[Return cached recommendations]
    C -->|No| G[Gemini ranking]
    G --> V{Valid structured output?}
    V -->|Yes| A[Ranked recommendations and reasons]
    V -->|No or unavailable| F[Server rule-based fallback]
    A --> R2[Up to five recommendations]
    F --> R2
    R --> R2
```

The backend accepts at most 130 candidate projects, shortlists up to 30, and returns at most five recommendations. Gemini output is checked against known project IDs, uniqueness, score bounds and non-empty reasons. Successful AI results are cached for 15 minutes; in-flight requests are coalesced. Temporary AI failures are not cached as successful results. If the recommendation API is unavailable, the mobile client has its own local rule-based fallback.

**Deterministic server scoring**

```text
Skill score      = matched required skills / unique required skills × 100
Experience score = 100 (meets difficulty), 60 (one level below), 20 (two below)
Final score      = round(0.85 × skill score + 0.15 × experience score)
```

When experience is unknown, the score falls back to skill coverage. When skill requirements are absent, the server's deterministic score is zero. This formula describes the rule-based ranking, not the exact scoring formula of Gemini or the separate mobile fallback.

### 2. Developer compatibility

Developer-to-developer matching uses **Jaccard similarity** over normalized unique skill sets:

```text
Compatibility = round(|A ∩ B| / |A ∪ B| × 100)
```

For example, a developer with `Flutter, Dart, Git` and another with `Flutter, Dart, Firebase` share two of four unique skills: **50% similarity**. Additional skills such as Firebase can be shown as complementary experience. Profiles without shared skills are excluded from the current ranking.

### 3. Project readiness

Readiness is a separate, transparent skill-gap calculation, independent of Gemini:

```text
Readiness = round(matched unique requirements / all unique requirements × 100)
```

Example: a project requires Flutter, Dart, Firebase and REST APIs. A developer listing Flutter and Dart has **50% listed skill coverage**, with Firebase and REST APIs identified as learning gaps. The score is unavailable when requirements are empty. Missing skills can become focus preferences for roadmap generation.

---

## Growth Studio

**A learning path that understands prerequisites, not just a checklist.**

Growth Studio transforms the developer's profile, experience level, learning goal and optional focus skills into an interactive skill dependency graph. Each graph contains 8–15 distinct milestones, measurable objectives, practical tasks and an explanation of why each skill matters.

```mermaid
flowchart LR
    A[Programming foundations] --> B[State management]
    A --> C[API integration]
    B --> D[Testing]
    C --> E[Data persistence]
    D --> F[Integrated capstone]
    E --> F
    classDef root fill:#E0E7FF,stroke:#6366F1,color:#1E1B4B
    classDef node fill:#F1F5F9,stroke:#64748B,color:#0F172A
    classDef goal fill:#D1FAE5,stroke:#059669,color:#064E3B
    class A root
    class B,C,D,E node
    class F goal
```

*Illustrative dependency pattern only; actual generated graphs contain 8–15 nodes and are tailored to the selected learning goal.*

| Engineering concept | Implementation |
| --- | --- |
| Directed acyclic graph (DAG) | Dependencies must reference earlier nodes; invalid references, cycles and duplicate nodes are rejected. |
| Parallel learning paths | Validation requires branching or multiple roots and convergence into a single final capstone. |
| Objective-based progress | Each milestone has 2–4 distinct objectives. Completion is derived from checked objectives, not a manually entered percentage. |
| Prerequisite enforcement | The backend prevents progress on locked skills and rejects changes that would invalidate dependent progress. |
| Persistent roadmap | `users/{uid}/roadmaps/activeGraph` stores the graph, goal, revision and completed objective indexes. |
| Revision protection | Replacement, progress and deletion use transaction-based revision checks to reject stale clients. |
| Learn by building | Relevant public GitHub repositories provide real practice opportunities. |

Supported goals: Mobile Development, Backend Development, Frontend Development, AI & Data Science, and Explore my potential.

Unlike recommendation ranking, roadmap generation does not fabricate a fallback graph if the AI provider is unavailable; the UI can report the failure and the user can retry. The existing saved graph is separate from generation.

---

## Collaboration & real-time notifications

A collaboration request is a controlled business operation, not an unrestricted client-side database write.

```mermaid
stateDiagram-v2
    [*] --> Pending: Developer sends request
    Pending --> Accepted: Project owner accepts
    Pending --> Declined: Project owner declines
    Accepted --> [*]
    Declined --> [*]
```

```mermaid
sequenceDiagram
    participant A as Sender app
    participant B as Express backend
    participant D as Firestore
    participant R as Recipient app
    participant F as Firebase Cloud Messaging
    A->>B: POST /api/requests + ID token
    B->>B: Verify identity and validate request
    B->>D: Atomic transaction: request + inbox event
    D-->>B: Commit
    B-->>A: 201 Created
    D-->>R: Real-time inbox update
    A->>B: Separate notification event request
    B->>B: Check participant, status and event claim
    B->>F: Send push to eligible registered devices
    F-->>R: Push delivery when available
```

The same transactional inbox pattern applies when a request is accepted or declined. The inbox event ID is derived from the request ID and event type. It belongs to the correct recipient; the client can read its own entries and mark them read, but cannot create or delete events.

**Persistence and delivery are separate.** The saved request and its inbox event do not depend on notification permissions or successful push delivery. Push is best-effort, not a guaranteed delivery service. The current inbox exposes the latest 100 entries, with no historical backfill or pagination; selecting an entry opens the relevant Incoming or Sent requests tab.

---

## System architecture

DevSync follows a **feature-based layered architecture with BLoC/Cubit and the Repository Pattern**. It separates presentation, state management, data access and selected pure domain calculations. It does not claim strict Clean Architecture across every module.

```mermaid
flowchart LR
    subgraph CLIENT[Flutter client]
        UI[Widgets and screens] --> C[Cubit and state]
        C --> R[Repositories and services]
        C --> L[Pure domain calculations]
    end
    R --> AUTH[Firebase Authentication]
    R --> DB[(Cloud Firestore)]
    R -->|HTTPS and Firebase ID token| API[Node.js / Express on Vercel]
    API --> ADMIN[Firebase Admin SDK]
    ADMIN --> DB
    ADMIN --> FCM[Firebase Cloud Messaging]
    API --> GH[GitHub REST API]
    API --> AI[Gemini API]
    FCM -.-> UI
    DB -.->|Live snapshots| R
```

**Why both Firebase and a custom backend?** Firebase provides identity, document storage and real-time listeners. Express protects external API secrets and enforces sensitive server-side operations: AI generation, external discovery, collaboration mutations, graph validation and push delivery. Firestore rules protect permitted direct client operations; server-side Admin SDK operations require their own authorization checks.

### Technology stack

| Layer | Technologies |
| --- | --- |
| Client | Flutter, Dart, Material widgets, Android and browser development targets |
| State & UI | `flutter_bloc`, Equatable, Google Fonts, shared theme tokens |
| Identity | Firebase Auth, Google Sign-In, GitHub OAuth provider |
| Data | Cloud Firestore, typed models, real-time streams, transactions and composite indexes |
| Networking | Dart `http`, JSON serialization, Bearer authentication |
| Backend | Node.js 24.x, Express, Axios, Firebase Admin SDK |
| Intelligence | Gemini Flash-Lite endpoint, deterministic matching, validated DAG generation |
| Notifications | Firebase Cloud Messaging, Flutter Local Notifications |
| Device preferences & utilities | Shared Preferences, image_picker, url_launcher |
| Deployment | Vercel backend, Firebase services, Android APK build |
| Testing | Flutter Test, Dart analyzer, Node.js test runner, LCOV |

### Repository map

```text
DevSync/
├── devsync_app/
│   ├── lib/
│   │   ├── core/                  # Configuration, networking, services, theme
│   │   ├── features/
│   │   │   ├── auth/              # Authentication and profile completion
│   │   │   ├── developers/        # Public profiles and skill compatibility
│   │   │   ├── explore/           # Unified project discovery
│   │   │   ├── growth/            # Adaptive skill graph and learning resources
│   │   │   ├── home/              # Personalized dashboard
│   │   │   ├── main/              # Application navigation
│   │   │   ├── notifications/     # Persistent notification inbox
│   │   │   ├── onboarding/        # First-launch experience
│   │   │   ├── profile/           # Developer settings and identity
│   │   │   ├── projects/          # Project management and readiness
│   │   │   ├── recommendations/   # Hybrid project ranking and feedback
│   │   │   ├── requests/          # Collaboration workflow
│   │   │   ├── saved/             # Personal project collection
│   │   │   └── splash/            # Animated brand introduction
│   │   └── main.dart
│   ├── test/                      # Dart and widget tests
│   ├── firestore.rules
│   └── firestore.indexes.json
├── devsync_backend/
│   ├── config/                    # Firebase Admin initialization
│   ├── middleware/                # Authentication and request limits
│   ├── routes/                    # REST endpoints
│   ├── services/                  # Matching, AI, GitHub, graph, notifications
│   ├── tests/                     # Node.js tests
│   └── server.js
└── docs/                          # Technical and release documentation
```

### Firestore data model

| Path | Responsibility |
| --- | --- |
| `users/{uid}` | Private developer profile |
| `publicProfiles/{uid}` | Opt-in discoverable developer identity |
| `projects/{projectId}` | Native project metadata and ownership |
| `requests/{requestId}` | Collaboration participants and status |
| `users/{uid}/savedProjects/{savedId}` | User-scoped saved opportunities |
| `users/{uid}/recommendationFeedback/{feedbackId}` | Recommendation feedback and provenance |
| `users/{uid}/roadmaps/activeGraph` | Server-owned adaptive graph and progress |
| `users/{uid}/roadmaps/active` | Separate legacy roadmap format |
| `users/{uid}/notifications/{eventId}` | Persistent recipient-scoped inbox |
| `users/{uid}/devices/{deviceId}` | Registered push devices |
| `requests/{requestId}/notificationEvents/{event}` | Server-side push-event deduplication |

## API surface

All POST endpoints require a valid Firebase ID token from an email-verified account. `GET /health` is public. API credentials remain on the backend.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| GET | `/health` | Backend health check |
| POST | `/api/recommend` | Personalized project recommendations |
| POST | `/api/github/discover` | Public GitHub repository discovery |
| POST | `/api/growth` | Generate a learning roadmap; schema version 2 returns a graph |
| POST | `/api/growth/graph/save` | Save or replace a validated graph |
| POST | `/api/growth/graph/progress` | Update a milestone objective |
| POST | `/api/growth/graph/delete` | Delete the current revision of a saved graph |
| POST | `/api/requests` | Create a collaboration request |
| POST | `/api/requests/:requestId/status` | Accept or decline a pending request |
| POST | `/api/notifications/request-event` | Validate a collaboration event and attempt push delivery |

---

## Security by design

- Firebase ID tokens are verified server-side, including revocation checks and verified-email enforcement.
- Request participants and project ownership are derived and validated on the backend, rather than trusting a sender ID supplied by a client.
- Firestore rules isolate private account data, restrict project changes to owners and deny direct client writes to collaboration requests and active skill graphs.
- Deterministic request IDs, transactions and state validation prevent duplicate requests and unauthorized state transitions under the implemented workflow.
- Gemini and Firebase Admin credentials stay server-side. Structured AI output is validated before it is used.
- Input validation, session-change checks, bounded request sizes, rate limits and caches reduce malformed requests and unnecessary external calls.

These are implemented controls, not a claim of a completed security audit. Deployed rules and cross-account authorization require environment-specific verification. Process-local rate limits and caches are not distributed guarantees across Vercel instances.

## Engineering quality

Recorded local verification on **30 November 2026**, during release-candidate preparation:

| Check | Recorded result |
| --- | ---: |
| Flutter automated tests | 29 passed / 29 |
| Backend automated tests | 13 passed / 13 |
| Combined automated tests | **42 passed / 42** |
| Dart analyzer errors | 0 |
| Dart analyzer warnings | 0 |
| Flutter measured line coverage | **74.01%** (561 / 758 lines) |

Coverage refers only to the executable lines represented in the Flutter LCOV report, not the entire repository or the backend. Informational deprecation diagnostics remained. These are recorded test results, not live CI badges or a comprehensive end-to-end certification.

Test areas include profile parsing, developer matching, inbox event parsing, intro flow, discovery, skill readiness, graph dependencies and backend notification-event creation. The backend graph tests reject malformed graphs, including cycles, missing dependencies, duplicate nodes/skills/objectives and disconnected leaves.

A browser-to-Android-emulator notification scenario was reported working during development. Full authenticated roadmap lifecycle, cross-account rules testing, device performance, physical-device push behavior and final release signing remain release-validation tasks.

```bash
# Flutter — from devsync_app/
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter test --coverage

# Backend — from devsync_backend/
npm ci
node --test
```

## Getting started

### Prerequisites

- Flutter SDK compatible with the repository's Dart constraint (`^3.13.4`). The recorded test environment used Flutter 3.50.1 and Dart 3.14.0.
- Node.js 24.x and npm.
- Android SDK/emulator or a physical Android device; Chrome for browser testing.
- Access to the configured Firebase project, or a separate Firebase project with equivalent provider setup, configuration, rules and indexes.
- A Gemini API key for AI features; optional GitHub API token for server-side discovery.

### 1. Clone the repository

```bash
git clone https://github.com/RodainaMohamed9/DevSync.git
cd DevSync
```

Repository access is required if it is private.

### 2. Configure Firebase

Enable the appropriate Authentication providers (Email/Password, Google, GitHub), configure each target platform, and use the project's generated Firebase configuration. For a new Firebase project, regenerate platform options and configure OAuth callbacks and Android signing fingerprints as required. Review and deploy `devsync_app/firestore.rules` and `devsync_app/firestore.indexes.json` to the intended project before running authenticated scenarios. Configure Cloud Messaging for the target platform if testing push delivery.

### 3. Run the backend

From the repository root:

```bash
cd devsync_backend
npm ci
```

Create a local `.env` using `.env.example` as the template:

```dotenv
PORT=3000
GEMINI_API_KEY=
GITHUB_TOKEN=
FIREBASE_SERVICE_ACCOUNT_JSON=
```

Set the required credentials securely. Local Firebase Admin credentials can alternatively be provided through the ignored `service-account.json` file expected by the backend. Never commit API keys, service-account credentials or private signing keys.

```bash
node server.js
```

Verify the service at `http://localhost:3000/health`.

### 4. Run the Flutter client

From the repository root:

```bash
cd devsync_app
flutter pub get
flutter devices
```

Use the hosted backend (the app's default configuration):

```bash
flutter run --dart-define=BACKEND_URL=https://devsync-backend-eight.vercel.app
```

Or use the local backend on an Android emulator or Chrome respectively:

```bash
flutter run -d <android-device-id> --dart-define=BACKEND_URL=http://10.0.2.2:3000
flutter run -d chrome --web-port=8080 --dart-define=BACKEND_URL=http://localhost:3000
```

Replace `<android-device-id>` with a value from `flutter devices`. Local plain HTTP may require development-only network security configuration on Android. A real phone cannot use the emulator's `10.0.2.2` address; use the hosted HTTPS endpoint or an appropriately configured accessible development server. Keep the backend and app on the same Firebase project.

### 5. Build an Android APK

After validating the backend, deployed rules and release configuration:

```bash
flutter build apk --release --dart-define=BACKEND_URL=https://devsync-backend-eight.vercel.app
```

Output: `devsync_app/build/app/outputs/flutter-apk/app-release.apk` (when run from `devsync_app/`). A successful release-mode build is not equivalent to production store signing or a completed device acceptance test.

## Documentation

| Reference | Focus |
| --- | --- |
| [Release candidate notes](./docs/FINAL_RELEASE.md) | Architecture, graph APIs, release gates and limitations |
| [Notification center](./docs/NOTIFICATION_CENTER.md) | Transactional inbox, event ownership, delivery and validation |
| [Release checklist](./docs/RELEASE_CHECKLIST.md) | Build, verification and deployment steps |
| [Backend configuration template](./devsync_backend/.env.example) | Required and optional environment settings |
| [Firestore rules](./devsync_app/firestore.rules) | Client authorization policies |
| [Firestore indexes](./devsync_app/firestore.indexes.json) | Query index configuration |

## What's next

The current focus is release validation, not adding untested features. Future directions include paginated notification history, reliable server-driven push retries, distributed rate limiting, deeper semantic skill matching, scalable discovery, stronger automated authorization tests, performance profiling and validated iOS release support. These are proposed improvements, not existing functionality.

---

<div align="center">

### Good projects bring people together. Great tools help them grow.

**DevSync · Discover. Match. Collaborate. Grow.**

[Project repository](https://github.com/RodainaMohamed9/DevSync) · [Rodaina Mohamed](https://github.com/RodainaMohamed9)

</div>
