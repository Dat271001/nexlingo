# Plan

## Today Plan detail follow-up

- [x] Refine Home backdrop without changing copy or loading geometry.
- [x] Pin the detail header and redesign activities with full-width titles.
- [x] Share one duration label between Home and detail; remove duplicate totals.
- [x] Verify 152 Home/Today Plan tests, plus rendered layout and contrast reruns.

Scoped analyzer (6 files), formatter and diff checks pass. Inspected captures at
`build/today-plan-refinement`, including 390px and 360px/2x text. Tests cover
header position while scrolling, full-width activity text, missing durations,
budget/estimate precedence, existing routes and completed/overdue states.
No build, full-suite run, commit or remote CI run.

## Illustrated Home follow-up

- [x] Generate five domain-specific illustrations and integrate fixed-size art.
- [x] Apply pale-blue plan surface, solid CTA and three vivid metric surfaces.
- [x] Verify changed widgets, analyzer and rendered Home layouts.

Follow-up verification: 184 related tests passed initially; the remaining Home
CTA test had stale color expectations and exact floating-point spacing equality.
Updated it to the approved colors and 0.01px geometry tolerance; its rerun passed.
All five new bundled-art decoding tests pass. Scoped analyzer (8 files), format
and diff checks pass. Reviewed captures in `build/illustrated-home-review`,
including standard Vietnamese Home and 320px/2x text. No full suite or build run.

- [x] Correct vocabulary submission and add no-result-ID regression coverage.
- [x] Share dictionary filter presentation; refine assignment list/detail.
- [x] Add server-backed topic search and image-led cards; lighten vocabulary.
- [x] Illustrate Home cards and separate three colored metrics.
- [x] Format, targeted tests/analyzer and rendered review; fix findings.

Verification: 158 Home/Today Plan/IPA detail tests passed; 48 word-round,
assignment, mapper and repository tests passed. After final responsive/image
adjustments, 13 directly affected tests passed with screenshots. The vocabulary
page tests also passed in the initial scoped run. Scoped analyzer is clean.
Reviewed Home, large-text Home, assignment details/list and game-topic captures
under `build/learning-cards-review`. No full-suite run, build or remote CI claim.
