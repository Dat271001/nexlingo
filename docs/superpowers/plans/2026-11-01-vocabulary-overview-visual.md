# Vocabulary Overview Plan

1. Complete: inspect overview, summary contract, routes, assets and state tests.
2. Complete: implement responsive ring, counters, review and discovery UI.
3. Complete: localizations, updated tests, analyzer, rendered review and fixes.

Verification:
- Formatter: 3 Dart files, no pending changes.
- Targeted analyzer: no issues in the page and 2 changed test files.
- Overview, vocabulary pages and catalog suites: 69 tests passed.
- Reviewed rendered normal/small/large-text layouts, dark theme, discovery,
  initial loading and zero-due states. Fixed the 320px ring overflow and dark
  overview background during review; large API counters scale down to fit.
- Screenshots: `artifacts/ui-review/vocabulary-overview-2026-11-01/`.
- `git diff --check` passed. No release build or physical-device run performed.

Follow-up requested: match Explore rows to Learning modes and use a waved review
silhouette instead of a rounded rectangle. Reuse the silhouette in loading;
preserve routes, API counts, zero/missing states and responsive content layout.
Complete: targeted analyzer clean, formatter clean, 47 overview/page tests pass.
Tests cover the curved clip and equal row widths. Reviewed phone, large-text,
dark and loading renders in
`artifacts/ui-review/vocabulary-overview-wave-2026-11-01/`.

Compact alignment follow-up complete: smaller mastery ring, centered upper
divider aligned with the middle counter boundary, reduced metric padding and
single-line labels. Overview suite: 21 tests passed including alignment, ring
size and label overflow assertions. Page analyzer clean; inspected 320px and
390px Vietnamese renders in
`artifacts/ui-review/vocabulary-overview-compact-2026-11-01/`.
