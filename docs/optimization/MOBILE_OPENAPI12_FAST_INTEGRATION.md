# Mobile OpenAPI 12 Fast Integration

Date: 2026-11-12. Branch: `feat/progress-premium-wow-redesign`.
Sources: `D:/api-docs (12).json` and the supplied November 10, 11 and 12
mobile change documents. Existing uncommitted work is preserved. No branch
change, commit, push, build, deployment or device/emulator test was performed.

This report supersedes the Catalog, Home entry, weeks endpoint and enum claims
in `COURSE_MOBILE_FAST_INTEGRATION.md`; that earlier report is preserved.

## IMPLEMENTED

| Area | API mapping and behavior |
| --- | --- |
| Catalog | `GET /student/courses/catalog`, page size 20; preserves pagination and backend order. Separate typed dataset from Available and My Courses. Optional thumbnail, teacher, plan, eligibility, enrollment dates and CTA are mapped without invented data; absent thumbnails use the existing school icon. |
| Catalog actions | Only `REQUEST_ENROLLMENT` opens confirmation and POSTs the existing enrollment request. Confirmation/submission are deduplicated. Returned status is displayed. `VIEW_REQUEST` finds the matching request ID in existing paginated requests; `UPGRADE_PLAN` opens Premium. `NOT_AVAILABLE` and unknown actions are disabled. |
| Home | Compact generic course promotion opens `/classrooms?tab=explore`, including for BASIC. Exact requested subtitle; no course request blocks Home. Scenic header, Today Plan, recommendations and statistics remain intact. |
| Student weeks | One `GET /student/courses/{id}/weeks`. Reads nested `week.courseId` (falls back to `week.classId` when absent or null) and `activities`; preserves ordering and displays PUBLISHED only. No teacher/admin weeks calls. |
| Activities | Explicit `hasAssignment`; false never enables submission, true/null shows coming soon, true/ID opens the existing assignment flow. Uses backend `effectiveDeadlineAt`, vocabulary/grammar/material IDs and existing historical-course behavior; no local extension/penalty calculations. |
| Live | Existing student `join-live` POST; only its returned HTTP(S) meeting URL is launched. Duplicate taps blocked; attended learners can rejoin while LIVE_NOW. Refreshes activity data; study minutes remain the backend total. Scheduled, cancelled, ended and access/plan errors use existing centralized banners. |
| Live time | Offset-free exact timestamps are interpreted explicitly as Vietnam UTC+7, not UTC. LocalTime object is typed and parsed; explicit offsets remain instants. Attendance values are retained without fabricating attendance. |
| Daily goal | `GET /onboarding/status.dailyGoalOptions` drives variable choices, including setup. Saved legacy goals are preserved. Invalid settings payload/code 4001 reloads status, clears the rejected selection and asks for explicit reselection; no automatic resubmission. Reminder behavior is unchanged. |
| Rewards | Mini-game missing per-answer award remains null, never inferred from total XP. Completed Speaking reports with actual awarded XP invalidate affected stats/summary/progress once across repository scopes. No reward is locally added to backend totals. |
| League | `GET /leagues/me`; small Cubit-backed view from Progress. Displays backend cohort size, promotion/demotion slots, minimum XP and standings in returned order. Missing rules have no fixed fallback. Refresh failures retain prior content. |
| Personal roadmap | Central formatter renders Chặng/Stage plus number and topic; strips legacy prefixes without duplicating Chặng. Current mountain path, setup/placement preview and Today Plan references use it. API fields, progression/unlocking and backend descriptions remain unchanged. |
| History | Session-guarded `GET /onboarding/roadmap/history` and `/history/{version}`; compact read-only list/detail. Legacy titles use the same formatter; saved module counts are used. |

## VERIFIED_NO_CHANGE

- `/student/courses/available` remains available separately; it is not the discovery source.
- Existing mini-game answer/round, vocabulary review and Speaking DTOs already
  read their endpoint-specific award fields. Speed feedback follows `speedBonus`,
  not a fixed threshold. Review result totals use actual submit receipts.
