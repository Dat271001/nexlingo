# Assignment Card Refinement

User-approved reference: compact module/icon/chevron header, assignment title,
course subtitle, subtle divider, then deadline at the start and a status/word
count capsule at the end. Preserve current module icons and remove their filled
background. Keep existing theme blue, card tokens and localized status labels.

List/filter -> assignment or graded report -> Back retains the existing filter
and refresh. Backend fields and current routing remain authoritative. Missing
course/count are omitted; missing deadlines retain the existing localized copy.
Long content wraps, including footer metadata on narrow or large-text layouts.
No new actions, API, status, cache or grading rule.

Implementation: update AssignmentCard and its local status presentation only.
Verify existing assignment route/filter tests, formatter/scoped analyzer, and
render normal and narrow/large-text cards using the existing capture harness.
Repository UX/design guidance applies; no applicable specialist skill or
material business unknown blocks this presentation change.

Verified: scoped analyzer and formatter pass; 10 existing assignment/filter and
graded/ungraded navigation tests pass. Reviewed 390dp Vietnamese graded card and
320dp, 1.6x text assignment list captures in
`artifacts/ui-review/assignment-card-2026-10-28`. No device or release build run.
