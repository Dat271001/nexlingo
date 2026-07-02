# Production Readiness Plan

Audit date: 2026-06-30

This plan is incremental. Do not rewrite the app or migrate folders solely for appearance. Preserve the current feature-first Clean Architecture shape and only add production foundations that are used by existing code.

## Must Fix Before Production

1. Provide real Android release signing secrets.
   - Evidence: `android/app/build.gradle.kts` now reads release signing from gitignored `android/key.properties`, and `android/key.properties.example` documents the expected keys.
   - Action: store signing values in CI secrets and generate `android/key.properties` during release workflows.
   - Priority: P0. Complexity: Medium.

2. Add real iOS schemes/configurations.
   - Evidence: Dart entrypoints exist in `lib/main_development.dart`, `lib/main_staging.dart`, and `lib/main_production.dart`; Android now has product flavors, but iOS still has only `Runner.xcscheme`.
   - Action: add iOS schemes/configurations on macOS after Apple team IDs and bundle IDs are known.
   - Priority: P1. Complexity: High.

3. Choose and wire observability backend.
   - Evidence: `lib/core/logging/app_logger.dart` currently has `NoopAppLogger`; no Crashlytics/Sentry dependencies or Firebase configs exist.
   - Action: choose Crashlytics or Sentry, wire Flutter/Platform/BLoC/network error reporting, and add redaction tests.
   - Priority: P1. Complexity: Medium.

## Should Fix Soon

1. Move stable dependency graph from manual bootstrap wiring into injectable modules.
   - Evidence: `configureGeneratedDependencies()` runs, but `lib/bootstrap.dart` manually constructs token manager, repository, use cases, and BLoCs.
   - Action: migrate one stable dependency cluster at a time; keep tests green after each cluster.

2. Add not-found route and deep-link validation.
   - Evidence: `lib/app/router/app_router.dart` has auth redirects and shell route, but no error route.
   - Action: add a localized not-found page and tests for unknown routes.

3. Replace hardcoded shell labels with localization.
   - Evidence: `lib/app/router/app_router.dart` hardcodes `Home`, `Learning`, `Practice`, `Profile`, `Settings`.
   - Action: use `AppLocalizations` labels already present in ARB files.

4. Add integration test skeleton.
   - Evidence: no `integration_test/` directory exists.
   - Action: add a login/session smoke flow once route test harness is stable.

5. Run the new GitHub Actions workflow remotely.
   - Evidence: `.github/workflows/flutter_ci.yml` was added locally but has not run on GitHub in this session.
   - Action: push branch and verify CI result; then add coverage and release jobs.

## Quality Improvements

1. Add auth flow, error handling, and testing strategy docs.
2. Add offline/error/skeleton UI components only when used by real feature screens.
3. Add accessibility checks for large text, semantics, focus order, and minimum touch targets.
4. Add profile-mode performance budget after first content-heavy feature.
5. Add repository/cache strategy when offline learning content exists.

## Optional Improvements

1. Add Firebase App Distribution or an equivalent internal distribution lane.
2. Add TestFlight upload automation after iOS signing is configured.
3. Add analytics conventions after product events are defined.
4. Add automated MobSF scan in CI after APK/IPA artifacts and scan runtime are stable.

## Not Applicable Right Now

1. Local database migration is not applicable until structured offline data exists.
2. Payment, health data, file upload, and WebView security controls are not applicable because these capabilities are not present.
3. Firebase configuration is not applicable until the project chooses Firebase services.

## Implemented In This Audit Pass

1. Fixed `AuthInterceptor` to stop sending `WWW-Authenticate` as a request header.
2. Added `test/core/network/auth_interceptor_test.dart` to prevent regression.
3. Added sanitized `AppBlocObserver` in `lib/core/logging/app_bloc_observer.dart`.
4. Wired `AppBlocObserver` in `lib/bootstrap.dart`.
5. Added `test/core/logging/app_bloc_observer_test.dart` to verify event/error payloads are not logged.
6. Added GitHub Actions validation workflow at `.github/workflows/flutter_ci.yml`.
7. Added production readiness, mobile security, and release documentation.
8. Added safe token refresh retry policy: unsafe methods require both explicit opt-in and an `idempotency-key`.
9. Added central `ExceptionMapper` and wired authentication repository fallback mapping through it.
10. Added localized not-found routing and localized shell navigation labels.
11. Added Android development/staging/production product flavors and release signing template.
