# Requirements

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

The identifiers below are documentation identifiers, not pre-existing issue numbers. Acceptance criteria describe intended behavior; status of tests is tracked separately.

| ID | Functional requirement | Acceptance condition |
|---|---|---|
| FR-01 | Identity and email verification | Verified user can enter the main workspace; unverified privileged calls fail |
| FR-02 | Profile and GitHub information | User edits own skills and controls discoverability |
| FR-03 | Project discovery | Native and public GitHub results remain distinguishable; partial provider failure is handled |
| FR-04 | Project management | Owner creates, edits, closes or reopens own native project |
| FR-05 | Recommendations | Up to five ranked projects with reasons and fallback |
| FR-06 | Developer compatibility | Shared skills and additional skills are explained |
| FR-07 | Readiness | Unique required skills split into matched and missing; missing requirements not treated as mastery |
| FR-08 | Learning graph | Generate, save, track objectives, replace and delete a valid graph |
| FR-09 | Collaboration | Only eligible open native projects accept a request; only receiver reviews pending request |
| FR-10 | Saved projects | User saves and removes own source-aware items |
| FR-11 | Notifications | New request events persist for recipient; read state and badge update |
| FR-12 | Introduction and appearance | Onboarding is shown on first launch; light/dark appearance supported |

| ID | Non-functional requirement | Criterion / evidence needed |
|---|---|---|
| NFR-01 | Access control | Firebase identity, ownership and rule tests with distinct accounts |
| NFR-02 | Responsiveness | Profile-mode traces on physical Android hardware; target frame budget appropriate to refresh rate |
| NFR-03 | Reliability | Graceful provider errors; valid state after retries and restart |
| NFR-04 | Maintainability | Feature modules, centralized shared infrastructure, automated tests |
| NFR-05 | Privacy | Private documents and public profile projections separated; credentials server-side |
| NFR-06 | Portability | Android and web smoke tests; other platforms not certified |

See [validation](12-testing-and-validation.md).
