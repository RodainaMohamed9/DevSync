# Project overview

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Problem and audience
Students, junior developers and contributors need a practical way to find projects aligned with their skills, discover collaborators and plan learning. Existing repository search alone does not explain skill gaps or coordinate native collaboration requests.

## Product vision
Connect discovery to learning and action: create a profile, explore, assess readiness, connect and improve. DevSync is a developer workspace, not a code-hosting service or recruitment guarantee.

## Scope
Native project creation and lifecycle, public GitHub discovery, skills and discoverability, project and developer matching, saved projects, requests, personalized learning graph, notification inbox and push delivery. External repositories are learning/contribution references; DevSync does not send native join requests to external owners. Acceptance represents the request state, not automatic repository access.

## Success criteria
Users can complete the above flows using genuine data; protected operations reject unauthorized requests; learning progress survives restarts; failure states are understandable. Performance and security are release gates, not assumed outcomes.

## Evidence
`devsync_app/lib/features/`, `devsync_backend/routes/`, `README.md` (baseline).
