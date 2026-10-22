# Placement Reading And Expression Verification

## Changes

- Removed repeated inline coach copy and correctness/lightbulb icons from all
  placement question types. Kept optional backend previous-answer explanation.
- Added a labeled reading card, paragraph spacing and localized task guidance.
  Nonblank backend instructions take priority; fallback copy matches choice or
  typed answers. Blank passages add no empty card. Full text uses the page scroll.
- Authored greeting blink/wave, success wink, happy-eye celebration and supportive
  eyebrow/nod/mouth/hand poses with cubic easing. Kept eight mode identities,
  one-shot settling, static reduced-motion fallback and existing reaction policy.
- Added an explicit replay trigger and optional reactionId so a new reaction can
  replay its expression without reloading the artboard. Rebuilds and hidden-screen
  updates do not replay. No business, API, route or answer-timing changes.

## Verification Results

- **153 focused tests passed**, `build/placement-reading-final.log`.
- Scoped analyzer: **No issues found**, `build/placement-reading-analyze.log`.
- Changed Dart files formatted; `git diff --check` clean (existing CRLF notices
  only, not whitespace errors).
- Official local Rive CLI 1.0.4 verify/inspect: **0 errors, 0 warnings**, one
  artboard/machine, eight timelines, 57 vector shapes and one optional trigger.
- Regenerated scene and packaged runtime asset: 17,802 bytes. Build output and
  bundled asset share SHA-256
  `5D6A3B1316DCBDE73A773559A011FC26EAA2D69589B261F875C6AB3EA891A575`.

Only the placement-view and native-mascot test files were edited. Added coverage
for EN/VI instructions, choice/free text, blank passages, preserved paragraphs,
missing inline coach/icon, backend explanation availability, real facial/limb
changes and interrupted-pose reset, explicit replay, stable controller identity
and ignored replay while hidden. Existing reduced-motion, lifecycle, fallback,
repaint-isolation and boundary-pixel checks remain enabled.

## Commands

```powershell
fvm flutter test --no-pub test/shared/mascot test/features/placement_test/presentation/placement_test_view_test.dart test/features/vocabulary/presentation/mini_game_instant_test.dart test/features/speaking/presentation/speaking_mascot_test.dart --dart-define=MASCOT_CAPTURE=true --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/placement-reading-2026-10-12/rendered --reporter expanded
fvm flutter analyze --no-pub lib/features/placement_test/presentation/placement_test_view.dart lib/shared/mascot lib/l10n/generated test/features/placement_test/presentation/placement_test_view_test.dart test/shared/mascot/nexlingo_mascot_test.dart
git diff --check
```

Tests used the existing writable `build/fcm_test_temp` as TEMP/TMP. ARB changes
were generated using `fvm flutter gen-l10n`; generated Dart was not hand edited.

## Rendered Review

Reviewed real-font captures in
`artifacts/ui-review/placement-reading-2026-10-12/rendered`:

- `reading-vi-choices.png`: 320px, text scale 1.6, labeled passage and guidance;
  full text scrolls, footer remains reachable.
- `reading-en-typed.png`: 720px dark, text scale 1.6, passage/question/input/footer.
- `placement-multipleChoice-320.0.png`: clean progress/question/answers without
  the removed coach row or lightbulb.
- `listenChoose-streak.png`: centered reaction and backdrop in dark landscape.

Inspected actual Rive `celebrating.png`, `encouraging.png` and `success.png` under
`artifacts/ui-review/rive-mascot/rendered`, including the final happy-eye arcs.
No clipping/overlap observed in reviewed captures. Native tests verify movement,
settling and paint isolation; no physical-device frame-time claim is made.

No full test suite, app build, device run, remote CI, commit or push was performed.
Unrelated pre-existing changes remain intact.
