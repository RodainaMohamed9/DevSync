# DevSync release candidate

## Architecture
Flutter uses Firebase Auth and Firestore for private profiles, public discovery and saved projects. Authenticated Express endpoints handle Gemini generation, GitHub discovery, collaboration mutations and notification delivery. Graph progress is server-owned at `users/{uid}/roadmaps/activeGraph`; legacy `active` remains separate. Graph generation validates ordered dependencies and objective counts. Revision checks protect replacement, progress and deletion.

## User journey
Sign in, complete profile and record skills; discover projects and developers; inspect listed skill coverage on native projects; open Growth Studio with skill gaps; generate a roadmap, complete prerequisites and objectives, explore documentation and public repositories. GitHub projects are learning resources, not native collaboration requests.

## API changes
POST /api/growth accepts schemaVersion 2 and optional focusSkills (untrusted learning preferences). POST /api/growth/graph/save uses expectedRevision; /progress uses revision, nodeId, index, done; /delete uses revision. All require verified authentication. No new paid service or package.

## Release gates
- Run node syntax checks and node --test tests/growth_graph.test.js.
- Run flutter analyze --no-fatal-infos and flutter test.
- Review and publish Firestore rules; test cross-user access denial and client graph writes denial.
- Deploy backend before testing new Flutter client. Test generation, replacement, deletion, reload, stale revisions and prerequisite enforcement on real accounts.
- Verify skill gap handoff, GitHub resources, light/dark themes, small screens and navigation.
- Test notifications with two physical devices and mobile data, computer off.
- Build Android APK; existing debug signing is not production store signing.

## Limitations
Skill coverage is exact normalized string overlap, not proof of expertise. Developer overlap is Jaccard similarity, not a teamwork prediction. GitHub search is metadata-based. Legacy roadmap is retained separately. iOS signing/APNs and web notification behavior require separate validation. In-memory rate limits are not distributed across serverless instances. No live credentials or device testing were available during this source revision.
