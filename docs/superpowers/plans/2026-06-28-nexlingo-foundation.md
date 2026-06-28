# Nexlingo Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a runnable, tested Flutter production foundation for Nexlingo with auth/session, responsive UI, localization, themes, routing, token refresh, and documentation.

**Architecture:** Replace the default counter app with a feature-first vertical slice. Shared app/core/design-system code owns bootstrap, DI, routing, token/session services, localization, theme, responsive primitives, and reusable presentation components. Authentication owns its data/domain/presentation layers and uses a demo backend while preserving Retrofit contracts for future real backend integration.

**Tech Stack:** Flutter 3.44.2 via FVM, Dart 3.12.2, flutter_bloc, bloc_concurrency, freezed, json_serializable, dio, retrofit, go_router, go_router_builder, get_it, injectable, flutter_secure_storage, shared_preferences, flutter gen_l10n, bloc_test, mocktail, build_runner.

---

## File Structure

- Modify `pubspec.yaml`: dependencies, code generation, l10n configuration.
- Modify `analysis_options.yaml`: stronger lint rules without blocking generated files.
- Replace `lib/main.dart`; create `lib/main_development.dart`, `lib/main_staging.dart`, `lib/main_production.dart`, `lib/bootstrap.dart`.
- Create `lib/app/**`: app composition, config, DI, router, startup, global app/session providers.
- Create `lib/core/**`: environment, result/failure, logging, storage, auth token management, networking, localization, theme, responsive primitives.
- Create `lib/design_system/**`: tokens, themes, adaptive scaffolds, buttons, inputs, feedback components.
- Create `lib/features/authentication/**`: DTOs, Retrofit contract, demo remote data source, repository, entities, use cases, validators, BLoCs, pages, widgets.
- Create `lib/features/home/**`, `lib/features/learning/**`, `lib/features/practice/**`, `lib/features/profile/**`, `lib/features/settings/**`: protected shell pages and settings controls.
- Create `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`, `lib/l10n/l10n.dart`.
- Replace `test/widget_test.dart`; add focused tests under `test/core/**`, `test/features/**`, `test/helpers/**`.
- Replace `README.md`; add `docs/architecture-boundaries.md`, `docs/feature-template.md`, `docs/responsive-layout.md`.

## Task 1: Project Configuration and Codegen

**Files:**
- Modify: `pubspec.yaml`
- Modify: `analysis_options.yaml`
- Create: `l10n.yaml`

- [ ] Add runtime dependencies for BLoC, Dio, Retrofit, typed routing, DI, secure storage, shared preferences, Freezed annotations, JSON annotations, and localization.
- [ ] Add dev dependencies for build_runner, freezed, json_serializable, retrofit_generator, injectable_generator, go_router_builder, bloc_test, and mocktail.
- [ ] Configure ARB l10n output as `package:nexlingo/l10n/generated/app_localizations.dart`.
- [ ] Run `.\.fvm\flutter_sdk\bin\flutter.bat pub get`.
- [ ] Keep the app compiling after generation by running `.\.fvm\flutter_sdk\bin\dart.bat run build_runner build --delete-conflicting-outputs` after generated annotations are added.

## Task 2: Write First Failing Core Tests

**Files:**
- Create: `test/core/result_test.dart`
- Create: `test/core/responsive/device_class_test.dart`
- Create: `test/features/authentication/domain/validators/auth_validators_test.dart`

- [ ] Write tests asserting `Result.success` exposes data and `Result.failure` exposes failure without throwing.
- [ ] Write tests asserting widths 320, 600, 840, and 1200 classify as compact, medium, expanded, and expanded.
- [ ] Write tests asserting email validation rejects empty/invalid values and password validation requires eight characters with letters and numbers.
- [ ] Run the targeted tests and verify they fail because production types are missing.

## Task 3: Implement Core Primitives

**Files:**
- Create: `lib/core/error/result.dart`
- Create: `lib/core/error/app_error_code.dart`
- Create: `lib/core/error/app_failure.dart`
- Create: `lib/core/error/app_exception.dart`
- Create: `lib/core/responsive/app_breakpoints.dart`
- Create: `lib/core/responsive/device_class.dart`
- Create: `lib/features/authentication/domain/validators/email_validator.dart`
- Create: `lib/features/authentication/domain/validators/password_validator.dart`

