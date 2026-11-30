# Database design

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

Cloud Firestore is document-oriented; the diagram is a logical relationship model, not a relational schema or foreign-key enforcement mechanism.

```mermaid
erDiagram
  USER ||--o{ PROJECT : owns
  USER ||--o{ REQUEST : sends
  USER ||--o{ REQUEST : receives
  PROJECT ||--o{ REQUEST : targets
  USER ||--o{ SAVED_PROJECT : saves
  USER ||--o{ NOTIFICATION : receives
  USER ||--o{ DEVICE : registers
  USER ||--o| PUBLIC_PROFILE : publishes
  USER ||--o{ ROADMAP : owns
  USER ||--o{ FEEDBACK : records
  REQUEST ||--o{ NOTIFICATION_EVENT : tracks
```

| Path | Key data / purpose | Write boundary |
|---|---|---|
| `users/{uid}` | UID, profile, skills, level, account state/preferences | Owner, restricted fields |
| `publicProfiles/{uid}` | Discoverable projection of developer profile | Verified owner |
| `projects/{projectId}` | Owner ID/name, title, description, required skills, difficulty, contribution type, repository URL, status, timestamps | Verified owner with validation |
| `requests/{requestId}` | Sender/receiver, project ID/title, sender name, status, created/updated timestamps | Backend only |
| `users/{uid}/savedProjects/{savedId}` | Source-aware project snapshot, repository metadata, savedAt | Verified owner create/delete |
| `users/{uid}/roadmaps/active` | Legacy plan, goal, completed indices, updatedAt | Verified owner under legacy rules |
| `users/{uid}/roadmaps/activeGraph` | Goal, plan, revision, completed objective map, updatedAt | Backend only |
| `users/{uid}/notifications/{id}` | Request ID, event, project title, sender name, createdAt, read, optional readAt | Server creates; owner marks read |
| `users/{uid}/devices/{token}` | FCM token, platform, updatedAt | Verified owner |
| `users/{uid}/recommendationFeedback/{id}` | Project/source, recommendation source/version, score, liked, timestamps | Verified owner, restricted update |
| `requests/{requestId}/notificationEvents/{event}` | Push event processing status, delivery result and timestamps | Backend only |

IDs: requests hash JSON `[senderId, projectId]`; inbox items hash `[requestId, event]`. Graph revisions use UUIDs. Firestore server timestamps are used for persisted event time and read operations.

## Composite indexes
`projects`: status ASC + createdAt DESC; ownerId ASC + createdAt DESC. `requests`: receiverId ASC + createdAt DESC; senderId ASC + createdAt DESC; senderId ASC + projectId ASC. Notification inbox uses a single-field createdAt descending query (latest 100).

## Consistency
Transactions bind request mutations to inbox creation. Graph revision checks prevent stale replacement and progress. No SQL joins or automatic cascading deletes are implied. Saved projects are snapshots rather than a guaranteed live mirror.

Sources: `devsync_app/firestore.rules`, `devsync_app/firestore.indexes.json`, backend request and growth routes, `services/notification_inbox.js`.
