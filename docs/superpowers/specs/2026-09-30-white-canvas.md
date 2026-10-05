# White Canvas Visual Refactor

## Approved Scope

The attached September 30 brief approves a presentation-only, theme-first change.
Keep the current branch and all earlier uncommitted work. No changes to routes,
state, requests, business behavior, or dependencies; no commit/push. No installed
Superpowers or UI specialist skill is available; repository product/design rules
and existing components govern the implementation.

Pure white applies to the light theme. Preserve the supported dark theme. Home is
explicitly a normal screen in this brief: replace its scenic/translucent treatment
with opaque surfaces, retaining identity, data, shortcuts, actions and keys.
Retain the current accessible primary blue rather than lighten filled CTAs.

## Screen Contract / States

| Journey | Presentation change | Preserved behavior |
| --- | --- | --- |
| Home -> review/learning/shortcuts | White canvas, opaque featured/standard cards | Independent data/loading/error/retry, caller navigation, mascot |
| Learn/catalog/games/history | White page, bordered cards, flat summary | Filters, virtualization, paging, gameplay and scores |
| Progress/IPA/Speaking report/Premium | White headers and content bands | Real metrics, recording/audio, session and payment flows |
| Profile -> settings/security/account actions | White grouped option surface | Identity, dialogs, deletion/logout/loading/error behavior |
| Settings and other normal lists | Inherit white theme, subtle filled inputs | Existing selections, focus, validation and actions |
| Auth/Splash/Welcome/setup/immersive tasks | Preserve explicit branded scenes/headers | Entire existing flow unchanged |

Loading, cached content, empty, error, retry and submission states retain their
current widgets/actions. Keep text scaling, SafeArea, semantics and comfortable
touch targets. No invented Roadmap/Today Plan/notification data or screens.

## Plan

- [x] Inspect tokens, shared surfaces, exceptions and relevant tests.
- [x] Centralize canvas/input/border roles and standard/interactive/featured cards.
- [x] Remove normal-screen tinted overrides and Home transparency; retain setup exceptions.
- [x] Run focused responsive tests and inspect rendered light/dark samples.
- [x] Format, analyze, diff-check; attempt Android profile and record real evidence.
- [ ] Validate current Android build UI/Raster frame budgets in DevTools.

## Performance

Prefer border-only repeated content; elevation 1 for interactive and 2 for featured
surfaces with one restrained theme shadow. No blur/filter/shader, new opacity
animation or repaint boundaries. Preserve existing lazy lists and builder scopes.
Profile on the connected device if build/tooling and access permit; distinguish
rendered fixture evidence from real authenticated journeys and frame measurements.

## Verification Outcome

- Formatted changed Dart files; `fvm flutter analyze`: no issues.
- Final focused `fvm flutter test ... --reporter expanded --no-pub`: 331 passed.
  Includes design-system/shared surfaces, Home, Profile, Progress, Premium,
  Settings, vocabulary games/catalog/progress/overview, placement, onboarding
  and Speaking presentation tests. No full suite was run.
- `git diff --check`: passed. Existing CRLF conversion warnings are not errors.
- Updated the old Register UI test to locate the existing submit key rather than
  the obsolete AuthPrimaryButton type; retained all keyboard/touch-target checks.
- Rendered evidence in ignored local `artifacts/ui-review/white-canvas-2026-09-30/`.
  Inspected Home 390, Profile 390, Progress 390, games 390, catalog 320/text 1.6,
  dark games 320/text 1.6, IPA 360 and dark 430/text 1.6, and scenic Register 390.
  These are fixture renders, not device frame-time measurements.

### Profile Limitation

Ran `fvm flutter run --profile --flavor development -t lib/main_development.dart
-d 2b93bb2f --no-pub` on RMX1973 (Android 11). Build/install/VM service succeeded,
but the installed app displayed an older UI. Inspection found a freshly compiled
20,795,880-byte arm64 app.so while Gradle's merged arm64 libapp.so remained
18,537,232 bytes and the installed UI matched that stale artifact. A targeted
build-cache cleanup was blocked by the execution policy; no source/build config
was changed to bypass it. The Flutter run process was stopped.

DevTools URL was produced, but browser automation reported no browser and the
native automation helper was unavailable. No reliable current-build UI/Raster
trace was captured. Startup skipped-frame logs from the stale build are not
evidence for this refactor. 60fps acceptance is NOT confirmed.

Remaining manual QA: rebuild without the stale native merge artifact, verify the
white Home is installed, then inspect DevTools frame charts for scrolling,
tab switching, navigation and the supported learning flows. Preserve real auth
and learning state. No commit or push was performed.
