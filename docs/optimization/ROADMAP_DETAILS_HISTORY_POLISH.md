# Roadmap Details And History Polish

## Scope

The current branch's Roadmap path and backend behavior are preserved. No API,
domain, history snapshot mapping, dependency, learning permission or assessment
eligibility rule changed.

- Stage sheets separate the stage label, topic, progress, description and lesson
  heading. Compact outlined lesson markers retain solid internal connections;
  primary lesson titles have stronger hierarchy, with small active progress bars.
- Locked stages/lessons show their readable locked state without counts,
  percentages or prerequisite instructions. Denied routes remain disabled.
- Both fixed sheets keep their pinned headers, scroll bodies and root Navigator
  ownership. The final action stays pinned and locked/disabled when ineligible;
  its introduction uses concise left-aligned text instead of an oversized emblem.
- History uses restrained, unframed version rows with optional real CEFR, date,
  current flag and progress. A selected version uses the existing version route
  and now has the correct Details AppBar title.
- Historical details group summary and expandable stages. Expanded lesson rows
  remain lazy and read-only, showing only supplied stored counts. Native Back,
  retained refresh and explicit retry remain available. A version change replaces
  the Cubit so an older pending response cannot overwrite the selected version.

## Verification

UI/UX Pro Max guidance was adapted to Flutter and the existing design system;
web breadcrumb and unrelated form guidance were not applied.

- **120 targeted tests passed** in the final capture-enabled run: Roadmap,
  onboarding repository/API and final-assessment Cubit.
- **49 page/render cases** include list-to-detail/back, real snapshot counts,
  hidden locked metrics/prerequisites, missing metadata, stale responses, initial
  loading/empty/retry, retained warm failures and lazy 100-lesson expansion.
- Inspected light VI at 390px, 320px/1.6x VI, 320px/2x EN dark, locked/unlocked
  sheets and the final assessment sheet. Existing short/landscape, modal chrome
  and nested-navigation tests remain passing.
- Scoped analyzer: **3 targets, no issues**. Formatter: **21 files unchanged**.
  Diff check passed; the final test log has no exceptions or hit-test warnings.

Evidence: `artifacts/roadmap-detail-history-targeted.log`,
`artifacts/roadmap-detail-history-analyze.log` and
`artifacts/ui-review/roadmap-detail-history-2026-11-15/`.

No full suite, native build, emulator/device run, branch change, commit or push.
Actual-device touch/scroll appearance remains manual QA.

## Curve, Summary And Assessment Follow-Up

- Deepened the alternating S curves and reduced stage title-to-marker gaps to
  8px. Right-side labels align toward their markers; touch targets remain intact.
- Replaced overlapping summary artwork with a reserved right-hand image slot.
  Actual levels, percentage and counts remain separate, without redundant copy.
- Used local primary-blue press feedback and compact 8px-radius lesson panels,
  preserving solid in-stage connectors and dashed connections between stages.
- Changed the final medal to blue/white and added an illustrated sheet overview
  with the actual assessment state. Large-text layouts give the introduction
  full width; the existing fixed header/footer and scroll body remain intact.
- No permission, progress, navigation or eligibility contract was changed.

Final verification: **120 targeted tests passed**, scoped analyzer clean for
Roadmap source/tests, **18 formatted files unchanged**, and diff check passed.
Reviewed rendered normal and small-screen layouts, including VI at 320px/1.6x
and the dark EN final sheet at 320px/2x. No native build or device run performed.

Evidence: `artifacts/roadmap-curve-polish-targeted.log`,
`artifacts/roadmap-curve-polish-analyze.log` and
`artifacts/ui-review/roadmap-curve-polish-2026-11-15/`.

## Goal Card Reference Follow-Up

The pinned summary now follows the user's card reference: localized goal heading,
contrasting current/target badges, feathered mountain artwork, full-width progress
bar and a footer with the actual completion percentage and completed/total modules.
Large text stacks footer values; compact wide layouts put the heading beside the
badges to retain usable path height. Missing metadata remains absent.

Verification: **62 Roadmap tests passed**, including partial metadata and updated
localized summary assertions; scoped analyzer clean, two formatted files unchanged
and diff check passed. Inspected light VI at 390px and 320px/1.6x and dark EN at
320px/2x. Existing 720x360/2x and 320x568/2x fixed-layout tests also pass. No native
build, device run, branch change, commit or push.

Evidence: `artifacts/roadmap-goal-card-tests.log`,
`artifacts/roadmap-goal-card-analyze.log` and
`artifacts/ui-review/roadmap-goal-card-2026-11-15/`.
