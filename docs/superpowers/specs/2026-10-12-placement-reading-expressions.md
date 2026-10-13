# Placement Reading And Expressive Mascot

## Approved Follow-Up

The user requests less repeated coaching text, a clearer reading passage with
task guidance, and more expressive mascot reactions. Existing product, design,
setup and mascot contracts apply. No scoring, request, routing or timing change.
No suitable additional UI/Superpowers skill is installed.

## Screen And State Contract

- Placement intro/start, questions, backend result and explicit Continue remain.
- Remove the always-present coach message and correctness/lightbulb icon from
  the question header. Keep progress and optional backend answer explanation.
- Nonblank reading passages get a labeled, bordered reading card and concise
  localized task guidance. Prefer a nonblank backend instruction; otherwise use
  choose-answer or enter-answer copy matching the existing answer controls.
- Full passages remain in the existing page scroll, with no truncation/nested
  scroll. Header/footer, keyboard safety, validation, retry and selection persist.
- Existing mascot reaction thresholds/lifetimes remain. Improve authored facial
  and limb keyframes, easing and pose reset within the current eight Rive modes.
- Explicit reaction events may replay a settled expression without reloading the
  artboard. Ordinary rebuilds, hidden routes and lifecycle resume never replay it.
- Reduced motion retains the existing still image; no new timers or loop policy.

## Plan And Verification

1. Simplify question header; replace the passage panel and add EN/VI strings.
2. Edit existing mascot source, verify/inspect/rebuild the bundled Rive asset;
   preserve geometry identity, mode mapping and one-shot settling.
3. Update only affected tests for reading, feedback absence, expression/reset,
   explicit replay, accessibility and responsive behavior.
4. Run formatting, scoped analyzer and focused placement/mascot/game tests. Review
   real-font reading renders and native Rive frames. No app build or full suite.
