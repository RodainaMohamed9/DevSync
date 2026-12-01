# DevSync — redesigned workspace and Project Blueprint

Base repository reviewed: `5b98e512eb680057064ea8f178d8cee06ff09a25` (main). The replacement files were assembled from the previously supplied source archive and its release/notification overlays, then reviewed against the repository source. Some files have pre-format versions of the same source; inspect the diff before committing. Do not overwrite unrelated local changes.

## Interface changes

- Centralized light/dark color tokens, app bar, card, input, button and progress indicator styling. Existing color constant names are retained for source compatibility.
- Home now displays real recommendation and developer-match results already loaded by its Cubit, along with separate surfaces and a compact graph derived from the current saved plan. No new Home data source is introduced.
- Explore has an editorial header, independent source/level filters and synchronized search reset; cards are compact independent surfaces. Matches has a clarified compatibility explanation.
- Growth Studio has a graph/list switch, centered initial fit and zoom controls, orthogonal directional edges, a dotted background, and separate milestone counts and objective completion. The mini graph uses actual nodes and relationships, not sample data.
- Common authentication fields/buttons use stable sizing and theme-aware contrast. Other screens inherit the shared theme; this is not a pixel-perfect rebuild of every prototype frame. Native logo assets remain unchanged. Validate screen sizes, text scaling, keyboard behavior and theme contrast on real devices.

## Project Blueprint flow

Explore → GitHub project → Project details → Learn to build this → Generate blueprint → preview evidence and milestones → explicitly save/replace → Growth Studio. Current roadmap is untouched until the user saves. The existing revision check rejects stale replacements. A single active graph remains the product's storage model; no multi-roadmap library is introduced.

`POST /api/growth/project-blueprint` (verified Firebase bearer token)

```json
{"repository":"owner/repository"}
```

The server reads the caller's profile, validates the repository identifier, obtains public repository metadata and default branch ref from the fixed GitHub API, fetches bounded README/root/manifest evidence and language metadata, and invokes the existing Gemini graph generator with a repository-specific prompt. README and manifests are fetched at the resolved commit; language metadata is repository-level. Dependency names are extracted from root `package.json`, `pubspec.yaml` and `requirements.txt`. Other supported manifests are presence-only evidence. Files over 32 KiB, unreadable files, and unsupported files are skipped. No clone, shell command, dependency install, code execution, arbitrary URL fetch or private repo token is used. Repository text is untrusted prompt data; generated output is schema-validated, not independently verified for factual correctness.

The response uses the existing graph schema version 2 with optional `blueprint: {repository, commit, evidence}`. The existing save endpoint validates and preserves this metadata inside the `plan` object, and existing clients/roadmaps without it remain supported. Metadata on an owner-submitted plan is shape-validated, not signed proof of repository analysis. No new Firestore collection, rules or client write privileges are required. Existing progress/delete routes retain revision and prerequisite enforcement.

This is bounded, partial repository analysis, not a comprehensive code audit. README can be inaccurate, optional evidence may be unavailable, and nested monorepo manifests are not inspected. A public repository may change or become private; no private contents are retrieved. GitHub's unauthenticated API quota is limited; caching is process-local and 15 minutes, and generation shares the existing per-user rate limiter. No new paid service or dependency is required. If analysis/generation fails the old roadmap remains. Users should respect original repository licenses and create their own implementations.

## Validation

- Node syntax checks and `node --test`: 20/20 passed in the working container (Node 22); the repository targets Node 24. Seven new backend tests cover input validation, bounded decoding, manifest parsing, fixed public API/pinned evidence, private rejection, insufficient evidence and graph metadata validation. Test doubles are restricted to test files.
- Four Flutter tests are supplied for repository URL validation and blueprint serialization/compatibility. The container lacks Flutter/Dart, so analyzer, Flutter tests, visual rendering, device performance, and authenticated end-to-end GitHub/Gemini/Firebase requests have not been verified here. Run locally before release.
- Deploy backend before exercising the new endpoint in the production app. Confirm unauthenticated call returns 401; test a verified account with a real public repository, cancel preview, save, reload, objective completion, replacement conflicts and deletion. Verify normal career generation and all old flows remain working. Test rate-limited/unavailable GitHub/Gemini and account switching.
