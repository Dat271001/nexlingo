# Nexlingo

Production-oriented Flutter foundation for a scalable English-learning app.

## Stack

- Flutter 3.44.2 through FVM (`.fvm/flutter_sdk/bin/flutter.bat`)
- `flutter_bloc` and `bloc_concurrency`
- Feature-first clean architecture
- `go_router` with protected shell navigation
- `dio`, `retrofit`, token interceptors, and single-flight refresh primitives
- `get_it` and `injectable` generated registration
- `flutter_secure_storage` for tokens
- `shared_preferences` for locale and theme
- Flutter `gen_l10n` with English and Vietnamese

## Architecture

Code is split by app-level concerns, core primitives, design system, and features:

```text
lib/
  app/                 bootstrap composition, DI, router
  core/                config, error, auth, network, storage, l10n, theme, responsive
  design_system/       tokens and reusable UI foundations
  shared/              cross-feature widgets, extensions, validators, models, constants
  features/            feature-first presentation/domain/data
  l10n/                ARB files and generated localizations
```

Dependency direction inside features:

```text
Presentation -> Domain <- Data
```

Domain does not import Flutter widgets, Dio, Retrofit, JSON, or storage packages. Presentation uses BLoCs/use cases; it does not call Dio or secure storage directly. Data maps DTOs to domain entities and converts technical failures into `Result<T>`.

## Run

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat pub get
.\.fvm\flutter_sdk\bin\dart.bat run build_runner build
.\.fvm\flutter_sdk\bin\flutter.bat run --flavor development -t lib/main_development.dart
```

Other entrypoints:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat run --flavor staging -t lib/main_staging.dart
.\.fvm\flutter_sdk\bin\flutter.bat run --flavor production -t lib/main_production.dart
```

## Authentication Runtime

Runtime DI uses `ApiAuthenticationRemoteDataSource` and a configured backend.
Provide `API_BASE_URL` or `BACKEND_BASE_URL` for staging/production; those builds
require an HTTPS origin without credentials, query parameters or fragments.
Development keeps its loopback default. Demo authentication exists only as a
test/development fixture and is not the application's live login mechanism.

Registration requests a six-digit email OTP. Verification creates the account;
the app shows registration success, then requires explicit Login. Password
recovery exchanges an OTP for a reset grant and never authenticates the user.
Secure token-bound identity drives session restoration, not cached profile data.

## Android Flavors

Android flavors are configured in `android/app/build.gradle.kts`:

- `development`: application ID `app.nexlingo.dev`, app name `Nexlingo Dev`
- `staging`: application ID `app.nexlingo.staging`, app name `Nexlingo Staging`
- `production`: application ID `app.nexlingo`, app name `Nexlingo`

Release signing reads `android/key.properties`, which is gitignored. Use `android/key.properties.example` as the local/CI template and store actual passwords in secrets.

## Token Refresh

`TokenRefreshCoordinator` shares refresh work within the same session revision.
`TokenRefreshInterceptor` retries eligible 401 requests once, skips public and
explicit skip-refresh requests, and requires opt-in plus an idempotency key for
non-idempotent requests. Each authenticated request retains its originating
session revision; stale responses/retries are cancelled after account changes.
Timeout/network/server failures retain credentials. Only rejected refresh
credentials expire the session. Refresh sends JSON `{"refreshToken":"..."}`
without query credentials, following the backend contract confirmed on 2026-10-30.
Logout also sends the refresh token in JSON (backend confirmed 2026-10-31),
using the captured session's bearer and no automatic refresh/query fallback. See
`docs/audits/BACKEND_SECURITY_CHANGES_REQUIRED.md`.

Sensitive values are never logged by the logging interceptor.

## Crash Reporting

