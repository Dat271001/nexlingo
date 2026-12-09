# Shared Mascot Reactions And Placement

Live WordRoundPage feedback is superseded by
[nonblocking mini-game feedback](2026-11-01-minigame-feedback.md).
Placement and unrouted legacy adapters retain the contract below.

## Approved Scope

User requests a reusable mascot overlay and its use during initial placement,
with richer, smooth gestures. Product/UX, journeys, screen/component/design rules,
architecture and existing placement/mascot specs were reviewed. No applicable
Superpowers or UI specialist skill is installed. No business unknown blocks this
presentation-only change.

## Journey And Screen Contract

Mini-games keep immediate greeting, every third correct/every second wrong
reaction and completion. Placement keeps its intro -> explicit start/resume ->
backend questions -> backend result -> explicit Continue journey. First loaded
question greets once; server-confirmed streaks trigger occasional overlays, and
confirmed completion celebrates. Never infer correctness from the selected answer
or result score. Missing correctness is neutral. Retry, selection, audio ticks,
recording and rebuilds do not repeat overlays or delay network/route transitions.

The shared layer owns only presentation: immutable reaction, controller, centered
layout, dim/blur backdrop, timer, dismiss, semantics and lifecycle. Features own
event policy, thresholds and copy. Placement retains its compact feedback and
optional previous-answer explanation, but removes its duplicate inline mascot.

## States And Motion

- Entry: mini-game greeting includes loading; placement greeting waits for a real
  question and never blocks start/skip requests or error recovery.
- Answer accepted: show sparse encouragement/celebration using verified feedback.
- Failure/exit/sync/recording/submission: dismiss; existing controls/banners remain.
- Result: celebrate once; Continue remains the existing explicit action.
- Motion: existing eight Rive expressions plus bounded, distinct greeting sway,
  supportive nod, success lift and celebratory bounce/small confetti. No new asset,
  dependency, per-frame feature rebuild, network image, indefinite loop or delay.
- Dismiss: tap backdrop or accessible Close; default 1600ms greeting/1800ms event.
  Block pointer and background semantics; no extra navigation route.
- Background/covered/disposal: cancel timers and motion, retain offstage controller.
- Reduced motion: static mascot/text, no transform or confetti animation.
- Narrow/landscape/large text: bounded visual area, wrapping copy, scroll when needed;
  Close and SafeArea stay reachable. No changes to answer timing/scoring semantics.

## Implementation / Verification Plan

1. Extract shared reaction component under `shared/mascot`; mini-game adapter
   retains policy and compatibility keys.
2. Add bounded local gesture/celebration painter, reusing existing mascot runtime.
3. Add placement adapter using existing coach/server state and stable view Stack.
4. Update impacted tests; add controller/lifecycle/reduced-motion/render coverage
   and placement server/null/failure/dedup cases. Keep assertions meaningful.
5. Format, scoped analyze, relevant tests and real-font rendered review. No full
   suite, build, device run, commit, push or CI config changes.
