# Shared Dialog Implementation

- [x] Inventory nine simple dialogs and two custom Speaking sheets; read theme/tests.
- [x] Record user-approved global layout and preserved per-flow outcomes.
- [x] Add one shared component and typed show helper; migrate simple dialogs.
- [x] Update small geometry/result coverage and existing dialog regressions.
- [x] Run focused tests, rendered review, analyzer, formatter and diff check.

## Verification Results

September 22, 2026, current working tree on `feat/learning-ui-polish`:

- Focused shared-dialog, placement, settings, session, Speaking, IPA practice,
  vocabulary pages and router selection: PASS 179/179 (61s).
- Final shared-dialog and placement rerun after the analyzer-only braces fix:
  PASS 40/40 (12s). No behavior changed in that fix.
- Real-font capture selection: PASS 11/11 (4s), ten PNGs in ignored
  `artifacts/ui-review/shared-dialogs-sep22`. Inspected 320/1.0, 320/2.0,
  430/1.6 dark, 800/1.0 and Vietnamese logout 320/1.6. Stacked/equal-width
  actions and wrapping were visible without incoherent overlap in these samples.
- `fvm flutter analyze`: PASS, no issues (16.7s); formatter: eleven files,
  zero changes; `git diff --check`: PASS.
- Initial focused run had one missed off-screen Speaking confirmation tap at
  320/1.6. The regression now scrolls to the action and asserts hit-testability
  before confirming; the existing session-end assertion remains. Long content
  and actions intentionally share a scroll viewport rather than clipping text.
- Nine simple dialogs migrated. Speaking text input and hints sheets remain
  custom. No copy, request contract, business result or dismissal rule changed.
- No full suite, APK, profiling or physical-device check. No commit, push,
  merge, branch switch or unrelated WIP discard.
