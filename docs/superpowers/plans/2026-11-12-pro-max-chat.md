# Pro Max Chat Implementation

- [x] Inspect contracts, current branch/dirty work and reusable infrastructure.
- [x] Add domain/API mapping, authenticated repository and private request handling.
- [x] Add shared ticket socket lifecycle, deduplication, backfill and unread state.
- [x] Add optimistic conversation state, read cursors and attachment flow.
- [x] Build compact message list/detail UI and Course/FCM integration.
- [x] Run affected tests/analyzer, inspect host renders and write integration report.

## Course-Only Entry (2026-11-13)

- [x] Confirm enrolled-course access and teacher eligibility contracts.
- [x] Remove the general course-list inbox entry and gate the course teacher action.
- [x] Test allowed/denied/missing teacher, direct navigation and request cleanup.
- [x] Run scoped analysis/tests and inspect a host-rendered course entry.

## Shared Teacher Inbox (Latest 2026-11-13 Request)

- [x] Confirm pair-based contract and reuse current-plan/subscription navigation.
- [x] Restore all-plan entries and replace per-course visibility with a silent upgrade gate.
- [x] Merge teachers and conversations into a full-page inbox, removing contact sheets.
- [x] Verify deduplication, plan gates, navigation, responsive renders and affected tests.

## Direct Entry and Scoped Realtime

- [x] Inspect receiver, lifecycle, route entry and composer contracts.
- [x] Scope socket activation to visible course/chat routes and add receive recovery/diagnostics.
- [x] Open known conversations immediately, preserve backend order and polish composer controls.
- [x] Verify native socket delivery, lifecycle, malformed-event recovery and affected UI/tests.
