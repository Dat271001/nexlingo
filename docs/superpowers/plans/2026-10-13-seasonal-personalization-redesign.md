# Implementation Plan

- [x] Audit shared Hero, picker, preferences, routes, design tokens and assets.
- [x] Refine Hero image presentation and rebuild picker with visual selectors.
- [x] Localize descriptions/applied state and update focused regression tests.
- [x] Inspect rendered UI across seasons, small screens and enlarged text.
- [x] Run formatter, analyzer, one final full suite and diff validation.

Full suite: 2,046 passed. Source analyzer: clean. Root analyzer still reports
10 informational lints in an unrelated generated local test listener under
`build/fcm_test_temp`; see the verification report for the explicit limitation.
