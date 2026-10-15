# Premium Seasonal Home Verification

## Scope and Files

Production changes for this task only:

- `lib/features/home/presentation/home_page.dart`: 64-96 dp background overlap.
- `lib/features/home/presentation/seasonal/seasonal_home_header.dart`: shorter
  scenic spacer, shorter bottom fade, control-free ambience bounds.
- `lib/features/home/presentation/seasonal/seasonal_artwork.dart`: enable ambient
  effects only after the displayed image decodes; keep the previous scene while
  its replacement is pending.
- `lib/features/home/presentation/seasonal/seasonal_ambience.dart`: new isolated,
  clipped outdoor painter and lifecycle/viewport control.
- `lib/features/home/presentation/seasonal/home_season_presentation.dart`: JPEG paths.
- `lib/features/home/presentation/seasonal/home_personalization_page.dart`: only
  the selected preview permits ambience; Apply/Back behavior is unchanged.
- `lib/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart`:
  full-width Start learning/Continue learning action below backend progress.

Assets: four generated photographic JPEGs and provenance/prompts in
`assets/images/seasons/README.md`. The former four stylized PNGs are replaced.
Total JPEG size is 1,445,460 bytes; each remains 1536 x 1024.

Tests: Home page, personalization, seasonal hero, Today Plan widget tests; new
`seasonal_ambience_test.dart` and `helpers/pump_home_transitions.dart` under
`test/features/home/`. Documentation: component registry and this task's spec,
plan and verification report. Previous dirty work is retained.

## Rendering and Performance

The plan remains in normal document flow. Only the background Stack extends
behind it by `(width * .22).clamp(64, 96)`. The scenic spacer is reduced from
96-144 dp to 64-104 dp, raising the card itself; there is no translated layout gap.
The static fade covers overlap plus 48 dp. Existing theme-aware surfaces remain:
white in light mode, the existing dark surface in dark mode.

Spring has three petals, Summer two faint clouds, Autumn four leaves, Winter
ten tiny snow marks. All clip to conservative glass rectangles after exactly
the image's cover/top-right transform, and to the spacer clear of identity,
actions, palette and plan. Window frames, interior plants/lamp and desk are
excluded. Reused paths, a repaint-driven painter and one RepaintBoundary avoid
per-frame widget rebuilds; no blur, saveLayer, shaders or new packages.

The controller stops offscreen, behind another route, in an inactive tab or app.
Reduced motion removes effects. A memory-pressure signal keeps the mounted
header static thereafter. Disposal removes observers, scroll listeners and ticker.
JPEGs reduce bundled bytes; decode width follows physical cover width capped at
1536, thumbnails at 320. Flutter's shared image cache is not globally cleared.

Snapshot comparison confirms `_HomeHeader` identity/PRO/bell code is unchanged,
and Home from `_LearningContent` onward, including statistics and vocabulary,
is unchanged. No new API calls, route, repository, state model or persistence rule.

## Verification

- Formatting: 15 files checked, zero further changes.
- Focused Home + Today Plan tests with screenshot capture: 181 passed.
- Final animation/image-decode subset after an additional integration test:
  **21 passed**, including clipping/movement pixel checks for all seasons at four
  sizes, lifecycle/visibility/reduced-motion/memory-pressure checks, no widget
  rebuild on animation ticks, delayed scene replacement and disposal.
- Home matrices cover 320-1024 dp, text scale 1-2, EN/VI, dark theme, safe insets,
  all seasons, first load, refresh, failure, empty/complete, CTA navigation,
  retained scrolling and no extra data reads.
- Finite transitions are awaited separately from the intentional repeating
  ambience. All existing assertions remain; scroll geometry uses 0.01 dp
  subpixel tolerance instead of exact floating-point equality. No skips.
- `fvm flutter analyze --no-pub lib test`: no issues, 24.8 seconds.
- Final scoped analyzer after the cloud refinement:
  `fvm flutter analyze --no-pub lib/features/home/presentation/seasonal test/features/home`:
  no issues (196.5 seconds on the memory-constrained local machine).
- `fvm flutter analyze`: found two new style infos (fixed, clean source rerun)
  plus ten pre-existing infos in ignored generated
  `build/fcm_test_temp/flutter_tools.4648e224/flutter_test_listener.3a2720fd/listener.dart`.
  The generated listener and analyzer/CI configuration were not modified.
- Full suite: **2,085 passed**, 6 minutes 11 seconds; run once with
  `--no-pub --concurrency=2 --reporter expanded`. A subsequent cloud-position
  refinement and four additional wide-viewport pixel cases are verified in the
  focused animation rerun, not a second full-suite run.
- `git diff --check`: passed; only existing LF/CRLF notices.

Rendered captures: `artifacts/ui-review/premium-seasonal-home/` and `preview/`.
Inspected all four Home seasons, narrow/large-text, dark Home and personalization.
Captures wait for image decoding and use real fonts. Pixel tests independently
verify moving marks remain in the outdoor/control-free bounds.

Logs: `build/premium-seasonal-focused-verified.log`,
`build/premium-seasonal-animation-final.log`, `build/premium-seasonal-analyze.log`,
`build/premium-seasonal-source-analyze.log`, `build/premium-seasonal-final-analyze.log`,
`build/premium-seasonal-full-suite.log`.

## Limits

No physical-device or emulator launch, release build, measured FPS or raster
profiling. Memory-pressure fallback is reactive; no device-class heuristics
or product settings were invented. Remote CI was not run. No branch change,
commit, push or merge; work stays on `feat/speaking-custom-scenarios-ux`.
