# Task 2 Report: Backend Onboarding Destination Resolver

## Status

DONE

## Scope completed

- Added `OnboardingDestinationKind`, `OnboardingDestination`, and `OnboardingStatusResolver`.
- Resolver fetches status through `OnboardingRepository.getStatus()` exactly once per resolution.
- Exact backend `nextStep` values are used for placement, goal survey, settings, and completion-pending destinations.
- Completed and internally inconsistent statuses are handled deterministically.
- Unknown or ambiguous status preserves the complete `OnboardingStatus` as raw evidence and returns a parsing failure for retry handling.
- Resolver never starts placement and does not emit a guessed placement-resume destination.
- Added onboarding resolving, destination-bearing onboarding required, and recoverable onboarding status failure SessionBloc states.
- Added retry event handling and routed authenticated status failures to onboarding rather than Login.
- Wired the resolver in bootstrap and updated the onboarding fake for exact status fixtures.
- Regenerated `session_state.freezed.dart`.

## TDD evidence

1. Resolver tests were added first.
2. `fvm flutter test test/features/onboarding/domain/onboarding_status_resolver_test.dart` was RED because the resolver and destination production types did not exist.
3. Resolver implementation was added and the focused resolver suite became GREEN.
4. SessionBloc behavioral tests were expanded for placement destination resolution and recoverable status failure.
5. Focused SessionBloc tests were run through the integration changes and became GREEN.

## Verification

- `fvm dart run build_runner build --delete-conflicting-outputs`: passed; generated outputs are current. The installed build_runner reported that this version ignores the removed option.
- `fvm dart format ...`: passed.
- `fvm flutter analyze`: passed with no errors after cleanup.
- Focused resolver, SessionBloc, and bootstrap tests: passed.
- `fvm flutter test`: passed, 457 tests.
- `git diff --check`: passed.

## Contract and scope review

- Backend onboarding status remains the source of truth.
- No onboarding truth, token, or session data was added to preferences.
- Router changes are state-only; it does not call storage or APIs.
- No placement start, deprecated next-question call, session ID invention, or resume assumption was added.
- No Task 3 or Task 4 UI/placement workflow implementation was included.
- Product documentation was not changed because this task only establishes the backend destination resolver and SessionBloc contract.

## Concern

The verified backend status contract does not expose a placement session ID or resume-safe in-progress contract. `placementResume` remains available in the typed destination model for the approved state vocabulary, but the resolver intentionally does not emit it. Ambiguous placement status resolves to unsupported with raw status evidence and retry handling.

## Follow-up Fix: Completed Status `nextStep` Validation

### Finding addressed

Completed onboarding now reaches `mainApp` only when the backend raw `nextStep` is exactly `COMPLETE`. Completed statuses with `UNKNOWN` or contradictory `SETTINGS` values resolve to `unsupported`, retain the complete `OnboardingStatus` as raw evidence, and expose a parsing failure for retry handling.

### TDD evidence

- Added behavioral tests for completed onboarding with `UNKNOWN` and `SETTINGS` raw `nextStep` values.
- RED command: `fvm flutter test test/features/onboarding/domain/onboarding_status_resolver_test.dart`
- RED result: both new tests failed because the resolver returned `mainApp`.
- GREEN implementation: completed branch now requires `rawNextStep == 'COMPLETE'`.

### Verification output

- `fvm flutter test test/features/onboarding/domain/onboarding_status_resolver_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart test/bootstrap_test.dart`: passed, 24 tests.
- `git diff --check`: passed.
- Scope remains limited to the resolver, behavioral regression tests, and this report update.
