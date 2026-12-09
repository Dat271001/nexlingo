# Mini-game Feedback Plan

1. Complete: inspect live routes, shared reactions, audio and result ownership;
   record approved scope and state contract.
2. Complete: add sound adapter/controller and compact live-round feedback.
3. Complete: regression tests, generation, format/analyze and rendered review.

## Verification

- `flutter analyze lib test tool/generate_game_sounds.dart`: no issues.
- 491 tests passed across vocabulary, shared mascot, placement coach reactions
  and the application router. Coverage includes mute persistence, confirmed-only
  effects, duplicate suppression, unknown correctness, lifecycle cancellation,
  audio/preference failures, bundled PCM cues and immediately usable Next.
- DTO/DI generation and localization generation completed. Existing AppConfig
  generation warnings remain: AppConfig is registered by bootstrap before DI.
- Format check: 71 changed/new Dart files, no changes required.
- `git diff --check`: passed.
- Inspected rendered 390px and 320px Vietnamese gameplay captures, including
  1.6x text. Streak feedback leaves questions and Next unobstructed, and the
  header geometry does not shift. Captures are under
  `artifacts/ui-review/minigame-feedback-2026-11-01/`.

## Device Follow-up

No native build or device audio audition performed. Check cue volume/timbre on
speaker/headphones and switching away during listening on a real device.
The local WAV files are generated reproducibly by
`dart run tool/generate_game_sounds.dart`; they contain no user data or network
dependency. No changes to backend grading, XP, route outcomes or Placement Test
reaction policy were made.
