# Courses UI Fast Production

## IMPLEMENTED

Branch: `feat/progress-premium-wow-redesign`. The working tree was clean at entry.
The user's subsequent visual correction supersedes the attachment's neutral
header direction: shared blue book AppBar, soft canvas, elevated course cards and
warm-accented request items follow the supplied reference. Existing decorative
book artwork is used only in the introduction, never as a course thumbnail.

- Replaced the three root tabs with one vertical sliver overview: compact intro,
  three navigable summary values, enrolled carousel and discovery tiles.
  Request history opens from the shared AppBar icon, with a pending badge.
  Large text uses vertical previews.
- Main previews are limited to two enrolled courses and three
  catalog items. API order is retained within each group. Pending requests and
  past decisions remain accessible through the paginated request history.
- Empty learning/request sections disappear; the compact introduction and summary
  remain visible for all learners. Ended enrollments remain in all-enrolled history.
- See-all opens paginated collections via explicit `view` URLs. Legacy Explore
  entries open the unified overview, not the former isolated text-only list.
  Read-only visits do not refetch the overview; mutations invalidate related data.
- Course items use real titles/teachers/CEFR/status and optional server thumbnails.
  No generated category covers, fake statistics or invented progress bars.
- Existing confirmation/cancel flows have duplicate guards. Accepted responses
  immediately update requests, then refresh catalog/requests; approved enrollment
  additionally refreshes enrolled data. Old reads cannot erase accepted responses;
  explicit access denials still clear protected data.
- Sections retain warm content on partial failure, with section retry and shared
  error banners. Large headings stack actions instead of breaking words.

## Floating Chat: IMPLEMENTED

- Courses-scoped 56dp button: native pan threshold, nearest safe-edge snap,
  reduced-motion support and retained position across rebuild/rotation/keyboard.
- Hides with the keyboard or insufficient safe space. Learning/catalog actions
  reserve the docked edge. Normal content scrolling remains available.
- Reuses existing inbox, contacts, conversations and authoritative unread count.
  Unread changes rebuild only the entry; no new socket/API is created.
- Messages always navigates immediately; its destination checks access and opens
  subscription for insufficient plans. Authorized read-only history remains
  reachable even when new-contact access is denied.
- Known conversation headers open immediately; new pairs resolve in an account-
  bound destination, with retry and protection against late navigation after Back.
- Returning refreshes cached inbox rows quietly in backend order. Only pagination
  shows a footer spinner. Incoming messages show avatar, sender name and time.
- No global overlay: absent from collection/chat/preview routes and behind sheets.

## VERIFIED_NO_CHANGE

Evidence: `D:/api-docs (12).json`, existing feature architecture and chat scope.

- Catalog, available and enrolled datasets remain separate. Catalog stays
  paginated at size 20; available is never used as a promotional fallback.
- Reused student courses/catalog/request GETs and enrollment POST/cancel DELETE.
  CourseResponse's existing optional thumbnailUrl is now mapped to the entity.
- Backend CTA remains authoritative: REQUEST_ENROLLMENT, VIEW_REQUEST,
  UPGRADE_PLAN, NOT_AVAILABLE; unknown actions are disabled.
- Existing course-detail/material/live/assignment access, pair identity, canSend,
  account guards, chat ordering, push routing and socket ownership are unchanged.

## TESTED

Reference-correction capture-enabled run: **70 tests passed** across these eight
affected files (the earlier implementation also passed 91 tests including
repository/Cubit coverage):

- `test/features/classroom/courses_dashboard_test.dart`
- `test/features/classroom/course_floating_chat_test.dart`
- `test/features/classroom/course_cover_card_test.dart`
- `test/features/classroom/course_catalog_page_test.dart`
- `test/features/classroom/classroom_pages_test.dart`
- `test/features/chat/shared_chat_inbox_widget_test.dart`
- `test/features/chat/chat_navigation_test.dart`
- `test/shared/widgets/network_image_boundary_test.dart`

Scoped analyzer: **6 input targets, no issues**. Changed Dart files formatted.
`git diff --check` passed. Test log has no layout/hit-test warnings or exceptions.
Evidence: `artifacts/courses-reference-tests.log`,
`artifacts/courses-reference-analyze.log` and
`artifacts/ui-review/courses-reference-2026-11-15/`.

