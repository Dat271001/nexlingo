# Speaking Report Short Wait

## Approved Scope

The user requests a short report check (about two reads or three seconds), then
a static return-later screen. Reopening must fetch again. No app build requested.
This supersedes the longer polling schedule in the Speaking Release 1.0 spec.

## Journey and States

Conversation End -> report, or history/deep link -> report -> Back/reopen.

| State | Presentation and behavior |
| --- | --- |
| Initial read | Existing skeleton, at most three seconds |
| Evaluating | At most one follow-up GET; no repeated End/retry mutation |
| Still pending | Static waiting message, manual check and Back |
| Slow End | Skeleton stops after three seconds; mutation remains safely owned |
| Request failure | Static screen and existing MaterialBanner; retry available |
| Ready | Render only backend-generated report |
| Reopen/resume | Fetch a fresh snapshot with a new bounded poll cycle |
| Hidden/disposed | Existing cancellation and stale-response guards |

Keep shared AppBar, spacing, accessibility and localization. No new backend or
business state. Keep conversation recovery timeouts separate from report reads.

## Verification Plan

Focused cubit/widget tests: two reads, slow requests, late responses, re-entry,
pending End and ready results. Formatter, analyzer and Speaking regression suite.
Inspect a rendered pending state at compact width/large text. Do not run a build.

## Verified

- Standalone report uses an initial GET and at most one follow-up after two
  seconds. Report GET timeout is three seconds; ordinary chat recovery retains
  its existing timeout. Live reports likewise allow only one automatic follow-up.
- Skeleton visibility is capped at three seconds independently of a slow End
  mutation. That mutation is not cancelled or replayed by the presentation timer.
- Pending copy is localized in Vietnamese/English. Manual check and reopening
  read current backend data; HTTP 200 alone never marks a report complete.
- Speaking regression suite: 318 passed. Scoped analyzer: no issues. Formatter
  and `git diff --check` pass.
- Inspected rendered pending state at 320px / 1.0 and 1.6 text scales in
  `artifacts/ui-review/speaking-2026-09-13/speaking-short-wait/`.
- No build was run for this patch, per the user's latest instruction.
