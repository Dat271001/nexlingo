# Classroom Assignment Filters Plan

1. Complete: inspect Practice, classroom reuse, assignment API and paging.
2. Complete: relocate entry, shared compact dropdown and course filtering.
3. Complete: domain/widget regressions, rendered review, formatter and analyzer.

## Verification

- Targeted analyzer: no issues; formatter and diff whitespace checks passed.
- Practice/classroom/assignment suite: 112 tests passed, including seven domain
  filter/paging/error/race cases and navigation to existing graded submissions.
- Final classroom render/menu verification: 13 tests passed.
- Router regression suite: 114 tests passed.
- Reviewed Practice tools, classroom assignment cards and open filter menus at
  390px, 320px with 2x text, and dark tablet size.
- Evidence: `artifacts/ui-review/classroom-filters-2026-11-01/`.
- No live backend, device or release build verification.
