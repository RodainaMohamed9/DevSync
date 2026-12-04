<div align="center">

<img src="./docs/devsync-hero.svg" width="100%" alt="DevSync — connected developer collaboration network" />

# DevSync

### Find your next project. Find your people. Build what's next.

**An AI-powered developer collaboration and personalized growth platform.**

Digital Egypt Pioneers Initiative (DEPI) · Flutter Development Track · Team 5 · 2026

Discover meaningful projects, find compatible developers, identify skill gaps, build personalized learning roadmaps, and execute projects together — in one connected experience.

![Flutter](https://img.shields.io/badge/Flutter-11182A?style=for-the-badge&logo=flutter&logoColor=38BDF8)
![Dart](https://img.shields.io/badge/Dart-11182A?style=for-the-badge&logo=dart&logoColor=38BDF8)
![Node.js](https://img.shields.io/badge/Node.js-11182A?style=for-the-badge&logo=nodedotjs&logoColor=86EFAC)
![Firebase](https://img.shields.io/badge/Firebase-11182A?style=for-the-badge&logo=firebase&logoColor=FBBF24)
![Gemini](https://img.shields.io/badge/Gemini_AI-11182A?style=for-the-badge&logo=googlegemini&logoColor=48C7AB)

![Status](https://img.shields.io/badge/status-release_candidate-078575?style=flat-square)
![Tests](https://img.shields.io/badge/recorded_tests-127%2F127_passed-16A34A?style=flat-square)
![AI resilience](https://img.shields.io/badge/AI-bounded_model_fallback-078575?style=flat-square)
![Analysis](https://img.shields.io/badge/analysis-0_errors_%7C_0_warnings-16A34A?style=flat-square)

[Product](#the-product) · [Features](#the-devsync-experience) · [Intelligence](#the-intelligence-engine) · [Growth Studio](#growth-studio) · [Workspace](#collaborative-project-workspace) · [Architecture](#system-architecture) · [Setup](#getting-started) · [Quality](#engineering-quality) · [Team](#team-5)

</div>

---

## The product

Developers often face three disconnected challenges: finding relevant projects, finding the right collaborators, and knowing what to learn next. Browsing repositories alone does not explain whether an opportunity fits a developer's skills or how to close the gap.

DevSync connects those decisions into a single experience. It combines real project discovery, explainable recommendations, skill-based developer matching, collaboration requests, shared project execution and personalized learning paths.

> **Discover with intent. Match with context. Collaborate with confidence. Grow with direction.**

**Built for** computer science students, early-career developers, open-source contributors, and project owners looking for collaborators.

A typical journey starts with a developer's skills and goals. DevSync recommends relevant opportunities, explains skill coverage, turns gaps into a practical learning plan, and gives accepted collaborators a shared place to plan, communicate and deliver work.

<img src="./docs/devsync-journey.svg" width="100%" alt="Discover, match, connect and build — the DevSync journey" />

## The DevSync experience

| 01 · Discover | 02 · Match |
| --- | --- |
| Explore native DevSync projects and public GitHub opportunities through one discovery interface. Search, filter, inspect requirements and save projects worth revisiting. | Receive personalized project recommendations with compatibility scores and reasons. Discover developers through shared and additional skills. |
| **03 · Collaborate** | **04 · Grow** |
| Publish and manage projects, send collaboration requests, review incoming requests, turn accepted collaborations into shared execution plans, and follow responses through a persistent notification center. | Understand your project readiness, identify missing skills, choose a technology path, master a concept or generate a repository-aware blueprint; complete prerequisite-gated objectives and practice with real GitHub repositories. |

### Feature inventory

| Module | Implemented experience |
| --- | --- |
| Identity & onboarding | Animated splash, first-launch onboarding, email/password authentication, Google and GitHub sign-in, password reset, email verification and profile completion |
| Developer profile | Editable skills, experience level, biography, GitHub connection, repository information, linked accounts, discoverability preferences and explicit consent for uploaded public photos |
| Home | Personalized dashboard, recommended projects, developer matches, collaboration activity, growth progress preview and notification bell |
| Unified discovery | Native and GitHub project sources, source-aware filtering, normalized discovery models and duplicate repository handling |
| Project management | Create, edit, view, close, reopen and permanently delete owned native projects; configure requirements, difficulty, contribution type and shared execution plans |
| GitHub repository library | Browse and search public repositories, optionally view own private repositories through explicit GitHub authorization, and select a public repository to prefill project metadata |
| Personal recommendations | Gemini-assisted ranking, deterministic fallback, explanations, matching and missing skills, recommendation feedback |
| Developer matching | Skill-set similarity, shared skills and additional skills; discoverable public profiles |
| Project readiness | Deterministic skill coverage, missing-skill analysis and handoff to Growth Studio |
| Growth Studio | Technology paths, concept mastery and public-repository blueprints; interactive dependency graphs, milestone list, prerequisite-gated objectives, progress, replacement and deletion |
| Collaboration | Incoming and sent requests, pending/accepted/declined states, ownership validation and duplicate prevention |
| Project workspace | Owner-defined or AI-drafted plans, task assignments, dependencies, submission evidence, owner review, personal task list, team, activity and live workspace progress |
| Team chat | Member-only real-time messaging, server-authorized sends, private JPEG/PNG attachments and read receipts |
| Notification center | Persistent collaboration inbox, FCM for collaboration, derived in-app chat summaries, recent unread badges and mark-read actions |
| Saved projects | Save and remove native or GitHub projects for later exploration |
| Visual system | Consistent brand, custom intro animations, centralized theme tokens, light/dark modes, bounded responsive layouts, adaptive bottom navigation / navigation rail and centralized typed named routes |

**Two project sources, different purposes:** native DevSync projects support collaboration requests. Public GitHub repositories are external discovery and learning opportunities; DevSync does not claim to submit contributions or grant repository membership.

---

## Team 5

| Team member | Presentation and module review responsibility |
| --- | --- |
| Rodaina Mohamed | Product vision, system architecture, technical integration, home dashboard, hybrid recommendations, developer matching and project readiness |
| Habiba Ali | Authentication, onboarding, developer profile, unified discovery, GitHub repository library, saved projects and project management |
| Nouran Abdelazeem | Growth Studio, technology learning paths, concept mastery, interactive skill dependency graphs, objectives and progress, repository-aware blueprints |
| Shaza Nader | Localization and RTL, collaboration requests, notification center, shared workspace, task lifecycle, live team chat, engineering quality and future development |

These are presentation and module review responsibilities, not claims of exclusive historical code authorship. Shaza contributed localization and Nouran contributed chat, as reported by the team; Rodaina coordinates integration and repository updates.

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
    classDef root fill:#DFE9FF,stroke:#345DE7,color:#172033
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

### Choose how to learn

| Path | Personalization |
| --- | --- |
| Career goal | Mobile, backend, frontend, AI & data science, or explore my potential |
| Technology path | Field, selected or custom technology, optional language, objective and focus skills |
| Concept mastery | Selected or custom concept and learning objective |
| Project blueprint | Public GitHub repository URL or `owner/repository`; bounded repository metadata, languages, README, manifests and tree evidence inform the plan |

Blueprint generation analyzes public repository context at a resolved reference without executing repository code. Repository text is untrusted input. Private repositories are not sent to Gemini through this workflow. Generated plans are previews: saving or replacing an active graph requires explicit confirmation; failed generation or cancellation does not overwrite progress. Structural validation does not guarantee the factual accuracy of AI learning advice.

See [personalized learning paths](./docs/LEARNING_PATHS.md) and [repository-aware blueprints](./docs/PROJECT_BLUEPRINT_AND_REDESIGN.md).

### AI resilience and graceful failure

The 4 December 2026 backend update adds configurable Gemini model fallback to both learning-path generation and project blueprints. Both endpoints share `generateGrowth` and the same output-validation pipeline.

```mermaid
flowchart TD
    A[Learning goal or public repository context] --> B[Configured primary Gemini model]
    B -->|Transient provider error and time remains| C[Configured fallback Gemini model]
    B -->|Response| D[JSON and graph validation]
    C -->|Response| D
    D -->|Valid| E[Unsaved roadmap preview]
    D -->|Repairable graph error and budget remains| F[One bounded repair attempt]
    F --> D
    C -->|Provider unavailable| G[Actionable error; saved roadmap unchanged]
    D -->|Invalid after repair or budget exhausted| G
```

- `GEMINI_MODEL` and `GEMINI_FALLBACK_MODEL` select the primary and alternative models; current code defaults are `gemini-3.5-flash-lite` and `gemini-3.8-flash`.
- Eligible transient failures include HTTP 408, 500, 502, 503 and 504 and selected network errors. A model switch uses a short randomized delay. There are at most three provider calls, one graph-repair attempt and a nominal 25-second generation budget, with each request capped at 12 seconds or the remaining budget.
- Quota, authorization and safety failures are not automatically retried. The backend still checks structured output and graph constraints; it does not return fabricated learning data. Existing saved progress is unaffected by failed generation.
- A regression test simulates a 503 on the first model and a successful validated response on the fallback. Live provider recovery and access to the configured models must be verified with the deployment's own API key; this is not a guarantee against provider-wide outages.

Project recommendations have their separate deterministic fallback; the configurable model switch described here applies to Growth Studio and project blueprints, not every AI endpoint.

---

## Collaborative project workspace

**Move from finding collaborators to building together.**

A native project can be published with an initial execution plan. Owners can design tasks manually or request an AI-generated draft and review it before saving. Accepted collaborators access the same workspace rather than independent copies of the plan.

```mermaid
stateDiagram-v2
    [*] --> Todo
    Todo --> InProgress: Assignee starts after prerequisites are approved
    InProgress --> Submitted: Assignee submits work
    Submitted --> Done: Owner approves
    Submitted --> InProgress: Owner requests changes
    Done --> [*]
```

| Capability | Implementation |
| --- | --- |
| Project plan | Owner defines tasks, roles, descriptions, acceptance criteria, required skills and dependencies; up to 40 tasks per workspace |
| Assignment | Assign only the owner or accepted collaborators; roles can remain unassigned; skill-based suggestions do not auto-assign |
| Dependencies | Tasks follow a validated dependency DAG; prerequisites must be approved before dependent work can proceed |
| Review | Assignee starts/submits; owner approves or requests changes; optional GitHub PR/commit evidence is URL-validated, not verified against repository contents |
| Progress | Approved tasks / total tasks; real-time workspace document updates and revision-checked mutations |
| Personal tasks | My Tasks aggregates assignments from up to 100 workspaces, with live updates for listed workspaces |
| Team and activity | Safe participant display data, opt-in public profiles, latest 30 activity entries |
| Learn to complete | Missing listed skills can become focus skills in a separate personal learning roadmap |

Closing a project makes workspace mutations read-only until reopened. Project owners can also **permanently delete a native project** after confirmation. The owner-authorized Firestore transaction removes the project, its workspace, embedded tasks and activity, associated requests and known notification events, cross-user native saved entries and recommendation feedback. It rejects operations exceeding 400 unique delete writes or bounded reference queries rather than committing partial cleanup.

Independent GitHub repositories, external discovery entries, user accounts and personal learning roadmaps are not deleted. Already-delivered OS notifications, offline caches and external backups cannot be recalled; unknown historical subcollections are outside the implemented cleanup schema. Live native-project guards and listeners help remove stale visible records on connected clients.

See [workspace design](./docs/PROJECT_WORKSPACE.md) and [permanent deletion](./docs/PROJECT_DELETION.md).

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

## Secure team messaging

Messages are stored at `projectWorkspaces/{projectId}/messages/{messageId}`; private attachments are stored at `projectWorkspaces/{projectId}/chatAttachments/{messageId}`. `POST /api/project-workspaces/:projectId/chat/messages` verifies identity, project membership and open status, derives sender information server-side and supports idempotent retries. Client rules restrict reads to verified members and allow only the caller's read receipt to be added; client message creation is denied. New JPEG/PNG attachments are capped at 128 KiB (up to 2048 × 2048 pixels) and stored in Firestore, not public Storage URLs. The chat view loads the latest 200 messages; the in-app chat unread count is bounded to the latest 30 per room. Chat push notifications are not implemented; collaboration FCM is separate. Permanent deletion includes new chat documents and attachments within the current 400-write / 4 MiB attachment budget. Legacy Storage objects and larger deletions require separate handling.

Arabic/English localization includes persisted language, RTL layout, directional graph ordering and selected notification/tooltips translations. Full visual and translation acceptance remains pending. Device Preview is opt-in and disabled in release.

See [chat stabilization](./docs/CHAT_STABILIZATION.md) for details and acceptance checks.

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

**Why both Firebase and a custom backend?** Firebase provides identity, document storage and real-time listeners. Express protects external API secrets and enforces sensitive server-side operations: AI generation, external discovery, collaboration mutations, graph validation, public profile publishing, shared workspace mutations, permanent project deletion and push delivery. Firestore rules protect permitted direct client operations; server-side Admin SDK operations require their own authorization checks.

### Adaptive navigation and layout

Flutter named routes are centralized in `core/routes/app_routes.dart` and `core/routes/app_router.dart`, with typed helpers, validated arguments, typed return values and session-aware protected screens. The root splash/onboarding/auth gate and stateful tab structure remain separate. This is not GoRouter, and deep-link restoration of argument-dependent pages after a browser reload is not implemented.

`core/layout/responsive_layout.dart` centralizes window breakpoints, bounded reference metrics, content frames and adaptive actions. Navigation uses a rail from 840 logical pixels when height is at least 500; at 1200 pixels the rail expands. Otherwise, bottom navigation is retained. Authentication and internal content use maximum widths; narrow layouts can stack actions vertically. Actual MediaQuery window metrics, system insets and text scaling remain intact. Responsive primitives have automated tests; full physical-device and browser-layout acceptance remains a separate validation step.

### Local storage and caching

- **SharedPreferences:** persists lightweight preferences, including theme selection and first-launch onboarding completion.
- **Firebase Authentication SDK:** manages session persistence and obtains ID tokens; the app does not manually store ID tokens in SharedPreferences.
- **Cloud Firestore:** authoritative shared application data with live snapshots and SDK caching capabilities. No separate Hive/SQLite database or complete offline-first synchronization layer is implemented.
- **In-memory caching:** external GitHub discovery results use a 10-minute client TTL, and successful server AI recommendation results use a 15-minute TTL. Native discovery TTL caching is disabled after the deletion-consistency update. Process-local caches and rate limits do not provide cross-instance guarantees.

### GitHub integration and privacy

Public repository discovery and the profile repository library are distinct from GitHub account linking. The library supports search and pagination; selecting a public repository can prefill empty project metadata. Optional private repository browsing requires explicit reauthentication with GitHub's broad `repo` OAuth scope (which grants write permissions even though DevSync uses read-only requests). Private entries and access tokens are not published to Firestore or sent to Gemini, and private entries cannot be imported through the picker. Manual links should not contain confidential data. DevSync does not create GitHub commits, grant repository membership, or delete GitHub repositories. A narrower GitHub App permission model remains future work.

### Technology stack

| Layer | Technologies |
| --- | --- |
| Client | Flutter, Dart, Material widgets, Android and browser development targets |
| State & UI | `flutter_bloc`, Equatable, Google Fonts, shared theme tokens |
| Identity | Firebase Auth, Google Sign-In, GitHub OAuth provider |
| Data | Cloud Firestore, typed models, real-time streams, transactions and composite indexes |
| Networking | Dart `http`, JSON serialization, Bearer authentication |
| Backend | Node.js 24.x, Express, Axios, Firebase Admin SDK |
| Intelligence | Gemini API, configurable model fallback for growth generation, deterministic matching, validated DAG generation |
| Notifications | Firebase Cloud Messaging, Flutter Local Notifications |
| Device preferences & utilities | Shared Preferences, image_picker, url_launcher |
| Deployment | Vercel backend, Firebase services, Android APK build |
| Testing | Flutter Test, Dart analyzer, Node.js test runner, LCOV |

### Repository map

```text
DevSync/
├── devsync_app/
│   ├── lib/
│   │   ├── core/                  # Configuration, networking, services, routes, layout, theme
│   │   ├── features/
│   │   │   ├── auth/              # Authentication and profile completion
│   │   │   ├── chat/              # Member-only team messaging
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
│   │   │   ├── splash/            # Animated brand introduction
│   │   │   └── workspace/         # Shared plans, tasks, dependencies and review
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
| `publicProfilePhotos/{uid}` | Explicitly opted-in uploaded public avatar; separate from private account data |
| `projectWorkspaces/{projectId}` | Server-managed plan, tasks, participants, revision and activity |
| `projectWorkspaces/{projectId}/messages/{messageId}` | Member-only chat messages and receipts |
| `projectWorkspaces/{projectId}/chatAttachments/{messageId}` | Private, bounded chat image attachments |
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
| POST | `/api/growth/project-blueprint` | Generate a public-repository-informed graph preview |
| POST | `/api/growth/graph/save` | Save or replace a validated graph |
| POST | `/api/growth/graph/progress` | Update a milestone objective |
| POST | `/api/growth/graph/delete` | Delete the current revision of a saved graph |
| POST | `/api/requests` | Create a collaboration request |
| POST | `/api/requests/:requestId/status` | Accept or decline a pending request |
| POST | `/api/requests/:requestId/workspace` | Legacy accepted-request responsibility notes |
| POST | `/api/project-workspaces/create` | Create a project with its initial execution plan atomically |
| POST | `/api/project-workspaces/suggest` | Generate an unsaved AI task-plan draft |
| POST | `/api/project-workspaces/:projectId/open` | Authorize and initialize or refresh the shared workspace |
| POST | `/api/project-workspaces/:projectId/plan` | Owner saves a revision-checked plan |
| POST | `/api/project-workspaces/:projectId/task` | Authorized task lifecycle mutation |
| POST | `/api/project-workspaces/:projectId/chat/messages` | Server-authorized, idempotent chat send |
| POST | `/api/project-workspaces/mine` | Fetch workspaces with the caller's assigned tasks |
| POST | `/api/project-workspaces/:projectId/delete` | Owner-authorized atomic native-project deletion |
| POST | `/api/profile/visibility` | Publish or remove caller's discoverable profile and photo consent |
| POST | `/api/profile/refresh` | Refresh the caller's published profile |
| POST | `/api/notifications/request-event` | Validate a collaboration event and attempt push delivery |

---

## Security by design

- Firebase ID tokens are verified server-side, including revocation checks and verified-email enforcement.
- Request participants and project ownership are derived and validated on the backend, rather than trusting a sender ID supplied by a client.
- Firestore rules isolate private account data, restrict project changes to owners and deny direct client writes to collaboration requests and active skill graphs.
- Deterministic request IDs, transactions and state validation prevent duplicate requests and unauthorized state transitions under the implemented workflow.
- Gemini and Firebase Admin credentials stay server-side. Structured AI output is validated before it is used.
- Workspace reads are limited to verified participants; task transitions, assignment and deletion are authorized on the server with transaction/revision safeguards.
- Public profiles are server-published from allowlisted fields; uploaded photos require separate explicit consent. Private account data and tokens are excluded.
- Saved native references and feedback are guarded against recreation after deletion; collection-group indexes support cross-user cleanup.
- Input validation, session-change checks, bounded request sizes, rate limits and caches reduce malformed requests and unnecessary external calls.

These are implemented controls, not a claim of a completed security audit. Deployed rules and cross-account authorization require environment-specific verification. Process-local rate limits and caches are not distributed guarantees across Vercel instances.

## Engineering quality

Recorded release-candidate verification, **3–4 December 2026** (separate developer-machine runs; Flutter after the RTL patch, backend after dependency remediation):

| Check | Recorded result |
| --- | ---: |
| Flutter automated tests (developer machine) | 57 passed / 57 |
| Backend automated tests (developer machine) | 70 passed / 70 |
| Combined recorded automated tests | **127 passed / 127** |
| Dart analyzer errors | 0 |
| Dart analyzer warnings | 0 |
| Dart analyzer informational diagnostics | 74 |
| npm audit / production audit (recorded) | 0 vulnerabilities |
| Historical Flutter measured line coverage (1–2 Dec; not remeasured) | 30.66% (766 / 2,498 lines) |

The subsequent Gemini fallback commit adds a regression test for simulated HTTP 503 recovery. A fresh full-suite result after that commit has not been recorded here; the table and badges intentionally retain the last documented run rather than assuming all new tests pass.

The LCOV figure measures only executable lines represented in the Flutter coverage report, not the entire repository or backend. Earlier coverage figures used a smaller measured scope and should not be presented as current coverage. The latest recorded tests are passing, including chat, localization, route validation and RTL regression tests, but substantial code remains untested. These badges are recorded results, not live CI or a claim of end-to-end certification.

Flutter regression tests cover profile parsing, developer matching, routing contracts, shared headers, first-launch behavior, notification parsing, learning preferences, repository models, project blueprints and responsive layout primitives. Backend tests cover graph validation, AI generation handling, task-plan authorization and validation, public profile sharing, notification-event construction and bounded atomic deletion, using test doubles where appropriate. They do not establish live Firebase/Gemini integration or Firestore Rules emulator coverage.

A prior Android release-mode APK was built successfully (57.7 MB before the final responsive and deletion updates); the developer subsequently reported a successful live project deletion. Full cross-account deletion cleanup, viewport/device acceptance, authenticated workspace lifecycle, physical-device push delivery and final release signing remain validation tasks unless separately recorded. No final APK size or build success is claimed for the latest source until rebuilt.

```bash
# Flutter — from devsync_app/
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter test --coverage

# Backend — from devsync_backend/
npm ci
npm test
# Equivalent direct test command: node --test tests/*.test.js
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

Enable the appropriate Authentication providers (Email/Password, Google, GitHub), configure each target platform, and use the project's generated Firebase configuration. For a new Firebase project, regenerate platform options and configure OAuth callbacks and Android signing fingerprints as required. Review and deploy `devsync_app/firestore.rules` and `devsync_app/firestore.indexes.json` to the intended project before running authenticated scenarios. Configure Cloud Messaging for the target platform if testing push delivery. The deletion workflow also needs collection-group single-field ascending indexes for `projectId` in `savedProjects` and `recommendationFeedback`. After reviewing the target project, deploy from `devsync_app/` using Firebase CLI:

```bash
firebase deploy --config firebase.project-deletion.json --project <firebase-project-id> --only firestore:rules,firestore:indexes
```

Retain unrelated existing indexes if prompted and wait for required indexes to become ready. For a new environment use its own Firebase project ID; do not publish to an unintended project.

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
# Optional overrides for Growth Studio / Project Blueprint:
GEMINI_MODEL=gemini-3.5-flash-lite
GEMINI_FALLBACK_MODEL=gemini-3.8-flash
GITHUB_TOKEN=
FIREBASE_SERVICE_ACCOUNT_JSON=
```

Set the required credentials securely. For Vercel, set the same variables in the intended deployment environment and redeploy after changing them. Verify the configured Gemini models are accessible to your API project before relying on fallback. See the [official Gemini model catalog](https://ai.google.dev/gemini-api/docs/models). Local Firebase Admin credentials can alternatively be provided through the ignored `service-account.json` file expected by the backend. Never commit API keys, service-account credentials or private signing keys.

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
| [Chat stabilization](./docs/CHAT_STABILIZATION.md) | Secure chat, private attachments, membership and acceptance checks |
| [Release candidate notes](./docs/FINAL_RELEASE.md) | Architecture, graph APIs, release gates and limitations |
| [Notification center](./docs/NOTIFICATION_CENTER.md) | Transactional inbox, event ownership, delivery and validation |
| [Release checklist](./docs/RELEASE_CHECKLIST.md) | Build, verification and deployment steps |
| [Personalized learning paths](./docs/LEARNING_PATHS.md) | Technology and concept path preferences and validation |
| [Project blueprint & redesign](./docs/PROJECT_BLUEPRINT_AND_REDESIGN.md) | Repository evidence, graph generation and UI changes |
| [Repository library](./docs/COLLABORATION_AND_REPOSITORY_LIBRARY.md) | GitHub browsing and legacy collaboration notes |
| [Project workspace](./docs/PROJECT_WORKSPACE.md) | Current shared execution plans, roles, tasks and authorization |
| [Permanent project deletion](./docs/PROJECT_DELETION.md) | Atomic cleanup scope, safety bounds and deployment |
| [Public profile and photo sharing](./docs/COMPACT_EXPLORE_PHOTO_SHARING.md) | Discoverability, photo consent and compact discovery |
| [Route and header design](./docs/ROUTE_HEADER_PUBLIC_PROFILE.md) | Shared header and public-profile design notes |
| [Navigation](./docs/NAVIGATION.md) | Centralized named routes and session behavior |
| [Backend configuration template](./devsync_backend/.env.example) | Required and optional environment settings |
| [Firestore rules](./devsync_app/firestore.rules) | Client authorization policies |
| [Firestore indexes](./devsync_app/firestore.indexes.json) | Query index configuration |

> Some feature notes describe earlier implementation stages. Use this README and the current source for the release-candidate behavior, particularly the shared workspace, removed authentication app bars, deletion and test counts.

## What's next

The current focus is release validation, not adding untested features. Future directions include paginated notification history, reliable server-driven push retries, distributed rate limiting, deeper semantic skill matching, scalable discovery, stronger automated authorization and integration tests, broader test coverage, a resumable administrative deletion process for large projects, least-privilege GitHub access, performance profiling and validated iOS release support. These are proposed improvements, not existing functionality.

---

<div align="center">

### Good projects bring people together. Great tools help them grow.

**DevSync · Discover. Match. Collaborate. Grow.**

[Project repository](https://github.com/RodainaMohamed9/DevSync) · DEPI Team 5

</div>
