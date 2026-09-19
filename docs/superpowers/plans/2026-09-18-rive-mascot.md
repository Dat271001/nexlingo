# Rive Mascot Implementation Plan

1. Record current profile APK baseline without changing feature behavior.
2. Author and inspect one vector artboard, eight timelines and mode machine.
3. Add the compatible Rive runtime and lifecycle-safe shared widget.
4. Integrate Home and Speaking presentation only; preserve current navigation.
5. Test actual asset, state mapping, lifecycle, fallback and responsive layouts.
6. Run analyzer/full regressions, inspect renders, fix concrete defects.
7. Verify profile packaging and bounded physical fixture performance; restore
   the normal app build and remove only diagnostic listeners/forwards.
8. Write the dated verification report with measured results and limitations.

## Completed September 19

Steps 1-8 completed. Actual vector asset authored/executed; final analyzer and
792-test full suite pass, focused 256 pass. Physical profile fixture measured
Home and Speaking modes, including a static-control investigation of transition
outliers. Normal app APK restored and its installed hash verified. Size growth,
transition spikes and platform/soak limits remain explicit in the
[verification report](../../../artifacts/ui-review/rive-mascot-system-2026-09-18.md).
No commit, push, merge or business-layer change.
