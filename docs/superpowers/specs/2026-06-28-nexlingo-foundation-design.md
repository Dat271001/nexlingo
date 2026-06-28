# Nexlingo Production Foundation Design

## Context

Nexlingo is an existing Flutter project with Android and iOS native folders already present. The current Dart app is the default counter sample. The repository uses FVM with Flutter 3.44.2 and Dart 3.12.2; all Flutter commands for this work use `.fvm/flutter_sdk/bin/flutter.bat`.

## Approved Scope

This iteration builds a production-ready vertical foundation slice:

- App bootstrap for development, staging, and production entrypoints.
- Feature-first architecture with clean presentation, domain, and data boundaries.
- Dependency injection with `get_it` and `injectable`.
- Result/failure/error mapping primitives.
- Secure token storage abstractions and token manager.
- Dio configuration, safe logging, auth headers, request IDs, and single-flight refresh.
- Demo authentication backend in-app for runnable login/register/OTP flows.
- Retrofit authentication contract kept in the data layer for future backend replacement.
- Authentication feature with login, registration, OTP, validation, loading, error, logout, and session restoration.
- Global `SessionBloc` and redirect-driven typed router.
- English and Vietnamese localization with runtime locale switching.
- Light and dark themes with persisted setting.
- Central responsive architecture and adaptive shell.
- Focused Learning visual direction for auth screens.
- Android/iOS as the official verification target. Existing web/desktop folders are preserved but not expanded.

Learning, placement, practice, subscription, offline, and audio features are represented only by protected shell routes/placeholders in this iteration. Their production implementation is intentionally out of scope.

## Architecture

The app uses feature-first organization. Each feature owns its presentation, domain, and data files. Domain code does not import Flutter, Dio, Retrofit, JSON annotations, or storage packages. Presentation code talks to BLoCs and use cases, not Dio or storage. Data code maps DTOs to domain entities and converts technical exceptions into `Result<T>` failures.

Top-level app code owns bootstrapping, DI, router, startup, environment config, global session state, theme, locale, and cross-cutting services. Shared primitives live under `core/`, design tokens and reusable UI components live under `design_system/`, and feature code lives under `features/`.

## Data Flow

Authentication flow:

```text
Auth page
  -> Login/Register/OTP Bloc event
  -> Use case
  -> AuthenticationRepository
  -> AuthenticationRemoteDataSource
  -> Demo authentication backend or Retrofit API contract
  -> TokenManager writes TokenPair
  -> SessionBloc publishes authenticated state
  -> Router redirect moves to protected shell
```

Session restoration flow:

```text
App starts
  -> SessionBloc restoration event
  -> RestoreSessionUseCase
  -> TokenManager restores cached secure tokens
  -> AuthenticationRepository loads demo profile
  -> Router redirects based on SessionState
```

Refresh flow:

```text
Main Dio request receives 401
  -> TokenRefreshInterceptor checks RequestOptions.extra
  -> TokenRefreshCoordinator.refreshOnce()
  -> separate refresh Dio / demo auth service refresh
  -> TokenManager persists rotated tokens only if session revision is current
  -> failed requests retry once with preserved request options
```

## Authentication and Demo Backend

The app remains runnable without a real backend. A demo auth service accepts deterministic credentials and OTP values, issues synthetic token pairs, rotates refresh tokens, and supports deterministic refresh failures for tests. Retrofit request/response DTOs and `AuthenticationApi` are still defined so replacing the demo service with real HTTP does not affect presentation or domain code.

The demo defaults are documented in the README. No real secrets are stored in source.

## Router

Routing uses `go_router` with generated typed routes. The app has routes for `/splash`, `/login`, `/register`, `/verify-otp`, `/home`, `/learning`, `/practice`, `/profile`, and `/settings`. A shell route preserves independent branch stacks for protected destinations. Redirects are derived from `SessionBloc` only; redirects do not perform API calls and BLoCs do not navigate.

## UI and Responsive Design

Auth screens use the Focused Learning visual direction: calm teal-led education UI, compact forms on phones, and a constrained two-column layout on medium/expanded screens. Structural layout uses Flutter-native responsive APIs rather than global size scaling. `flutter_screenutil` is not used in this iteration.

The responsive system defines central breakpoints:

- Compact: below 600 logical pixels.
- Medium: 600 to below 840 logical pixels.
- Expanded: 840 logical pixels and above.

`ResponsiveBuilder` derives layout from available constraints, text scaler, insets, padding, and orientation. Auth forms are scrollable, keyboard-aware, constrained on tablets, and safe for large text.

## Localization and Settings

Flutter `gen_l10n` uses English and Vietnamese ARB files. Runtime locale switching persists to shared preferences. Theme mode supports system, light, and dark and also persists to shared preferences. Settings is a protected route that demonstrates both controls responsively.

## Error Handling

The data layer maps Dio exceptions and unexpected errors into `AppFailure`. No `DioException` reaches BLoCs. Presentation maps failures to localized `AppErrorPresentation` values for inline or full-screen display. Safe logging redacts authorization, tokens, passwords, OTPs, cookies, payment data, and sensitive personal information.

## Testing

Tests focus on the highest-risk foundation behavior:

- `Result<T>` and error mapping.
- Responsive breakpoint classification.
- Theme and locale persistence.
- Email/password validation.
- Token manager session revision behavior.
- Single-flight refresh success, refresh failure, retried 401, refresh endpoint 401, and logout during refresh.
- SessionBloc restoration/logout/expiration behavior.
- Login form validation, password visibility, loading state, localization, theme, large text, keyboard insets, and multiple screen sizes.

Widget tests fail on Flutter framework overflow exceptions. Verification uses FVM commands:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat pub get
.\.fvm\flutter_sdk\bin\dart.bat run build_runner build --delete-conflicting-outputs
.\.fvm\flutter_sdk\bin\dart.bat format .
.\.fvm\flutter_sdk\bin\flutter.bat analyze
.\.fvm\flutter_sdk\bin\flutter.bat test
```

## Deliberate Non-Goals

- No real payment provider.
- No audio recording or playback implementation.
- No offline lesson download engine.
- No production learning content engine.
- No real backend integration beyond typed contracts and replaceable data-source boundaries.
- No `flutter_screenutil` dependency unless a later UI system proves a narrow need.
