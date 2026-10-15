# Mini-game Centered Reaction Verification

## Scope

Follow-up to the October 11 refresh, using the
[approved screen contract](../superpowers/specs/2026-10-12-minigame-reaction-overlay.md).
All four games now greet immediately over a full-page muted/blurred backdrop.
Contextual localized text and existing mascot expressions accompany consecutive
mistakes, correct-answer milestones and completion. Tap/Close or the bounded
timer dismisses the overlay. Listen & Choose has an icon-only audio control below
the answers, retaining its accessible label and playback behavior.

No changes to scoring, question generation, API contracts, submission queue,
learning progress, routes, or CI configuration. Existing unrelated work was kept.

## Verification Results

- `fvm flutter gen-l10n`: completed; EN/VI and generated localizations updated.
- Scoped `fvm dart format --output=none --set-exit-if-changed`: 12 files, clean.
- Scoped `fvm flutter analyze --no-pub`: no issues.
- Mini-game instant, question-view and vocabulary page tests: **82 passed**.
- Router tests filtered with `--plain-name "game completion"`: **3 passed**.
- Final test logs contain no hit-test warnings or test exceptions.
- `git diff --check`: passed (only repository CRLF normalization notices).

Coverage includes all four immediate greetings, blocked taps without accidental
answers, localized visible/semantic text, reduced motion, error/empty loading,
streak thresholds/reset, native controller identity/offstage activity, timer
cleanup, replay, completion, Home/Learn/direct callers and audio-only rebuilds.
Existing shared-frame flashcard/review interaction/layout tests remain intact.

## Rendered Review

Real-font captures are in the ignored local folder
`artifacts/ui-review/minigames-2026-10-12/rendered/`.
Reviewed greeting at 390x844, encouragement at 320x780 with 1.6x text, streak at
720x480 dark with 1.6x text, completion at 320x780 and the new audio position.
Mascot/text are centered, the backdrop covers the header and footer, Close stays
reachable, and longer text wraps. Automated layout coverage also includes 320x568
and 1024x768 shared vocabulary surfaces. No device FPS/performance claim.

## Reproduction

```powershell
fvm flutter test --no-pub test/features/vocabulary/presentation/mini_game_instant_test.dart test/features/vocabulary/presentation/widgets/mini_game_question_view_test.dart test/features/vocabulary/presentation/vocabulary_pages_test.dart --reporter expanded
fvm flutter test --no-pub test/app/router/app_router_test.dart --plain-name "game completion" --reporter expanded
```

For captures, add `--dart-define=NAVIGATION_CAPTURE=true` and
`--dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/minigames-2026-10-12/rendered`
to the first command. Final local logs are `build/minigame-overlay-final.log`,
`build/minigame-overlay-router.log`, and `build/minigame-overlay-analyze.log`.
No full suite, device run, APK build, commit, push or remote CI execution was done
for this follow-up; the October 11 full-suite result is not a new verification.
