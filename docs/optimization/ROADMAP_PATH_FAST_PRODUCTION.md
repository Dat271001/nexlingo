# Roadmap Path Fast Production

Date: 2026-11-14. Branch: `feat/progress-premium-wow-redesign`.

## Implemented

- Compact editorial Roadmap heading, current/target CEFR where provided, raw
  server overall percent and current-stage context. No derived progress.
- Ascending backend stage numbers, original peer-module order and variable counts.
  Stage headings and interactive circles replace the collapsed card presentation.
- Local curved connectors share their row-edge anchors, including the final
  checkpoint. Neutral canvas, semantic blue/success/locked roles, no artwork,
  gradients, pulse controllers, giant canvas or topic-specific icons.
- Accessible supported modules reuse the existing destinations. Locked/unsupported
  nodes open stage information without granting navigation. Backend stage denial
  also prevents learning actions; future stage numbers do not impose local locks.
- Draggable, dismissible details use one controller-backed scroll view and a lazy
  module list. Actual description/progress/unlock condition and module availability
  are preserved. Selecting a permitted peer is allowed without a local prerequisite.
- The final checkpoint remains after the last stage, outside stage/module counts.
  Shared eligibility, active session, version-safe report and explicit start/resume
  flows are reused. Independent loading/retry does not hide the roadmap.

## Focus And Scroll

`RoadmapJourney` flattens metadata into keyed heading/node entries. The initial
backend `currentWeek` selects the heading's index, not a guessed pixel offset.
The indexed sliver lays out around that index from the start, including distant
stage 9/11, with a viewport-relative 12% inset. There is no sequence of blind
ensureVisible calls or animated traversal through earlier stages.

`initIndex` and its inset are captured once per mounted journey. Refresh, module
return, current-stage/version updates and ordinary rebuilds do not change them.
Backend refresh retains the existing content; keyed `keepPosition` preserves the
visible anchor. Tab branches retain their page state. Pointer input during the
initial loading view cancels automatic focus before the journey is mounted.

The small return control appears only when no current-stage row is visible. It
performs explicit indexed navigation, using a 320ms curve or a nonanimated jump
with reduced motion. Inherited bottom clearance keeps it and the endpoint clear
of the floating navigation bar. User scrolling does not trigger centering.

## Rendering And Dependency

