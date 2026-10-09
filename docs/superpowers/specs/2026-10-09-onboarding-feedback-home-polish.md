# Onboarding Feedback And Home Polish

Explicit user approval: blue Back/Skip controls, survey validation through the
existing transient app banner, less top spacing, notification permission on
Login entry, and a more balanced Home journey section. No applicable installed
Superpowers/UI specialist skill; use repository UX/design/components.

## Journey And States

- Intro -> Login: request OS notification permission after the Login frame,
  without awaiting it for navigation/login. No prompt on intro/register; discard
  deferred prompt if Login is no longer current. Existing installed permission
  flag prevents repeat OS prompts. Denial/Firebase failure never blocks login.
- Authenticated/restored session: existing token binding, resume synchronization,
  logout cleanup and cold-tap gating remain unchanged. Never register a token
  with the backend while signed out.
- Survey empty required selection or fourth skill: one existing localized error
  banner; no error row, no geometry shift, no POST. Selections/three-skill limit
  stay intact. Clear only this view's own feedback on editing/Back/disposal.
- Banner: one SafeArea inset plus 4dp gap, preserve horizontal notch protection,
  expiry, close action, scrolling large content and replacement ownership.
- Home journey: two evenly sized metric cells when space permits; stack with
  large text/narrow constraints. Real XP/streak only; retain partial, zero, empty,
  skeleton, error and retained-data refresh behavior. Existing premium action.
- Enabled Back/Skip use primary; disabled styles/duplicate-submit guards remain.

## Verification Plan

Focused files only: survey, public intro, placement, Home, notification host,
FCM service and app notification scope; router regressions where relevant.
Format and analyze affected paths; inspect rendered Home/survey at normal and
large text. No full suite, build/device run, commit or push.

## Progress

- [x] Inspect product contracts, affected widgets, session/router and FCM ownership.
- [x] Implement scoped changes and regressions.
- [x] Targeted tests, format/analyzer, rendered review, diff check.

## Verification Results

- 278 focused tests pass: notification scope, notifications feature/shared host,
  public intro, survey, placement and Home. No full-suite run.
- Regression coverage includes deferred initialization after leaving Login,
  allow/deny, overlapping authentication, permission failure, disposal, and a
  session change while Login is already visible. The last case also ensures a
  frame is scheduled for the deferred permission callback.
- Survey required/max-three validation uses one expiring banner without moving
  the footer; editing/Back clears only owned feedback. Banner inset checks cover
  0/24/48dp status bars plus horizontal safe insets.
- Formatter check: 16 files, zero changes. Targeted analyzer: no issues.
- Six capture tests pass. Inspected Vietnamese Home at 390px/1x and 320px/2x,
  plus survey validation at 390px/1x and 320px/1.6x. Render evidence is local in
  `build/onboarding-polish-renders/`; cards remain balanced and large text stacks.
- `git diff --check` passes. No build, device run, commit or push. Actual native
  permission-dialog delivery still requires device verification.
