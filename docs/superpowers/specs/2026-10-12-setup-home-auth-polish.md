# Setup, Home and Auth Polish

## Approved Scope

The user requests compact assessment results, blue recording controls, removal
of the roadmap next-step hint, a fixed Home identity/actions header with a PRO
entry, and explicit keyboard focus traversal with a higher auth card.
No scoring, entitlement, API, persistence or submission semantics change.

## Screen Contracts and States

- Assessment result: preserve all available backend scores and feedback. Use
  three skill columns and two rows for the five supported scores; do not invent
  a sixth skill. Allow fewer columns with large text on narrow screens. Missing
  scores remain absent. Continue keeps its existing loading/duplicate guard.
- Pronunciation: idle and active recording controls use blue/white. Only the
  finished recording shows discard beside retake. Discard uses the existing
  cancellation event and file cleanup. Pending operations disable both actions.
- Roadmap: loading and loaded content retain their shared frame and footer;
  remove only the next-step explanatory sentence.
- Home: pin identity and actions above the refreshable content. Keep unread
  badges and the existing Premium route. PRO precedes the borderless bell.
  Reflow the header at narrow widths/large text rather than overlap controls.
- Auth: Next or Done on a non-final input moves to the next field. Final Done
  dismisses the keyboard, never submits. Both forms lift an additional 24 px
  while focused with the keyboard open. Dispose owned focus nodes.

## Plan and Verification

1. Reuse current tokens, setup frame, session identity, and Premium navigation.
2. Implement scoped presentation changes and English/Vietnamese copy.
3. Update focused layout, interaction, navigation and state regression tests.
4. Format and analyze changed code; run only affected test files. Review
   captured result, Home and keyboard layouts, including small/large-text cases.

No material backend unknowns. No suitable UI specialist/Superpowers skill is
installed; repository product, design and responsive guidelines apply.
