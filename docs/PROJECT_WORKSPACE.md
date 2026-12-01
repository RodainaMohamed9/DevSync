# DevSync project execution workspace

## Scope and application flow

The project owner's execution plan is separate from personal Growth Studio roadmaps. On Create Project, enter the project details, select **Design project plan**, add tasks manually or request an AI draft, confirm **Use this plan**, then publish. An initial non-empty plan and its project are created atomically by the backend. Projects without a draft retain the existing creation flow. On Edit Project or My Projects, open **Project workspace** to edit the shared plan. Project metadata editing and workspace editing are separate saves for existing projects.

Define each task's title, required role, description, acceptance criteria, skills, assignee and earlier prerequisites. A role can remain unassigned until the appropriate developer accepts a collaboration. The owner can assign only themselves or actual accepted collaborators. Accepted requests open the shared workspace, not a separate personal plan. Older requests and their responsibility notes are not deleted, but those notes are not automatically converted to tasks. New participants are discovered when the workspace is opened/refreshed or mutated.

Roadmap renders the real dependency DAG, Tasks includes a My tasks filter, Team shows accepted collaborators and opted-in public profiles, and Activity displays the last 30 updates. The Home My tasks screen aggregates assignments from up to 100 workspaces via the backend (manual refresh, not a global realtime listener). Workspace progress is approved tasks / total tasks, not an estimated percentage.

## Authorization and data consistency

The `projectWorkspaces/{projectId}` document is server-owned. It holds project context, member IDs, safe display names, tasks, revision, and bounded activity. Verified members can get their own workspace document and subscribe to it; client writes and listing are denied. Members are derived from existing accepted requests and project ownership. The backend revalidates membership, project state and revision on each mutation. Current accepted collaboration has no revoke operation; any future membership removal must update the workspace membership atomically before releasing a revoke feature. Up to 40 tasks and 200 request records per project are supported. Tasks must be in topological order, with unique IDs and dependencies referencing earlier tasks. Completed status is server-controlled; started tasks cannot be deleted or structurally edited.

Assigned developer: todo -> in_progress -> submitted. Owner: submitted -> done, or submitted -> in_progress with review note. A task cannot start or complete before prerequisites are approved. A project owner who is also assigned a task may submit and review their own work. A closed project is read-only for workspace mutations until reopened. Evidence is an optional GitHub PR/commit link; the backend validates URL structure, not ownership or contents of the referenced PR. Use public links only; do not share private data in shared workspace fields.

## Intelligence

AI planner receives the project form metadata, uses the existing server-side Gemini key, and returns an unassigned draft. It validates task structure before returning and never saves without owner confirmation. Do not send confidential project descriptions to AI. Skill assignment comparison uses only opted-in public profile skill labels for up to 30 team members; it is not verified competence and does not auto-assign. Learn to complete compares the current user's listed skills and task requirements, then opens the existing personalized Growth Studio with missing skills. The personal roadmap is separate and retains its existing preview/save protections.

## Discoverability and brand

`POST /api/profile/visibility` uses verified Firebase identity, reads the caller's own profile and writes an allowlisted public snapshot, normalizing legacy experience labels. It never copies email, private repository information, credentials or tokens. Existing public profile rules are not weakened. The private profile remains owner-only; a collaborator cannot bypass discovery opt-out. The client refreshes its ID token and shows the actual safe API error. Main App Bar retains DevSync across the five tabs and uses the existing SyncMark painter with current semantic colors. The launcher asset is unchanged.

## API surface

- `POST /api/project-workspaces/create` — atomic create with initial tasks, stable client-generated document ID.
- `POST /api/project-workspaces/suggest` — manual AI draft request; no data saved.
- `POST /api/project-workspaces/:projectId/open` — authorize and initialize or refresh shared workspace.
- `POST /api/project-workspaces/:projectId/plan` — owner saves tasks with expected revision.
- `POST /api/project-workspaces/:projectId/task` — authorized start/submit/approve/changes with expected revision.
- `POST /api/project-workspaces/mine` — tasks assigned to caller in existing workspaces.
- `POST /api/profile/visibility` — opt-in / opt-out only for caller.

## Release validation

1. Run `node --test` and syntax checks. Publish the merged Firestore rules and deploy the backend to Vercel before running the new UI. Preserve the existing Firebase project configuration and credentials.
2. Run `dart format lib test`, `flutter analyze --no-fatal-infos`, `flutter test` locally; no Flutter SDK was available in the preparation environment.
3. Use verified owner, accepted contributor and unrelated account: create a plan before publishing; edit assignments after acceptance; deny pending/unrelated access and direct writes; check revision conflict; test blocked task, start, submit, changes, approve, realtime update and reload; check activity and My tasks. Test public profile opt-in, opt-out and sanitized fields. Confirm old roadmaps, notifications and repository picker still work.
4. Test AI draft with live Gemini and verify invalid/failed suggestions leave the draft unchanged. Confirm Learn to complete uses actual skill gaps and preserves old personal roadmap until save. Check light/dark and narrow/large displays.

Local Node service tests are not evidence of Firestore emulator rules tests, authenticated endpoint integration, or real device UI verification. Chat and automatic GitHub webhook tracking remain future work.
