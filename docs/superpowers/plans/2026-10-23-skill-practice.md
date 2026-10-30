# Implementation Plan

1. Shared typed models, answer completeness/encoding, Retrofit repository.
2. Account-scoped draft journal, frozen submission and assignment recovery cubit.
3. Catalog, six question controls, listening player, result and history views.
4. Practice/Today Plan/assignment routes and backend progress invalidation.
5. Targeted tests, generation/format/analyze, rendered review, full CI checks.

## Outcome

Steps 1-4 implemented. Step 5 verification:

- FVM Flutter 3.44.2; no package or workflow changes.
- Full app suite: 2,426 tests passed. After final exit/recovery/UI refinements,
  all 40 feature tests passed (including three additional recovery tests).
- `fvm flutter analyze --no-pub lib test`: no issues.
- Full workspace analysis has one pre-existing, ignored local preview error:
  `artifacts/ui-review/rive-mascot/profile_fixture.dart:219` omits the required
  `progressRepository`. Not modified; not a tracked CI input.
- Formatter check covered all 731 tracked/new Dart files; zero changes required.
- Repeated build_runner generation left DI and exercise Retrofit outputs unchanged.
- Android development profile APK built successfully. Existing Firebase/Rive KGP
  migration warnings remain unrelated. Final small presentation adjustments were
  recompiled and rendered by widget tests afterward.
- Reviewed actual widget renders at 320/390 portrait and 800 landscape, plus
  question controls at 2x text. Captures are local ignored artifacts under
  `artifacts/ui-review/rlg-2026-10-23`.
- No authenticated backend calls, physical-device frame profiling, remote CI,
  commit, push, or deployment performed. Windows verification does not replace
  the preserved Linux Rive setup step in CI.

Remaining P1 verification: backend assignment-version pinning, assignment-link
idempotency under concurrent requests and real learner-progress propagation.
The mobile implementation uses the confirmed contract, reconciles assignment
status before retries and never locally awards scores or completion. No verified
backend contract gap or known remaining P0 mobile issue was found.
