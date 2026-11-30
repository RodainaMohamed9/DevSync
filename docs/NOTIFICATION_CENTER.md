# Notification center

New collaboration requests and accepted/declined responses create a server-owned inbox event in the same Firestore transaction as the request mutation. Push delivery is still handled by the existing notification endpoint. Inbox persistence does not depend on push permission or delivery success.

Path: `users/{uid}/notifications/{eventId}`. IDs are deterministic hashes of request ID and event. Clients can read their own inbox and mark entries read; no client can create or delete events. The bell, filters and mark-all action cover the latest 100 entries. No historical backfill or older-page browsing is provided. Opening an entry marks it read and navigates to the Incoming or Sent tab, not an individual request detail page.

Deploy the merged Firestore rules, then the updated backend, then the app. Test with two verified accounts: create a project, request collaboration, see owner inbox and badge, open and verify read persistence, accept and verify sender inbox, repeat on another project for decline. Disable push and verify inbox still records new events. Confirm unauthorized reads/writes using the Firestore emulator. Existing notification API and push preferences are unchanged.