The existing dependency set had no indexed variable-height list. Added only
`flutter_list_view: ^1.1.29`, a pure Flutter sliver implementation with no added
native plugin, animation engine or raster assets. Its documented
[delegate](https://pub.dev/documentation/flutter_list_view/1.1.29/flutter_list_view/FlutterListViewDelegate-class.html)
supports initial index positioning and keyed position retention; its
[controller](https://pub.dev/documentation/flutter_list_view/1.1.29/flutter_list_view/FlutterSliverListController-class.html)
supports explicit indexed return.

`CustomScrollView` contains a lazy `FlutterSliverList`. Metadata is flattened, but
widgets and connectors are built only near the viewport. Offscreen widget caching
and keep-alives are disabled. A 100-module-stage test checks bounded mounted nodes.
Titles have natural heights, and large text uses a narrower rail and smaller
visual circle without shrinking the full-row tap area. Each path segment is painted
locally; list repaint boundaries isolate scrolling work. No performance claim for
a physical Android device is made.

The package's debug onstage visitor is empty. Widget tests traverse mounted children
and then assert real hit testing, geometry and rendered output; this is not an
assertion that offscreen content is visible.

## Backend Safety

No endpoint, request, repository ownership, DI or learning rule was changed.
The existing DTO/domain mapping now preserves optional `currentCefrLevel`,
`targetCefrLevel`, stage status/access/completion/progress/unlockCondition and
module `isCompleted`, as supplied in the user's brief. Absent metadata is omitted;
legacy responses still parse. Existing `canAccess`, supported module destinations,
FinalAssessmentCubit and version reconciliation remain authoritative. Final-test
pseudo-modules do not duplicate the separate endpoint on the path or sheet.

## Files

- `lib/features/roadmap/presentation/roadmap_page.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_journey.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_path_nodes.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_stage_sheet.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_summary.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_skeleton.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_final_summit.dart`
- Onboarding `onboarding_dtos.dart` / generated serializer, repository mapper,
  `onboarding_roadmap.dart` and `roadmap_progress.dart`.
- VI/EN ARBs and generated localization files; `pubspec.yaml` / lock.
- Roadmap page tests and onboarding repository mapping tests.
- Task-local Superpowers spec/plan and this report.

## Verification

Targeted suite: **83 tests passed** across `test/features/roadmap`, onboarding
repository mapping and final-assessment Cubit. The suite covers ascending and
variable stages/modules, distant initial entry, canceled initial focus, free
scrolling, retained position on rebuild/refresh/version changes, explicit return,
lazy long stages, details, actual route/permission checks, final ordering,
eligibility/start/resume/report/version safety, empty/retry and bottom clearance.
Evidence: `artifacts/roadmap-path-targeted-tests.log`.

Scoped analyzer: **7 targets, no issues**.
Evidence: `artifacts/roadmap-path-analyze.log`.

Dedicated host render run: **28 page tests passed**, with inspected captures at
390px / 1x VI, 320px / 2x EN dark, stage 9/11 and the locked final endpoint.
Additional captures include 320px / 1.6x VI, wide EN and draggable stage details.
Evidence: `artifacts/roadmap-path-render-tests.log` and
`artifacts/ui-review/roadmap-path-2026-11-14/`.
Formatter and `git diff --check` passed.

No full test suite, whole-project analyzer, APK/AAB, emulator/device run, deployment,
branch change, commit, push or merge was performed. Unrelated generated files
removed by targeted code generation were restored to their existing contents;
the remaining diff is scoped to this task.

## Manual QA

- Open new entries at stages 1, 5 and 9 on real Android; confirm no first-frame flash.
- Fling both directions, switch tabs, refresh and return from lessons; check the
  selected position and actual scroll smoothness on a mid-range device.
- Tap Return to current, including with reduced motion, after scrolling far away.
- Drag/dismiss details and choose different permitted peers. Verify real locked
  conditions, unknown module types and long localized backend titles.
- Check final eligibility failure/retry, active-session resume, current reports and
  a newly generated version with real backend data. Ordinary scrolling must not poll.
- Check landscape, large system text, system insets and the floating bottom bar.

Native performance, real server optional-field contents and end-to-end learning
completion remain unverified on a physical device.

## Schema V2 Unlock Condition Regression Fix

The successful response supplied by the user and OpenAPI 12 define
`unlockCondition` as an object with `reasonCode` and `prerequisiteWeek`, on both
milestones and modules. The initial redesign incorrectly treated the milestone
field as a nullable string, causing a cast exception and the roadmap error state
even though the HTTP request succeeded.

Added typed DTO/domain unlock conditions at both levels and explicit nested JSON
serialization. The mapper preserves the object without changing backend access
or completion decisions. `PREVIOUS_WEEK_REQUIRED` displays a localized message
using the supplied prerequisite; missing or future reasons do not fail parsing
or grant access. A module-only reason is shown in details without repeating the
same stage reason.

The regression fixture reproduces the user's two-stage, six-module schema v2
response, including the active IPA module, completed vocabulary and locked next
stage. It failed with the original string cast and now passes; JSON round-trip,
missing/future reason and module-only UI cases are covered.

Verification for this correction: **78 targeted tests passed** across roadmap,
onboarding repository and onboarding API tests; scoped analyzer **7 targets, no
issues**. Formatter and `git diff --check` passed. Evidence:
`artifacts/roadmap-unlock-regression-before.log`,
`artifacts/roadmap-unlock-fixed-tests.log` and
`artifacts/roadmap-unlock-fixed-analyze.log`.

The additional render test passed and its 320px / 1.6x VI stage-sheet capture was
inspected: the localized condition wraps without overflow and the locked module
has no navigation action. Evidence: `artifacts/roadmap-unlock-render.log` and
`artifacts/ui-review/roadmap-path-2026-11-14/roadmap-module-unlock-320-1.6-vi.png`.
No native build or live/device request was performed for this fix.

## Marker And Root Sheet Refinement

The approved visual follow-up replaces flat path markers with layered semantic
medallions, a compact stage label/chevron and an active-module progress line.
Text starts closer to the path. Completed stage markers still require explicit
server completion; they are not inferred from one completed lesson or the mockup.

Return-to-current is an icon-only, 48dp floating arrow at the right, with the
existing localized tooltip and clearance above the floating navigation. Its
direction follows whether the current stage is above or below the visible rows.
Indexed scrolling, reduced motion and backend navigation checks are unchanged.

The final checkpoint is a distinct trophy medallion with ribbons and a small
state/action badge. There is no visible title, subtitle or CTA stack below it.
Tap opens a live draggable detail sheet with the existing loading, retry, locked
reason, start, resume or current-report action. An explicit action closes the
sheet before routing; opening/dismissing it never starts an assessment or adds
an eligibility request. Both stage and final sheets use the root Navigator,
covering the entire shell bottom bar without changing shell visibility rules.

Verification: **104 targeted tests passed** across roadmap, onboarding repository
and API, and final-assessment Cubit. Scoped analyzer: **5 targets, no issues**.
Tests cover loading-to-error-to-ready while the sheet remains open, locked
permissions, start/resume/report/version handling, nested Navigator ownership,
blocked bottom-bar hits, endpoint/FAB clearance and the icon-only 48dp target.
Evidence: `artifacts/roadmap-marker-targeted-tests.log` and
`artifacts/roadmap-marker-analyze.log`.

Host render runs passed: 29 existing page cases, three additional responsive
assessment cases and the final nested-navigation capture. Inspected normal VI,
320px / 1.6x VI, 320px / 2x EN dark, stage/final sheets covering navigation and
the floating return arrow. Evidence: `artifacts/roadmap-marker-render-tests.log`,
`artifacts/roadmap-marker-responsive-tests.log`,
`artifacts/roadmap-marker-modal-render.log` and
`artifacts/ui-review/roadmap-markers-2026-11-14/`.
Formatter and diff checks pass. No native build, emulator/device run, branch
change, commit or push was performed; real-device appearance and scrolling remain
manual QA.

## November 15 Illustrated Summary And Winding Geometry

The level/overall-progress context is now an opaque pale-blue illustrated card,
using the existing bundled mountain/flag artwork, localized real percentages and
server completed/total module counts. Artwork is bounded to the lower right and
softly blended so it cannot compete with the top values. Missing metadata is not
fabricated, and the server's 10.6% remains independent of its 1/6 module count.

The summary is the first stable indexed row instead of a large pinned header.
The editorial title stays pinned; the card scrolls away when viewing later stages.
Initial focus, visible-row tracking and explicit return now account for that row.
Warm refresh/rebuild/version changes retain position. Empty responses still show
any supplied summary while retaining their existing empty state.

Neighboring path rows share exact edge coordinates and vertical tangents. The
rail bends through laterally offset stage/lesson medallions, with blue solid
segments for accessible items and neutral dashed segments for unavailable ones.
Stage percentages preserve one decimal when supplied; locked zero-percent badges
are omitted. Consistent lesson separators, counts and active progress follow the
reference. Large text moves percentage badges above the topic, and a measured
longest-word fit prevents a stage heading from splitting a single long word.
No lesson order, permission, score, API, final endpoint or sheet behavior changed.

Verification: **110 targeted tests passed** across roadmap, onboarding repository
and API, and final-assessment Cubit. The six additional cases cover exact segment
joins at both text layouts, summary fields, missing metadata and scrolling.
**38 page/render tests passed**; a focused three-case artwork run also verifies
that the real image provider decodes before capture. The indexed list's existing
test traversal constraint requires `skipOffstage: false` for nested image finders.
Scoped analyzer: **5 targets, no issues**; formatter and diff checks passed.

Inspected captures include the real two-stage/six-module fixture at 390px / 1x VI,
320px / 1.6x VI and 320px / 2x EN dark, the scrolled winding path and distant stage
9 entry. Evidence: `artifacts/roadmap-card-path-targeted-tests.log`,
`artifacts/roadmap-card-path-render-tests.log`,
`artifacts/roadmap-card-path-artwork-tests.log`,
`artifacts/roadmap-card-path-analyze.log` and
`artifacts/ui-review/roadmap-card-path-2026-11-15/`.
No full suite, native build, device/emulator, branch change, commit or push.

## November 15 Stage-Only S Path And Fixed Sheets

This revision supersedes the preceding scrollable-card/inline-lesson layout.
The title and compact illustrated level/progress card stay pinned; only the
stage path scrolls. Stages alternate between .18/.82 width anchors on broad
S curves. All main-path connections, including the short marker approaches,
are dashed. Blue check/flag medallions distinguish completed/current stages;
locked markers remain neutral. No access/completion is inferred from order.
Lesson nodes are no longer mounted on the main path.

Stage taps open a fixed-height root modal with a pinned title/close/progress
header and a lazy scrolling lesson list. Lessons keep their server order,
backend permissions, destination mapping and localized unlock explanations.
Their internal connectors are solid. Neither modal can be dragged/resized.
The assessment modal uses the same frame, a trophy introduction and a pinned
full-width action. Ineligible access shows a disabled lock action; loading,
retry, start, resume and current-version report behavior retain existing rules.

Render review caught and fixed a width-shrinking row that clipped the right
marker. Geometry now uses the full path width. Markers anchor near the stage
heading so long/large-text titles cannot push the touch target below a short
viewport. Compact modal titles and full-title tooltips preserve readable
headers without consuming the entire scroll area.

Verification: **114 targeted tests passed**, both without captures and in the
final capture-enabled run. This includes **42 page/render cases** covering
pinned summary, S geometry/marker bounds, lazy detail lists, fixed modal chrome,
long scrolling lock reasons, 320x568 portrait and 720x360 landscape at 2x text,
root bottom-bar coverage, permissions and final-session/report version safety.
Inspected final normal VI, small/large-text VI, 2x EN dark, stage/assessment
modals and nested-navigation captures. Scoped analyzer: **6 targets, no issues**;
formatter: **17 files unchanged**; diff check passed.

Evidence: `artifacts/roadmap-stage-s-targeted.log`,
`artifacts/roadmap-stage-s-render.log`, `artifacts/roadmap-stage-s-analyze.log`
and `artifacts/ui-review/roadmap-stage-s-2026-11-15/`.
No full suite, native build, device/emulator, branch change, commit or push.