- IPA result schema has no award field: no XP amount or bonus was invented.
  Existing learning-summary invalidation remains in place.
- Course reviews use WEEK/BLOCK/FINAL; extensions support REQUESTED/APPROVED/REJECTED;
  enrollment states remain PENDING/WAITLISTED/APPROVED/REJECTED/CANCELLED.
- Teacher-led curriculum stays Tuần/Week. Billing periods, calendar weeks and
  global leaderboard WEEKLY were not globally renamed. No new global leaderboard
  API integration was added.

## Changed Files

- `lib/features/classroom/`: domain contracts/use cases, remote source, mapper,
  repository, course discovery/detail pages, error messages and Home promo.
- `lib/features/onboarding/`: status entity/DTO/mapper, settings UI;
  `lib/app/account_setup/account_setup_page.dart` passes server options.
- `lib/features/vocabulary/data/word_round_mapper.dart` and
  `lib/features/speaking/data/repositories/speaking_repository_impl.dart`: award handling.
- `lib/features/progress/`: league domain, repository, Cubit/page and Progress entry.
- `lib/features/roadmap/`: stage formatter, history domain/repository/Cubit/pages,
  current roadmap entry/header. Today Plan uses the shared formatter.
- `lib/app/di/`, `lib/app/router/`, affected ARBs and generated localization,
  targeted onboarding DTO/DI generation only; no broad API-client regeneration.
- Affected classroom, Home, notifications, onboarding, roadmap, league, reward
  tests and onboarding fake. Earlier dirty course integration files were retained.

## TESTED

- Affected-only tests: 497 passed across 23 directly related files; recorded in
  `artifacts/openapi12-final-targeted-tests.log`. The final missing-image fallback
  and all five Catalog CTA cases were rerun: 5 passed in
  `artifacts/openapi12-catalog-final-tests.log`.
- Live widget test additionally verifies one in-flight join, returned URL launch,
  post-join refresh, attended rejoin, LATE presentation and unchanged total minutes.
  `artifacts/openapi12-live-widget-tests.log`: 15 passed.
- Scoped analysis: `artifacts/openapi12-scoped-analyze-final.log`, 27 affected
  analysis targets, no issues. Final classroom page/test analysis also has no
  issues (`artifacts/openapi12-final-local-analyze.log`). Formatter and
  `git diff --check` passed.
- Host widget-render capture run: 32 passed. Reviewed screenshots of Catalog
  at 320px, League at 320px/1.6 text scale, legacy history details, daily goal
  at 320px/1.6, roadmap preview and course syllabus at 320px/2.0.
  Evidence: `artifacts/ui-review/openapi12-2026-11-12/`.
- Coverage includes Catalog parsing/order/pagination/CTA/BASIC access, nested
  student weeks, assignment flag combinations and deadline, exact/LocalTime
  parsing, join response, dynamic/legacy/rejected goal choices, nested XP fields,
  dynamic league rules and backend ordering, legacy stage/history and course-week
  separation, affected navigation, responsive/large-text layouts and retained data.

## BLOCKED_BY_BACKEND

None found in the supplied contracts. API behavior was verified against local
contract fixtures, not a live deployment. Missing optional fields are not replaced
with fabricated values. Runtime authorization and rollout availability remain
device checks, not proven backend results.

## NEEDS_DEVICE_TEST

- BASIC Catalog browsing, actual thumbnails and all server CTA actions; matching
  request status, confirmation/cancel and repeated taps on a slow connection.
- Published/empty weeks, self-study/not-open/assigned activities and historical
  courses after plan expiry; backend-provided personal deadlines.
- Live join before/during/after the window; codes 9422/9423/9424/9408/9410/9008/9013;
  external meeting launch/return and rejoin without extra attendance/minutes.
- Administrator goal-option changes, saved legacy goal and rejected stale goal;
  actual reward totals, repeat report visits and week-to-week league rules.
- Placement/final-test next-roadmap journeys, active mountain progression and
  historical version detail using real backend records.
