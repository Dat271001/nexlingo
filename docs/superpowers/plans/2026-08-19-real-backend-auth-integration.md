# Real Backend Auth Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the temporary/demo authentication runtime with the verified backend authentication contract while preserving the existing shell/session architecture, tightening token refresh/session restoration, retiring production OTP reachability, and keeping Login/Register/Change Password UX truthful.

**Architecture:** Introduce a real backend authentication API and DTO layer, a production `ApiAuthenticationRemoteDataSource`, a repository that owns token persistence through `TokenManager`, a two-Dio network topology for public/authenticated calls, refresh/session-expiration coordination, Register success-to-Login behavior, Login without demo credential UI, and a small Change Password surface reachable from the current authenticated Settings screen.

**Tech Stack:** Flutter, Dart, BLoC, go_router, Dio, Retrofit, Injectable/GetIt, Freezed/JSON Serializable, Flutter Secure Storage, Flutter l10n ARB generation, widget tests, Bloc tests, repository/API unit tests.

**Spec:** `docs/superpowers/specs/2026-08-19-real-backend-auth-integration-design.md`

## Global Constraints

- Stay within the approved Real Backend Auth Integration design spec.
- Do not change backend contracts or invent endpoints.
- Do not implement password reset, forgot-password, social auth, email verification, OTP production flow, profile editing, or account-management redesign.
- Do not add phone UI or phone validation.
- Do not send `phone` as an empty string. Omit it when absent unless the verified backend schema explicitly accepts `null`.
- Do not add backend terms/privacy fields. Preserve the existing Register terms checkbox as local product validation only.
- Do not expose refresh tokens, access tokens, or passwords in logs, diagnostics, UI, route locations, or test failure messages.
- Keep Login success responsible for establishing authenticated session state only. The router/session redirect moves the user into the authenticated Home shell.
- Register success produces localized success feedback and replaces/goes to Login. It must not authenticate and must not navigate to OTP.
- Logout must locally clear active token/session state regardless of remote logout success.
- Use existing design tokens, auth component family, responsive helpers, and localization system.
- Use contract-shaped backend tests with fakes/mocks only. Do not run tests that mutate the live production backend.
- Keep generated-file changes restricted to files produced by `build_runner` or `flutter gen-l10n` for the changed inputs.
- Each task must verify its focused scope before committing.

## Implementation Base

Before creating/starting the implementation worktree, record the immutable base from the main checkout:

```bash
IMPLEMENTATION_BASE="$(git rev-parse main)"
git branch --show-current
git status --short
git rev-parse HEAD
```

Expected branch is `main`. Expected status is clean except known ignored tooling output. If tracked or untracked user work is present, stop before creating a worktree.

## Mapped File Structure

Production files expected to change:

- `lib/app/app_dependencies.dart`
- `lib/app/router/app_router.dart`
- `lib/bootstrap.dart`
- `lib/app/di/injection.config.dart`
- `lib/app/di/modules/network_module.dart`
- `lib/core/auth/token_manager.dart`
- `lib/core/auth/token_refresh_coordinator.dart`
- `lib/core/error/exception_mapper.dart`
- `lib/l10n/generated/app_localizations.dart`
- `lib/l10n/generated/app_localizations_en.dart`
- `lib/l10n/generated/app_localizations_vi.dart`
- `lib/core/network/interceptors/auth_interceptor.dart`
- `lib/core/network/interceptors/safe_logging_interceptor.dart`
- `lib/core/network/interceptors/token_refresh_interceptor.dart`
- `lib/core/network/request_options_extension.dart`
- `lib/features/authentication/data/api/authentication_api.dart`
- `lib/features/authentication/data/api/authentication_api.g.dart`
- `lib/features/authentication/data/data_sources/authentication_remote_data_source.dart`
- `lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart`
- `lib/features/authentication/data/dto/authentication_dtos.dart`
- `lib/features/authentication/data/dto/authentication_dtos.g.dart`
- `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- `lib/features/authentication/domain/repositories/authentication_repository.dart`
- `lib/features/authentication/domain/use_cases/login_use_case.dart`
- `lib/features/authentication/domain/use_cases/logout_use_case.dart`
- `lib/features/authentication/domain/use_cases/register_use_case.dart`
- `lib/features/authentication/domain/use_cases/restore_session_use_case.dart`
- `lib/features/authentication/domain/validators/password_validator.dart`
- `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
- `lib/features/authentication/presentation/bloc/login/login_event.dart`
- `lib/features/authentication/presentation/bloc/login/login_state.dart`
- `lib/features/authentication/presentation/bloc/register/register_bloc.dart`
- `lib/features/authentication/presentation/bloc/register/register_event.dart`
- `lib/features/authentication/presentation/bloc/register/register_state.dart`
- `lib/features/authentication/presentation/pages/login_page.dart`
- `lib/features/authentication/presentation/pages/register_page.dart`
- `lib/features/settings/presentation/settings_page.dart`
- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- `docs/product/PRODUCT.md`
- `docs/product/USER_FLOWS.md`

Production files expected to be created:

- `lib/core/network/backend_dio_qualifiers.dart`
- `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart`
- `lib/features/authentication/data/api/authentication_api_envelopes.dart`
- `lib/features/authentication/domain/use_cases/change_password_use_case.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_bloc.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_event.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_state.dart`
- `lib/features/authentication/presentation/pages/change_password_page.dart`

Production files that may be deleted only after reference analysis proves no production/test references remain:

- `lib/features/authentication/domain/use_cases/verify_otp_use_case.dart`
- `lib/features/authentication/domain/use_cases/resend_otp_use_case.dart`
- `lib/features/authentication/domain/entities/otp_challenge.dart`
- `lib/features/authentication/domain/use_cases/refresh_session_use_case.dart`
- `lib/features/authentication/presentation/bloc/otp_verification/otp_verification_bloc.dart`
- `lib/features/authentication/presentation/pages/otp_verification_page.dart`

Test files expected to change or be created:

