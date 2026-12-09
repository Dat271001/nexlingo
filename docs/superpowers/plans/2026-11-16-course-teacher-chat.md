# Direct Course Teacher Chat Implementation

- [x] Inspect detail header, routes, current-plan gate and authorized pair flow.
- [x] Confirm insufficient plans open Premium and record the approved contract.
- [x] Replace header decoration/inline action with direct teacher entry.
- [x] Preserve authorization, immediate navigation and stale-result guards.
- [x] Verify targeted tests/analyzer and inspect responsive header captures.

Verification: 62 tests passed across chat inbox, shared inbox widgets, chat
navigation and classroom pages. Scoped analyzer is clean. Inspected compact,
320dp/2x Vietnamese and dark tablet header captures under
`artifacts/ui-review/course-teacher-chat-2026-11-16/`. Plan denial upgrades without
a banner; stale account/contact results cannot open a pair, and an account switch
redacts the pending destination. Existing root inbox behavior remains covered.
No app build or live backend/device verification was run.

## Single-Surface Follow-Up

- [x] Inspect the two-step destination-to-detail navigation and shared chat shell.
- [x] Make the header action a filled primary icon and resolve course chat in place.
- [x] Reuse the actual conversation AppBar/composer for pending and ready states.
- [x] Verify route stability, authorization, Back/account races and rendered UI.

Follow-up verification: 72 tests passed across shared chat inbox widgets,
chat widgets, navigation, inbox and classroom pages. Scoped analyzer (four files),
formatter and diff whitespace checks passed. Inspected the updated filled action,
pending/ready compact chat surfaces, 320dp/2x Vietnamese and dark tablet captures
under `artifacts/ui-review/course-teacher-single-surface-2026-11-16/`.
The route observer verifies one push and no replacement when a course conversation
resolves; the AppBar and composer keep their bounds through history loading.
No app build or live backend/device verification was run.
