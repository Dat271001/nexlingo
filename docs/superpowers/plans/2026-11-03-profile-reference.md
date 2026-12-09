# Profile Reference Plan

1. Complete: inspect product/design/state/navigation/assets and record screen contract.
2. Complete: recompose Profile header, ability gauge and existing destination cards with
   semantic tokens, bounded static art, responsive layout and localized copy.
3. Complete: verify states/navigation/layout through existing tests and focused additions;
   inspect rendered captures, fix issues, run scoped analyzer and formatter.

Verification: 246 scoped tests passed across Profile, Settings, Progress and the
full router suite. Nine focused render/journey tests passed at 320/390/768px,
VI/EN, light/dark and up to 2x text. Reviewed success, loading, unassessed,
failure/retry and lower-card captures under
`artifacts/ui-review/profile-reference-2026-11-03/rendered`.
Visual review corrected Vietnamese encoding, tightened the Skills entry into
the section header and refined the mountain landscape. Final follow-up reuses
the bundled crown and StatusBarRegion for correct light/dark system icons.
Final Profile rerun: all 51 tests passed with captures enabled, including
system-bar contrast assertions. Scoped analyzer clean; formatter and diff
whitespace checks pass. Final Premium capture inspected after the crown change.
No physical-device frame-time, live backend or Play purchase validation.
No commit, push or dependency changes.

Follow-up navigation/header fix: Roadmap now uses the canonical tab route rather
than push; the title/settings toolbar sits above the Expanded scroll viewport.
175 Profile/router tests pass, including selected-tab/return regression coverage.
Two focused 320px normal/2x-text captures pass and were visually inspected after
scrolling; the toolbar remains fixed and Settings stays usable.