- `test/app/router/app_router_test.dart`
- `test/bootstrap_test.dart`
- `test/core/auth/token_manager_test.dart`
- `test/core/auth/token_refresh_coordinator_test.dart`
- `test/core/network/auth_interceptor_test.dart`
- `test/core/network/safe_logging_interceptor_test.dart`
- `test/core/network/token_refresh_interceptor_test.dart`
- `test/features/authentication/data/api/authentication_api_test.dart`
- `test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart`
- `test/features/authentication/data/dto/authentication_dtos_test.dart`
- `test/features/authentication/data/demo_authentication_remote_data_source_test.dart`
- `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- `test/features/authentication/domain/validators/auth_validators_test.dart`
- `test/features/authentication/domain/use_cases/login_use_case_test.dart`
- `test/features/authentication/domain/use_cases/register_use_case_test.dart`
- `test/features/authentication/domain/use_cases/change_password_use_case_test.dart`
- `test/features/authentication/presentation/bloc/login_bloc_test.dart`
- `test/features/authentication/presentation/bloc/register_bloc_test.dart`
- `test/features/authentication/presentation/bloc/change_password_bloc_test.dart`
- `test/features/authentication/presentation/login_page_test.dart`
- `test/features/authentication/presentation/register_page_test.dart`
- `test/features/authentication/presentation/change_password_page_test.dart`
- `test/features/settings/presentation/settings_page_test.dart`
- `test/helpers/fakes/fake_authentication_repository.dart`
- `test/helpers/fakes/fake_token_storage.dart`
- `test/helpers/network/fake_dio_adapter.dart`

Generated files expected from commands:

- `lib/app/di/injection.config.dart`
- `lib/l10n/generated/app_localizations*.dart`
- `*.g.dart` files paired with changed Retrofit/JSON DTO files.

## Task 1: Backend Authentication API And DTO Contract

**Purpose:** Replace old `/auth/*` and OTP DTO assumptions with verified `/api/v1/auth/*` request/response contracts and envelope handling.

**Files:**

- Modify `lib/features/authentication/data/api/authentication_api.dart`
- Modify `lib/features/authentication/data/api/authentication_api.g.dart`
- Create `lib/features/authentication/data/api/authentication_api_envelopes.dart`
- Modify `lib/features/authentication/data/dto/authentication_dtos.dart`
- Modify `lib/features/authentication/data/dto/authentication_dtos.g.dart`
- Modify `test/features/authentication/data/api/authentication_api_test.dart`
- Modify `test/features/authentication/data/dto/authentication_dtos_test.dart`
- Create `test/helpers/network/fake_dio_adapter.dart`

**Steps:**

- [ ] Inspect the approved OpenAPI paths and current generated Retrofit signatures:

  ```bash
  rg -n "auth/login|auth/register|verify-otp|resend-otp|refresh|change-password|/me" lib/features/authentication/data
  rg -n "ApiResponse|AuthResponse|UserResponse|ChangePassword" docs/superpowers/specs/2026-08-19-real-backend-auth-integration-design.md
  ```

- [ ] Add or update tests that compile against current public API symbols and fail behaviorally because the old API paths/serialization are present:

  - `AuthenticationApi.login` must POST `/api/v1/auth/login` with email/password JSON.
  - `AuthenticationApi.register` must POST `/api/v1/auth/register`.
  - `AuthenticationApi.refreshToken` must POST `/api/v1/auth/refresh-token` with query `refreshToken`.
  - `AuthenticationApi.logout` must POST `/api/v1/auth/logout` with query `refreshToken`.
  - `AuthenticationApi.changePassword` must POST `/api/v1/auth/change-password`.
  - `AuthenticationApi.me` must GET `/api/v1/auth/me`.
  - `RegisterRequestDto.toJson()` omits `phone` when no phone value exists.

- [ ] Run the focused RED check:

  ```bash
  fvm flutter test test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart
  ```

  Expected: tests fail because the current Retrofit paths, response shapes, register DTO, refresh path, logout path, change-password method, and `/me` method do not match the approved backend contract.

- [ ] Implement DTO/envelope support:

  - `ApiResponseAuthResponseDto`
  - `ApiResponseUserResponseDto`
  - `ApiResponseVoidDto`
  - `AuthResponseDto`
  - `UserResponseDto`
  - `ChangePasswordRequestDto`
  - `LoginRequestDto`
  - `RegisterRequestDto` with optional `phone` omitted from JSON when absent
  - `TokenPairDto`

- [ ] Map backend user ids to existing local model ids using `toString()` at the data/domain boundary.

- [ ] Generate Retrofit/JSON output:

  ```bash
  fvm dart run build_runner build --delete-conflicting-outputs
  ```

- [ ] Run the focused GREEN check:

  ```bash
  fvm flutter test test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart
  git diff --check
  ```

- [ ] Review generated diffs. Keep only generated files paired with the changed API/DTO inputs.

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/api/authentication_api.dart lib/features/authentication/data/api/authentication_api.g.dart lib/features/authentication/data/api/authentication_api_envelopes.dart lib/features/authentication/data/dto/authentication_dtos.dart lib/features/authentication/data/dto/authentication_dtos.g.dart test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart test/helpers/network/fake_dio_adapter.dart
  git commit -m "feat: model backend authentication API contract"
  ```

## Task 2: Authentication Domain Contracts And Password Policy Split

**Purpose:** Align repository/use-case interfaces with real backend auth while separating Login credential validation from Register/Change Password creation policy.

**Files:**

- Modify `lib/features/authentication/domain/repositories/authentication_repository.dart`
- Modify `lib/features/authentication/domain/use_cases/login_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/register_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/logout_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/restore_session_use_case.dart`
- Delete `lib/features/authentication/domain/use_cases/refresh_session_use_case.dart` if reference analysis confirms no runtime/test owner remains.
- Create `lib/features/authentication/domain/use_cases/change_password_use_case.dart`
- Modify `lib/features/authentication/domain/validators/password_validator.dart`
- Modify `test/features/authentication/domain/use_cases/login_use_case_test.dart`
- Modify `test/features/authentication/domain/use_cases/register_use_case_test.dart`
- Create `test/features/authentication/domain/use_cases/change_password_use_case_test.dart`
- Modify `test/features/authentication/domain/validators/auth_validators_test.dart`
- Create `test/helpers/fakes/fake_authentication_repository.dart`

**Steps:**

- [ ] Inspect current validators and auth use-case tests:

  ```bash
  rg -n "PasswordValidator|RegisterUseCase|LoginUseCase|LogoutUseCase|RestoreSessionUseCase|verifyOtp|resendOtp" lib/features/authentication test/features/authentication
  ```

- [ ] Add/update use-case tests that fail behaviorally against current behavior:

  - Login password validation requires only non-empty input before repository login.
  - Login email validation remains required plus email-format.
  - Register password validation uses the verified backend creation regex.
  - Register returns `Result<void>` and does not produce an OTP challenge.
  - Register omits phone by using no phone parameter.
  - Change Password validates current password required, new password creation regex, confirm password exact match.
  - Logout use case delegates to repository and preserves the repository result shape chosen in this task.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart
  ```

  Expected: tests fail because current Register returns `OtpChallenge`, Login uses the creation-style password validator, and Change Password does not exist.

- [ ] Update `AuthenticationRepository` to contain only production auth methods:

  ```dart
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<TokenPair>> fetchRefreshedTokenPair(String refreshToken);

  Future<Result<void>> logout();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
  ```

- [ ] Remove `verifyOtp` and `resendOtp` from the production repository interface.

- [ ] Implement a Login credential password validator that does not enforce the creation regex.

- [ ] Implement a backend password creation validator for Register and Change Password using:

  ```text
  ^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!])(?=\S+$).{8,72}$
  ```

- [ ] Update use cases to return the approved `Result` shapes and to stop before repository calls when local validation fails.

- [ ] Remove `RefreshSessionUseCase` if no caller remains after the repository refresh contract is replaced by `fetchRefreshedTokenPair`.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/domain/repositories/authentication_repository.dart lib/features/authentication/domain/use_cases/login_use_case.dart lib/features/authentication/domain/use_cases/register_use_case.dart lib/features/authentication/domain/use_cases/logout_use_case.dart lib/features/authentication/domain/use_cases/restore_session_use_case.dart lib/features/authentication/domain/use_cases/refresh_session_use_case.dart lib/features/authentication/domain/use_cases/change_password_use_case.dart lib/features/authentication/domain/validators/password_validator.dart test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart test/helpers/fakes/fake_authentication_repository.dart
  git commit -m "feat: align authentication domain contracts"
  ```

## Task 3: Real Remote Data Source And Repository Implementation

**Purpose:** Implement the real API-backed authentication data path, envelope validation, token persistence boundaries, `/me` restore mapping, and demo isolation.

**Files:**

- Modify `lib/features/authentication/data/data_sources/authentication_remote_data_source.dart`
- Create `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart`
- Modify `lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart`
- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Create `test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart`
- Modify `test/features/authentication/data/demo_authentication_remote_data_source_test.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`

**Steps:**

- [ ] Inspect current remote/repository behavior:

  ```bash
  rg -n "AuthenticationRemoteDataSource|ApiAuthenticationRemoteDataSource|AuthenticationRepositoryImpl|DemoAuthenticationRemoteDataSource|restoreSession|refreshSession|verifyOtp|resendOtp" lib/features/authentication test/features/authentication
  ```

- [ ] Add/update remote-data-source tests:

  - `success == false` envelope maps to an exception/failure path instead of treating 2xx as success.
  - Missing required auth data in a success envelope is parsing/contract failure.
  - Login maps `AuthResponseDto` to a local `AuthSessionDto`.
  - Register success returns void.
  - Refresh returns only the refreshed token pair DTO and does not persist it.
  - `/me` returns user DTO.
  - Logout and Change Password return void on successful backend envelope.

- [ ] Add/update repository tests:

  - Login persists tokens through `TokenManager.writeTokenPair`.
  - Login storage-write failure returns failure and does not authenticate.
  - Register success returns `Result<void>`.
  - Refresh fetch returns token pair without writing.
  - Restore reads the current token, calls `/me`, and builds an `AuthSession` using the current token after any refresh completed during `/me`.
  - Restore returns unauthenticated when no token exists.
  - Change Password delegates to remote and maps failures.
  - Demo remote remains isolated from production runtime wiring.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  ```

  Expected: tests fail because current remote/repository still use demo/OTP/session DTO contracts and old refresh persistence behavior.

- [ ] Update `AuthenticationRemoteDataSource` to include:

  ```dart
  Future<AuthSessionDto> login(LoginRequestDto request);
  Future<void> register(RegisterRequestDto request);
  Future<TokenPairDto> fetchRefreshedTokenPair(String refreshToken);
  Future<UserResponseDto> me();
  Future<void> logout(String refreshToken);
  Future<void> changePassword(ChangePasswordRequestDto request);
  ```

- [ ] Remove OTP methods from the production remote-data-source interface.

- [ ] Implement `ApiAuthenticationRemoteDataSource` using `AuthenticationApi` and envelope checks.

- [ ] Update `AuthenticationRepositoryImpl` to:

  - map Login through remote -> token manager durable write -> session result;
  - map Register to `Result<void>`;
  - map refresh to `Result<TokenPair>`;
  - map Restore through token manager restore/read plus `/me`;
  - map Logout through remote logout attempt plus mandatory local clear;
  - map Change Password through remote call;
  - stop exposing `AuthenticationRepositoryImpl.demo` as production bootstrap path.

- [ ] If `DemoAuthenticationRemoteDataSource` remains, remove `implements AuthenticationRemoteDataSource` and keep it as a test/development fixture with no production bootstrap dependency.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/data_sources/authentication_remote_data_source.dart lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart lib/features/authentication/data/repositories/authentication_repository_impl.dart test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  git commit -m "feat: connect authentication repository to backend contract"
  ```

## Task 4: TokenManager Persistence And Race Semantics

**Purpose:** Make token memory/durable storage updates atomic enough for Login, refresh rotation, logout, restore, and stale-session race protection.

**Files:**

- Modify `lib/core/auth/token_manager.dart`
- Modify `test/core/auth/token_manager_test.dart`
- Create or modify `test/helpers/fakes/fake_token_storage.dart`

**Steps:**

- [ ] Inspect existing token manager and token-storage tests:

  ```bash
  rg -n "class TokenManager|writeTokenPair|writeTokenPairFromRefresh|clear|sessionRevision|TokenStorage" lib test
  ```

- [ ] Add token-manager tests:

  - Normal `writeTokenPair` writes durable storage first, then commits active memory.
  - Normal write failure leaves active memory unchanged and reports the failure.
  - Refresh write with matching revision writes durable storage and active memory exactly once.
  - Refresh write with stale revision returns false and does not write durable storage or active memory.
  - Refresh write re-checks revision after an async durable write delay and does not install stale tokens if logout/clear occurred while the write was in flight.
  - `clear` increments revision and clears active memory before durable clear.
  - Durable clear failure leaves active memory null and revision advanced.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/auth/token_manager_test.dart
  ```

  Expected: tests fail because current normal write commits memory before durable write and refresh write delegates to normal write without the required race guard.

- [ ] Update `TokenManager`:

  - expose current revision/current token only through existing accessors;
  - durable-write success must precede memory commit for normal writes;
  - refresh write must check revision before and after durable storage write;
  - clear must increment revision and null memory before storage clear;
  - clear storage failure must be thrown/returned while memory remains null.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/auth/token_manager_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/auth/token_manager.dart test/core/auth/token_manager_test.dart test/helpers/fakes/fake_token_storage.dart
  git commit -m "fix: harden token persistence race semantics"
  ```

## Task 5: Safe Auth Logging Redaction

**Purpose:** Prevent auth secrets from appearing in request/response/error logs, including nested maps, lists, FormData, headers, and query values.

**Files:**

- Modify `lib/core/network/interceptors/safe_logging_interceptor.dart`
- Create `test/core/network/safe_logging_interceptor_test.dart`

**Steps:**

- [ ] Inspect current logging:

  ```bash
  rg -n "SafeLoggingInterceptor|refreshToken|password|authorization|FormData|queryParameters" lib/core/network test/core/network
  ```

- [ ] Add tests that fail because current logging exposes nested or form-data secrets:

  - redacts request headers `authorization`;
  - redacts query `refreshToken`;
  - redacts nested body keys `accessToken`, `refreshToken`, `password`, `oldPassword`, `newPassword`, `confirmPassword`, `token`;
  - redacts those keys case-insensitively;
  - redacts `FormData` field values with secret names;
  - redacts response/error payloads containing secret keys.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/network/safe_logging_interceptor_test.dart
  ```

  Expected: tests fail because current logging strips query from URI but does not recursively redact all secret keys and form-data fields.

- [ ] Implement recursive redaction using a single redacted marker:

  ```dart
  const redactedValue = '<redacted>';
  ```

- [ ] Keep query logging safe by removing or redacting query values before logging.

- [ ] Ensure logging code never mutates the original request data object.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/network/safe_logging_interceptor_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/network/interceptors/safe_logging_interceptor.dart test/core/network/safe_logging_interceptor_test.dart
  git commit -m "fix: redact authentication secrets from network logs"
  ```

## Task 6: Public And Authenticated Dio Topology

**Purpose:** Build an explicit two-Dio backend topology so public auth calls skip normal auth/refresh behavior and authenticated calls use auth plus bounded refresh handling.

**Files:**

- Create `lib/core/network/backend_dio_qualifiers.dart`
- Modify `lib/app/di/modules/network_module.dart`
- Modify `lib/app/di/injection.config.dart`
- Modify `lib/bootstrap.dart`
- Modify `lib/core/network/request_options_extension.dart`
- Modify `lib/core/network/interceptors/auth_interceptor.dart`
- Modify `test/core/network/auth_interceptor_test.dart`
- Modify `test/bootstrap_test.dart`

**Steps:**

- [ ] Inspect current network construction and generated DI registrations:

  ```bash
  rg -n "DioFactory|NetworkModule|Dio\\(|AuthInterceptor|TokenRefreshInterceptor|RequestExtraKeys|configureGeneratedDependencies|AuthenticationApi" lib test
  ```

- [ ] Add/update tests:

  - public Login/Register/Refresh requests carry `skipAuthentication` and `skipTokenRefresh` metadata;
  - authenticated `/me`, Change Password, and protected APIs attach the access token when available;
  - Logout attaches the access token when available, skips refresh, and does not retry after 401;
  - bootstrap/runtime wiring does not use `DemoAuthenticationRemoteDataSource`;
  - generated dependencies no longer require OTP use cases.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/network/auth_interceptor_test.dart test/bootstrap_test.dart
  ```

  Expected: tests fail because current bootstrap uses demo auth and the project does not expose public/authenticated Dio wiring.

- [ ] Add explicit qualifiers:

  ```dart
  abstract final class BackendDioQualifiers {
    static const publicBackend = 'publicBackendDio';
    static const authenticatedBackend = 'authenticatedBackendDio';
  }
  ```

- [ ] Update request metadata helpers to keep these keys:

  - `skipAuthentication`
  - `skipTokenRefresh`
  - `hasBeenRetried`
  - `allowTokenRefreshRetry`

- [ ] Build public Dio with request id, safe logging, timeout/base-url configuration, and no auth/refresh interceptors.

- [ ] Build authenticated Dio with request id, safe logging, auth interceptor, and token refresh interceptor.

- [ ] Use staged construction in `bootstrap.dart` so `TokenManager`, refresh operation, and authenticated Dio do not form a construction cycle.

- [ ] Regenerate Injectable configuration:

  ```bash
  fvm dart run build_runner build --delete-conflicting-outputs
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/network/auth_interceptor_test.dart test/bootstrap_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/network/backend_dio_qualifiers.dart lib/app/di/modules/network_module.dart lib/app/di/injection.config.dart lib/bootstrap.dart lib/core/network/request_options_extension.dart lib/core/network/interceptors/auth_interceptor.dart test/core/network/auth_interceptor_test.dart test/bootstrap_test.dart
  git commit -m "feat: split public and authenticated backend clients"
  ```

## Task 7: Refresh Coordinator And Authenticated Retry Rules

**Purpose:** Wire backend refresh through the existing coordinator, preserve single-flight refresh, support token rotation, prevent recursive refresh calls, and avoid unsafe POST retries.

**Files:**

- Modify `lib/core/auth/token_refresh_coordinator.dart`
- Modify `lib/core/network/interceptors/token_refresh_interceptor.dart`
- Modify `test/core/auth/token_refresh_coordinator_test.dart`
- Modify `test/core/network/token_refresh_interceptor_test.dart`

**Steps:**

- [ ] Inspect refresh coordinator and interceptor tests:

  ```bash
  rg -n "TokenRefreshCoordinator|TokenRefreshInterceptor|allowTokenRefreshRetry|hasBeenRetried|skipTokenRefresh|sessionExpired" lib/core test/core
  ```

- [ ] Add/update tests:

  - concurrent 401 responses trigger one refresh operation.
  - refresh uses the public refresh operation and never recursively refreshes the refresh request.
  - refreshed token pair is persisted exactly once through `TokenManager.writeTokenPairFromRefresh`.
  - refresh token rotation updates both access and refresh tokens.
  - failed refresh clears active session state and notifies session expiration once.
  - unsafe POST requests are not retried unless `allowTokenRefreshRetry` and an idempotency key are present.
  - Change Password requests are not auto-retried.
  - requests marked `skipTokenRefresh` are not refreshed.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  ```

  Expected: tests fail where current refresh path persists through old repository semantics and where new request classifications are not wired.

- [ ] Update coordinator refresh operation to call `AuthenticationRepository.fetchRefreshedTokenPair(refreshToken)` or the equivalent public remote refresh operation exposed by the auth runtime graph.

- [ ] Ensure refresh failures are mapped to session expiration only once per failed refresh wave.

- [ ] Ensure retry request metadata sets `hasBeenRetried` before retrying.

- [ ] Ensure no request marked `skipAuthentication` or `skipTokenRefresh` enters the refresh path.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/auth/token_refresh_coordinator.dart lib/core/network/interceptors/token_refresh_interceptor.dart test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  git commit -m "feat: wire bounded backend token refresh"
  ```

## Task 8: Session Restore Through `/me`

**Purpose:** Restore existing sessions by validating the current token with `/me`, keeping token-pair/current-user mapping honest after refresh, and blocking stale reauthentication after logout.

**Files:**

- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Modify `lib/features/authentication/domain/use_cases/restore_session_use_case.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- Modify `test/features/authentication/domain/use_cases/restore_session_use_case_test.dart`

**Steps:**

- [ ] Add/update tests:

  - no stored token returns `Result.success(null)`.
  - stored token triggers authenticated `/me`.
  - if `/me` succeeds without refresh, restored session uses stored token pair and `/me` user.
  - if `/me` succeeds after interceptor refresh, restored session uses the current token pair from `TokenManager`, not the pre-refresh pair.
  - if logout/clear advances revision while `/me` is in flight, `/me` success cannot reauthenticate.
  - unauthorized/session-expired restore returns unauthenticated session state through the existing session flow.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  ```

  Expected: tests fail because current restore delegates to remote `restoreSession()` DTO behavior instead of stored-token plus `/me` mapping.

- [ ] Implement restore as:

  1. token manager restores or returns current token;
  2. no token -> success null;
  3. capture revision;
  4. call authenticated `/me`;
  5. read current token after `/me`;
  6. if revision is stale or token is absent -> success null;
  7. map `/me` user plus current token to `AuthSession`.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/repositories/authentication_repository_impl.dart lib/features/authentication/domain/use_cases/restore_session_use_case.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  git commit -m "feat: restore sessions through backend user profile"
  ```

## Task 9: Logout Semantics And Session Expiration

**Purpose:** Make logout and refresh-expiration behavior clear: remote logout is attempted, local cleanup is mandatory, and session state changes do not depend on remote success.

**Files:**

- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Modify `lib/features/authentication/domain/use_cases/logout_use_case.dart`
- Modify `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- Modify `test/features/authentication/presentation/bloc/session_bloc_test.dart`

**Steps:**

- [ ] Inspect session/logout handling:

  ```bash
  rg -n "LogoutUseCase|SessionLogoutRequested|SessionUnauthenticated|sessionExpired|logout\\(" lib/features/authentication test/features/authentication
  ```

- [ ] Add/update tests:

  - logout captures current refresh token before clearing;
  - logout calls backend `/logout` with refreshToken query when a refresh token exists;
  - logout request skips token refresh and does not retry;
  - backend logout failure still clears local token/session state;
  - durable clear failure leaves current process unauthenticated and exposes a failure result;
  - session bloc ends unauthenticated after logout even if remote logout fails;
  - refresh-expiration notification drives unauthenticated state once.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  ```

  Expected: tests fail because current logout only clears tokens locally and does not express remote/logout-clear failure semantics.

- [ ] Implement repository logout order:

  1. capture refresh token and access token availability;
  2. attempt remote logout through authenticated Dio if refresh token exists;
  3. skip refresh handling for logout request;
  4. clear local token manager in all cases;
  5. return failure only as an observable logout/clear result while keeping local unauthenticated state.

- [ ] Update SessionBloc to prioritize unauthenticated local state after logout while retaining visible failure handling already supported by the app.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/repositories/authentication_repository_impl.dart lib/features/authentication/domain/use_cases/logout_use_case.dart lib/features/authentication/presentation/bloc/session/session_bloc.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  git commit -m "feat: enforce local logout cleanup"
  ```

## Task 10: Login Production Surface Alignment

**Purpose:** Remove demo credential UI from production Login while preserving the truthful LoginBloc/LoginUseCase/session flow, local validation, loading locks, and generic failure presentation.

**Files:**

- Modify `lib/features/authentication/presentation/pages/login_page.dart`
- Modify `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
- Modify `lib/features/authentication/presentation/bloc/login/login_event.dart`
- Modify `lib/features/authentication/presentation/bloc/login/login_state.dart`
- Modify `lib/l10n/arb/app_en.arb`
- Modify `lib/l10n/arb/app_vi.arb`
- Modify `lib/l10n/generated/app_localizations.dart`
- Modify `lib/l10n/generated/app_localizations_en.dart`
- Modify `lib/l10n/generated/app_localizations_vi.dart`
- Modify `test/features/authentication/presentation/login_page_test.dart`
- Modify `test/features/authentication/presentation/bloc/login_bloc_test.dart`
- Modify `test/app/router/app_router_test.dart`

**Steps:**

- [ ] Inspect current Login tests and UI:

  ```bash
  rg -n "demo@nexlingo.app|Use demo credentials|LoginValidationActivated|LoginFailureCleared|forgot|LoginBloc|LoginPage" lib/features/authentication test/features/authentication test/app/router
  ```

- [ ] Add/update tests:

  - Login contains no visible demo credential hint.
  - Login contains no "Use demo credentials" action.
  - Email and password fields remain empty by default.
  - Forgot-password affordance remains absent.
  - Button tap and keyboard done use the same validated submit handler.
  - Invalid local input activates validation and does not dispatch `LoginSubmitted`.
  - After validation activation, field errors update live on edits.
  - `LoginFailureCleared` clears form-level failure and preserves `wasSubmitted` and password visibility state.
  - Loading disables email editing, password editing, and duplicate submission.
  - Generic auth failure copy is localized and does not expose backend details.
  - Router-level Login test enters credentials, taps actual Login button, authenticates through LoginBloc/LoginUseCase/repository/session, and reaches the authenticated Home shell by router redirect.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart test/app/router/app_router_test.dart
  ```

  Expected: tests fail because current Login includes demo UI from the previous cycle and current wiring does not yet use the real backend repository path in runtime.

- [ ] Remove production demo credential card/action and related localized production copy from Login.

- [ ] Keep field values controller-owned. Do not add credential fields to LoginBloc.

- [ ] Keep `LoginValidationActivated` and `LoginFailureCleared` as presentation-state events.

- [ ] Ensure local invalid input never dispatches `LoginSubmitted`.

- [ ] Ensure valid input dispatches `LoginSubmitted`, LoginBloc calls LoginUseCase, repository persists tokens, SessionBloc receives authenticated session, and router redirects.

- [ ] Generate localization:

  ```bash
  fvm flutter gen-l10n
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart test/app/router/app_router_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/bloc/login/login_bloc.dart lib/features/authentication/presentation/bloc/login/login_event.dart lib/features/authentication/presentation/bloc/login/login_state.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart test/app/router/app_router_test.dart
  git commit -m "feat: align login with backend authentication flow"
  ```

## Task 11: Register Flow And OTP Production Retirement

**Purpose:** Change Register to backend registration success -> localized feedback -> Login, and remove production OTP reachability/dependencies.

**Files:**

- Modify `lib/features/authentication/presentation/pages/register_page.dart`
- Modify `lib/features/authentication/presentation/bloc/register/register_bloc.dart`
- Modify `lib/features/authentication/presentation/bloc/register/register_event.dart`
- Modify `lib/features/authentication/presentation/bloc/register/register_state.dart`
- Modify `lib/app/router/app_router.dart`
- Modify `lib/app/app_dependencies.dart`
- Modify `lib/bootstrap.dart`
- Modify `lib/l10n/arb/app_en.arb`
- Modify `lib/l10n/arb/app_vi.arb`
- Modify `lib/l10n/generated/app_localizations.dart`
- Modify `lib/l10n/generated/app_localizations_en.dart`
- Modify `lib/l10n/generated/app_localizations_vi.dart`
- Modify `test/features/authentication/presentation/register_page_test.dart`
- Modify `test/features/authentication/presentation/bloc/register_bloc_test.dart`
- Modify `test/app/router/app_router_test.dart`
- Modify `test/bootstrap_test.dart`

**Steps:**

- [ ] Inspect production OTP references:

  ```bash
  rg -n "verify-otp|VerifyOtp|ResendOtp|OtpChallenge|OtpVerification|onChallengeCreated|challengeId" lib test
  ```

- [ ] Add/update tests:

  - Register local invalid input does not call repository.
  - Terms checkbox remains local validation and is not serialized to backend request.
  - Register request does not include phone when no phone field exists.
  - Register success shows localized success feedback and replaces/goes to Login.
  - Register success does not authenticate SessionBloc.
  - Register success does not navigate to OTP.
  - `/verify-otp` is not reachable as a production auth route.
  - `AppDependencies` and bootstrap do not require VerifyOtpUseCase or ResendOtpUseCase.
  - Existing Create Account link from Login remains functional.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  ```

  Expected: tests fail because current Register emits an OTP challenge and router exposes `/verify-otp`.

- [ ] Update RegisterBloc/RegisterState to model `Result<void>` success instead of OTP challenge.

- [ ] Update RegisterPage success listener to show localized success feedback and replace/go to `AppRoutes.login`.

- [ ] Remove `AppRoutes.verifyOtp` and its production route from `app_router.dart`.

- [ ] Remove OTP use cases from `AppDependencies` and `bootstrap.dart`.

- [ ] Keep OTP files only if reference analysis shows isolated test/demo/historical references. Delete fully dead OTP source/test files only when `rg` proves no production references remain and the deletion reduces active runtime complexity.

- [ ] Generate localization:

  ```bash
  fvm flutter gen-l10n
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/presentation/pages/register_page.dart lib/features/authentication/presentation/bloc/register/register_bloc.dart lib/features/authentication/presentation/bloc/register/register_event.dart lib/features/authentication/presentation/bloc/register/register_state.dart lib/app/router/app_router.dart lib/app/app_dependencies.dart lib/bootstrap.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  git commit -m "feat: register through backend without OTP route"
  ```

## Task 12: Change Password From Settings

**Purpose:** Add the smallest authenticated Change Password surface from the current Settings screen without redesigning Settings/Profile.

**Files:**

- Create `lib/features/authentication/presentation/bloc/change_password/change_password_bloc.dart`
- Create `lib/features/authentication/presentation/bloc/change_password/change_password_event.dart`
- Create `lib/features/authentication/presentation/bloc/change_password/change_password_state.dart`
- Create `lib/features/authentication/presentation/pages/change_password_page.dart`
- Modify `lib/features/settings/presentation/settings_page.dart`
- Modify `lib/app/router/app_router.dart`
- Modify `lib/app/app_dependencies.dart`
- Modify `lib/bootstrap.dart`
- Modify `lib/l10n/arb/app_en.arb`
- Modify `lib/l10n/arb/app_vi.arb`
- Modify `lib/l10n/generated/app_localizations.dart`
- Modify `lib/l10n/generated/app_localizations_en.dart`
- Modify `lib/l10n/generated/app_localizations_vi.dart`
- Create `test/features/authentication/presentation/bloc/change_password_bloc_test.dart`
- Create `test/features/authentication/presentation/change_password_page_test.dart`
- Create `test/features/settings/presentation/settings_page_test.dart`
- Modify `test/app/router/app_router_test.dart`

**Steps:**

- [ ] Inspect Settings and route conventions:

  ```bash
  rg -n "SettingsPage|AppRoutes.settings|GoRoute|logoutUseCase|ListTile|AppRoutes" lib/features/settings lib/app/router test
  ```

- [ ] Add tests:

  - Settings displays a localized Change Password action for authenticated users.
  - Tapping the actual Settings action navigates to Change Password.
  - Change Password validates old password required.
  - Change Password validates new password using backend creation regex.
  - Change Password validates confirmation exact match.
  - Invalid local input does not call repository/use case.
  - Valid submit calls ChangePasswordUseCase once.
  - Loading prevents duplicate submit and editing of password fields.
  - 401/unauthorized failure renders generic localized form-level failure and does not assume old password is wrong.
  - Success pops back to Settings and shows localized success feedback.
  - Session/token remain active after Change Password success.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/bloc/change_password_bloc_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart test/app/router/app_router_test.dart
  ```

  Expected: tests fail because Change Password route/page/BLoC do not exist.

- [ ] Implement ChangePasswordBloc with validation before use-case submission.

- [ ] Implement `ChangePasswordPage` as a constrained single-column authenticated form using existing tokens/components.

- [ ] Add Settings action as one existing-surface entry point.

- [ ] Add route to the authenticated router shell without creating a broad Settings redesign.

- [ ] Wire `ChangePasswordUseCase` through `AppDependencies` and `bootstrap.dart`.

- [ ] Generate localization:

  ```bash
  fvm flutter gen-l10n
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/presentation/bloc/change_password_bloc_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart test/app/router/app_router_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/presentation/bloc/change_password/change_password_bloc.dart lib/features/authentication/presentation/bloc/change_password/change_password_event.dart lib/features/authentication/presentation/bloc/change_password/change_password_state.dart lib/features/authentication/presentation/pages/change_password_page.dart lib/features/settings/presentation/settings_page.dart lib/app/router/app_router.dart lib/app/app_dependencies.dart lib/bootstrap.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/bloc/change_password_bloc_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart test/app/router/app_router_test.dart
  git commit -m "feat: add authenticated change password flow"
  ```

## Task 13: Exception Mapping And Auth Error Presentation

**Purpose:** Map backend/network failures to existing `AppErrorCode` values and keep user-facing Login/Register/Change Password errors generic and localized where required.

**Files:**

- Modify `lib/core/error/exception_mapper.dart`
- Modify `lib/features/authentication/presentation/pages/login_page.dart`
- Modify `lib/features/authentication/presentation/pages/register_page.dart`
- Modify `lib/features/authentication/presentation/pages/change_password_page.dart`
- Modify `lib/l10n/arb/app_en.arb`
- Modify `lib/l10n/arb/app_vi.arb`
- Modify `lib/l10n/generated/app_localizations.dart`
- Modify `lib/l10n/generated/app_localizations_en.dart`
- Modify `lib/l10n/generated/app_localizations_vi.dart`
- Modify `test/core/error/exception_mapper_test.dart`
- Modify `test/features/authentication/presentation/login_page_test.dart`
- Modify `test/features/authentication/presentation/register_page_test.dart`
- Modify `test/features/authentication/presentation/change_password_page_test.dart`

**Steps:**

- [ ] Inspect current error mapping:

  ```bash
  rg -n "AppErrorCode|ExceptionMapper|DioExceptionType|unauthorized|validation|sessionExpired|loginFailure|register" lib test
  ```

- [ ] Add/update tests:

  - HTTP 400, 409, and 422 map to `AppErrorCode.validation`.
  - HTTP 401 and 403 map to `AppErrorCode.unauthorized` unless refresh/session-expiration path upgrades it to `sessionExpired`.
  - HTTP 429 maps to `AppErrorCode.server`.
  - HTTP 5xx maps to `AppErrorCode.server`.
  - timeout/network/parsing failures map to existing codes.
  - Login auth failure renders the approved generic localized form-level copy.
  - Register backend failure stays on Register and uses existing failure presentation architecture.
  - Change Password backend failure stays on Change Password and uses generic form-level copy.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/error/exception_mapper_test.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart
  ```

  Expected: tests fail where current mappings/copy do not match the approved auth behavior.

- [ ] Update `ExceptionMapper` with the approved status mappings and keep the existing `AppErrorCode` enum unchanged.

- [ ] Keep underlying `AppFailure` in BLoC state. Presentation renders approved localized copy without replacing or exposing underlying failure details.

- [ ] Generate localization:

  ```bash
  fvm flutter gen-l10n
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/error/exception_mapper_test.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/error/exception_mapper.dart lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/pages/register_page.dart lib/features/authentication/presentation/pages/change_password_page.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/core/error/exception_mapper_test.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart
  git commit -m "fix: map backend auth failures truthfully"
  ```

## Task 14: Product Documentation Source Of Truth

**Purpose:** Update concise product docs to reflect the verified real backend auth runtime without broad rewriting.

**Files:**

- Modify `docs/product/PRODUCT.md`
- Modify `docs/product/USER_FLOWS.md`

**Steps:**

- [ ] Inspect current auth documentation:

  ```bash
  rg -n "demo|temporary|OTP|verify-otp|backend submission|LoginBloc|Register|authentication failure|password reset" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  ```

- [ ] Update only the Auth/Login/Register sections:

  - production runtime uses real backend auth endpoints;
  - Login submits through LoginBloc -> LoginUseCase -> repository -> token/session pipeline;
  - Register success gives localized feedback and goes to Login;
  - production Register does not go to OTP;
  - demo auth remains test/development fixture only;
  - production authentication policy beyond verified backend behavior remains unresolved;
  - password recovery, social login, OTP/email verification remain unsupported.

- [ ] Verify stale wording is absent with a command that preserves real `rg` errors:

  ```bash
  if rg -n "comments out backend submission|hard-coded temporary local user|temporary login bypass|Use demo credentials|verify-otp production route" docs/product/PRODUCT.md docs/product/USER_FLOWS.md; then
    echo "Stale auth wording is still present." >&2
    exit 1
  else
    status=$?
    [ "$status" -eq 1 ] || exit "$status"
  fi

  rg -n "LoginBloc|LoginUseCase|real backend auth|Register success|localized feedback|authentication failure" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  ```

- [ ] Run docs diff hygiene:

  ```bash
  git diff --check -- docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  ```

- [ ] Commit:

  ```bash
  git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  git commit -m "docs: record real backend auth product flow"
  ```

## Task 15: Rendered Auth State Review

**Purpose:** Verify the implemented Login/Register/Change Password UI states under mobile, narrow, large-text, and tablet constraints without introducing golden-test or Widgetbook infrastructure.

**Files:**

- Modify `test/features/authentication/presentation/login_page_test.dart`
- Modify `test/features/authentication/presentation/register_page_test.dart`
- Modify `test/features/authentication/presentation/change_password_page_test.dart`
- Modify `test/features/settings/presentation/settings_page_test.dart`

**Steps:**

- [ ] Add rendered-state widget tests that capture Flutter framework/layout errors and require an empty captured error list.

- [ ] Cover Login states:

  - normal empty fields;
  - no demo credential hint/action;
  - validation errors;
  - generic auth failure;
  - loading with edit lock and duplicate-submit prevention;
  - narrow phone at 320x568;
  - large text with `TextScaler.linear(1.6)`;
  - tablet width at 1024x768.

- [ ] Cover Register states:

  - normal form;
  - terms checkbox local validation;
  - backend validation failure;
  - success feedback flow to Login;
  - narrow phone;
  - large text.

- [ ] Cover Change Password states:

  - normal form from Settings;
  - validation errors;
  - generic backend failure;
  - loading;
  - success pop/feedback;
  - narrow phone;
  - large text;
  - tablet width.

- [ ] Run focused RED if added assertions target currently missing visual/state behavior. If all implementation tasks already satisfy these assertions, record that no new RED is expected because this task is verification-hardening after previous behavior changes.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart
  git diff --check
  ```

- [ ] If live device/emulator inspection is available, inspect these rendered states manually and record the device/viewport in the task review notes. If unavailable, record that limitation and cite widget-rendered evidence.

- [ ] Commit:

  ```bash
  git add test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart
  git commit -m "test: cover rendered authentication states"
  ```

## Task 16: Full Verification And Whole-Branch Review

**Purpose:** Verify the complete branch against the approved spec, generated-file freshness, formatting, analyzer, tests, and diff scope.

**Files:**

- No planned file changes.

**Steps:**

- [ ] Run generated code and localization:

  ```bash
  fvm dart run build_runner build --delete-conflicting-outputs
  fvm flutter gen-l10n
  ```

- [ ] Verify generated files are current:

  ```bash
  git diff --exit-code
  ```

  If this command reports differences, inspect the exact generated diff and return to the task that owns the changed input file.

- [ ] Run formatter check:

  ```bash
  fvm dart format --output=none --set-exit-if-changed lib test android ios linux macos web windows
  ```

- [ ] Run analyzer:

  ```bash
  fvm flutter analyze
  ```

- [ ] Run focused auth/router suites:

  ```bash
  fvm flutter test test/features/authentication test/features/settings test/app/router/app_router_test.dart test/core/auth test/core/network test/core/error
  ```

- [ ] Run full Flutter tests:

  ```bash
  fvm flutter test
  ```

- [ ] Run whitespace diff check:

  ```bash
  git diff --check
  ```

- [ ] Run Android profile build where practical:

  ```bash
  fvm flutter build apk --profile
  ```

  If disk/tooling constraints make this unreliable, record the concrete command output and do not claim build success.

- [ ] Review complete branch diff:

  ```bash
  git diff --stat "$IMPLEMENTATION_BASE"..HEAD
  git diff --name-only "$IMPLEMENTATION_BASE"..HEAD
  rg -n "DemoAuthenticationRemoteDataSource|Use demo credentials|verify-otp|VerifyOtp|ResendOtp|OtpVerification|forgot password|reset password|app_links|uni_links|phone" lib test docs/product
  ```

  Confirm every remaining match is test/development fixture, documentation of unsupported behavior, or a verified non-production reference.

- [ ] Perform whole-branch review using `superpowers:requesting-code-review`.

- [ ] If final verification discovers a scoped defect, stop normal completion. Invoke `superpowers:systematic-debugging`, identify the root cause and exact affected files, return to the owning implementation task or define a concrete corrective step using exact file paths and exact impacted tests, rerun the failed verification plus impacted focused tests, then create a concrete commit using actual file paths.

- [ ] If final verification finds no defect, Task 16 creates no commit.

## Plan Self-Review Checklist

- The plan follows the approved spec and does not change backend contracts.
- The plan removes production demo Login UI and production OTP reachability.
- Register success goes to Login and does not authenticate.
- Login success establishes session state; router redirects.
- Token persistence, refresh, restore, logout, and stale-session races are covered.
- Public/authenticated Dio topology is explicit.
- Safe logging redacts auth secrets recursively.
- Change Password is hosted by current Settings, not a broad Settings/Profile redesign.
- Product docs are updated narrowly.
- Tests cover Login, Register, Change Password, router/session, token manager, refresh, logging, DTO/API, repository, docs, and rendered states.
- Final verification includes build_runner, gen-l10n, formatter, analyzer, focused tests, full tests, `git diff --check`, generated-file freshness, and Android profile build where practical.
