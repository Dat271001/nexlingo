# Course Live Sessions Implementation

- [x] Inspect product/design context, course detail, schedule/join APIs and tests.
- [x] Record user-approved relocation, screen states and unchanged backend rules.
- [x] Move online lessons above the detail tabs with localized loading/empty/retry.
- [x] Retain join behavior and remove duplicated live entries from the roadmap.
- [x] Verify focused tests/analyzer and inspect compact/large-text rendered UI.

Verification: 54 tests passed across course live sessions, classroom pages,
classroom repository and material files. Scoped analyzer and formatting passed.
Inspected Vietnamese compact empty/live, 320dp/2x text (including pinned tabs)
and English dark renders in `artifacts/ui-review/course-live-2026-11-16/`.
No app build or live-device/backend test was run; native meeting-app handoff
was verified with the existing mocked launcher test, not a real meeting.
