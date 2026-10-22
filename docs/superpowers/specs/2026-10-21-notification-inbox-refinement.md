# Notification Inbox Refinement

## Approved Design

Use the user's reference layout, preserving NexLingo primary-blue AppBar and
theme tokens: All/Unread filters, read-all action below, full-width flat rows,
soft blue unread surface, unread dot, circular type icon, title/time and body.
Group consecutive items by local calendar date; unknown dates have an Earlier
group and no time. Center a bell illustration and supportive text when empty.
Use the existing system icon language, not a new image asset or dependency.

## Journey and State Contract

Home bell -> inbox -> existing mark-read mutation -> verified local destination.
Back, account isolation, badge refresh and mutation protection stay unchanged.
Reuse AppFilterBar. Filter only loaded data; the API has no unread filter.
When filtered results are empty but more pages exist, show a truthful loaded-page
message and keep Load more accessible rather than claim all notifications read.
Once pagination is exhausted, show the unread-empty state. Keep global read-all
semantics, error banner, refresh, retry and explicit pagination.
Empty-all has no filter/read-all toolbar; unread-empty keeps filters for exit.
Cold loading matches list rows; refresh preserves existing rows and selection.
Use theme colors in dark mode, wrapping titles/messages, accessible read status,
48dp controls, natural heights and stacked title/time for large text.

## Implementation Plan

- [x] Inspect notification UI, cubit, repository, navigation and focused tests.
- [x] Refine page/rows, add grouping/filter and localized empty states.
- [x] Update focused filter/pagination/layout tests and localization output.
- [x] Format and check scoped diff; no tests/analyzer/build per standing request.

No new endpoints, local marking-read shortcuts, persistence or auto-pagination.
No rendered UI or CI-pass claim without execution.
