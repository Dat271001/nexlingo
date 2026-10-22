# Shared Mascot And Placement Verification

## Scope

- Extracted reusable presentation into `lib/shared/mascot/mascot_reaction_overlay.dart`.
- Added bounded greeting, encouragement, success and celebration accents in
  `lib/shared/mascot/src/mascot_reaction_motion.dart`, reusing the existing Rive asset.
- Kept mini-game reaction policy in its feature adapter; added a placement adapter
  driven only by accepted backend feedback and confirmed result state.
- Removed the duplicate inline placement mascot. Question state, scrolling,
  requests, answer timing, scoring, retry and explicit Continue remain unchanged.
- Updated component documentation and the shared-mascot placement spec.

## Checks

Targeted tests: **200 passed**. No overflow, test exception or hit-test warnings
found in `build/shared-mascot-final.log`.

```powershell
fvm flutter test --no-pub test/shared/mascot test/features/placement_test/presentation test/features/vocabulary/presentation/mini_game_instant_test.dart test/app/account_setup/account_setup_page_test.dart --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/shared-mascot-2026-10-12/rendered --reporter expanded
```

Scoped analyzer: **No issues found**, logged in `build/shared-mascot-analyze.log`.

```powershell
fvm flutter analyze --no-pub lib/shared/mascot lib/features/placement_test/presentation lib/features/vocabulary/presentation/widgets/mini_game_reaction.dart test/shared/mascot/mascot_reaction_overlay_test.dart test/features/placement_test/presentation/placement_test_view_test.dart test/features/vocabulary/presentation/mini_game_instant_test.dart
```

The tests use the existing writable `build/fcm_test_temp` directory for TEMP/TMP.
Coverage includes controller replacement/disposal, no timer reset on rebuild,
explicit replay, lifecycle cancellation, pointer/semantics blocking, short
landscape scrolling, bounded and reduced motion, backend/null correctness,
resumed questions, failed submissions, result flow and retained question state.
Existing mini-game and account-setup integration assertions remain enabled.

## Rendered Review

Reviewed PNGs under `artifacts/ui-review/shared-mascot-2026-10-12/rendered`:

- `placement-shared-320.0-greeting.png` and `placement-shared-320.0-encourage.png`:
  Vietnamese, 320x740, 1.6 text scale, reduced motion.
- `placement-shared-720.0-celebrate.png`: English, dark landscape, 1.6 text scale,
  reduced motion.
- `listenChoose-streak.png` and `listenChoose-encouragement.png`: existing native
  Rive expressions plus shared motion, confetti on celebration, dim/blur backdrop.

Copy wraps without overlap, the mascot is centered and Close remains reachable.
Reduced motion uses the existing static mascot fallback, without accent motion.
Animation settling is verified by widget tests, not device frame-time profiling.

No full test suite, release build, device run, remote CI, commit or push was run
for this follow-up. Other pre-existing worktree changes were left intact.
