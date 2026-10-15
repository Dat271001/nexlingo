# Seasonal Personalization Redesign Verification

## Changes in This Refinement

- `home_personalization_page.dart`: bright learning-space header, expanded shared
  preview, finite carousel, thumbnail selectors, selected/check semantics,
  pagination, descriptions and bottom Apply scenery / Already applied states.
  Preview content scrolls on short displays; supplementary introduction follows
  the preview when vertical space is constrained. Apply remains accessible.
- `today_plan_home_card.dart`: more visible local scenery, compact Home layout,
  translucent 48 dp palette action and image-only crossfade after decoding.
  Stale decode completions cannot replace the latest requested scene. Motion
  respects accessibility, route visibility and foreground lifecycle.
- `home_season_presentation.dart`, both ARBs and generated localizations:
  localized descriptions, title and explicit apply/applied labels.
- Picker/router tests now assert real thumbnail semantics instead of old chips.
  `seasonal_hero_test.dart` covers deferred decoding, rapid changes, disposal,
  lifecycle and reduced motion. Product component/flow docs and spec/plan updated.

Existing uncommitted Seasonal Home changes were preserved. No branch change,
commit, push, reset, stash, dependency, signing or backend changes were made.

## Assets and Persistence

Reused the same four bundled 1536x1024 study-room images, with no asset changes.
No remote images, new mascot or runtime artwork generation. Existing mascot
poses do not match a seated study companion; no decorative floating overlay was
added. Hero decode width accounts for cover cropping and DPR, capped at native
1536 px; thumbnail decodes are capped at 320 px. The carousel stays lazy.

SharedPreferences and the existing account-scoped HomeSeasonCubit are unchanged.
Only explicit Apply writes; failure retains the draft and prior saved season.
Back discards, already-applied state makes no write, account replacement clears
the owner, and invalid values fall back to Summer. Personalization never fetches
Today Plan or resets Home scroll; real learning return refreshes still work.

## Verification

- Formatter: 10 modified Dart/generated files, zero pending formatting changes.
- Final focused picker/image run: 15 passed, including saved/cancel/failure,
  rapid selection, deferred decode, disposal, SafeArea, DPR and reduced motion.
  Log: `build/seasonal-redesign-final-focused.log`.
- Home/router/Today Plan regression run: all existing tests passed. One new
  decode test initially needed the second frame pump to render the completed
  image; that test then passed without sleeps or weakened assertions.
- Render run: 9 passed. Inspected four Home scenes and picker captures at
  390x844/1x VI, 320x568/2x VI, 430x932/1.6x EN in dark app theme and
  720x420/1.3x EN. Also tested 3x DPR and 59/34 dp system insets.
  Images: `artifacts/ui-review/seasonal-redesign/`.
- `fvm flutter analyze --no-pub lib test`: no issues found (41.7 s).
  All project Dart source and tests are under these two directories.
- Full `fvm flutter test --no-pub --reporter expanded` run once after the final
  code changes: **2,046 passed**, zero failures, 4m01s.
  Log: `build/seasonal-redesign-full-suite.log`.
- Final root `fvm flutter analyze --no-pub`: 10 informational diagnostics,
  exclusively in the old generated listener described below (exit code 1).
  No production/test-source diagnostic remains. Log:
  `build/seasonal-redesign-root-analyze-final.log`.
- `git diff --check`: passed; Git only reports existing LF/CRLF notices.

## Remaining Limits

The workspace contains an old generated listener under
`build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/`.
Root analysis reports informational lints in this ignored local artifact.
It is not source code for this feature; exclusions and CI have not been weakened.
Test TEMP/TMP were directed outside the repo to avoid adding similar files.

No release build, emulator, device run or physical UI/raster profiling was done.
Screenshots are Flutter widget renders, not FPS measurements. Remote CI was not
triggered. Preferences remain account-scoped and device-local, not cloud synced.
