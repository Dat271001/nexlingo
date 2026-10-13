# Compact Learning Surfaces

## Approved Scope and Journey

User-requested presentation follow-up to the October 12 setup/Home changes.
Home keeps a fixed compact identity/PRO/bell header without an avatar. Profile
opens its existing read-only name/email details as a separate protected route,
outside the bottom navigation, with Back returning to Profile. No edit endpoint,
new identity field, scoring rule or subscription behavior is introduced.

Placement recording retains blue capture/stop; retake and discard become plain
icon buttons after capture. Backend CEFR description is preserved and presented
as secondary information. Feedback uses a shared heading and two columns with
independent full text; it stacks only when large text leaves inadequate width.
Skill scoring and the existing skill grid are unchanged. Ready shortens daily XP
copy and removes the redundant completion sentence.

Shared mascot reactions retain triggers, timing, gestures, semantics and dismiss.
Short localized titles stay on one line; supporting copy is concise. Today Plan
cards compact category/title/reason/time/action, retaining available, unsupported,
in-progress, complete and removed states and the existing route mapping.

## State and Accessibility Checks

- No extra API calls for identity/details; session updates remain live.
- Profile entry/Back/auth guard, missing/long values and large text are tested.
- Recording actions keep tooltips, 48 px targets and pending-operation guards.
- PRO and activity buttons have compact visible surfaces but 48 px tap targets.
- Result feedback/description wrap without clipping; no fabricated word counts.
- Mascot live-region announces full copy and controls remain reachable.
- Activity disabled/unsupported behavior, progress and duplicate-open guard stay.

## Implementation and Verification

Use current design tokens and feature components. Update affected localization,
UI and regression tests only. Format, scoped analyze, targeted tests, inspect
rendered narrow/large-text/light/dark layouts. No full suite/build/commit/push.
No suitable specialist/Superpowers skill is available; existing repository
product/design guidance applies. No material business unknown blocks this scope.
