# Home final polish verification

## Changes in this task

- `today_plan_home_card.dart`: compact tonal Start/Continue action beside minutes
  and progress, stacking for narrow/large-text layouts. Vocabulary action color,
  spacing and corner tokens are reused; touch target remains 48 dp. Existing
  complete, empty, loading, refresh, failure and navigation behavior is retained.
- `seasonal_home_header.dart`: place its unchanged scrims between artwork and
  ambience. Identity/PRO/bell implementation is identical to the pre-task snapshot.
  Header geometry, palette location and 64-96 dp background overlap are unchanged.
- `seasonal_artwork.dart`: accepts the static scrim overlay; existing decoded-image
  gating, crossfade and stale replacement protection remain unchanged.
- `seasonal_ambience.dart`: reuse the existing controller and lifecycle system;
  bound the repaint layer to visible window glass. Twelve small winter flakes,
  four spring petals, four autumn leaves or two summer clouds occupy only this
  control-free region. Different snow sizes and speeds keep the movement gentle.
- `home_personalization_page.dart`: shared AppBar with a local neutral theme,
  20 dp preview inset and rounded border; remove repeated explanation, season
  heading and indicator. Keep four labeled thumbnail selectors and the shared
  Apply button. Back, save guards, failure banner and local persistence unchanged.

Tests changed: Home page, personalization, seasonal hero, ambience and Today Plan
widget tests. Component registry, task spec/plan and this report document the work.
No Home lower sections, business BLoCs, routes, APIs, assets, packages, platform
configuration or CI workflows were changed in this task. Earlier dirty work stays.

## Why the snow was hard to see

The existing particles traversed the whole source image but were only visible
through a short spacer between header controls. Only a few tiny flakes reached
that strip, and the white readability scrim painted over them. The fix distributes
particles across actual visible glass intersections and draws them above the
scrim. A fine cool edge gives small white flakes contrast over pale winter scenery.
The image's top-right cover transform still determines the mask, excluding window
frames, desk, indoor plants and all interactive/header content.

## Rendering evidence

Captures are in `artifacts/ui-review/home-final-polish/` and `preview/`.
Reviewed compact VI/EN Home, all four seasonal effects, Winter Home, neutral
personalization, dark preview and narrow large-text preview. The latter scrolls
when necessary while the bottom Apply action remains accessible.

The integration tests decode the real JPEGs, include the real scrim, and compare
frames one second apart at 320/390/720 dp and text scales 1/1.3/2. They require
visible pixel changes inside the tight painted region and glass mask. Separate
pixel tests cover all seasons at 390x320, 720x360, 320x500 and 1024x320. Lifecycle
tests cover hidden route/tab, app pause, scroll, reduced motion, memory pressure,
no glass, no per-tick widget rebuild and disposal.

## Checks

- Changed Dart files formatted; `git diff --check` passes.
- Focused final Home/personalization/decoded-image run: 152 passed, with captures.
- `fvm flutter analyze`: two new import-order infos fixed. Ten existing infos
  remain solely in ignored generated
  `build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/listener.dart`.
  No config changes, suppression or generated-file deletion.
- `fvm flutter analyze --no-pub lib test`: no issues, 44.1 seconds.
- Final animation/image-decode tests: 34 passed without screenshot/font flags,
  including tightly scoped pixel alignment and no-visible-glass ticker checks.
- Full-suite continuation completed. The initial command
  `fvm flutter test --no-pub --concurrency=1 --reporter expanded` was interrupted
  by the conversation interruption after 310 passing tests and no failures.
  The next two tests in `premium_blue_pages_test.dart` had run; resuming the
  design-system directory reran those two. The continuation covered the unfinished
  files with `fvm flutter test test/design_system test/features test/helpers
  test/shared test/widget_test.dart --no-pub --concurrency=1 --reporter expanded`.
  It passed 1,793 tests. Counting the two repeated design-system tests once, the
  complete suite passed **2,101 unique tests**, with no failures.

The initial concurrent focused run hit Dart process out-of-memory on this local
machine. Runs are serialized thereafter without changing assertions or CI.
Three stale navigation-bar expectations were updated for the neutral page.
The new render-test harness was corrected to use the header's natural height,
matching Home instead of imposing a full-screen height.

## Limits

No emulator/device launch, build, measured FPS or on-device raster profiling.
Painting is repaint-driven in a small isolated layer, not a full-screen canvas;
there is no blur, shader, particle dependency or continuous widget rebuild.
Effects pause when hidden/backgrounded, and disabled animations retain static
artwork. Remote CI was not triggered. No branch change, commit, push or merge.
