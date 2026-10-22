# Full-Bleed Seasonal Home Verification

## Delivered Behavior

- Home has one vertical viewport. The seasonal scene begins at y=0, spans the
  viewport width and clips only its bottom corners. Greeting, name, PRO and
  notifications are inside it; their controls use real top and side insets.
- The palette action belongs to the scrolling artwork. Home horizontal drags
  do not select a season. The existing bottom navigation remains stationary.
- Today Plan is a separate compact, non-illustrated section. Its single CTA,
  minutes, completion and progress continue to use backend values. The linear
  indicator has a short value transition, disabled for reduced motion.
- The existing three vocabulary statistics and learning destinations remain.
- Personalization previews the shared header, not a plan. Swipes/thumbnails edit
  a local draft; Apply persists once and returns; Back discards changes.
- Applying a season preserves Home state, scroll offset and learning reads.
  Account isolation, default/invalid preferences and restoration are unchanged.

## Files in This Structural Revision

- Home: `lib/features/home/presentation/home_page.dart`.
- Shared scene/identity: `seasonal/seasonal_home_header.dart` and
  `seasonal/seasonal_artwork.dart` below the same presentation directory.
- Preview: `seasonal/home_personalization_page.dart`.
- Plan: `lib/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart`.
- Vietnamese/English ARBs and generated localizations.
- Home/preview/scene tests, Today Plan widget tests and Home PRO router test.
- Component registry, user flows, full-bleed specification and implementation plan.

Prior seasonal preferences, scopes, routes, assets and unrelated dirty changes
were preserved. No branch, commit, CI, signing, release or backend changes.

## Rendering Review

Captures: `artifacts/ui-review/full-bleed-home/home/` and
`artifacts/ui-review/full-bleed-home/personalization/` (local artifacts).
Inspected all four Home seasons, 390 dp Home/preview, 320 dp at 2x text,
430 dp large-text preview, 1024 dp Home and dark Home with 59 dp top/18 dp
side cutouts at DPR 3. Header and preview use the same composition.

Widget tests cover 320-1024 dp, English/Vietnamese, text scales 1-2, dark theme,
top insets 24/44/59 dp, DPR 1/2/3, safe actions, full-width artwork and fixed
bottom navigation. Layer annotation checks confirm dark status icons over the
scene, theme-appropriate icons after scrolling, and route style restoration.
Very large text intentionally increases natural height; content remains
scrollable and Apply remains outside the preview scroll area.

## Performance Scope

One decorative image with bounded DPR-aware decode; decoded image retained
during replacement. No particles, blur, parallax or per-scroll BLoC updates.
Image transitions respect route/app lifecycle and reduced motion; delayed
completion after disposal is tested. Backend state does not own visual state.

No emulator, physical-device operation or build was performed. Captures do not
contain OS-drawn clock/battery/cutout pixels; real-device system rendering and
60/90/120 Hz UI/raster timings have not been measured.

## Verification Results

- Focused Home/seasonal/Today Plan checks with real-font captures: **159 passed**.
  Log: `build/full-bleed-render.log`.
- Full `fvm flutter test --reporter expanded`: **2,049 passed**, 3m39s.
  Log: `build/full-bleed-full-suite.log`.
- `fvm flutter analyze --no-pub lib test`: **No issues found**, 25.2s.
  Log: `build/full-bleed-source-analyze.log`.
- Final formatter check: 15 Dart files, no changes required.
- `git diff --check`: passed; Git only reports existing LF/CRLF policy notices.
- Root analyzer initially found six new style infos, corrected before final
  verification, plus ten pre-existing infos solely in the ignored generated file
  `build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/listener.dart`.
  No CI configuration or lint suppression was changed to conceal this artifact.
- Final `fvm flutter analyze --no-pub` confirms exactly those **10 pre-existing
  infos**, with no source/test issues. It exits nonzero because of that local
  generated artifact. Log: `build/full-bleed-root-analyze-final.log`.
- Remote CI was not triggered. No FPS claim is made from widget-test captures.