Crashlytics attaches asynchronously to existing Android/iOS Firebase push startup;
it never gates the startup shell, login or retry. Development is always OFF,
including release builds. Staging enables automatically with the matching Firebase
client. Production enables only after a reviewed commit records privacy approval
in `lib/core/config/crashlytics_release_config.dart`; approval is currently absent.
All subsequent builds of that approved source use the same gate without activation
flags. The entry point must match Flutter's actual `--flavor`, otherwise collection
stays OFF. The existing Closed Testing CD builds the **production** flavor, even
though its GitHub environment is named staging.

Emergency stop: set `collectionSuspended=true` in the reviewed release config, or
add `--dart-define=CRASHLYTICS_DISABLED=true` to a build. Rebuild/distribute through
the normal approved process; this is not a remote switch for installed binaries.
Old `CRASHLYTICS_ENABLED` / `CRASHLYTICS_PRODUCTION_APPROVED` flags have no effect.
These gates are not a consent UI or a compliance guarantee.

Only fixed diagnostic categories/origins are sent by Dart; raw exceptions,
HTTP payloads, identity and learning/voice content are excluded. Raw stack traces
are intentionally replaced with a clearly bounded reporting-origin frame, which
trades detailed source diagnosis for conservative privacy. Native SDK diagnostics
still require device/privacy review. No Analytics or user identifiers are added.

Android resets the persisted SDK collection override before Firebase providers
start. Reports from a previously unapproved collection session are deleted
before enabling. Native cold-start collection stays OFF until Dart evaluates the
policy and backlog; it is not an independent environment activation setting.
iOS keeps automatic upload disabled and explicitly submits previously approved
reports on a subsequent launch. Its unflavored Runner matches only the production
entry point; production still requires reviewed approval. Other platforms remain
unsupported. See [iOS Firebase setup](docs/ios-firebase-setup.md).
The official staging client is in `android/app/src/staging/google-services.json`.
Dashboard/device verification and Apple signing remain manual gates; get
approval before transmitting synthetic diagnostic events. Gradle symbol upload tasks are disabled;
release owners must explicitly approve symbol publication. Details and local
verification: [remediation report](docs/audits/SECURITY_REMEDIATION_RESULT.md).

## Debug Network Console

`SafeLoggingInterceptor` is registered in non-release builds. It prints complete,
indented request/response blocks with existing X-Request-ID and independent
per-request duration in debug/profile for every flavor, including production.
Release skips console logging and body formatting. Logging never changes request
data or consumes streams.

ANSI colors are auto-detected: cyan requests, green 2xx, yellow redirects, red
failures. For an IDE that supports ANSI but is not detected, use
`--dart-define=NETWORK_LOG_COLORS=true`; set it to `false` for plain ASCII labels.
These flags cannot enable release logging.

Passwords, tokens, OTP/OAuth codes, secrets, cookies and payment credentials are
recursively redacted, including known credential values echoed by the server.
Auth bodies/headers retain ordinary diagnostic fields rather than being hidden
entirely. JSON arrays and text are not truncated by default; an explicit optional
length limit is available in the interceptor constructor. Binary/audio and unknown
objects are summarized; multipart shows size/type but not private filenames.
Cycles and pathological recursion are guarded without consuming streams.
SSE logs contain lifecycle/turn metadata, never heartbeats or conversation text.
`--dart-define=NETWORK_LOG_VERBOSE_SSE=true` includes report turn metadata in
debug only; it never enables SSE payload dumps. Use test accounts when debugging:
ordinary JSON, including Speaking reports, can contain learner email/content.

## Responsive Layout

Use `LayoutBuilder`, constraints, `SafeArea`, `Flexible`, `Expanded`, `Wrap`, and constrained content widths. Breakpoints:

- Compact: `< 600`
- Medium: `>= 600 && < 840`
- Expanded: `>= 840`

The auth UI uses a single-column compact form and a constrained two-column tablet layout. `flutter_screenutil` is not used in this iteration.

## Typography and Colors

Design tokens live under `lib/design_system/foundations/`:

