# Speaking Performance and Stability Plan

## November 23 History Contract Update

- [x] Verify report/active OpenAPI contracts and existing selection/history flows.
- [x] Parse history status and present report-ready/pending/failed states.
- [x] Synchronize backend-ended state and refresh ongoing candidates.
- [x] Add regression tests; format, analyze and review rendered history states.

- [x] Verify clean branch/base, read product context, audit contract and owners.
- [x] Record approved journey, states and unresolved segment event contract.
- [x] Protect SSE state and avoid redundant snapshot work.
- [x] Bound audio readiness, cancellation and stale native callbacks.
- [x] Consolidate contextual banners; remove inline no-speech feedback.
- [x] Add automated regressions and run formatter/analyzer/tests.
- [x] Record evidence and remaining backend/device limitations.

Segmented playback remains deferred pending the owner's actual SSE payload;
this plan does not claim that undocumented integration is complete.

## November 24 Follow-through

- [x] Confirm contract path and existing shared banner with owner.
- [x] Implement heartbeat inactivity, bounded pending state, short recordings,
  explicit multiple-session selection, and transcript/error separation.
- [x] Add regression coverage and fix failures under updated requirements.
- [x] Run scoped formatter, analyzer, Speaking tests; record limitations.

Final November 24 verification: 361 Speaking tests passed; analysis of `lib` and
`test` reported no issues; scoped format check covered 83 files with no changes;
`git diff --check` passed. No app build, manual UI/device test or remote CI run.
