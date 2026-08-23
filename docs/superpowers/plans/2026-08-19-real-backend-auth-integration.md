# Real Backend Auth Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace demo authentication runtime with the verified backend authentication contract while preserving the existing shell/session architecture, token/session boundaries, and truthful Login/Register/Change Password UX.

**Architecture:** Use one public backend Dio for Login/Register/Refresh and one authenticated backend Dio for `/me`, Change Password, Logout, and protected calls. Instantiate two qualified `AuthenticationApi` clients from those Dio instances, feed both into `ApiAuthenticationRemoteDataSource`, and keep refresh persistence owned only by `TokenRefreshCoordinator` plus `TokenManager`.

**Tech Stack:** Flutter, Dart, BLoC, go_router, Dio, Retrofit, Injectable/GetIt, Freezed/JSON Serializable, Flutter Secure Storage, Flutter gen-l10n ARB, widget tests, Bloc tests, repository/API unit tests.

**Spec:** `docs/superpowers/specs/2026-08-19-real-backend-auth-integration-design.md`

## Global Constraints

- Stay within `docs/superpowers/specs/2026-08-19-real-backend-auth-integration-design.md`.
- Do not change backend contracts or invent endpoints.
- Do not implement password reset, forgot-password, social auth, email verification, OTP production flow, profile editing, or account-management redesign.
- There is no Register phone UI in this increment.
- When no phone value exists, omit `phone` from Register JSON.
- Do not send `phone` as an empty string.
- Do not send synthetic `null` for `phone`.
- Future phone/nullability behavior is outside this increment.
- Preserve the Register terms checkbox only as existing local product validation. Do not serialize it to backend JSON.
- Do not expose refresh tokens, access tokens, or passwords in logs, diagnostics, UI, route locations, or test failure messages.
- Login success establishes authenticated session state; the existing router/session redirect moves the user into the authenticated Home shell.
- Register success shows localized feedback and replaces/goes to Login. It must not authenticate and must not navigate to OTP.
- Logout locally revokes active token/session state regardless of remote logout outcome.
- Use existing design tokens, auth components, responsive helpers, localization patterns, and architecture boundaries.
- Use contract-shaped backend tests with fakes/mocks only. Do not run tests that mutate the live production backend.
- Keep generated-file changes restricted to outputs from changed Retrofit/JSON/l10n inputs.
- Each task must verify focused scope before committing.
- Every implementation task commit must leave the project dependency graph compile-safe. A subsequent task may replace transitional behavior, but an earlier task must not change an interface in a way that leaves existing tracked callers uncompilable until another task.
- After interface-heavy tasks, run `fvm flutter analyze` or the narrowest repo-approved compile verification that proves there are no stale callers. Analyzer success is a compile invariant, not behavioral GREEN.

---

## Execution Controller Preconditions

- Start from the main checkout.
- Allow exactly one pre-existing untracked workspace entry: `?? .vscode/`.
- Do not modify, delete, stage, or commit `.vscode/`.
- Stop before creating the implementation worktree if `git status --short` contains anything other than no output or exactly `?? .vscode/`.
- Record the exact implementation base SHA immediately before creating the implementation branch/worktree:

  ```bash
  git rev-parse main
  ```

- The execution controller must pass the concrete 40-character base SHA in every task/subagent prompt and review prompt.
- Task 16 consumes that recorded base SHA explicitly for whole-branch diff review.
- Do not depend on a shell variable from an earlier agent/task.
- The implementation branch name for execution should be chosen during the execution workflow, not during this plan-only phase.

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
- `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- `lib/features/authentication/presentation/pages/login_page.dart`
- `lib/features/authentication/presentation/pages/register_page.dart`
- `lib/features/settings/presentation/settings_page.dart`
- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- `lib/l10n/generated/app_localizations.dart`
- `lib/l10n/generated/app_localizations_en.dart`
- `lib/l10n/generated/app_localizations_vi.dart`
- `docs/product/PRODUCT.md`
- `docs/product/USER_FLOWS.md`

Production files expected to be created:

- `lib/core/network/backend_dio_qualifiers.dart`
- `lib/features/authentication/data/api/authentication_api_envelopes.dart`
- `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart`
- `lib/features/authentication/data/data_sources/backend_refresh_token_operation.dart`
- `lib/features/authentication/domain/use_cases/change_password_use_case.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_bloc.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_event.dart`
- `lib/features/authentication/presentation/bloc/change_password/change_password_state.dart`
- `lib/features/authentication/presentation/pages/change_password_page.dart`

Production files that may be deleted only after reference analysis proves no production/test references remain:

- `lib/features/authentication/domain/entities/otp_challenge.dart`
- `lib/features/authentication/domain/use_cases/refresh_session_use_case.dart`
- `lib/features/authentication/domain/use_cases/resend_otp_use_case.dart`
- `lib/features/authentication/domain/use_cases/verify_otp_use_case.dart`
- `lib/features/authentication/presentation/bloc/otp_verification/otp_verification_bloc.dart`
- `lib/features/authentication/presentation/pages/otp_verification_page.dart`

Test files expected to change or be created:

- `test/app/router/app_router_test.dart`
- `test/bootstrap_test.dart`
- `test/core/auth/token_manager_test.dart`
- `test/core/auth/token_refresh_coordinator_test.dart`
- `test/core/error/exception_mapper_test.dart`
- `test/core/network/auth_interceptor_test.dart`
- `test/core/network/safe_logging_interceptor_test.dart`
- `test/core/network/token_refresh_interceptor_test.dart`
- `test/features/authentication/data/api/authentication_api_test.dart`
- `test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart`
- `test/features/authentication/data/demo_authentication_remote_data_source_test.dart`
- `test/features/authentication/data/dto/authentication_dtos_test.dart`
- `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- `test/features/authentication/domain/use_cases/change_password_use_case_test.dart`
- `test/features/authentication/domain/use_cases/login_use_case_test.dart`
- `test/features/authentication/domain/use_cases/register_use_case_test.dart`
- `test/features/authentication/domain/validators/auth_validators_test.dart`
- `test/features/authentication/presentation/bloc/change_password_bloc_test.dart`
- `test/features/authentication/presentation/bloc/login_bloc_test.dart`
- `test/features/authentication/presentation/bloc/register_bloc_test.dart`
- `test/features/authentication/presentation/bloc/session_bloc_test.dart`
- `test/features/authentication/presentation/change_password_page_test.dart`
- `test/features/authentication/presentation/login_page_test.dart`
- `test/features/authentication/presentation/register_page_test.dart`
- `test/features/settings/presentation/settings_page_test.dart`
- `test/helpers/fakes/fake_authentication_repository.dart`
- `test/helpers/fakes/fake_token_storage.dart`
- `test/helpers/network/fake_dio_adapter.dart`

Generated files expected from commands:

- `lib/app/di/injection.config.dart`
- `lib/l10n/generated/app_localizations*.dart`
- `*.g.dart` files paired with changed Retrofit/JSON DTO files.

## Cross-Task Interfaces

These signatures are the shared contract for the plan. Each task repeats the slice it consumes and produces.

