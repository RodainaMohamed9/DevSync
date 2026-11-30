# User flows

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## First launch and identity
```mermaid
flowchart TD
 A[Splash] --> B{Onboarding completed?}
 B -->|No| C[Onboarding or skip]
 B -->|Yes| D[Auth gate]
 C --> D
 D --> E{Signed in?}
 E -->|No| F[Login or signup]
 F --> D
 E -->|Yes| G{Profile complete?}
 G -->|No| H[Complete profile]
 H --> D
 G -->|Yes| I{Email verified?}
 I -->|No| J[Verification]
 J --> D
 I -->|Yes| K[Main workspace]
```

## Discovery to action
Native open project → details → assess readiness → send request if eligible, or save. External GitHub project → repository/issues link or save; no native request. Missing skills → Growth Studio focus → graph generation → save → objectives.

## Collaboration state machine
```mermaid
stateDiagram-v2
 [*] --> Pending: Eligible sender creates request
 Pending --> Accepted: Owner accepts open project
 Pending --> Declined: Owner declines
 Accepted --> [*]
 Declined --> [*]
```
A request cannot transition out of a reviewed state. Duplicate requests for the same sender/project are rejected, including older records. Acceptance is not a grant of GitHub permissions.

## Cross-device interaction
```mermaid
sequenceDiagram
 participant S as Sender client
 participant A as Express API
 participant F as Firestore
 participant R as Receiver client
 participant P as FCM
 S->>A: POST /api/requests
 A->>F: Transaction: validate, create request and inbox
 F-->>R: Live inbox and request snapshot
 A-->>S: 201 pending
 S->>A: POST /api/notifications/request-event
 A->>F: Authorize and claim push event
 A->>P: Send push (if enabled)
 P-->>R: Device notification
 R->>A: POST /api/requests/id/status
 A->>F: Transaction: review and sender inbox
 F-->>S: Status and inbox snapshot
 A-->>R: Updated status
 R->>A: Separate push event for response
 A->>P: Send response push (if enabled)
 P-->>S: Device notification
```
Push is a separate best-effort operation; inbox creation is atomic with the request change. See [notifications](10-notifications.md).

Sources: `lib/features/auth/`, `splash/`, `onboarding/`, `projects/`, `requests/` under the Flutter app; backend request and notification routes.
