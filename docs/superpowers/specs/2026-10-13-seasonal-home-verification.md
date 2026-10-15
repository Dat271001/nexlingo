# Seasonal Home Verification

## Delivered

- Home now integrates the existing Today Plan into a single seasonal Hero, with
  a translucent 48 dp palette entry inside the scrolling artwork. Home does not
  change seasons on horizontal swipes.
- `/home/personalization` uses the root navigator, the same Hero component and
  existing Today Plan data. Four finite snapping pages and explicit selection
  chips; Apply persists, Back discards. Pending writes block duplicates and Back;
  failures retain the draft and use the shared banner.
- A separate HomeSeasonCubit stores only visual preference. SharedPreferences
  keys include account identity; recreation restores the saved season, invalid
  data falls back to Summer, and disposed accounts ignore late completions.
- Home scroll and Today Plan survive personalization. Theme selection does not
  request backend data; subsequent real learning returns still refresh.
- Streak, vocabulary-scoped XP and mastered count sit below the Hero. The
  vocabulary section and existing shortcuts retain their supported routes.
- Four coherent generated PNG assets are bundled locally. Prompt briefs and
  asset filenames are in `assets/images/seasons/README.md`. Total source asset
  size: 6,925,640 bytes; each image is 1536 x 1024.
- The existing notification host now defers updates during frame disposal,
  fixing the active-banner/session-expiry race exposed by the new route test.
  The Home PRO action can wrap on narrow, large-text layouts.

## Reused Components

TodayPlanCubit/repository/models/navigation, VocabularyHomeCubit, account session
scope, GoRouter, AppTheme/tokens, NexLingoPrimaryButton, NexLingoSkeleton,
AppNotificationHost and Flutter's asset cache. No package, backend, learning
progress, notification permission, CI, signing or release configuration changes.

## Checks

- Format changed Dart files: 19 files checked, zero remaining changes.
- Focused tests: 275 passed across Home, Today Plan widgets, router and shared
  notifications (`build/seasonal-targeted-verified.log`).
- Render tests: 7 passed; all four Home scenes plus preview at 390x844/1.0 VI,
  320x568/2.0 VI, 430x932/1.6 EN dark and 720x420/1.3 EN
  (`build/seasonal-render-final.log`). Preview remains vertically scrollable on
  short/large-text screens, with Apply fixed outside the preview scroll area.
- Rendered PNGs inspected locally under `artifacts/ui-review/seasonal-home/`.
  Hero text and controls stay separate, artwork decodes correctly, and each
  seasonal variant preserves the same composition. This is widget rendering,
  not an Android/iOS device performance profile.
- Full `fvm flutter test --no-pub --reporter expanded` run once at final
  verification: **2,042 passed**, zero failures, 4m27s
  (`build/seasonal-full-suite.log`).
- `fvm flutter analyze --no-pub lib test`: **No issues found**
  (`build/seasonal-source-analyze.log`). These directories contain all project
  Dart source and tests.
- Root `fvm flutter analyze --no-pub`: 10 informational lints remain solely in
  the generated local file
  `build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/listener.dart`.
  An interrupted test left this generated launcher behind; no production or
  test-source diagnostic remains. A cleanup command was blocked, so the file was
  left untouched. Subsequent test temp output was placed outside the repo.
  Analyzer exclusions, lint severity and CI were not weakened.
- `git diff --check`: passed (only Git's existing LF/CRLF notices).

## Limits and Git State

Static scenes only: optional particles and mascot reactions are deferred, with
no continuous scenery ticker or blur effect. Existing mascot behavior elsewhere
is unchanged. Carousel transitions respect reduced motion. Decoding is capped
at 1536 physical pixels and lazy carousel construction avoids eagerly decoding
all four full-resolution scenes.

No runtime frame timing, memory profiling, release build, emulator or physical
device run was performed. Do not infer a measured FPS guarantee or a completed
remote CI run from the local checks. Preferences are device-local, without
cross-device sync or personal-image uploads.

Implementation stayed on `feat/speaking-custom-scenarios-ux`. No branch change,
commit, push, merge, stash or reset was performed.
