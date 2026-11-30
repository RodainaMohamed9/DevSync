# Testing and validation

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Recorded evidence — 30 November 2026
| Check | Result | Scope |
|---|---|---|
| Flutter automated | 29 passed, 0 failed | Latest local run and coverage rerun |
| Node automated | 13 passed, 0 failed | Graph validation and inbox event helpers |
| Combined | 42 passed | Two independent suites, not 42 end-to-end tests |
| Static analysis | 0 errors, 0 warnings | Deprecation infos remain (95 in latest cleanup report) |
| Measured Flutter lines | 561 covered / 758 total = 74.01% | 197 uncovered; only instrumented files |
| Backend production health | 200, status ok | Recorded prior to latest UI commit |
| Auth-negative route smoke | 8/8 returned 401 | Seven initial checks plus delete retest after deployment |
| npm audit --omit=dev | 0 reported vulnerabilities | Earlier audit snapshot, not a security guarantee |
| Android debug build | Succeeded previously | Before final notification changes; web/emulator smoke subsequently reported |
| Notification live test | Developer reported success | Chrome sender and Android emulator receiver; details not independently logged |

## Flutter suite inventory
`auth_profile_model_test.dart`, `developer_matching_test.dart`, `inbox_notification_test.dart`, `intro_flow_test.dart`, `project_discovery_test.dart`, `skill_graph_test.dart`, `skill_readiness_test.dart`, `widget_test.dart`. Covers profile flags, ranking, parsing, graph progress/validation, readiness, source-aware projects, introduction behavior and configuration/model behavior. Node: `growth_graph.test.js` (8), `notification_inbox.test.js` (5).

## Coverage history
| Stage | Covered | Measured | Coverage |
|---|---:|---:|---:|
| Initial | 83 | 102 | 81.37% |
| Extended | 539 | 730 | 73.84% |
| Notification integration | 561 | 758 | 74.01% |

Different denominators make percentages non-comparable as whole-app coverage. These are line metrics from LCOV, not branch coverage or backend coverage.

## Reproduction
```powershell
cd D:\DevSync\devsync_app
flutter analyze --no-fatal-infos
flutter test --reporter expanded
flutter test --coverage
cd D:\DevSync\devsync_backend
node --test
npm audit --omit=dev
```

## Open acceptance gates
| ID | Scenario | Expected | Status |
|---|---|---|---|
| E2E-01 | Two verified accounts; create project, send, accept/decline | Correct states and no duplicate request | Partial smoke only |
| E2E-02 | Generate, save, progress, restart, replace/delete graph | Valid graph, persistent state, conflict handling | Pending |
| SEC-01 | Account B reads/updates account A private resources | Denied via rules/API | Pending |
| SEC-02 | Unverified, revoked or wrong-owner operations | Denied | Pending |
| E2E-03 | Inbox read/filter/badge and push foreground/background | Correct account-scoped behavior | Partial smoke only |
| PERF-01 | Physical device profile mode | Record frame timing, memory and network behavior | Pending |
| REL-01 | Signed APK on physical phone, PC off | Cloud-only smoke test | Pending |

No new tests were executed while producing this documentation. Results are transcribed from developer logs and must be rerun against the final release commit. No coverage threshold or production certification is claimed.
