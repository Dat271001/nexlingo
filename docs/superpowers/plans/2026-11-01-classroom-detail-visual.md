# Classroom Detail Visual Plan

1. Complete: inspect current detail, shared assignment variant, artwork and tests.
2. Complete: localized title, backdrop/overview, pill tabs and content rows.
3. Complete: fixtures, rendered review, analyzer and regression verification.

## Verification

- Generated localization and formatted changed Dart files.
- Targeted analyzer: no issues.
- Classroom/assignment regression suite: 84 tests passed.
- Final classroom render/action suite: 13 tests passed, including title
  distinction, filtering, topic action, attachment selection and file open.
- Reviewed all three tabs at phone size, 320px large text and dark tablet.
  Softened the lower background transition after render review. Capture tests
  enable actual shadows temporarily and restore debug state before completion.
- Evidence: `artifacts/ui-review/classroom-detail-2026-11-01/`.
- No live backend/device or release build validation performed.