```dart
abstract final class BackendDioQualifiers {
  // Produced by Task 7.
  static const publicBackendDio = 'PublicBackendDio';
  static const authenticatedBackendDio = 'AuthenticatedBackendDio';
  static const publicAuthenticationApi = 'PublicAuthenticationApi';
  static const authenticatedAuthenticationApi = 'AuthenticatedAuthenticationApi';
}

abstract final class AuthenticationRequestExtras {
  static const publicAuth = <String, dynamic>{
    RequestExtraKeys.skipAuthentication: true,
    RequestExtraKeys.skipTokenRefresh: true,
  };

  static const logout = <String, dynamic>{
    RequestExtraKeys.skipTokenRefresh: true,
  };
}

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthSessionDto> login(LoginRequestDto request);
  Future<void> register(RegisterRequestDto request);
  Future<UserResponseDto> me();
  Future<void> logout(String refreshToken);
  Future<void> changePassword(ChangePasswordRequestDto request);
}

// Transitional shape from Task 2 through Task 10.
// TRANSITIONAL ONLY: legacy Register/OTP members are removed in Task 11.
abstract interface class AuthenticationRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<void>> registerBackend({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<void>> logout();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });

  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  });

  Future<Result<OtpChallenge>> resendOtp({
    required String challengeId,
  });
}

// Final shape after Task 11.
// Task 11 renames/migrates registerBackend into register and removes OTP.
abstract interface class AuthenticationRepositoryAfterOtpRetirement {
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

  Future<Result<void>> logout();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}

typedef RefreshTokenOperation = Future<TokenPair> Function(String refreshToken);

final class BackendRefreshTokenOperation {
  BackendRefreshTokenOperation(this._publicAuthenticationApi);
  final AuthenticationApi _publicAuthenticationApi;

  Future<TokenPair> call(String refreshToken);
}

final class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);
  final AuthenticationRepository _repository;

  Future<Result<void>> call({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}

abstract final class AppRoutes {
  static const changePassword = '/settings/change-password';
}

Future<bool?> changePasswordRouteResult = context.push<bool>(
  AppRoutes.changePassword,
);
```

## Task 1: Backend Auth API, DTO, And Request Extras Contract

**Purpose:** Create compile-safe Retrofit/DTO/envelope/request-extra contracts, then verify real backend paths, JSON, envelope parsing, and request metadata behavior.

**Files:**

- Modify `lib/features/authentication/data/api/authentication_api.dart`
- Modify `lib/features/authentication/data/api/authentication_api.g.dart`
- Create `lib/features/authentication/data/api/authentication_api_envelopes.dart`
- Modify `lib/features/authentication/data/dto/authentication_dtos.dart`
- Modify `lib/features/authentication/data/dto/authentication_dtos.g.dart`
- Modify `lib/core/network/request_options_extension.dart`
- Modify `test/features/authentication/data/api/authentication_api_test.dart`
- Create `test/features/authentication/data/dto/authentication_dtos_test.dart`
- Create `test/helpers/network/fake_dio_adapter.dart`

**Interfaces:**

- Consumes: existing `Dio`, Retrofit annotations, `TokenPair`, current `RequestExtraKeys.skipAuthentication`, `RequestExtraKeys.skipTokenRefresh`, `RequestExtraKeys.hasBeenRetried`, `RequestExtraKeys.allowTokenRefreshRetry`.
- Produces: `AuthenticationApi.login(LoginRequestDto, Map<String, dynamic>) -> Future<ApiResponseAuthResponseDto>`, `register(RegisterRequestDto, Map<String, dynamic>) -> Future<ApiResponseUserResponseDto>`, `refreshToken(String, Map<String, dynamic>) -> Future<ApiResponseAuthResponseDto>`, `me() -> Future<ApiResponseUserResponseDto>`, `changePassword(ChangePasswordRequestDto) -> Future<ApiResponseVoidDto>`, `logout(String, Map<String, dynamic>) -> Future<ApiResponseVoidDto>`, DTO/envelope classes listed in this task, and `AuthenticationRequestExtras.publicAuth/logout`.

**Steps:**

- [ ] Inspect current generated API/DTO files:

  ```bash
  rg -n "auth/login|auth/register|verify-otp|resend-otp|refresh|change-password|/me|RequestExtraKeys" lib/features/authentication/data lib/core/network
  ```

- [ ] Create compile-safe DTO/API/envelope/request-extra declarations for every produced interface above, but keep the generated request behavior intentionally legacy/incomplete so behavioral tests can fail. The scaffold must use these temporary annotations:

  ```dart
  @POST('/auth/login')
  Future<ApiResponseAuthResponseDto> login(
    @Body() LoginRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/auth/register')
  Future<ApiResponseUserResponseDto> register(
    @Body() RegisterRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/auth/refresh')
  Future<ApiResponseAuthResponseDto> refreshToken(
    @Query('refreshToken') String refreshToken,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/auth/logout')
  Future<ApiResponseVoidDto> logout(
    @Query('refreshToken') String refreshToken,
    @Extras() Map<String, dynamic> extras,
  );

  @GET('/auth/me')
  Future<ApiResponseUserResponseDto> me();

  @POST('/auth/change-password')
  Future<ApiResponseVoidDto> changePassword(
    @Body() ChangePasswordRequestDto request,
  );
  ```

- [ ] Keep scaffold request-extra constants compile-safe but intentionally wrong:

  ```dart
  abstract final class AuthenticationRequestExtras {
    static const publicAuth = <String, dynamic>{};
    static const logout = <String, dynamic>{};
  }
  ```

- [ ] Keep `RegisterRequestDto.toJson()` scaffold simple enough to compile but not yet proven to omit absent phone. Keep envelope classes compile-safe but do not implement final `success == false` or missing-data contract checks before RED.

- [ ] Run generation for compile-safe scaffold:

  ```bash
  fvm dart run build_runner build --delete-conflicting-outputs
  fvm flutter analyze
  ```

  Expected: analyzer passes. This is compile verification only, not behavioral RED.

