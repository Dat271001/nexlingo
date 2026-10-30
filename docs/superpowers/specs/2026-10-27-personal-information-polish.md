# Personal Information Refinement

## Scope and Journey

User requests a more professional read-only Personal Information screen and
removal of the trailing icon button on the Profile identity card. Profile's
Personal Information row remains the entry. Native Back returns to the retained
Profile; direct entry uses the existing Profile fallback. No route/API changes.

## Presentation and States

- A full-width pale primary identity band contains the shared avatar and name.
- An unframed account section shows labeled name/email rows, subtle separators
  and plain primary icons. No fake editing, verification status or new fields.
- SessionBloc remains the source; updates repaint immediately without another
  request, loading state or cache. Missing fields retain localized fallback copy.
- Long names/email, large text, dark mode and narrow screens wrap and scroll.
- Avatar uses the existing shared image loading/error fallback. No upload action.
- Remove the Profile identity button and its callback; preserve other actions.

## Plan and Verification

No suitable specialist/Superpowers skill is available. This is presentation-only
work within the requested scope; no material business unknown needs approval.
Update the two views, adjust entry tests, add detail layout/missing-value checks,
run formatter/scoped analyzer/Profile and route tests, and inspect captured
normal/narrow/large-text/dark screens before completion.

## Verified

- Formatter and scoped analyzer pass; diff whitespace check is clean.
- 38 Profile tests and 3 actual-router information-entry tests pass.
- Reviewed rendered 390dp Vietnamese identity/details and 320dp, 1.6x text,
  dark detail images under `artifacts/ui-review/personal-information-2026-10-27`.
- No device run, full build or remote CI run was performed.
