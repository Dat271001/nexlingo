# Mini-game UI And Rendering Verification

## Scope

The four existing mini-games were updated on `feat/speaking-custom-scenarios-ux`.
Existing unrelated Speaking/Home work was preserved. No new dependency, route,
backend field, answer rule, scoring rule or queue behavior was introduced.

- Listen: large play/stop control, in-control loading, playback-only pulse,
  answer cards with optional existing cached word thumbnails.
- Scramble: numbered stable slots, separate letter bank, tap/remove/reset,
  subtle letter transitions and a pinned, SafeArea-aware Check action.
- Fill: wrapped sentence with emphasized blanks and selected-word insertion.
- Matching: two labeled groups, equal-height adjacent cards, visible selected,
  correct, incorrect and completed-pair states; completed pairs remain locked.
- Shared: pinned progress, question-entry fade/slide, scroll reset between
  questions, shaped loading skeleton, actual local score/accuracy and pinned
  replay/back actions. The existing 300ms advance remains unchanged.

## Mascot And Motion

One mascot/controller is retained between reactions and hidden offstage, with
TickerMode disabled when hidden. Events trigger a 1600ms greeting, 900ms positive
reaction or occasional encouragement, and 1800ms completion celebration.
Repeated mistakes do not produce a popup after every answer. Timers cancel on
replacement, backgrounding, covered routes and disposal. Overlays ignore input.

Rendered review caught a centered greeting covering the audio label and first
answer on a narrow phone. The greeting now uses the reserved progress corner,
like other reactions, with its message exposed through live semantics. The
progress area stays above scrolling answers, so reactions cannot obscure them.

Other motion is bounded: local press scale, state color/border transitions,
one-shot success scale, letter crossfade, sentence insertion fade and progress
tween. Reduced-motion mode disables these movements and native mascot motion.

## Performance Evidence

Code-level changes, not device benchmarks:

- The screen-level builder tracks structural phase/question changes only.
- Progress, question interactions, audio state and mascot reactions rebuild
  independently. Animation builders retain their static children.
- Tests assert that loading/playing audio does not replace the question or frame,
  and that tile selection does not replace the session frame.
- A real Rive controller test verifies reuse across questions and inactivity
  after the reaction dismisses, without rebuilding the question.
- No new blur, shader, particle loop, connection painter, per-tile Rive asset,
  blanket repaint boundaries, API calls or persistence work was added.
- Equal-height matching rows use a bounded intrinsic measurement for the
  existing three/four-pair board, not an unbounded list or animation loop.

No UI-thread/raster-thread timings or FPS were measured. Physical-device,
emulator, profile and release operations were not performed.

## Verification

- Localization regenerated with `fvm flutter gen-l10n`.
- Changed Dart files: formatter check passed, zero changes.
- `fvm flutter analyze --no-pub`: passed, no issues.
- Focused mini-game mechanics/widget/capture run: 45 tests passed.
- Wider Vocabulary/mascot/router run: 354 passed; one newly added scroll fixture
  did not actually overflow at 780dp. It was corrected to 560dp (assertions kept),
  and the focused rerun passed.
- Final full suite: `fvm flutter test --no-pub --reporter expanded` passed,
  **1,969 tests, zero failures**, in 3m34s reported test time. Run exactly once.
  Log: `build/minigame-full-suite.log`.
- `git diff --check`: passed (Windows line-ending notices only).

The first full analyzer pass included two stale generated Flutter test listeners
under `build/fcm_test_temp` and a nullable-element lint in the new frame. The lint
was fixed; only the two verified generated listener files were removed. Analyzer
configuration and CI were not changed to suppress anything.

Tests cover rapid duplicate taps, queue identity/retries, immediate progression,
correct/wrong visuals, accessible status labels, repeated-letter interaction,
long words/sentences, footer reachability, intro dismissal, reaction deduplication,
audio isolation, background/route cleanup, replay and caller-preserving exits.

## Render Review

Captures: `artifacts/ui-review/minigames-2026-10-11/rendered/` (ignored artifacts).
Real-font widget captures include four games in ready/correct/result states at
320x780 with 1.6x text, 390x844 with 1.0x text, and dark 720x480 with 1.6x text,
plus wrong-answer, loading and introduction states. Representative images were
inspected, including every game, narrow large text, dark landscape, and results.

Review fixes: stable status-icon space; matched card heights; greeting overlap;
audio-icon contrast; pinned progress and footer; new-question scroll reset.
Long content remains scrollable rather than clipped or shrunk.

## Files

- `lib/features/vocabulary/presentation/pages/mini_game_page.dart`
- `lib/features/vocabulary/presentation/widgets/mini_game_controls.dart` (new)
- `lib/features/vocabulary/presentation/widgets/mini_game_stage.dart` (new)
- `lib/features/vocabulary/presentation/widgets/mini_game_question_view.dart`
- `lib/features/vocabulary/presentation/widgets/mini_game_reaction.dart`
- `lib/features/vocabulary/presentation/widgets/vocabulary_session_frame.dart`
- `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`
- Three generated localization files under `lib/l10n/generated/`
- `test/features/vocabulary/presentation/mini_game_instant_test.dart`
- `test/features/vocabulary/presentation/widgets/mini_game_question_view_test.dart`
- Mini-game spec/plan dated 2026-10-11 and this verification report

Local Windows validation does not replace the remote Linux CI run or physical
device performance profiling. No commit, push, merge, signing or CI/CD changes.
