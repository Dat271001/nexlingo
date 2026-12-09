# Course Covers Plan

1. Complete: inspect course fields, list/card, routes, tokens and asset conventions.
2. Complete: generate six original covers and optimize to 800x600 WebP.
3. Complete: title resolver, adaptive cover cards, asset registration and tests.
4. Complete: targeted analyzer clean, 79 classroom tests pass, rendered review
   at 320/390/768 logical pixels including 200% text, dark mode and DPR 3.

## Verification

- `dart format`: seven related Dart files formatted.
- `flutter analyze --no-pub`: seven related Dart files, no issues.
- `flutter test --no-pub test/features/classroom`: 79 passed.
- Rendered card test suite: seven passed with NAVIGATION_CAPTURE enabled.
- All six bundled WebP assets decoded by Flutter at 800x600.
- Checked one/multiple classes, missing fields, title normalization/ambiguity,
  per-course navigation and return, stable keys, decode size and unchanged AppBar.
- Screenshots: `artifacts/ui-review/course-covers-2026-11-02/` (local artifacts).
- Initial screenshot tests failed because shadow debug state was restored after
  invariant checks. Fixed with try/finally inside the test wrapper and reran.
- No full app build, full-repository test run or physical-device profiling.
- No commit, push or deploy.

## Assets

Generated using imagegen; exported to optimized WebP, quality 84. Each is 800x600.
No external image downloads, runtime generation, new dependencies or API changes.

| Path | Bytes |
| --- | ---: |
| assets/images/courses/communication.webp | 69154 |
| assets/images/courses/travel.webp | 115902 |
| assets/images/courses/business.webp | 47560 |
| assets/images/courses/exam.webp | 50290 |
| assets/images/courses/beginner.webp | 41124 |
| assets/images/courses/default.webp | 69464 |

## Changed Files In This Task

- The six assets above.
- `pubspec.yaml`: register the courses subdirectory only.
- `lib/features/classroom/presentation/course_cover_resolver.dart`
- `lib/features/classroom/presentation/widgets/course_cover.dart`
- `lib/features/classroom/presentation/widgets/classroom_widgets.dart`: CourseTile only.
- `lib/features/classroom/presentation/pages/classroom_pages.dart`: stable list key only.
- `test/features/classroom/course_cover_resolver_test.dart`
- `test/features/classroom/course_cover_card_test.dart`
- `test/features/classroom/classroom_pages_test.dart`: unique fixture IDs.
- `docs/superpowers/specs/2026-11-02-course-covers.md`
- This plan and verification record.

Local title-based artwork is illustrative, not backend classification. Unknown or
multi-category titles intentionally use default.webp; no verified ID/category
mapping exists. Other pre-existing worktree changes were left in place.

## Compact Metadata Follow-up

- Moved CEFR badge from image to the right column under the title.
- List cards use dd/MM/yyyy dates; shared date helper and other screens unchanged.
- Updated tests assert badge placement and exact numeric date range.
- Formatter completed; 20 card/page tests passed with screenshot capture.
- Inspected 390px and 320px/200% renders in
  `artifacts/ui-review/course-covers-compact-metadata/`.

## Bottom-left Badge Follow-up

- Latest user request supersedes the right-column placement: CEFR is now over
  the bottom-left of the cover, inset 6px, with an opaque theme surface.
- Numeric dates remain unchanged. Removed the duplicate right-column badge.
- Formatter completed, targeted analyzer clean, seven card tests passed.
- Tests assert the badge's left/bottom offsets across responsive layouts.
- Inspected 390px and 320px/200% renders in
  `artifacts/ui-review/course-cover-bottom-badge/`.
