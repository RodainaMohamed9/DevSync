# Growth Studio

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Purpose and generation
Growth Studio turns declared skills and a learning goal into a structured prerequisite graph. Goals: Mobile Development, Backend Development, Frontend Development, AI & Data Science, Explore my potential. Optional focus skills prioritize project gaps. Gemini output uses a structured response schema, temperature 0.2 and max output tokens 8192. Non-STOP or invalid JSON responses are rejected; generation failure returns a temporary error.

## Schema v2
`schemaVersion: 2`, `title`, `insight`, `steps[]`. Nodes contain `id`, `skill`, `reason`, `task`, `dependencies[]`, `objectives[]`. 8–15 nodes, up to four dependencies, two to four distinct objectives. IDs are unique lowercase slugs (max 32 chars), skills unique case-insensitively. Dependencies must reference earlier nodes, eliminating cycles. Server requires one terminal capstone, a converging node and parallel paths. Text limits: title 100, insight 600, skill 80, reason 300, task 400, objective 160.

```mermaid
flowchart TD
 A[Foundations] --> B[Branch A]
 A --> C[Branch B]
 B --> D[Practice A]
 C --> E[Practice B]
 D --> F[Integration]
 E --> F
 F --> G[Validation]
 G --> H[Capstone]
```
Illustrative topology, not a generated user plan.

## Persistence and progress
Generation is separate from saving. Save validates full plan and checks expectedRevision in a transaction; replacement creates a new revision and clears progress. `completed` maps node IDs to sorted zero-based objective indices. A node is complete when all its objectives are checked. A node is available when all direct prerequisites are complete. Progress = completed valid objectives / total objectives. Unchecking that would invalidate direct dependent progress is rejected. Delete requires the current revision and affects only activeGraph. Stale mutations return 409.

```mermaid
sequenceDiagram
 participant U as Flutter
 participant API as Express
 participant G as Gemini
 participant F as Firestore
 U->>API: Generate goal + focus skills
 API->>F: Read verified user profile
 API->>G: Structured graph prompt
 G-->>API: JSON plan
 API-->>U: Validated v2 plan
 U->>API: Save plan + expectedRevision
 API->>F: Transaction, new revision
 F-->>U: Live graph snapshot
 U->>API: Mark objective with revision
 API->>F: Check prerequisites and update
 F-->>U: Progress snapshot
```

Legacy schema v1 is retained separately (3–5 linear steps). Flutter renders the graph interactively and offers related public GitHub projects as practice resources. Learning completion is self-reported, not an examination result.

Sources: `devsync_backend/services/growth_graph.js`, `growth_service.js`, `routes/growth_routes.js`, `devsync_app/lib/features/growth/models/skill_graph.dart`, `data/skill_graph_repository.dart`.