Host review covered mixed VI at 390px/1x and 320px/2x, EN dark at 320px/2x, plus enrolled-only
320px/1.6x EN and 768px/2x dark. Fixed observed heading/CTA overlap before final
capture. The legacy-entry regression render covers the user's single B1 catalog
item without a supplied image, now inside the branded overview. Status CTAs use
tonal treatment, while enrollment/continue remain primary and upgrade outlined.
Remote thumbnails were not verified as live downloads.

## Latest Verification: Course Composition And Chat Entry

Verified 116 relevant cases across 12 test files. The combined run passed 115;
one inbox test still supplied authorized history while expecting an upgrade.
After correcting that fixture to have no history, all 19 inbox tests passed.
Production code did not change after the combined run.

Scoped analyzer over 12 affected inputs reports no issues. Formatter and
`git diff --check` pass. Logs: `artifacts/courses-chat-final-tests.log`,
`artifacts/courses-chat-inbox-final-tests.log`, and
`artifacts/courses-chat-analyze.log`.

Reviewed host renders under `artifacts/ui-review/courses-chat-2026-11-15/`:
course overview/discovery at 390px/1x VI and 320px/2x VI/EN dark; incoming chat at
390px/1x VI and 320px/2x EN dark. Verified navigation before delayed plan/history/
pair responses, late-result cancellation after Back, warm inbox refresh versus
pagination, read-only history and sender presentation. Live remote image delivery
and device animation/keyboard/realtime timing still require device checks.

## Empty Discovery Refinement

Empty-discovery follow-up (2026-11-16): dashboard and paginated catalog share a
compact centered book symbol, a clear title and supporting text. Uses existing
theme roles/localizations and natural height, with no new actions or API changes.
The 29 affected course tests pass; reviewed empty-state captures at 390px/1x VI
and 320px/2x VI under `artifacts/ui-review/courses-empty-2026-11-16/`.

## Compact Enrolled And Request Shortcut Follow-Up

Enrolled cards now use one compact whole-card link, actual optional artwork or
a school symbol, title/teacher and CEFR/status/date metadata. Request rows move
to their paginated history, reachable from the AppBar with a pending/waitlisted
badge and from the existing summary. The chat control uses a filled message
symbol with dots, white rim and restrained elevation.

OpenAPI 12 GET student/courses returns a paginated list. Mobile has no one-course
limit. A three-active-course fixture verifies carousel order, independent detail
navigation and See all. The schema does not specify enrollment-count limits.

All 70 affected tests pass across seven files; scoped analyzer reports no issues,
formatter and diff whitespace checks pass. Logs: `artifacts/courses-compact-tests.log`
and `artifacts/courses-compact-analyze.log`. Inspected normal 390px VI, 320px/2x VI
and multiple-course renders in `artifacts/ui-review/courses-compact-2026-11-16/`.
No application build or device run.

## BLOCKED_BY_BACKEND

OpenAPI 12 CourseResponse has no verified learning-progress/count fields.
Progress is omitted instead of deriving it from unrelated assignment/syllabus
totals. Backend must expose authoritative progress for that optional mockup
element. No blocker prevents the implemented core workflows.

## Changed Files

- `lib/app/router/classroom_routes.dart`
- `lib/features/classroom/presentation/pages/classroom_pages.dart`
- `lib/features/classroom/presentation/bloc/classroom_cubit.dart`
- `lib/features/classroom/domain/entities/classroom.dart`
- `lib/features/classroom/data/dto/classroom_mapper.dart`
- New `course_dashboard_widgets.dart` and `course_floating_chat.dart`.
- Chat entry in `chat_pages.dart`; EN/VI ARBs and regenerated localizations.
- Affected classroom page/catalog/cover tests; new dashboard/floating-chat tests.
- Product flow/contracts and task-local Courses spec/plan.

## NEEDS_DEVICE_TEST

- Android/iOS drag/tap, edge snapping, cutouts, gesture areas and rotation.
- Keyboard during enrollment, retained position and native Back/scroll retention.
- Actual thumbnails and accepted/waitlisted/rejected/approved/cancel responses.
- Large catalogs/history, slow networks and session/plan changes while away.
- Pro Max sending, denied-plan introduction, permitted read-only history, realtime
  unread updates and no floating button over chat/image previews.

No full suite, full-project analyzer, emulator, device run, APK/AAB build,
deployment, branch change, reset, stash, clean, commit, push or merge.