- [ ] Implement minimal immutable result/failure/error types.
- [ ] Implement central breakpoint classifier.
- [ ] Implement validators as pure domain helpers with localized-message-free outputs.
- [ ] Run core targeted tests and verify they pass.

## Task 4: Token and Refresh Tests

**Files:**
- Create: `test/core/auth/token_manager_test.dart`
- Create: `test/core/auth/token_refresh_coordinator_test.dart`
- Create: `test/core/network/token_refresh_interceptor_test.dart`
- Create: `test/helpers/fakes/fake_token_storage.dart`
- Create: `test/helpers/fakes/fake_session_expiration_notifier.dart`

- [ ] Write tests for token persistence, memory caching, clear-on-logout, and stale refresh rejection by session revision.
- [ ] Write tests proving ten simultaneous refresh calls execute one refresh operation.
- [ ] Write tests proving refresh failure clears tokens and emits session expiration once.
- [ ] Write tests proving retried 401 is not refreshed again.
- [ ] Write tests proving refresh endpoint requests skip refresh handling.
- [ ] Run targeted tests and verify they fail because token/network code is missing.

## Task 5: Implement Storage, Token Manager, and Networking

**Files:**
- Create: `lib/core/constants/storage_keys.dart`
- Create: `lib/core/auth/token_pair.dart`
- Create: `lib/core/auth/token_manager.dart`
- Create: `lib/core/auth/token_refresh_coordinator.dart`
- Create: `lib/core/auth/session_expiration_notifier.dart`
- Create: `lib/core/storage/token_storage.dart`
- Create: `lib/core/storage/secure_storage_service.dart`
- Create: `lib/core/network/network_config.dart`
- Create: `lib/core/network/dio_factory.dart`
- Create: `lib/core/network/request_options_extension.dart`
- Create: `lib/core/network/interceptors/request_id_interceptor.dart`
- Create: `lib/core/network/interceptors/auth_interceptor.dart`
- Create: `lib/core/network/interceptors/token_refresh_interceptor.dart`
- Create: `lib/core/network/interceptors/safe_logging_interceptor.dart`
- Create: `lib/core/logging/app_logger.dart`

- [ ] Implement secure token storage through `flutter_secure_storage`.
- [ ] Implement `TokenManager` with session revision guarding.
- [ ] Implement single-flight `TokenRefreshCoordinator`.
- [ ] Implement Dio request extra keys, auth attachment, refresh skip/retry logic, request IDs, and redacted logging.
- [ ] Run targeted token/network tests and verify they pass.

## Task 6: Authentication Data and Domain

