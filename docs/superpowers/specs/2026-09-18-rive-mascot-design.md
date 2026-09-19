# NexLingo Rive Mascot

## Approved Scope

The user's production-mascot brief and supplied `assets/rive/image.png` are the
visual and behavior requirements. Preserve the current Home work and paused
Subscription stash. No business logic, network, auth, recorder or payment changes.

## Journey And Screens

Home renders its existing content immediately, with one robot in the hero.
An initial wave settles into idle inside the asset; ordinary rebuilds do not
restart it. Existing Continue and module navigation remain unchanged.
Speaking shows one compact coach alongside its existing title. Recording maps
to listening, actual audio playback to speaking, pending processing to thinking,
and a completed report to success. Animation never supplies business truth.
No third integration is needed: avoid expanding other feature surfaces.

## Asset And Component Contract

Author simplified vectors using the official Rive CLI, no raster embedding or
scripts. Artboard `NexLingoMascot`, machine `MascotStateMachine`, numeric `mode`
0..7. Eight timelines match the user brief. One-shot states settle to an idle
hold that cannot retrigger while the same mode is retained.

Keep editable RML and reproducible generation beside the asset source, outside
the Flutter asset bundle. Preserve the user's exact PNG as fallback. The shared
widget accepts domain-independent enum, size, fit, alignment, animate, optional
semantic label and readiness callback. Each instance owns its file/controller.
Use the stable SDK-compatible Rive runtime, no network-loaded assets or analytics.

## State Matrix

| Condition | Presentation | Resource behavior |
| --- | --- | --- |
| Loading or invalid asset/machine/input | Exact PNG, same box | No crash or raw diagnostics |
| Loaded and visible | Requested vector state | One instance, coarse updates |
| Reduced motion / animate false | Stable PNG | No active animation |
| Hidden route / TickerMode off / background | Preserve visual state | Stop ticker |
| Visible again | Resume existing controller | No reload or greeting replay |
| Disposal / late load | No callback into disposed widget | Dispose owned resources |

Decorative mascot is excluded from semantics by default. Explicit semanticLabel
is supported; existing text conveys all important information. Home retains
small-screen and large-text stacking. Speaking reserves fixed header space.

## Verification

Verify real binary import, names/input, all modes and one-shot settling. Test
fallback, lifecycle, rapid changes and rebuild identity. Run current Home,
Speaking/router/shared audio regression tests, analyzer and full suite. Render
320/360/390/430/tablet at 1.0/1.3/1.6. Inspect actual vector screenshots.
Build comparable profile APKs before/after. Use a separate local diagnostic
entry for physical animation samples, without Speaking mutations or microphone.
Record frame counts, build/raster percentiles/maxima and overhead honestly.

## Tooling And Limits

Official CLI 1.0.4 is available and checksum verified. Script-free local builds
do not need script signing. Browser editor is unavailable; do not simulate it.
Windows Flutter 3.44.2 / Dart 3.12.2 meets Rive 0.14.11 requirements.
Do not infer release certification from fixture or profile evidence.
