# Pronunciation Mobile Modernization Design

## Audit

BASE_BLOC_FOUND: NO
BASE_BLOC_PATH: NOT_FOUND
BASE_BLOC_USAGE_COUNT: 0
BASE_PAGE_FOUND: NO
CURRENT_STATE_MANAGEMENT_PATTERN: feature-local `flutter_bloc` Blocs/Cubits with strongly typed states; app-wide `AppBlocObserver` is registered in `bootstrap.dart`.
CURRENT_DESIGN_SYSTEM: `design_system/foundations` (`AppColors`, `AppSpacing`, `AppRadius`, typography/theme extensions), plus shared `AppLoadingIndicator`, `AppErrorState`, `AppEmptyState`.
CURRENT_MODEL_PATTERN: pronunciation DTOs use `json_serializable`; domain entities are immutable final classes; presentation Bloc events/states are hand-written classes.
CURRENT_ERROR_PATTERN: `Result<T>`, `AppFailure`, `AppErrorCode`, `ExceptionMapper`, plus pronunciation-specific `PronunciationFailureDetails`.
RECOMMENDED_BASE_ARCHITECTURE: keep normal `Bloc<Event, State>`; convert pronunciation events/states to Freezed for equality/copyWith while preserving feature-specific state shape. Do not introduce BaseBloc/BaseEvent/BaseState.

## BaseBloc decision

BASE_BLOC_DECISION: NOT_NEEDED

No real `BaseBloc` exists, and the pronunciation work does not prove three or more existing Blocs need a shared inheritance layer. Existing cross-cutting behavior already lives in composition: `AppBlocObserver`, `AppFailure`, repositories, and shared UI widgets.

## File map

- Practice entry: `lib/features/practice/presentation/practice_page.dart`
- Exercise list: `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`
- Recording/result screen: `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`
- History screen: `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart`
- Detail screen: `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart`
- API client: `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`
- Repositories: `lib/features/pronunciation/data/repositories/*`
- DTOs: `lib/features/pronunciation/data/dto/*`
- Domain entities: `lib/features/pronunciation/domain/entities/*`
- Blocs: `lib/features/pronunciation/presentation/bloc/pronunciation_*`
- Result widgets: `lib/features/pronunciation/presentation/widgets/*`
- Routes: `lib/app/router/app_router.dart`

## Design

1. Convert pronunciation Bloc Event/State files to Freezed while keeping the existing class names used by tests and UI.
2. Keep private/internal upload/progress events in the public event union as internal-looking variants so the Bloc can remain single-source and generated equality works.
3. Convert state `copyWith(clear...)` behavior to a small feature-local extension instead of creating a BaseState.
4. Preserve DTO/API contract; DTOs already have generated JSON support and will not be mass-converted unless a touched model benefits directly.
5. Modernize visible UI by reusing the current design system: larger feature cards, status badges, rounded surfaces, accessible icon+text chips, polished loading/fallback panels, and responsive constrained layouts.
6. Reuse existing result widgets where possible; extract only focused pronunciation widgets when they reduce duplication.
7. Preserve Backend-only API and all routes.

## Testing and verification

- Add red tests for Freezed event/state equality/copyWith/default construction.
- Update widget tests for modern labels/surfaces while keeping behavior assertions.
- Run code generation, format, analyze, tests, debug APK.
- Run Android emulator visual review with screenshots in `artifacts/ui-review/pronunciation/` when available.