- `AppColors`: primitive brand, neutral, success, warning, info, and error colors.
- `AppColorScheme`: semantic light/dark colors for background, surface, title, body, muted text, links, and status states.
- `AppTypography`: complete Material text roles for `display`, `headline`, `title`, `body`, and `label`.
- `AppMotion`: shared component, progress and navigation durations. Honor
  reduced motion; use `AppMotion.scrollTo` for a user-initiated animated scroll
  that should jump immediately when animations are disabled.

Roboto regular, medium and bold are bundled with the app. The Apache license
is included under `assets/fonts/roboto/`; no font download is needed at startup.

`AppTheme.light()` and `AppTheme.dark()` wire these into `ThemeData.textTheme`, `InputDecorationTheme`, buttons, app bars, navigation bars, and a theme extension. In widgets, prefer:

```dart
Theme.of(context).textTheme.titleLarge
Theme.of(context).textTheme.bodyMedium
context.appColors.muted
```

over hardcoded text styles or colors.

## Shared Foundation

Cross-feature building blocks live under `lib/shared/`:

- `constants/`: app-level constants that are not infrastructure settings.
- `constraints/`: shared UI sizing constraints such as readable widths and touch targets.
- `extensions/`: small Dart/Flutter ergonomics such as string and `BuildContext` helpers.
- `models/`: generic UI/domain-neutral value objects such as selectable options.
- `validators/`: reusable primitive validators that return typed `ValidationResult` values.
- `widgets/`: reusable state widgets such as loading, empty, error, and section header views.

Keep feature-specific business rules in `lib/features/<feature>/domain/validators`. Keep infrastructure primitives in `core/`, and keep visual tokens in `design_system/`.

## Localization and Themes

Localization uses `lib/l10n/arb/app_en.arb` and `lib/l10n/arb/app_vi.arb`. Theme mode and locale are runtime-switchable from Settings and persisted with `shared_preferences`.

## Tests

```powershell
.\.fvm\flutter_sdk\bin\dart.bat format .
.\.fvm\flutter_sdk\bin\flutter.bat analyze
.\.fvm\flutter_sdk\bin\flutter.bat test
```

Coverage includes result handling, responsive classification, validators, token manager, single-flight refresh, refresh failure, retry-once behavior, demo auth, use cases, SessionBloc, theme/locale persistence, localized login UI, password visibility, and multiple responsive login sizes.

## Mobile Google Login

Google uses the backend-managed OAuth flow, not a Google SDK/client secret in the
app. Authorization opens `https://api.englishapp.id.vn/oauth2/authorization/google`;
exchange uses the existing `BACKEND_BASE_URL` / `API_BASE_URL` HTTPS backend.
The backend must redirect mobile sign-ins to `englishapp://oauth2/redirect` and
support public POST `/api/v1/auth/oauth2/exchange` with `{ "code": "UUID" }`.
Both platforms use the installed url_launcher external browser and Flutter's
built-in deep-link delivery. One app-lifetime Flutter owner buffers initial and
warm callbacks and deduplicates codes in memory. Android MainActivity uses
singleTask; iOS registers englishapp once. No custom native OAuth bridge remains.
Login credentials and routing snapshots use existing secure storage. LoginBloc
and its completion listener live above routes, with SessionBloc and
AccountSetupResolver retaining destination ownership.
Native configuration changes require rebuilding, not only hot reload.
See `docs/superpowers/specs/2026-10-03-flutter-oauth-callback.md` for scope and QA.

## Generated Files

Generated files are produced by build_runner. Do not edit:

- `*.g.dart`
- `*.freezed.dart`
- `lib/app/di/injection.config.dart`

Run:

```powershell
.\.fvm\flutter_sdk\bin\dart.bat run build_runner build
```

## More Docs

- `docs/architecture-boundaries.md`
- `docs/feature-template.md`
- `docs/mobile_security_checklist.md`
- `docs/production_readiness_checklist.md`
- `docs/production_readiness_plan.md`
- `docs/release_guide.md`
- `docs/responsive-layout.md`
