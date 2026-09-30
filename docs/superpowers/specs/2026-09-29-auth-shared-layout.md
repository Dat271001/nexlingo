# Shared Auth Presentation

Approved direction: the user's September 29 refactor brief. Presentation only;
no changes to events, validators, payloads, repositories, navigation or session
resolution. No suitable Superpowers/UI specialist skill is available.

## Journey And Screen Contract

Login -> existing password/Google authentication -> existing SessionBloc routing.
Login <-> Register uses existing callbacks. Registration success remains a
notification followed by the existing callback, not authentication or OTP.

Both screens use the supplied background_login.png, top-centered cover, outside
the foreground scroll viewport. Scaffold does not resize for the keyboard.
SafeArea and keyboard padding constrain only foreground content. A minimum-height
scroll child bottom-aligns naturally sized cards with shared margins/max width.
On short screens or large text, content scrolls rather than clipping. Register
extends upward; equal top edges are deliberately not required.

Reuse AuthCard and AuthTextField; add a compact field variant without changing
Change Password's existing field appearance. Add AuthScaffold, AuthGradientButton
and AuthSecondaryButton for the actual repeated layout and control styling.
Use existing blue, spacing, typography and radius tokens (card radius 28),
neutral surfaces, one subtle shadow, no blur. Keyboard/disabled transitions use
160ms and respect reduced motion. SVG loading requires flutter_svg, absent from
the current dependencies; register assets/svg/ic_google.svg explicitly.

## Applicable States

| State | Contract |
| --- | --- |
| Idle | Existing localized form, autofill, keyboard actions and toggles |
| Validation | Existing rules/messages; natural height and scroll |
| Password loading | Preserve field lock, action locks, PopScope |
| Google loading/resolving | Preserve phase handling and existing editable fields |
| Auth failure/cancel | Existing localized inline recovery / silent cancel |
| Register success | Existing notification/callback, no new session behavior |
| Keyboard / small viewport | Foreground scroll; background bounds unchanged |
| Dark / large text | Theme-aware surface/text; wrapping and minimum targets |

Existing keys remain on their native controls. No outstanding product unknowns.

## Implementation Plan

- [x] Inspect current user-modified pages, components, flows and focused tests.
- [x] Run baseline: 48 pass, 5 fail (obsolete UI expectations and large-text layout).
- [x] Extract shared layout/controls and migrate presentation only.
- [x] Test alignment, background geometry, form behavior and SVG/loading.
- [x] Format, analyze, focused tests, rendered review and diff check.

Existing branding/splash assets and user onboarding edits are outside this task.
No full suite, builds, commits or pushes.

## Verification

- Changed Dart files formatted; `fvm flutter analyze`: no issues.
- Focused Login, Register, Change Password and auth layout tests: 91 passed.
- Rendering run: 28 passed, 62 PNGs under the ignored directory
  `artifacts/ui-review/auth-shared-layout-2026-09-29/rendered/`.
- Inspected Login/Register at 390px Vietnamese, Register at 320px/1.6,
  dark validation at 430px/1.6, both keyboard states and tablet Login.
  Test captures use the repository's Roboto font loader; keyboard is simulated
  through viewInsets, not a rendered native keyboard.
- `git diff --check`: passed. Existing native branding files produce only
  Git line-ending notices, not whitespace errors.

Regression fixes include wrapped input hints, content-sized actions, stable
loading geometry and provider-scoped Register callbacks. The primary control
dismisses editing focus before invoking its existing callback, preventing
selection handles from obscuring validation/terms after the layout grows.
Business code, localization, route ownership and user onboarding edits remain
unchanged. Real Android/iOS keyboard and autofill QA remains a manual check.
