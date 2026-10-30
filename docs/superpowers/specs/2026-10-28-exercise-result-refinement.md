# Exercise Result Refinement

User requests compact, well-ordered Exercise Results and removal of the redundant
assignment-submitted success text. Applies to both just-submitted attempts and
history/direct results through their existing shared result view.

## Screen Contract

One pale-blue summary emphasizes the official score, title/skill, correct/total
and duration. Optional passage/listening transcript stay collapsible. A review
heading precedes individual question cards: localized correctness status,
prompt, selected answer, correct answer when wrong/different, and full server
explanation. Use semantic green/red plus text/icons; never infer correctness or
recalculate score/count from returned item subsets.

Remove only the linked-success sentence. Pending/failed assignment linking and
explicit recovery remain visible and keep existing locks. Compact Replay/Done
actions stay in a SafeArea footer; Replay is conditional exactly as before on
the live attempt. Historical results get the same footer with existing replay
and Back-equivalent Done. Score/answer formatting, routes and mutations remain
unchanged. No invented assessment, teacher comment or completion threshold.

Cold result loading uses matching summary/question shapes. Long text wraps and
scrolls, including answers/explanations; large text and both themes use current
tokens. No unnecessary entry animation or extra requests.

## Plan

Inspect model, Cubit, two result hosts, shared components and tests. Update shared
presentation/footer/copy, then formatter, localization generation, analyzer and
affected exercise tests. Inspect normal, narrow/large-text/dark captures and fix
layout issues. No applicable specialist skill or material business unknown
blocks this user-authorized presentation change.

## Verification

Formatted all four affected Dart files; scoped analyzer reports no issues.
Exercise widget and engine suites pass all 52 tests, including official server
metrics, correct/wrong answers, explanation preservation, fixed footer, and
successful/failed assignment-link recovery without the removed success text.
Inspected rendered result summary and answer review at 390px, 320px with 1.6x
text, and 430px dark mode. Captures are under
`artifacts/ui-review/exercise-results-2026-10-28/`. Score and review hierarchy
remain legible, long content scrolls, and footer actions remain reachable.
No release build, physical-device review, or remote CI run was performed.

## Follow-Up: Selected Question Review

User requests no gray press effect on the passage toggle and question selection
instead of rendering every answer card at once. Keep the passage expansion and
focus indication, suppress only its splash/highlight. Apply the same source-toggle
behavior to the listening transcript for consistency.

The review section displays wrapping numbered controls, semantic correct/review
colors, selected outline, localized tooltips and selected accessibility state.
Only the selected question detail is rendered; default to position 1, falling back
to the first returned item if unavailable. Selection is local to the attempt and
does not navigate or request data. All answers and explanations remain reachable;
summary and footer stay unchanged. Match the skeleton to numbered controls and
one detail card. Verify selection and narrow/large-text/dark rendering.

Follow-up verified: formatter and scoped analyzer pass; all 52 exercise widget
and engine tests pass. Updated tests cover default-first display, switching to
question 2 and back with only one detail mounted, and transparent passage press
feedback. Reviewed normal, large-text and dark captures in
`artifacts/ui-review/exercise-result-picker-2026-10-28/`.
