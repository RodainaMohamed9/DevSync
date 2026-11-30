# AI and matching engine

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Hybrid project recommendations
1. Collect native and external candidates. Client discovery preserves source and prefers native records for duplicate repository links.
2. Server reads the authenticated user's profile; normalizes candidate data and ranks up to 30 shortlisted candidates by deterministic matching.
3. Gemini Flash-Lite receives the shortlist and profile context. Validate known project IDs, uniqueness, finite scores in 0–100, and reasons; return up to five recommendations.
4. If the AI path fails or is limited, use deterministic ranking. Client also has its own fallback. Successful Gemini responses are cached for 15 minutes, maximum 200 entries; cache key hashes UID, profile, candidates and prompt version. In-flight requests with the same key are coalesced.

```mermaid
flowchart TD
 A[Profile and candidates] --> B[Normalize and rank]
 B --> C[Shortlist up to 30]
 C --> D{AI available and valid?}
 D -->|Yes| E[Gemini results]
 D -->|No| F[Rule-based fallback]
 E --> G[Up to five results]
 F --> G
```

### Deterministic backend score
Normalize case/whitespace and aliases (JS → JavaScript, TS → TypeScript, etc.). Let S = 100 × matched required skills / unique required skills; use 0 when requirements are empty. Experience E is 100 if developer level meets/exceeds project difficulty, 60 for one level below, 20 for two below. If experience is unknown or requirements empty, use S alone. Otherwise score = round(0.85S + 0.15E), clamped to 0–100. Ties use project ID.

Illustrative example: 3 of 4 requirements match and experience meets difficulty: S=75, E=100, final score=79. Gemini may output a different score; it is not the deterministic formula.

### Developer-to-developer matching
Normalize to unique lowercase trimmed skills. Jaccard = round(100 × |A ∩ B| / |A ∪ B|). Exclude empty or disjoint skill sets; sort score descending then UID; limit 1–20 (default 5). Return shared and additional skills. No Gemini call is required.

### Project readiness
Normalize and deduplicate declared required skills; compare with user skills. Percent = round(100 × matched / total). Empty requirements produce null (unknown). This is distinct from AI score; case/trim normalization here does not implement backend alias equivalence. Missing skills can inform Growth Studio focus.

## Interpretation and limits
Scores are heuristic compatibility indicators, not probability, measured accuracy, or verified mastery. Candidate metadata comes from the client and is not authoritative authorization data. Recommendation feedback is stored; no demonstrated model retraining or measured recommendation precision/recall exists.

Sources: `devsync_backend/services/{matching_service,recommendation_service,recommendation_cache}.js`, `devsync_app/lib/features/developers/services/developer_matching_service.dart`, `devsync_app/lib/features/projects/domain/skill_readiness.dart`.