**Files:**
- Create: `lib/features/authentication/data/api/authentication_api.dart`
- Create: `lib/features/authentication/data/dto/*.dart`
- Create: `lib/features/authentication/data/data_sources/authentication_remote_data_source.dart`
- Create: `lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart`
- Create: `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Create: `lib/features/authentication/domain/entities/*.dart`
- Create: `lib/features/authentication/domain/repositories/authentication_repository.dart`
- Create: `lib/features/authentication/domain/use_cases/*.dart`
- Create: `test/features/authentication/domain/use_cases/login_use_case_test.dart`
- Create: `test/features/authentication/data/demo_authentication_remote_data_source_test.dart`

- [ ] Write failing use-case tests for login success, invalid credentials failure, register requiring OTP, verify OTP success, resend cooldown, restore session, and logout.
- [ ] Implement Freezed DTOs/entities and Retrofit API contract.
- [ ] Implement deterministic demo backend and repository mapping.
- [ ] Run build_runner.
- [ ] Run authentication domain/data tests and verify they pass.

## Task 7: SessionBloc and App State

**Files:**
- Create: `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- Create: `lib/features/authentication/presentation/bloc/session/session_event.dart`
- Create: `lib/features/authentication/presentation/bloc/session/session_state.dart`
- Create: `test/features/authentication/presentation/bloc/session_bloc_test.dart`

- [ ] Write failing BLoC tests for restoration, authenticated, logout, duplicate logout avoidance, and expiration handling.
- [ ] Implement SessionBloc using use cases and session expiration notifier subscription.
- [ ] Use Freezed for complex session states.
- [ ] Run build_runner and session tests.

## Task 8: App Bootstrap, DI, Router, Locale, and Theme

**Files:**
- Create: `lib/app/app.dart`
- Create: `lib/app/app_config.dart`
- Create: `lib/app/di/injection.dart`
- Create: `lib/app/di/modules/*.dart`
- Create: `lib/app/router/app_router.dart`
- Create: `lib/app/router/router_refresh_notifier.dart`
- Create: `lib/app/router/routes/*.dart`
- Create: `lib/app/router/redirect/session_redirect.dart`
- Create: `lib/core/config/environment.dart`
- Create: `lib/core/config/build_config.dart`
- Create: `lib/core/localization/*.dart`
- Create: `lib/core/theme/*.dart`
- Create: `test/core/localization/locale_cubit_test.dart`
- Create: `test/core/theme/theme_cubit_test.dart`

- [ ] Write failing tests for persisted locale and theme mode.
- [ ] Implement app entrypoints and bootstrap with global error hooks.
- [ ] Implement generated DI registration.
- [ ] Implement typed routes and session redirects.
- [ ] Implement locale/theme cubits and preference-backed storage.
- [ ] Run build_runner, locale/theme tests, analyze.

## Task 9: Design System, Responsive UI, and Auth Pages

**Files:**
- Create: `lib/design_system/foundations/*.dart`
- Create: `lib/design_system/theme/*.dart`
- Create: `lib/design_system/components/**/*.dart`
- Create: `lib/core/responsive/responsive_info.dart`
- Create: `lib/core/responsive/responsive_builder.dart`
- Create: `lib/core/responsive/content_constraints.dart`
- Create: `lib/features/authentication/presentation/bloc/login/*.dart`
- Create: `lib/features/authentication/presentation/bloc/register/*.dart`
- Create: `lib/features/authentication/presentation/bloc/otp_verification/*.dart`
- Create: `lib/features/authentication/presentation/pages/*.dart`
- Create: `lib/features/authentication/presentation/widgets/*.dart`
- Create: `test/features/authentication/presentation/login_page_test.dart`
- Create: `test/helpers/widget_test_app.dart`

- [ ] Write failing widget tests for login validation, password visibility, loading state, English/Vietnamese text, light/dark themes, keyboard insets, and responsive sizes.
- [ ] Implement design tokens and app themes.
- [ ] Implement reusable auth form widgets and responsive auth scaffold.
- [ ] Implement LoginBloc, RegisterBloc, OtpVerificationBloc with droppable/restartable concurrency where useful.
- [ ] Implement login, register, and OTP pages.
- [ ] Run widget tests and fix overflows.

## Task 10: Protected Shell, Settings, Docs, and Final Verification

**Files:**
- Create: `lib/features/home/presentation/home_page.dart`
- Create: `lib/features/learning/presentation/learning_page.dart`
- Create: `lib/features/practice/presentation/practice_page.dart`
- Create: `lib/features/profile/presentation/profile_page.dart`
- Create: `lib/features/settings/presentation/settings_page.dart`
- Modify: `README.md`
- Create: `docs/architecture-boundaries.md`
- Create: `docs/feature-template.md`
- Create: `docs/responsive-layout.md`

- [ ] Implement adaptive protected shell with bottom navigation on compact widths and navigation rail on medium/expanded widths.
- [ ] Implement settings page controls for theme and locale.
- [ ] Replace README with architecture, command, l10n, ScreenUtil policy, auth, refresh, responsive, and testing documentation.
- [ ] Run `.\.fvm\flutter_sdk\bin\dart.bat run build_runner build --delete-conflicting-outputs`.
- [ ] Run `.\.fvm\flutter_sdk\bin\dart.bat format .`.
- [ ] Run `.\.fvm\flutter_sdk\bin\flutter.bat analyze`.
- [ ] Run `.\.fvm\flutter_sdk\bin\flutter.bat test`.

## Self-Review

- Spec coverage: the tasks cover config, architecture, DI, Result/failure, storage, token refresh, auth data/domain/presentation, SessionBloc, typed routing, l10n, themes, responsive UI, shell/settings, tests, and README. Learning/offline/audio/subscription are intentionally non-goals beyond shell routes.
- Placeholder scan: this plan has no TBD/TODO markers and no unspecified implementation buckets.
- Type consistency: the plan consistently uses `TokenPair`, `TokenManager`, `TokenRefreshCoordinator`, `SessionBloc`, `Result<T>`, and `DeviceClass` as the shared names across tasks.
