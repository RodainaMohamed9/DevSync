# Notifications

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Two channels, one event
Persistent inbox is the source of in-app history. FCM is a best-effort delivery channel. Disabling push does not prevent the server from writing an inbox record.

| Event | Recipient | Inbox navigation |
|---|---|---|
| created | Project owner / receiver | Incoming requests |
| accepted | Original sender | Sent requests |
| declined | Original sender | Sent requests |

The request transaction invokes `createInboxEvent`, which derives recipient and event ID from server-side data and creates the Firestore record atomically. Fields: requestId, event, projectTitle, senderName, createdAt, read=false; readAt added on reading. For response events, senderName is the original request sender, not necessarily the person who reviewed the request.

Flutter `InboxRepository` watches latest 100 records ordered by createdAt descending, filters malformed entries, scopes session by UID and verification, and marks unread items using a batch. The badge and All/Unread views are based on the loaded window; Mark all read applies to that window, not older unseen records. There is no historical backfill.

Push: client calls notification API separately after request mutation; server validates actor and state, claims event in `requests/{id}/notificationEvents/{event}`, then sends to registered devices when appropriate. The claim suppresses duplicate push attempts; a failed or interrupted claimed event is not automatically retried. Device tokens are managed separately from inbox state. A successful inbox update does not prove FCM delivery.

## Test evidence
Five backend inbox tests and three Flutter model tests passed. Developer reported a successful Chrome → emulator notification smoke test. Detailed foreground/background/tap/relaunch and multi-account test results remain to be recorded independently.

Sources: `devsync_backend/services/notification_inbox.js`, `routes/request_routes.js`, `routes/notification_routes.js`, `devsync_app/lib/features/notifications/`, `lib/core/services/notification_service.dart`.