- [ ] Add behavioral tests that compile and verify:

  - Login/Register/Refresh hit `/api/v1/auth/*` paths.
  - Login/Register/Refresh carry `AuthenticationRequestExtras.publicAuth`.
  - Logout hits `/api/v1/auth/logout`, sends query `refreshToken`, and carries `AuthenticationRequestExtras.logout`.
  - `/me` and Change Password use `/api/v1/auth/me` and `/api/v1/auth/change-password`.
  - `/me` and Change Password do not carry public-auth extras.
  - `RegisterRequestDto.toJson()` omits `phone` when no phone value exists.
  - `RegisterRequestDto.toJson()` never serializes empty string or synthetic null for absent phone.
  - Success envelopes map only when `success == true` and required data is present.
  - `success == false` envelopes produce contract failure mapping input for Task 5.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart
  ```

  Expected FAIL because the compile-safe scaffold still uses legacy `/auth/*` paths, incomplete absent-phone JSON behavior, or incomplete envelope validation.

- [ ] Implement final `/api/v1/auth/*` DTO/API behavior, request metadata support, absent-phone omission, and envelope validation:

  ```dart
  @POST('/api/v1/auth/login')
  Future<ApiResponseAuthResponseDto> login(
    @Body() LoginRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/register')
  Future<ApiResponseUserResponseDto> register(
    @Body() RegisterRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/refresh-token')
  Future<ApiResponseAuthResponseDto> refreshToken(
    @Query('refreshToken') String refreshToken,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/logout')
  Future<ApiResponseVoidDto> logout(
    @Query('refreshToken') String refreshToken,
    @Extras() Map<String, dynamic> extras,
  );

  @GET('/api/v1/auth/me')
  Future<ApiResponseUserResponseDto> me();

  @POST('/api/v1/auth/change-password')
  Future<ApiResponseVoidDto> changePassword(
    @Body() ChangePasswordRequestDto request,
  );
  ```

- [ ] Replace scaffold request-extra constants with the approved values:

  ```dart
  abstract final class AuthenticationRequestExtras {
    static const publicAuth = <String, dynamic>{
      RequestExtraKeys.skipAuthentication: true,
      RequestExtraKeys.skipTokenRefresh: true,
    };

    static const logout = <String, dynamic>{
      RequestExtraKeys.skipTokenRefresh: true,
    };
  }
  ```

- [ ] Implement final DTOs and API methods:

  - `ApiResponseAuthResponseDto`
  - `ApiResponseUserResponseDto`
  - `ApiResponseVoidDto`
  - `AuthResponseDto`
  - `UserResponseDto`
  - `ChangePasswordRequestDto`
  - `LoginRequestDto`
  - `RegisterRequestDto`
  - `TokenPairDto`

- [ ] Map backend numeric user id values to existing local string ids at the data/domain boundary.

- [ ] Generate final Retrofit/JSON output:

  ```bash
  fvm dart run build_runner build --delete-conflicting-outputs
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart
  git diff --check
  ```

- [ ] Review generated diffs and retain only outputs paired with changed API/DTO inputs.

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/api/authentication_api.dart lib/features/authentication/data/api/authentication_api.g.dart lib/features/authentication/data/api/authentication_api_envelopes.dart lib/features/authentication/data/dto/authentication_dtos.dart lib/features/authentication/data/dto/authentication_dtos.g.dart lib/core/network/request_options_extension.dart test/features/authentication/data/api/authentication_api_test.dart test/features/authentication/data/dto/authentication_dtos_test.dart test/helpers/network/fake_dio_adapter.dart
  git commit -m "feat: model backend authentication contract"
  ```

## Task 2: Authentication Domain Contracts And Password Policy Split

**Purpose:** Split Login credential validation from backend creation-password validation and add compile-safe real-auth domain additions without breaking existing Register/OTP callers.

**Files:**

- Modify `lib/features/authentication/domain/repositories/authentication_repository.dart`
- Modify `lib/features/authentication/domain/use_cases/login_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/logout_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/register_use_case.dart`
- Modify `lib/features/authentication/domain/use_cases/restore_session_use_case.dart`
- Delete `lib/features/authentication/domain/use_cases/refresh_session_use_case.dart` after reference analysis shows no caller remains.
- Create `lib/features/authentication/domain/use_cases/change_password_use_case.dart`
- Modify `lib/features/authentication/domain/validators/password_validator.dart`
- Modify `test/features/authentication/domain/use_cases/change_password_use_case_test.dart`
- Modify `test/features/authentication/domain/use_cases/login_use_case_test.dart`
- Create `test/features/authentication/domain/use_cases/register_use_case_test.dart`
- Modify `test/features/authentication/domain/validators/auth_validators_test.dart`
- Create `test/helpers/fakes/fake_authentication_repository.dart`

**Interfaces:**

- Consumes: `Result<T>`, `AuthSession`, `AuthenticationRepository` concept from current repo, `EmailValidator`, existing `PasswordValidator` file.
- Produces: transitional `AuthenticationRepository` interface from Cross-Task Interfaces, `ChangePasswordUseCase.call({required String oldPassword, required String newPassword, required String confirmPassword}) -> Future<Result<void>>`, `RegisterUseCase.call(RegisterCommand) -> Future<Result<OtpChallenge>>` retained as TRANSITIONAL ONLY, `AuthenticationRepository.registerBackend({required String fullName, required String email, required String password}) -> Future<Result<void>>`, Login password credential validation requiring non-empty only, backend password creation regex `^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!])(?=\S+$).{8,72}$`.

**Steps:**

- [ ] Inspect validators and auth use-case callers:

  ```bash
  rg -n "PasswordValidator|LoginUseCase|RegisterUseCase|RefreshSessionUseCase|LogoutUseCase|RestoreSessionUseCase|verifyOtp|resendOtp" lib/features/authentication test/features/authentication
  ```

- [ ] Create compile-safe domain signatures from this task's produced interfaces, including `ChangePasswordUseCase` and `AuthenticationRepository.registerBackend`.

- [ ] Retain these existing repository members as TRANSITIONAL ONLY until Task 11:

  ```dart
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  });

  Future<Result<OtpChallenge>> resendOtp({
    required String challengeId,
  });
  ```

- [ ] Update fake repository helper so tests compile against the exact new `AuthenticationRepository` signature.

- [ ] Run compile verification:

  ```bash
  fvm flutter analyze
  ```

- [ ] Add behavioral tests:

  - Login accepts a non-empty existing credential that does not satisfy the new-password creation regex.
  - Empty Login password still returns validation failure before repository call.
  - Legacy RegisterUseCase remains `Future<Result<OtpChallenge>>` so RegisterBloc and OTP callers compile before Task 11.
  - Legacy RegisterUseCase uses backend creation-password validation for password creation.
  - `AuthenticationRepository.registerBackend` exposes the future real Register `Result<void>` backend boundary without changing RegisterBloc yet.
  - Register invalid local input does not call repository.
  - Change Password rejects empty old password before repository call.
  - Change Password rejects new password values that violate backend creation regex.
  - Change Password rejects confirm password mismatch.
  - Change Password valid input calls repository once.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart
  ```

  Expected FAIL because current Login applies creation-style password validation and Register does not yet use the backend creation-password regex consistently.

- [ ] Implement compile-safe transitional domain contracts and validators.

- [ ] Keep `register`, `verifyOtp`, and `resendOtp` repository members as TRANSITIONAL ONLY. Do not remove OTP-facing members in Task 2.

- [ ] Delete `RefreshSessionUseCase` only if `rg -n "RefreshSessionUseCase|refreshSession\\(" lib test` shows no required caller after this task's updates.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/domain/repositories/authentication_repository.dart lib/features/authentication/domain/use_cases/login_use_case.dart lib/features/authentication/domain/use_cases/logout_use_case.dart lib/features/authentication/domain/use_cases/register_use_case.dart lib/features/authentication/domain/use_cases/restore_session_use_case.dart lib/features/authentication/domain/use_cases/refresh_session_use_case.dart lib/features/authentication/domain/use_cases/change_password_use_case.dart lib/features/authentication/domain/validators/password_validator.dart test/features/authentication/domain/use_cases/change_password_use_case_test.dart test/features/authentication/domain/use_cases/login_use_case_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/domain/validators/auth_validators_test.dart test/helpers/fakes/fake_authentication_repository.dart
  git commit -m "feat: align authentication domain contracts"
  ```

## Task 3: TokenManager Serialized Mutation Semantics

**Purpose:** Make token memory and durable storage deterministic across restore, normal writes, refresh writes, and clear/logout races.

**Files:**

- Modify `lib/core/auth/token_manager.dart`
- Modify `test/core/auth/token_manager_test.dart`
- Create or modify `test/helpers/fakes/fake_token_storage.dart`

**Interfaces:**

- Consumes: `TokenPair`, `TokenStorage.readTokenPair()`, `TokenStorage.writeTokenPair(TokenPair)`, `TokenStorage.clear()`.
- Produces: `TokenManager.currentTokenPair`, `TokenManager.sessionRevision`, `restore() -> Future<TokenPair?>`, `writeTokenPair(TokenPair) -> Future<void>`, `writeTokenPairFromRefresh(TokenPair, {required int expectedRevision}) -> Future<bool>`, `clear() -> Future<void>`, and a private TokenManager-local serialized mutation gate used by restore/write/refresh-write/clear.

**Steps:**

- [ ] Inspect token state:

  ```bash
  rg -n "class TokenManager|currentTokenPair|sessionRevision|writeTokenPair|writeTokenPairFromRefresh|clear|TokenStorage" lib test
  ```

- [ ] Add fake storage controls for delayed read/write/clear, stored token inspection, write count, clear count, and injected failures.

- [ ] Add behavioral tests:

  - Normal write: durable success then active memory commit.
  - Normal write durable failure: new token is not active in memory and durable contents are unchanged.
  - Refresh write stale before mutation: no durable write and no memory write.
  - Refresh write success: durable and memory contain the rotated token pair exactly once.
  - Clear during delayed refresh write: final memory is null, final durable storage does not contain stale refreshed credentials, revision reflects clear, and late refresh returns false.
  - Clear during delayed normal write: serialized final memory and durable storage agree with the deterministic operation order.
  - Durable clear failure: memory is null, revision advanced, storage failure remains observable.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/auth/token_manager_test.dart
  ```

  Expected FAIL because current mutation behavior permits memory-before-durable writes or stale durable state during clear/write races.

- [ ] Implement a private TokenManager mutation queue/gate with no new dependency.

- [ ] Route `restore`, `writeTokenPair`, `writeTokenPairFromRefresh`, and `clear` through the same serialized mutation gate.

- [ ] Implement required invariants:

  - normal durable write success precedes memory commit;
  - durable write failure leaves new token out of memory;
  - refresh stale revision before mutation skips durable write;
  - clear invalidates revision and memory inside the serialized mutation;
  - clear/write interleavings end with durable and memory state matching the serialized order.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/auth/token_manager_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/auth/token_manager.dart test/core/auth/token_manager_test.dart test/helpers/fakes/fake_token_storage.dart
  git commit -m "fix: serialize token state mutations"
  ```

## Task 4: Safe Auth Logging Redaction

**Purpose:** Ensure auth secrets are redacted from request/response/error logs, including nested maps, lists, FormData, headers, and query values.

**Files:**

- Modify `lib/core/network/interceptors/safe_logging_interceptor.dart`
- Create `test/core/network/safe_logging_interceptor_test.dart`

**Interfaces:**

- Consumes: existing `SafeLoggingInterceptor`, `AppLogger`, Dio request/response/error objects.
- Produces: recursive redaction for keys `authorization`, `accessToken`, `refreshToken`, `password`, `oldPassword`, `newPassword`, `confirmPassword`, `token`, using case-insensitive matching and marker `[REDACTED]`.

**Steps:**

- [ ] Inspect logging code:

  ```bash
  rg -n "SafeLoggingInterceptor|authorization|refreshToken|password|FormData|queryParameters" lib/core/network test/core/network
  ```

- [ ] Add behavioral tests:

  - request headers redact `authorization`;
  - query values redact `refreshToken`;
  - nested request bodies redact all sensitive keys;
  - list entries redact sensitive keys;
  - FormData fields redact sensitive keys;
  - response bodies redact sensitive keys;
  - error payloads redact sensitive keys;
  - original request objects are not mutated by logging.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/network/safe_logging_interceptor_test.dart
  ```

  Expected FAIL because current logging does not recursively redact every approved auth secret surface.

- [ ] Implement recursive redaction with `[REDACTED]`.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/network/safe_logging_interceptor_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/network/interceptors/safe_logging_interceptor.dart test/core/network/safe_logging_interceptor_test.dart
  git commit -m "fix: redact authentication secrets from logs"
  ```

## Task 5: Remote Data Source, Repository Basics, And Public Refresh Operation

**Purpose:** Implement real API-backed data mapping for Login/RegisterBackend/Change Password and create a public-only refresh operation while preserving compile-safe demo/bootstrap compatibility until Task 7.

**Files:**

- Modify `lib/features/authentication/data/data_sources/authentication_remote_data_source.dart`
- Create `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart`
- Create `lib/features/authentication/data/data_sources/backend_refresh_token_operation.dart`
- Modify `lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart`
- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Create `test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart`
- Modify `test/features/authentication/data/demo_authentication_remote_data_source_test.dart`
- Create `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`

**Interfaces:**

- Consumes: Task 1 `AuthenticationApi` clients and DTOs, Task 2 `AuthenticationRepository`, Task 3 `TokenManager.writeTokenPair`, Task 4 safe logging policy.
- Produces: `ApiAuthenticationRemoteDataSource({required AuthenticationApi publicApi, required AuthenticationApi authenticatedApi})`, `AuthenticationRemoteDataSource` exact interface from Cross-Task Interfaces, `BackendRefreshTokenOperation.call(String) -> Future<TokenPair>`, `AuthenticationRepositoryImpl.login/registerBackend/changePassword` basics, and TRANSITIONAL ONLY demo compatibility for still-compiled legacy/bootstrap references.

**Steps:**

- [ ] Inspect current remote/repository behavior:

  ```bash
  rg -n "AuthenticationRemoteDataSource|AuthenticationRepositoryImpl|DemoAuthenticationRemoteDataSource|restoreSession|refreshSession|verifyOtp|resendOtp" lib/features/authentication test/features/authentication
  ```

- [ ] Add behavioral remote-data-source tests:

  - Login uses public API and passes `AuthenticationRequestExtras.publicAuth`.
  - RegisterBackend uses public API, passes `AuthenticationRequestExtras.publicAuth`, and omits absent phone.
  - `/me`, Change Password, and Logout use authenticated API.
  - Logout passes `AuthenticationRequestExtras.logout`.
  - `success == false` envelopes map to failure input.
  - missing domain-critical auth data maps to parsing/contract failure input.
  - Change Password maps successful void envelope to success.

- [ ] Add behavioral repository tests owned by this task:

  - Login persists tokens through `TokenManager.writeTokenPair`.
  - Login storage-write failure returns failure and does not authenticate.
  - `AuthenticationRepositoryImpl.registerBackend` returns `Result<void>`.
  - Change Password delegates to remote and maps success/failure.
  - `BackendRefreshTokenOperation` maps a public refresh response to `TokenPair` and never calls `TokenManager.write*`.
  - `DemoAuthenticationRemoteDataSource` remains adapted only enough to satisfy still-compiled legacy/bootstrap references.
  - Demo compatibility is marked TRANSITIONAL ONLY and does not define the final production remote-data-source interface.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  ```

  Expected FAIL because current data/repository behavior still uses demo/OTP/session DTO assumptions, old refresh persistence, or lacks the new real backend mapping path.

- [ ] Implement the real remote data source with both qualified API instances:

  ```dart
  final class ApiAuthenticationRemoteDataSource
      implements AuthenticationRemoteDataSource {
    ApiAuthenticationRemoteDataSource({
      required AuthenticationApi publicApi,
      required AuthenticationApi authenticatedApi,
    });
  }
  ```

- [ ] Keep final `/me` restore behavior for Task 8 and final logout/session behavior for Task 9. Task 5 repository tests must not depend on those final behaviors.

- [ ] Implement `BackendRefreshTokenOperation` against `PublicAuthenticationApi` only.

- [ ] Keep `AuthenticationRepositoryImpl.demo` and `DemoAuthenticationRemoteDataSource` compile-safe only for still-compiled legacy/bootstrap references. Mark both TRANSITIONAL ONLY in code comments or test fixture names. Do not claim demo is isolated from runtime until Task 7 switches bootstrap to the real API-backed graph.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/data_sources/authentication_remote_data_source.dart lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart lib/features/authentication/data/data_sources/backend_refresh_token_operation.dart lib/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart lib/features/authentication/data/repositories/authentication_repository_impl.dart test/features/authentication/data/data_sources/api_authentication_remote_data_source_test.dart test/features/authentication/data/demo_authentication_remote_data_source_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart
  git commit -m "feat: connect authentication repository to backend basics"
  ```

## Task 6: Refresh Coordinator And Retry Rules

**Purpose:** Wire single-flight refresh through a public-only dependency and keep `TokenRefreshCoordinator` as the only refresh persistence owner.

**Files:**

- Modify `lib/core/auth/token_refresh_coordinator.dart`
- Modify `lib/core/network/interceptors/token_refresh_interceptor.dart`
- Modify `test/core/auth/token_refresh_coordinator_test.dart`
- Modify `test/core/network/token_refresh_interceptor_test.dart`

**Interfaces:**

- Consumes: Task 3 `TokenManager.writeTokenPairFromRefresh`, Task 5 `BackendRefreshTokenOperation.call(String) -> Future<TokenPair>`, `RefreshTokenOperation = Future<TokenPair> Function(String refreshToken)`, `RequestExtraKeys.skipTokenRefresh`, `RequestExtraKeys.hasBeenRetried`, `RequestExtraKeys.allowTokenRefreshRetry`.
- Produces: `TokenRefreshCoordinator(refresh: RefreshTokenOperation, tokenManager: TokenManager, sessionExpirationNotifier: SessionExpirationNotifier)`, single-flight `refreshOnce() -> Future<TokenPair>` behavior, and interceptor retry rules. Successful refresh returns `TokenPair`; failed refresh performs approved expiration/clear semantics and throws or maps the failure without returning null.

**Steps:**

- [ ] Inspect refresh flow:

  ```bash
  rg -n "TokenRefreshCoordinator|TokenRefreshInterceptor|allowTokenRefreshRetry|hasBeenRetried|skipTokenRefresh|sessionExpired" lib/core test/core
  ```

- [ ] Add behavioral tests:

  - concurrent 401 responses trigger one refresh operation;
  - coordinator calls a `RefreshTokenOperation` backed by public-only refresh behavior;
  - refresh operation result is persisted exactly once by `TokenManager.writeTokenPairFromRefresh`;
  - rotated refresh token replaces previous refresh token;
  - failed refresh clears active session state and notifies session expiration once;
  - failed refresh does not return null;
  - refresh request itself never recursively refreshes;
  - unsafe POST requests are not retried unless `allowTokenRefreshRetry` and an idempotency key are present;
  - Change Password request is not auto-retried;
  - requests marked `skipTokenRefresh` are not refreshed.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  ```

  Expected FAIL because current refresh wiring uses old repository/session refresh semantics or does not enforce all approved retry classifications.

- [ ] Wire `TokenRefreshCoordinator` only to `RefreshTokenOperation`.

- [ ] Ensure `BackendRefreshTokenOperation` never calls `TokenManager.write*`.

- [ ] Ensure retry request metadata sets `hasBeenRetried` before retry.

- [ ] Ensure `skipAuthentication` and `skipTokenRefresh` requests never enter refresh logic.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/core/auth/token_refresh_coordinator.dart lib/core/network/interceptors/token_refresh_interceptor.dart test/core/auth/token_refresh_coordinator_test.dart test/core/network/token_refresh_interceptor_test.dart
  git commit -m "feat: wire public-only token refresh"
  ```

## Task 7: Public/Authenticated Dio And API Runtime Wiring

**Purpose:** Instantiate the exact two-Dio/two-AuthenticationApi topology and wire production runtime auth off the demo backend while leaving OTP production retirement to Task 11.

**Files:**

- Create `lib/core/network/backend_dio_qualifiers.dart`
- Modify `lib/app/di/modules/network_module.dart`
- Modify `lib/app/di/injection.config.dart`
- Modify `lib/bootstrap.dart`
- Modify `lib/core/network/interceptors/auth_interceptor.dart`
- Modify `test/core/network/auth_interceptor_test.dart`
- Modify `test/bootstrap_test.dart`

**Interfaces:**

- Consumes: Task 1 `AuthenticationApi`, `AuthenticationRequestExtras`, and `RequestExtraKeys` behavior; Task 3 `TokenManager`; Task 4 `SafeLoggingInterceptor`; Task 5 `ApiAuthenticationRemoteDataSource`, transitional demo compatibility, and `BackendRefreshTokenOperation`; Task 6 `TokenRefreshCoordinator`.
- Produces: `BackendDioQualifiers.publicBackendDio`, `BackendDioQualifiers.authenticatedBackendDio`, `BackendDioQualifiers.publicAuthenticationApi`, `BackendDioQualifiers.authenticatedAuthenticationApi`, qualified `PublicBackendDio`, qualified `AuthenticatedBackendDio`, qualified `PublicAuthenticationApi`, qualified `AuthenticatedAuthenticationApi`, and bootstrap runtime auth graph using real `ApiAuthenticationRemoteDataSource` instead of `DemoAuthenticationRemoteDataSource`.

**Steps:**

- [ ] Inspect runtime construction:

  ```bash
  rg -n "DioFactory|NetworkModule|AuthenticationApi|DemoAuthenticationRemoteDataSource|VerifyOtpUseCase|ResendOtpUseCase|configureGeneratedDependencies" lib test
  ```

- [ ] Add behavioral tests:

  - `PublicBackendDio` has request ID and safe logging but no auth interceptor and no refresh interceptor.
  - `AuthenticatedBackendDio` has request ID, safe logging, auth interceptor, and refresh interceptor exactly once.
  - `PublicAuthenticationApi` is constructed with `PublicBackendDio`.
  - `AuthenticatedAuthenticationApi` is constructed with `AuthenticatedBackendDio`.
  - `ApiAuthenticationRemoteDataSource` receives both qualified API instances.
  - bootstrap does not instantiate `DemoAuthenticationRemoteDataSource`.
  - authenticated requests attach bearer token when available.
  - public auth calls carry public request extras even though public Dio has no auth/refresh interceptors.
  - logout uses authenticated Dio, sends refresh-token query, carries `skipTokenRefresh`, and is not retried.
  - transitional OTP/Register dependencies, if still required by tracked callers, remain compile-safe and are not removed in Task 7.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/network/auth_interceptor_test.dart test/bootstrap_test.dart
  ```

  Expected FAIL because current runtime graph uses demo auth or lacks qualified public/authenticated API ownership.

- [ ] Implement `BackendDioQualifiers`.

- [ ] Wire qualified Dio/API providers:

  ```dart
  @Named(BackendDioQualifiers.publicBackendDio)
  Dio publicBackendDio(
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
  );

  @Named(BackendDioQualifiers.authenticatedBackendDio)
  Dio authenticatedBackendDio(
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
    AuthInterceptor authInterceptor,
    TokenRefreshInterceptor tokenRefreshInterceptor,
  );

  @Named(BackendDioQualifiers.publicAuthenticationApi)
  AuthenticationApi publicAuthenticationApi(
    @Named(BackendDioQualifiers.publicBackendDio) Dio dio,
  );

  @Named(BackendDioQualifiers.authenticatedAuthenticationApi)
  AuthenticationApi authenticatedAuthenticationApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  );
  ```

- [ ] Use staged bootstrap construction so authenticated Dio retry wiring does not create a generated-DI cycle.

- [ ] Switch bootstrap runtime auth data source from `DemoAuthenticationRemoteDataSource` to `ApiAuthenticationRemoteDataSource`.

- [ ] After bootstrap switches to the real API-backed graph, remove Task 5 transitional production-runtime compatibility from `DemoAuthenticationRemoteDataSource`. Keep demo only as test/development fixture if tests still need it.

- [ ] Do not remove VerifyOtpUseCase, ResendOtpUseCase, OTP route, Register OTP state, or OTP repository members in Task 7. Task 11 owns those removals.

- [ ] Regenerate Injectable:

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
  git add lib/core/network/backend_dio_qualifiers.dart lib/app/di/modules/network_module.dart lib/app/di/injection.config.dart lib/bootstrap.dart lib/core/network/interceptors/auth_interceptor.dart test/core/network/auth_interceptor_test.dart test/bootstrap_test.dart
  git commit -m "feat: wire public and authenticated auth clients"
  ```

## Task 8: Session Restore Through `/me`

**Purpose:** Restore sessions by validating current secure token state with `/me`, using current token pair after refresh, and rejecting stale restore completions after clear/logout.

**Files:**

- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Modify `lib/features/authentication/domain/use_cases/restore_session_use_case.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- Create `test/features/authentication/domain/use_cases/restore_session_use_case_test.dart`

**Interfaces:**

- Consumes: Task 3 `TokenManager.restore/currentTokenPair/sessionRevision`, Task 5 `AuthenticationRemoteDataSource.me() -> Future<UserResponseDto>`, Task 2 `AuthenticationRepository.restoreSession() -> Future<Result<AuthSession?>>`.
- Produces: final repository restore semantics and `RestoreSessionUseCase.call() -> Future<Result<AuthSession?>>`.

**Steps:**

- [ ] Add behavioral restore tests:

  - no stored token returns `Result.success(null)`;
  - stored token calls authenticated `/me`;
  - `/me` success without refresh maps `/me` user plus stored token pair;
  - `/me` success after interceptor refresh maps `/me` user plus current token pair from `TokenManager`;
  - logout/clear during in-flight `/me` makes late `/me` success return unauthenticated;
  - unauthorized/session-expired restore returns unauthenticated session result through the existing session flow.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  ```

  Expected FAIL because current restore does not yet implement stored-token plus `/me` mapping with stale completion protection.

- [ ] Implement restore order:

  1. restore/read token pair;
  2. no token returns success null;
  3. capture session revision;
  4. call authenticated `/me`;
  5. read current token pair after `/me`;
  6. stale revision or missing token returns success null;
  7. map `/me` user plus current token pair to `AuthSession`.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/repositories/authentication_repository_impl.dart lib/features/authentication/domain/use_cases/restore_session_use_case.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/domain/use_cases/restore_session_use_case_test.dart
  git commit -m "feat: restore sessions through backend profile"
  ```

## Task 9: Logout Repository And SessionBloc Semantics

**Purpose:** Make logout exact: remote logout is best-effort, local revocation is mandatory, and SessionBloc always leaves protected UI after logout attempt.

**Files:**

- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Modify `lib/features/authentication/domain/use_cases/logout_use_case.dart`
- Modify `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- Modify `test/features/authentication/presentation/bloc/session_bloc_test.dart`

**Interfaces:**

- Consumes: Task 2 `AuthenticationRepository.logout() -> Future<Result<void>>`, `LogoutUseCase.call() -> Future<Result<void>>`; Task 3 `TokenManager.clear() -> Future<void>`; Task 5 `AuthenticationRemoteDataSource.logout(String)`; Task 7 logout request extras.
- Produces: exact logout contract: remote logout failure plus local clear success returns `Result.success(null)`, durable local clear failure returns `Result.failure(mappedStorageFailure)`, `SessionBloc` always emits unauthenticated current-process state after logout attempt.

**Steps:**

- [ ] Inspect logout/session tests:

  ```bash
  rg -n "LogoutUseCase|SessionLogoutRequested|SessionUnauthenticated|logout\\(" lib/features/authentication test/features/authentication
  ```

- [ ] Add behavioral tests:

  - logout captures refresh token before local clear;
  - logout calls backend logout with refresh-token query when refresh token exists;
  - backend logout failure still performs local clear;
  - backend logout failure plus local clear success returns success;
  - durable clear failure returns failure while memory/session revision are already revoked;
  - SessionBloc transitions to unauthenticated after logout success;
  - SessionBloc transitions to unauthenticated after logout failure;
  - SessionBloc never leaves protected UI active because logout result is failure;
  - refresh-expiration notification transitions to unauthenticated once.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  ```

  Expected FAIL because current logout does not implement remote best-effort plus mandatory local revocation and exact SessionBloc unauthenticated transition.

- [ ] Implement repository logout:

  1. capture current refresh token;
  2. attempt remote logout only when refresh token exists;
  3. ignore remote failure for user-outcome result if local clear succeeds;
  4. call `TokenManager.clear()` in every path;
  5. return storage/local clear failure when clear fails;
  6. never leak tokens/passwords in logging.

- [ ] Implement `LogoutUseCase.call() -> Future<Result<void>>`.

- [ ] Update `SessionBloc` so logout attempt always transitions current process to unauthenticated and never reauthenticates from a logout failure result.

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/data/repositories/authentication_repository_impl.dart lib/features/authentication/domain/use_cases/logout_use_case.dart lib/features/authentication/presentation/bloc/session/session_bloc.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
  git commit -m "feat: enforce logout local revocation"
  ```

## Task 10: Login Production Surface Alignment

**Purpose:** Remove production demo Login UI and keep Login flowing through LoginBloc/LoginUseCase/repository/session with truthful validation/loading/failure behavior.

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

**Interfaces:**

- Consumes: Task 2 `LoginUseCase`, Task 9 `SessionBloc`, existing `LoginValidationActivated`, `LoginFailureCleared`, `LoginSubmitted`, existing auth widgets, l10n accessors.
- Produces: production Login without demo card/action, validated submit handler shared by button and keyboard done, loading edit lock, generic localized auth failure presentation, router-level proof that Login success reaches Home through session redirect.

**Steps:**

- [ ] Inspect Login:

  ```bash
  rg -n "demo@nexlingo.app|Use demo credentials|LoginValidationActivated|LoginFailureCleared|forgot|LoginPage|LoginBloc" lib/features/authentication test/features/authentication test/app/router
  ```

- [ ] Add behavioral tests:

  - Login contains no demo credential hint.
  - Login contains no "Use demo credentials" action.
  - fields are empty on initial render.
  - forgot-password affordance is absent.
  - invalid local input activates validation and does not dispatch `LoginSubmitted`.
  - after validation activation, field errors update live on edits.
  - button tap and password keyboard done share the same validated submit behavior.
  - loading disables email/password editing and duplicate submit.
  - generic auth failure copy is localized and does not expose backend detail.
  - editing credentials clears stale form-level auth failure.
  - router-level test enters valid credentials, taps actual Login button, authenticates through LoginBloc/LoginUseCase/repository/session, and reaches Home by router redirect.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart test/app/router/app_router_test.dart
  ```

  Expected FAIL because current Login still exposes demo credential affordance or still lacks the final real-auth runtime/session proof.

- [ ] Remove production demo credential UI and production demo-copy localization.

- [ ] Keep credential values controller-owned; do not move email/password into LoginBloc.

- [ ] Keep LoginPage out of direct Home navigation after success.

- [ ] Generate l10n:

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
  git commit -m "feat: align login with real authentication"
  ```

## Task 11: Register Flow And OTP Production Retirement

**Purpose:** Change Register to backend registration success -> localized feedback -> Login and remove production OTP route/dependency reachability.

**Files:**

- Modify `lib/features/authentication/presentation/pages/register_page.dart`
- Modify `lib/features/authentication/presentation/bloc/register/register_bloc.dart`
- Modify `lib/features/authentication/domain/repositories/authentication_repository.dart`
- Modify `lib/features/authentication/domain/use_cases/register_use_case.dart`
- Modify `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- Modify `lib/app/router/app_router.dart`
- Modify `lib/app/app_dependencies.dart`
- Modify `lib/bootstrap.dart`
- Modify `lib/l10n/arb/app_en.arb`
- Modify `lib/l10n/arb/app_vi.arb`
- Modify `lib/l10n/generated/app_localizations.dart`
- Modify `lib/l10n/generated/app_localizations_en.dart`
- Modify `lib/l10n/generated/app_localizations_vi.dart`
- Modify `test/features/authentication/presentation/register_page_test.dart`
- Create `test/features/authentication/presentation/bloc/register_bloc_test.dart`
- Modify `test/features/authentication/domain/use_cases/register_use_case_test.dart`
- Modify `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- Modify `test/app/router/app_router_test.dart`
- Modify `test/bootstrap_test.dart`

**Interfaces:**

- Consumes: Task 2 transitional `RegisterUseCase.call(RegisterCommand) -> Future<Result<OtpChallenge>>`, Task 2 transitional `AuthenticationRepository.registerBackend({required String fullName, required String email, required String password}) -> Future<Result<void>>`, Task 7 real backend runtime graph with transitional OTP compatibility, existing Login route.
- Produces: final `AuthenticationRepository.register({required String fullName, required String email, required String password}) -> Future<Result<void>>`, final `RegisterUseCase.call(RegisterCommand) -> Future<Result<void>>`, removed repository `verifyOtp/resendOtp/registerBackend` members, Register success feedback and `context.go(AppRoutes.login)` stack behavior, no production `AppRoutes.verifyOtp`, no production OTP dependency wiring.

**Steps:**

- [ ] Inspect OTP references:

  ```bash
  rg -n "verify-otp|VerifyOtp|ResendOtp|OtpChallenge|OtpVerification|onChallengeCreated|challengeId" lib test
  ```

- [ ] Add behavioral tests:

  - Register invalid local input does not call repository.
  - terms checkbox remains local-only validation.
  - Register request has no phone field because no Register phone UI exists.
  - Register success shows localized success feedback.
  - Register success uses Login route replacement/go semantics.
  - Register success does not authenticate SessionBloc.
  - Register success never navigates to OTP.
  - `/verify-otp` is not reachable as a production route.
  - `AppDependencies` and bootstrap do not require VerifyOtpUseCase or ResendOtpUseCase.
  - `AuthenticationRepository` no longer exposes `verifyOtp`, `resendOtp`, or `registerBackend`.
  - `AuthenticationRepository.register` returns `Result<void>`.
  - `RegisterUseCase.call(RegisterCommand)` returns `Result<void>`.
  - Login Create Account link remains functional.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  ```

  Expected FAIL because current Register success is OTP-oriented and router/runtime still expose production OTP references.

- [ ] Update RegisterBloc/RegisterState to model `Result<void>` success.

- [ ] Replace transitional `registerBackend` with final `AuthenticationRepository.register`.

- [ ] Remove repository `verifyOtp` and `resendOtp` members.

- [ ] Remove VerifyOtpUseCase and ResendOtpUseCase production dependencies.

- [ ] Update RegisterPage success listener to show localized feedback and `context.go(AppRoutes.login)`.

- [ ] Remove `AppRoutes.verifyOtp` and its route from production router.

- [ ] Remove OTP use cases from `AppDependencies` and bootstrap.

- [ ] Delete OTP source/test files only if reference analysis shows they are fully dead and deletion reduces active runtime complexity.

- [ ] Generate l10n:

  ```bash
  fvm flutter gen-l10n
  ```

- [ ] Run focused GREEN:

  ```bash
  fvm flutter test test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  git diff --check
  ```

- [ ] Commit:

  ```bash
  git add lib/features/authentication/presentation/pages/register_page.dart lib/features/authentication/presentation/bloc/register/register_bloc.dart lib/features/authentication/domain/repositories/authentication_repository.dart lib/features/authentication/domain/use_cases/register_use_case.dart lib/features/authentication/data/repositories/authentication_repository_impl.dart lib/app/router/app_router.dart lib/app/app_dependencies.dart lib/bootstrap.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/bloc/register_bloc_test.dart test/features/authentication/domain/use_cases/register_use_case_test.dart test/features/authentication/data/repositories/authentication_repository_impl_test.dart test/app/router/app_router_test.dart test/bootstrap_test.dart
  git commit -m "feat: register through backend without OTP"
  ```

## Task 12: Change Password From Settings

**Purpose:** Add a small authenticated Change Password flow from Settings without redesigning Settings/Profile.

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

**Interfaces:**

- Consumes: Task 2 `ChangePasswordUseCase.call({required String oldPassword, required String newPassword, required String confirmPassword}) -> Future<Result<void>>`, Task 7 `AppDependencies`, Task 13 owns final generic failure copy while Task 12 retains underlying `AppFailure`, existing Settings route.
- Produces: `ChangePasswordBloc`, `ChangePasswordPage`, `AppRoutes.changePassword = '/settings/change-password'`, Settings action, route result `bool?` with `true` on success.

**Steps:**

- [ ] Create compile-safe Change Password BLoC/page/route skeleton and Settings action wiring so tests can compile.

- [ ] Run compile verification:

  ```bash
  fvm flutter analyze
  ```

- [ ] Add behavioral tests:

  - Settings displays exactly one localized Change Password action.
  - tapping the actual Settings action navigates to Change Password.
  - unauthenticated access to Change Password redirects to Login.
  - empty old password blocks repository call.
  - weak new password blocks repository call.
  - confirmation mismatch blocks repository call.
  - valid submit calls ChangePasswordUseCase once.
  - loading prevents duplicate submit and password-field editing.
  - 401/unauthorized failure renders generic form-level failure and does not say old password is wrong.
  - success pops to Settings with route result `true`.
  - Settings shows localized success feedback when route result is `true`.
  - session/token remain active after success.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/features/authentication/presentation/bloc/change_password_bloc_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart test/app/router/app_router_test.dart
  ```

  Expected FAIL because the compile-safe skeleton lacks final validation, Settings success feedback, or submit/loading semantics.

- [ ] Implement ChangePasswordBloc validation and use-case submission.

- [ ] Implement `ChangePasswordPage` as a constrained single-column authenticated form using existing tokens/components.

- [ ] Wire Settings action and route result handling.

- [ ] Wire `ChangePasswordUseCase` through dependencies/bootstrap.

- [ ] Generate l10n:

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
  git commit -m "feat: add authenticated change password"
  ```

## Task 13: Exception Mapping And Auth Failure Presentation

**Purpose:** Map backend/network failures to existing `AppErrorCode` values and render Login/Register/Change Password failures with approved localized boundaries.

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

**Interfaces:**

- Consumes: existing `AppFailure`, existing `AppErrorCode` values `unknown`, `validation`, `networkUnavailable`, `unauthorized`, `sessionExpired`, `server`, `timeout`, `parsing`, and BLoC states retaining underlying failure objects.
- Produces: HTTP/status/network mapping to existing error codes and localized generic failure presentation without replacing or exposing underlying `AppFailure`.

**Steps:**

- [ ] Inspect error mapping and UI copy:

  ```bash
  rg -n "AppErrorCode|ExceptionMapper|DioExceptionType|unauthorized|validation|sessionExpired|loginFailure|registerFailure|changePassword" lib test
  ```

- [ ] Add behavioral tests:

  - HTTP 400, 409, and 422 map to validation.
  - HTTP 401 and 403 map to unauthorized unless refresh/session-expiration path produces sessionExpired.
  - HTTP 429 maps to server.
  - HTTP 5xx maps to server.
  - timeout/network/parsing failures map to existing codes.
  - Login auth failure renders approved generic localized copy.
  - Register backend failure stays on Register and uses existing failure architecture.
  - Change Password backend failure stays on Change Password and uses generic form-level copy.

- [ ] Run focused RED:

  ```bash
  fvm flutter test test/core/error/exception_mapper_test.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart
  ```

  Expected FAIL because current mappings or localized failure surfaces do not fully match the approved auth behavior.

- [ ] Update `ExceptionMapper` without adding new `AppErrorCode` values.

- [ ] Keep the underlying `AppFailure` in BLoC state and render approved user-facing copy in presentation.

- [ ] Generate l10n:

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

**Purpose:** Update concise product docs to reflect verified real backend auth runtime without broad rewriting.

**Files:**

- Modify `docs/product/PRODUCT.md`
- Modify `docs/product/USER_FLOWS.md`

**Interfaces:**

- Consumes: verified behavior from Tasks 1-13, approved product source-of-truth boundaries.
- Produces: concise docs stating real backend auth runtime, Register without OTP, Login through token/session pipeline, refresh/session restore, logout local revocation, Change Password from Settings, and unsupported password-reset/social/OTP scope.

**Steps:**

- [ ] Inspect current auth docs:

  ```bash
  rg -n "demo|temporary|OTP|verify-otp|backend submission|LoginBloc|Register|authentication failure|password reset" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  ```

- [ ] Update only Auth/Login/Register/session sections:

  - production runtime uses real backend auth endpoints;
  - Login submits through LoginBloc -> LoginUseCase -> repository -> token/session pipeline;
  - Register success gives localized feedback and goes to Login;
  - production Register has no OTP transition;
  - demo auth remains test/development fixture only;
  - production authentication policy beyond verified backend behavior remains unresolved;
  - password recovery, social login, OTP/email verification remain unsupported.

- [ ] Verify stale wording is absent:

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

- [ ] Run docs hygiene:

  ```bash
  git diff --check -- docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  ```

- [ ] Commit:

  ```bash
  git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md
  git commit -m "docs: record real backend auth product flow"
  ```

## Task 15: Rendered Auth State Review Coverage

**Purpose:** Verify Login/Register/Change Password rendered states under mobile, narrow, large-text, and tablet constraints using existing widget-test infrastructure.

**Files:**

- Modify `test/features/authentication/presentation/login_page_test.dart`
- Modify `test/features/authentication/presentation/register_page_test.dart`
- Modify `test/features/authentication/presentation/change_password_page_test.dart`
- Modify `test/features/settings/presentation/settings_page_test.dart`

**Interfaces:**

- Consumes: UI behavior from Tasks 10-13 and existing Flutter widget test harness.
- Produces: rendered-state verification evidence and no new production interface.

**Steps:**

- [ ] Add widget tests that capture Flutter framework/layout errors and assert the captured list is empty.

- [ ] Cover Login:

  - normal empty fields;
  - no demo credential hint/action;
  - validation errors;
  - generic auth failure;
  - loading edit lock and duplicate-submit prevention;
  - 320x568 narrow phone;
  - `TextScaler.linear(1.6)`;
  - 1024x768 tablet width.

- [ ] Cover Register:

  - normal form;
  - terms checkbox local validation;
  - backend validation failure;
  - success feedback to Login;
  - 320x568 narrow phone;
  - large text.

- [ ] Cover Change Password:

  - normal form from Settings;
  - validation errors;
  - generic backend failure;
  - loading;
  - success pop/feedback;
  - 320x568 narrow phone;
  - large text;
  - 1024x768 tablet width.

- [ ] Run focused verification:

  ```bash
  fvm flutter test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart
  git diff --check
  ```

- [ ] If live device/emulator inspection is available, inspect rendered states and record device/viewport in task notes. If no live target is available, record that limitation and cite widget-rendered evidence.

- [ ] Commit:

  ```bash
  git add test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart test/features/authentication/presentation/change_password_page_test.dart test/features/settings/presentation/settings_page_test.dart
  git commit -m "test: cover rendered auth states"
  ```

## Task 16: Full Verification, Whole-Branch Review, And Finishing Handoff

**Purpose:** Verify the complete branch against the approved spec and hand off to the finishing workflow without auto-merging or auto-pushing.

**Files:**

- No planned file changes.

**Interfaces:**

- Consumes: complete feature branch, concrete implementation base SHA passed by execution controller, all produced interfaces from Tasks 1-15.
- Produces: verification evidence, whole-branch review result, and human-facing `superpowers:finishing-a-development-branch` choices. No production interface.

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

  If this reports differences, inspect the exact generated diff and return to the task that owns the changed input file.

- [ ] Run formatter:

  ```bash
  fvm dart format --output=none --set-exit-if-changed lib test android ios linux macos web windows
  ```

- [ ] Run analyzer:

  ```bash
  fvm flutter analyze
  ```

- [ ] Run focused suites:

  ```bash
  fvm flutter test test/features/authentication test/features/settings test/app/router/app_router_test.dart test/core/auth test/core/network test/core/error
  ```

- [ ] Run full tests:

  ```bash
  fvm flutter test
  ```

- [ ] Run whitespace check:

  ```bash
  git diff --check
  ```

- [ ] Run Android profile build where practical:

  ```bash
  fvm flutter build apk --profile
  ```

  If disk/tooling constraints make this unreliable, record exact command output and do not claim build success.

- [ ] Review branch diff using the concrete base SHA from execution context:

  ```bash
  git diff --stat BASE_SHA_FROM_EXECUTION_CONTEXT..HEAD
  git diff --name-only BASE_SHA_FROM_EXECUTION_CONTEXT..HEAD
  rg -n "DemoAuthenticationRemoteDataSource|Use demo credentials|verify-otp|VerifyOtp|ResendOtp|OtpVerification|forgot password|reset password|app_links|uni_links|phone" lib test docs/product
  ```

  The execution controller must replace `BASE_SHA_FROM_EXECUTION_CONTEXT` with the recorded concrete SHA before dispatching Task 16.

- [ ] Confirm remaining matches are test/development fixture references, documentation of unsupported behavior, or verified non-production references.

- [ ] Perform whole-branch review using `superpowers:requesting-code-review`.

- [ ] If final verification discovers a scoped defect, stop normal completion. Invoke `superpowers:systematic-debugging`, identify the root cause and exact affected files, return to the owning task or define a concrete corrective step using exact file paths and impacted tests, rerun the failed verification plus impacted focused tests, then create a concrete commit using actual file paths.

- [ ] If final verification finds no defect, Task 16 creates no commit.

- [ ] After verification evidence and whole-branch review have no unresolved defects, transition to `superpowers:finishing-a-development-branch`.

- [ ] Present the human with these choices and stop:

  1. Merge back to base locally
  2. Push and create Pull Request
  3. Keep branch as-is

- [ ] Do not merge, push, create a PR, delete branches, or remove worktrees until the human chooses.

## Intended Behavioral RED Summary

- Task 1: auth API requests use wrong paths, request metadata, absent-phone JSON, or envelope validation.
- Task 2: Login rejects non-empty existing credentials under creation policy, or Register password creation validation still accepts/rejects values outside the backend creation regex.
- Task 3: token storage/memory can diverge during write/clear/refresh races.
- Task 4: safe logging exposes nested auth secret values.
- Task 5: data/repository mapping still uses demo/OTP/session DTO assumptions or refresh persists outside coordinator.
- Task 6: refresh retry behavior persists outside coordinator or violates retry/skip classifications.
- Task 7: runtime graph uses demo auth or lacks qualified public/authenticated API ownership.
- Task 8: restore does not use stored token plus `/me` with stale completion protection.
- Task 9: logout does not implement remote best-effort plus mandatory local revocation and exact SessionBloc unauthenticated transition.
- Task 10: Login still exposes demo UI or lacks real auth/session proof.
- Task 11: Register success is OTP-oriented or production OTP remains reachable.
- Task 12: Change Password skeleton lacks final validation, Settings feedback, submit, or loading behavior.
- Task 13: backend failure mapping or localized presentation does not match approved boundaries.
- Task 14: product docs contain stale demo/OTP auth runtime wording.
- Task 15: rendered state coverage exposes layout/framework errors or missing state coverage.
- Task 16: final verification, generated freshness, branch review, or finishing handoff evidence is incomplete.

## Plan Self-Review Checklist

- Every Task 1-16 has an `**Interfaces:**` block.
- Every intended RED is behavioral; scaffold-only or analyzer-only breakage is not accepted as RED evidence.
- Task 1 does not implement final endpoint paths, final request extras, phone omission, or final envelope validation before behavioral RED.
- Task 2 keeps existing Register/OTP callers compile-safe through TRANSITIONAL ONLY repository/use-case members.
- Task 11 is the single owner of final OTP repository/use-case/router/dependency removal.
- Task 5 keeps demo compatibility transitional until bootstrap migrates.
- Task 7 produces `BackendDioQualifiers`; it does not consume them from Task 1.
- Task 7 GREEN does not depend on OTP retirement.
- `TokenRefreshCoordinator.refreshOnce() -> Future<TokenPair>`, not nullable.
- Every task commit leaves the project dependency graph compile-safe.
- Public/authenticated Dio and public/authenticated `AuthenticationApi` ownership is exact.
- Retrofit request-extra ownership belongs to Task 1.
- Refresh coordinator depends only on `RefreshTokenOperation`.
- `BackendRefreshTokenOperation` depends on `PublicAuthenticationApi` and never writes tokens.
- `AuthenticationRepository` has no refresh-infrastructure method.
- Phone is always omitted when absent in this increment.
- Task 5 does not own final restore/logout semantics.
- Task 8 owns final `/me` restore semantics.
- Task 9 owns final logout/SessionBloc semantics.
- TokenManager uses a local serialized mutation gate across restore/write/refresh-write/clear.
- `.vscode/` is explicitly preserved as pre-existing untracked workspace state.
- Task 16 consumes a concrete base SHA from execution context, not an inherited shell variable.
- Task 16 hands off to `superpowers:finishing-a-development-branch` and does not auto-integrate.
