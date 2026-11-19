# Full Flutter Test Reliability

## Approved Scope

The November 19 user brief authorizes fixing all reproducible test failures,
focused regression tests and a final full suite, without builds, dependency/SDK
upgrades, branch changes or weakened CI checks. Initial worktree is clean on
feat/progress-premium-wow-redesign at 806fbfe8144d9b3eefefed42c27550f23b99a164.

## Baseline And Plan

One complete expanded run reproduced 23 failures, 3285 passes, exit 1; the
provided CI excerpt reported 24 failures but does not include the full inventory.
Keep the local inventory distinct from unobserved Linux CI results.

1. Repair the shared router harness to include the real ChatScope with fake
   transport ownership and cleanup, as production already does.
2. Supply backend-shaped roadmap and daily-goal data where the journey needs it;
   exercise the current summit bottom sheet before entering final assessment.
3. Test floating-navigation clearance using actual final content geometry rather
   than assuming every tab ends with a ListView/SliverPadding.
4. Reveal lazy/offscreen chat and history content before testing avatars, counts
   and actions. Preserve send/read, read-only and route/back-stack assertions.
5. Repair the real pinned-roadmap-header overflow at 2x text and short heights.
   Keep all level/progress/count text and the pinned header. Compact typography
   uses existing tokens and smaller horizontal gutters on short large-text
   screens; omit only decorative mountains when large text needs the width.
   Preserve floating-navigation clearance at 320px/1.6x in Vietnamese as well.
   Do not disable text scaling, clip data or lower viewport assertions.
6. Run affected files, related regressions, responsive rendered captures, changed
   file format/analyzer checks, and one final complete test run. Record outcomes
   in docs/optimization/FLUTTER_FULL_TEST_FIX_REPORT.md.

## Journey And State Contract

Notification -> course detail -> Back to the same inbox remains unchanged.
Home assessment entry and Roadmap summit -> details sheet -> assessment -> Back
to the actual caller; no session starts until an explicit assessment action.
Onboarding remains server-owned ROADMAP_FAILED -> SETTINGS -> COMPLETE ->
COMPLETED, with one mutation per user action and no guessed Home navigation.

Roadmap loading/empty/error/retry, summary values and scrollable stages retain
their current semantics. History stays read-only. Chat retains outgoing and
incoming identity, send validation, single-flight and delivery/read behavior.
Only responsive presentation changes production code; no endpoint, progress,
permission, polling or business rule changes are authorized or needed.

No material product unknowns. Use current product/UX/design/component contracts;
installed UI/UX guidance is advisory. Superpowers skills are not available in
this session, so this spec records the approved bounded repair workflow.

## Verification Outcome

All six implementation steps are complete. Related regression: 360 passed.
Rendered review: 11 passed, with inspected mobile/large-text/dark/tablet
captures. Six changed Dart files pass formatting and scoped analysis; diff
whitespace check passes. Final whole suite: 3308 passed, zero failed/skipped,
exit 0. See docs/optimization/FLUTTER_FULL_TEST_FIX_REPORT.md for the complete
failure inventory and evidence. Actual Ubuntu GitHub Actions execution remains
NEEDS_CI_VERIFICATION; no remote run or app build was performed.
