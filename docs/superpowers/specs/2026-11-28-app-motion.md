# Motion and perceived performance

Motion acknowledges an interaction or a change in the data already available to
the UI. It must not hold a network request, navigation, or the first usable frame.

| Journey | Contract |
| --- | --- |
| Splash / Home / Today Plan | Keep the existing independent reads and stale-content-on-refresh behavior. Do not wait for a reveal. Carousel selection only invalidates the dots, not banner text measurements. |
| Courses / Roadmap | Week expansion is local to its course and week. Modal content owns its scroll position. A sheet animates on open/close, not on every data update. |
| Vocabulary / Profile / Progress | First known progress is painted immediately. Interpolate only between known values; text reports the real value, not intermediate scores. |
| Placement / adaptive questions | Only an actual change of question ID transitions the question. The outgoing question cannot receive taps or accessibility focus. |
| Speaking / Pronunciation | Recorder events drive microphone phase and sampled levels. A single painted meter replaces 7 or 16 independent animated bar layouts. No simulated audio. |
| Tutor | Render each published server chunk immediately. Do not reparse intermediate typewriter strings. Preserve ordered immutable snapshots, keyed row identity and a reader's scroll position. |
| Navigation / attachment preview | Retain native iOS edge gestures and Android predictive Back. Use horizontal shared-axis on desktop routes, native touch-route Hero for photo zoom, and Material container transform on non-gesture platforms. |

Use the shared duration policy for app-owned animations. Keep shimmer limited
to the existing NexLingoSkeleton; do not animate every row entering a lazy
viewport. See the package contracts for [flutter_animate](https://pub.dev/packages/flutter_animate)
and [animations](https://pub.dev/packages/animations). Resolved versions are
4.5.2 and 2.2.0 with the repository's Flutter 3.44.2. The animations 2.x line
uses Flutter Material directly rather than adding the 3.x material_ui dependency.

## Local measurements

The same Windows Dart AOT benchmark, 300 retained messages, 3,000 deltas,
3 warm-ups and median of 9 measured runs per revision:

| Metric | Before | After |
| --- | ---: | ---: |
| Reducer and snapshot publication loop | 132,022 us | 37,564 us |
| Whole benchmark process peak RSS | 18,505,728 B | 18,366,464 B |

Reproduce with `dart compile exe tool/bench_tutor_stream.dart -o build/bench.exe`,
then run the executable. RSS includes the VM and allocator; the small difference
is not evidence of a mobile memory improvement. For the earlier Home request
fixture (800 ms to 40 ms), see [startup and Home](2026-11-28-home-startup-performance.md).
Neither test measures HTTP latency. Cold/warm mobile startup, scrolling frame
percentiles, GPU raster and real app RSS remain unmeasured. No phone install,
launch or tracing was authorized.

## Follow-up: tactile actions and startup handoff

- Preserve native splash during essential local initialization. Bound the
  initial platform UI/preferences wait to 12 seconds before DI starts; a
  timeout uses the existing explicit retry path. Once Flutter is ready, only
  unresolved session routing displays the centered native brand mark and
  bottom loader. Do not hold a resolved route for a minimum display time.
- Shared primary actions keep a fixed target with a thin painted lower edge.
  Accepted activations get one haptic, never a duplicate during submission.
  Reduced motion disables the press movement, haptic and Home reveals.
- Home offsets only the visual reveals (0/32/64 ms); reads, content mounting,
  pointer handling and route selection are not scheduled by the animation.
- The Tutor reducer retains a private ordered row list, patches changed rows
  and publishes immutable snapshots. Older REST corrections, evictions and
  terminal responses follow the existing ordering and reconciliation rules.

Host validation (pinned FVM, Windows): on the same 300-message/3,000-delta
AOT benchmark above, median 31,972 us before vs 3,403 us after this change.
Home fixture still published the plan at 40 ms with reads 1/1/1. Inspected
the 390 px bootstrap render. These measurements are not device frame times,
network latency or proof of 60/120 FPS.
