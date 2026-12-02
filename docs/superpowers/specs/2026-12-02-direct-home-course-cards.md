# Direct Home and course cards

Approved scope: the user's request removes the second loading surface, prioritizes
Today Plan over notification reads, and makes discovery cards the enrollment entry.
This supersedes the bootstrap overlay and fixed 230px discovery previews.

## Screen contract

| Journey/state | Behavior |
| --- | --- |
| Session restoration | Keep authentication checks and existing retry/logout; static launch logo, no new preload screen |
| Home initial/slow/error | Mount immediately; Today Plan dispatches first, summaries run independently; each existing loading/error state remains local |
| Notifications | Defer initial badge read until Home overview settles or another authenticated destination opens; explicit inbox/push actions remain immediate; account changes discard old work |
| My courses | Shared blue AppBar, compact intro and summary shortcuts; real CEFR/teacher/date content, no fabricated progress |
| One discovery item | Full available content width, no empty horizontal slot or trailing inset |
| Multiple discovery items | Horizontal previews with a next-item peek on phones; two columns visible on wide layouts; backend ordering unchanged |
| Card action | Latest user correction: whole-card tap opens `/classrooms/catalog/:courseId` with the existing catalog snapshot. Read first, then use the detail CTA to open the existing enrollment form/request/upgrade flow. Unknown actions remain readable with a disabled detail CTA. |
| Empty/error/refresh | Existing section states, retry, retained data and request guards preserved |
| Accessibility | Natural text heights, shared semantic colors, button semantics with action hint, existing reduced-motion navigation |

UI review guidance: use native Row/Column layouts, real course covers only,
restrained borders and no decorative nested cards. No new business assumptions.

## Catalog detail follow-up

Approved journey: dashboard or paginated catalog -> informational detail ->
existing confirmation form -> server request -> confirmed request status.
The fixed SafeArea action changes to view-request after a successful submission.
Description is untruncated, with optional real cover, CEFR, teacher, seats and dates.
Missing fields are omitted, not replaced by invented benefits or curriculum.
No enrolled-course API is called to advertise courses. Without a valid navigation
snapshot, direct entry redirects to the catalog rather than inventing a detail API.
Opening/back without changes performs no extra reads; confirmed mutations invalidate
only the relevant source sections. Failures keep the detail and existing app banner;
double-submit guards, account scope, native Back and existing modal remain in place.

Plan: reuse the existing course action owner, add a separate presentation widget
and registered route, then update catalog/dashboard/router regression coverage.

Follow-up verification: 30 catalog/dashboard/detail cases passed (29 in the
combined run; error-banner timer cleanup fixed and its case rerun successfully).
Registered-route fallback test also passed. Scoped analysis of eight files found
no issues. Covered full descriptions at 320px/2x text, dark/wide layouts, read-only
Back without extra calls, unknown actions, upgrade, confirmed requests, failure
recovery and duplicate-submit disabling. No device/rendered-image review performed.

## Implementation and validation

1. Remove Home startup overlay and retain session protection.
2. Defer account-bound initial notification counts; preserve direct-entry handling.
3. Adapt preview widths and make catalog cards whole-card actions.
4. Run pinned FVM formatting, scoped analysis and Home/Courses/notification tests.
5. Device startup timing and visual approval remain manual; no build or device install.

## Verified

- 214 tests passed across Home, course dashboard/catalog/covers, Home overview
  coordination and notification cubit suites.
- Router/notification regression run: 150 passed, three stale expectations found
  (removed carousel dots and bootstrap spinner). Updated to swipe and static
  restoration-logo assertions; all three passed on targeted rerun.
- Notification scope: all 10 tests passed, including initial Home deferral,
  release on a pushed destination, and no duplicate badge read on return.
- Home's slow-plan test verifies the screen is scrollable before plan completion
  and the initial unread count waits. Single-course test verifies 358px card width
  in a 390px viewport and title-tap confirmation without posting enrollment.
- No screenshot, build, device install or mobile profile timing was performed.
