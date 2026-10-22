# Mini-game Interaction And Rendering Refresh

## Approval And Evidence

The attached October 11 implementation brief approves all four game presentation
updates and contextual mascot reactions. It supersedes the permanent mascot
header in the September 26 spec, not its instant evaluation/queue contract.
Product, UX, flows, component/design rules, architecture, responsive guide and
prior vocabulary plans were inspected. No applicable specialist skill is installed.

## Journey And Screen Contract

Existing picker/topic/word entry -> real vocabulary pool -> local answer feedback
-> existing 300ms automatic progression (immediate for reduced motion) -> local
result -> replay or existing caller/picker. Exit confirmation and audio ownership
remain in VocabularySessionFrame. No new routes, dependencies or API fields.

- Listen: prominent play/stop control, local loading indicator, bounded pulse
  during playback, full answer labels with optional existing word thumbnails.
- Scramble: stable 48dp-or-larger letter slots, tap/remove/reset as before,
  separate letter bank and pinned Check. Repeated letters retain index identity.
- Fill: readable wrapped sentence with highlighted blank/selected word; choices
  still evaluate immediately. Never change matching or answer validation.
- Matching: two labeled groups, equally readable cards, selected/check/error
  symbols, completed pairs remain disabled. No connection painter.
- Result: actual local correct/answer counts and accuracy; no invented rewards.

## State / Accessibility Matrix

| State | Presentation |
| --- | --- |
| First read | Question/option-shaped skeleton, no blocking mascot |
| Empty / failed read | Existing empty/retry and shared error banner |
| Ready | Controls available immediately, no animation waits |
| Selection | Local press scale and short border/surface feedback |
| Correct / wrong | Existing locked feedback, symbols plus colors, then existing advance |
| Audio loading / playing / error | Only audio control rebuilds; shared audio banner and stop lifecycle |
| Completion | Local result, pinned replay/back; queue never blocks |
| Background / hidden / exit sheet | Existing game clock/advance/audio pause; mascot cancels and stops |
| Narrow / long / large text | Content scrolls; tiles wrap; labels grow; footer honors SafeArea |
| Reduced motion | Static feedback; no press/entry/pulse motion; same data and actions |

## Mascot And Performance Decisions

One existing mascot instance, event-driven introduction, success, occasional
encouragement (not every mistake), milestones and completion. Short appearance,
IgnorePointer, no overlay stacking. Timers are canceled on replacement/disposal
and inactive routes. Reuse the existing lifecycle-aware asset/controller, paused
offstage after each reaction; no new animation package or per-tile Rive instance.
Introduction does not delay loaded questions. A game interaction replaces/dismisses
the introduction. Render review showed a centered greeting covered the audio label
and first answer on 320dp phones. All reactions therefore use the reserved progress
corner, including the greeting; its optional message is announced semantically.
Progress stays pinned while answers scroll, and new questions reset the scroll.

Screen-level builders track structural phases only; question state, progress,
audio and reactions update independently. Use short transforms and Material color
transitions; no blur/shader/large dynamic shadows or extra blanket repaint layers.
No runtime FPS claims: device/emulator/profile/release operations are not authorized.

## Verification

Target mechanics, duplicate taps, scoring/queue invariance, audio ownership,
mascot dedup/timer cleanup, hidden lifecycle, responsive text and reachable footer.
Real-font widget captures for four games and feedback/result, light/dark and
narrow/large text. Format and analyzer; focused tests during iteration; exactly
one complete suite at final verification. No commit/push/CI changes.
