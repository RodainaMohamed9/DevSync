# Contributing to DevSync

Discuss scope with maintainers before adding features. Use a focused branch for future changes; keep commits small and descriptive. Preserve existing architecture and use real provider data in production. Test fixtures belong in tests. Do not commit `.env`, service-account JSON, credentials, build outputs or local Kotlin caches.

Before review: format Dart changes, run `flutter analyze --no-fatal-infos`, `flutter test`, `node --test` for backend changes, and `git diff --check`. Document API or Firestore schema changes alongside implementation. For authorization changes include negative tests using isolated accounts or an emulator. For UI changes include actual screenshots and accessibility/overflow checks. Do not claim unsupported platform verification.

Avoid force-pushing shared history. Obtain approval before production deploys and verify Firebase rule changes separately. See [documentation](docs/INDEX.md).
