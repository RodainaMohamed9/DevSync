# Limitations and future work

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Known boundaries
- Skill data and completion are self-reported; no formal proficiency assessment. Ranking is heuristic and Gemini output can vary.
- GitHub discovery is restricted to public data and provider quotas; no guarantee of issue availability or maintainer acceptance.
- Candidate metadata is client supplied for recommendations; not a trusted permission source.
- Rate limits, caches and coalescing are process-local and may reset across serverless instances.
- Inbox is bounded to the most recent 100 records, no historical backfill or pagination; mark-all affects the loaded window.
- Push delivery is best effort, separate from the transactional inbox; failed claims have no automatic retry.
- Legacy roadmap remains separate from v2; graph replacement intentionally resets progress.
- SDK deprecations remain, including Material and Firebase Messaging APIs. Toolchain upgrades should be separately tested.
- Android/emulator and web development behavior has limited evidence; iOS, physical device release, performance and formal security tests remain open.

## Prioritized next steps (not current scope)
1. Complete release acceptance, account isolation and physical-device profile measurements.
2. Review signing, versioning and production rule parity; archive reproducible evidence.
3. Add integration tests in a dedicated Firebase test environment and CI automation.
4. Consider notification pagination/retry, distributed rate limiting and cache if usage warrants it.
5. Evaluate recommendations against labeled examples before making quality or accuracy claims.

Do not add speculative features to the current release simply to complete this list.
