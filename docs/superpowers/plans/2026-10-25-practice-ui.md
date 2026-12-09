# Implementation Plan

## Compact Follow-Up

- [x] Inspect current card, picker and catalog filter contracts.
- [x] Reduce Speaking/Grammar height and increase picker density.
- [x] Replace Grammar chip rows with two compact menu selectors.
- [x] Verify filters, layouts, routes, formatter, analyzer and widget renders.

Follow-up verification: 77 Practice/RLG tests pass, including menu selection,
clear/dismiss, retained answers, 48dp dense picker targets and Practice routes.
Scoped analyzer is clean; formatter checked 28 files with no changes. Reviewed
actual 320/390px Practice, selected filters at 1x/2x and question-sheet renders in
`artifacts/ui-review/practice-compact-2026-10-25`. Speaking text and mascot have
non-overlapping layout bounds. No APK build or remote CI run.

1. [x] Inspect Practice, exercise flow, routes, state and existing components.
2. [x] Add bundled skill backgrounds and compact 2-2-1 layout.
3. [x] Refine shared exercise header, passage, player, picker and keyboard.
4. [x] Add/update focused tests, render review, format and analyze.

## Artwork

Built-in image_gen generated five independent landscape backgrounds. Final paths:
`assets/images/practice_{vocabulary,pronunciation,reading,listening,grammar}_wide.png`.
Prompt set: premium friendly 3D clay educational objects, soft studio lighting,
rightmost 40% subject and left 60% clean negative space, no UI/text/watermarks.
Subjects/palettes: blue open book/A tile on pale sky blue; coral microphone on
pale peach; emerald storybook on mint; blue headphones/turquoise waveform on
pale periwinkle; golden pencil and word blocks on pale ivory. Source originals
are retained under the Codex generated_images directory.

## Verification Outcome

- 180 tests passed: Practice, full RLG feature suite and app router regressions.
- After final artwork contrast/spacing polish, all 36 affected widget tests passed again.
- `fvm flutter analyze --no-pub lib test`: no issues; final scoped analysis also clean.
- Formatter checked 27 feature/test files without changes; `git diff --check` passed.
- Inspected widget renders for 320/390/430px, large-text picker, reading, listening
  and dark Practice. Captures: `artifacts/ui-review/practice-2026-10-25` (local).
- No API changes, package changes, APK build, live backend mutation, commit,
  deployment or physical-device profiling performed.
