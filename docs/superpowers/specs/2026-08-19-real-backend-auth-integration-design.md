# Real Backend Auth Integration Design

Date: 2026-08-19

## Context / Problem

Nexlingo's authenticated shell, session state, token storage foundation, and
auth presentation flows already exist, but runtime authentication has been
based on a deterministic demo implementation. The next product increment moves
production runtime authentication onto the verified backend auth contract while
keeping the UI truthful, preserving the existing router/session architecture,
and avoiding unsupported account-management work.

The approved design integrates only the backend auth capabilities that are
currently documented and usable:

- Login.
- Register.
- Refresh token.
- Logout.
- `GET /me`.
- Change Password.
- Secure token persistence and restoration.
- Auth header injection.
- 401 refresh handling.
- Session-expiration handling.

Forgot password, reset password, reset email delivery, reset deep links, OTP,
email verification, social auth, and backend contract changes are explicitly
deferred.

## Goals

- Replace production runtime demo auth with real backend auth calls.
- Preserve the existing authenticated shell and router/session redirect model.
- Remove production-visible demo credential guidance from Login.
- Preserve Login through `LoginBloc -> LoginUseCase -> AuthenticationRepository`.
- Register through the backend, show localized success feedback, and return to
  Login without OTP or automatic authentication.
- Restore authenticated sessions at startup from secure tokens plus `GET /me`.
- Add refresh-token support with single-flight coordination and stale-session
  protection.
- Add authenticated Change Password from the smallest existing Settings
  surface.
- Ensure logout always revokes local authenticated state even when remote
  logout fails.
- Harden auth logging so credentials and tokens are never exposed.
- Keep all new user-facing copy localized.
- Update focused product source-of-truth docs for the verified auth behavior.
- Test with fake/mock network infrastructure rather than live production
  mutations.

## Non-Goals

- Do not implement forgot-password.
- Do not implement reset-password.
- Do not implement reset email delivery.
- Do not implement reset deep links.
- Do not add Android App Links, iOS Universal Links, custom reset URI schemes,
  or the `app_links` package.
- Do not implement OTP verification, OTP resend, or email verification.
- Do not keep OTP as a production auth route.
- Do not add social login.
- Do not add profile editing or a broad account-management redesign.
- Do not change backend contracts.
- Do not run live production mutation tests without explicit human approval.
- Do not add a phone field to Register in this increment.
- Do not serialize a terms checkbox to the backend.
- Do not tighten Login credential validation to the new-password creation
  policy.
- Do not auto-authenticate after Register unless a future backend contract
  returns an authenticated token/session response.
- Do not force logout after successful Change Password.
- Do not replay unsafe password-changing requests after refresh unless future
  backend idempotency support is verified.

## Recommended Approach

Use **Real Backend Auth Integration With Public/Authenticated Dio Split**.

Introduce a real backend auth data-source layer under the existing repository
and use-case boundaries. Build two Dio clients from the same network factory:
a public backend client for public auth calls and an authenticated backend
client for protected calls. Keep `TokenManager` as the single owner of active
and persisted token state. Add a refresh coordinator that fetches rotated
tokens through the public client and commits them exactly once through
`TokenManager`.

This approach keeps auth behavior aligned with the verified backend contract
without creating a second repository architecture, widening UI scope, or
inventing unsupported backend behavior.

## Verified Backend Contract

OpenAPI source:

https://english-app-backend-production.onrender.com/v3/api-docs

Verified metadata:

- `openapi`: `3.1.0`
- API title: `English App API`
- API version: `v1`
- Global security declares `bearerAuth` as HTTP bearer JWT.
- Auth operations do not declare operation-level security overrides.
- Only `200` responses are documented in OpenAPI; error response schemas and
  status-specific bodies are not documented.
- No `verify-otp` or `resend-otp` auth endpoints are documented.

The global bearer security on auth endpoints is an OpenAPI ambiguity. The
approved client interpretation is explicit:

- Public auth calls skip normal auth headers and skip recursive refresh:
  `login`, `register`, and `refresh-token`.
- Authenticated calls use normal auth headers: `/me` and `change-password`.
- Logout uses `AuthenticatedBackendDio`, attaches the current access token when
  available, sends the verified `refreshToken` query parameter, skips token
  refresh handling, never auto-refreshes merely to make remote logout succeed,
  never retries the logout `POST`, and always performs local token/session
  revocation regardless of the remote logout outcome.

Current-cycle endpoints:

| Endpoint | Request | Success Envelope |
| --- | --- | --- |
| `POST /api/v1/auth/login` | JSON `LoginRequest` | `ApiResponseAuthResponse` |
| `POST /api/v1/auth/register` | JSON `RegisterRequest` | `ApiResponseUserResponse` |
| `POST /api/v1/auth/refresh-token` | query `refreshToken` | `ApiResponseAuthResponse` |
| `POST /api/v1/auth/logout` | query `refreshToken` | `ApiResponseVoid` |
| `POST /api/v1/auth/change-password` | JSON `ChangePasswordRequest` | `ApiResponseVoid` |
| `GET /api/v1/auth/me` | no body | `ApiResponseUserResponse` |

Deferred endpoints are known but out of scope for this increment:

- `POST /api/v1/auth/forgot-password`
- `POST /api/v1/auth/reset-password`

### Request Schemas

`LoginRequest`:

- required `email`: string
- required `password`: string

`RegisterRequest`:

- required `email`: string, max length 100, pattern
  `^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$`
- required `fullName`: string, min length 2, max length 100
- required `password`: string, pattern
  `^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!])(?=\S+$).{8,72}$`
- optional `phone`: string, pattern `^(0|\+84)[3|5|7|8|9][0-9]{8}$`

`ChangePasswordRequest`:

- required `oldPassword`: string
- required `newPassword`: string, same pattern as Register password
- required `confirmPassword`: string

This increment has no Register phone field. When the app has no phone value,
omit `phone` from Register JSON. Do not send an empty string or synthetic
`null`.

### Response Schemas

`AuthResponse` includes:

- `accessToken`: string
- `refreshToken`: string
- `tokenType`: string
- `expiresIn`: integer int64
- `userId`: integer int64
- `email`: string
- `fullName`: string
- `role`: string
- `provider`: string
- `avatarUrl`: string

`UserResponse` includes:

- `id`: integer int64
- `email`: string
- `phone`: string
- `fullName`: string
- `role`: string
- `avatarUrl`: string
- `provider`: string
- `locale`: string
- `isActive`: boolean
- `createdAt`: date-time string
- `updatedAt`: date-time string

The `ApiResponse*` envelopes include:

- `success`: boolean
- `message`: string
- `data`: typed payload or object
- `timestamp`: date-time string

HTTP 2xx alone is not success. If `success == false`, map the response to
`AppFailure`. If `success == true` but required domain/authentication data is
missing, map it to a parsing/contract failure. Do not manufacture partial
`AuthSession` objects.

## API / DTO / Domain Boundaries

Use this layering:

```text
AuthenticationApi
-> ApiAuthenticationRemoteDataSource
-> AuthenticationRepositoryImpl
-> use cases
-> BLoC/UI
```

Production `AuthenticationRemoteDataSource` represents the current real backend
auth contract. Do not retain OTP methods in the production interface merely for
legacy demo compatibility.

The demo authentication data source may remain only as an isolated test or
explicit development fixture. Production runtime Login must not depend on demo
constants, demo credentials, or a visible demo credential UI.

DTOs must follow actual OpenAPI field names, required metadata, nullable
metadata, and response envelope shapes. Separately identify:

- OpenAPI optional fields.
- Domain-required fields.
- Presentation-optional profile fields.

Login and refresh success must fail parsing/contract mapping when a successful
envelope lacks domain-critical token/user fields. `/me` must map user data only
and must not invent tokens.

Register repository semantics should be:

```text
Future<Result<void>> register(...)
```

The data layer parses and validates `ApiResponse<UserResponse>`, but user data
is not surfaced to Register presentation unless a later product need appears.

## Login

Production Login flow:

```text
LoginPage
-> LoginBloc
-> LoginUseCase
-> AuthenticationRepository
-> real backend Login
-> TokenManager
-> Login success
-> SessionBloc
-> existing router/session redirect
-> Home
```

`LoginPage` must not directly navigate to Home after successful authentication.
Login success establishes authenticated `SessionBloc` state; the existing
router/session redirect moves the user into the authenticated Home shell.

Remove from the production Login surface:

- Visible demo credential hint/card.
- `Use demo credentials` action.
- Login UI dependency on demo constants.
- Temporary hard-coded local session bypass.

Login credential validation remains distinct from new-password creation policy.
Login should prevent empty or obviously malformed credential submission using
existing Login validation rules, but it must not reject existing backend
credentials merely because a stricter account-creation password policy exists.

## Register

Authoritative Register flow:

```text
Register
-> local validation
-> POST /api/v1/auth/register
-> parse valid ApiResponse<UserResponse>
-> AuthenticationRepository returns Result<void>
-> localized registration-success feedback
-> replace/go to Login
```

Register success must not auto-authenticate and must not dispatch authenticated
session state. The navigation primitive should produce a clean auth stack so
Back does not return to a completed registration form.

Register has no production OTP transition in this increment. Register success
never navigates to `/verify-otp`.

Do not add a phone field. The backend field is optional, and absent phone must
be omitted from Register JSON.

If the existing Register screen has a terms/acceptance checkbox, preserve it as
local product validation only. Do not serialize terms/acceptance to the backend
unless a future verified backend contract defines such a field.

Register local validation failures must not call the repository. Backend
registration failures remain on Register and render through the existing
`AppFailure` / presentation architecture. Do not invent duplicate-email or
field-specific backend messages unless the backend contract later proves them.

## OTP Production Retirement

OTP must not exist in the production runtime auth path.

Remove runtime dependency on:

- `verifyOtp`.
- `resendOtp`.
- `VerifyOtpUseCase`.
- `ResendOtpUseCase`.
- Register-to-OTP navigation.
- Active production `/verify-otp` route reachability.
- OTP requirements in `AppDependencies`.
- OTP bootstrap runtime wiring.
- OTP methods in the real `AuthenticationRepository` /
  `AuthenticationRemoteDataSource` contract.

Existing OTP source files may remain only if reference analysis shows they are
fully isolated as test/demo/historical code and retaining them does not force
production interfaces to carry OTP concepts. Preferred implementation rule:
remove runtime/router/dependency references now; delete source files only when
reference analysis shows they are fully dead and scoped deletion reduces
complexity.

Do not maintain an unreachable production route merely to avoid deleting old
code.

## Password Policy

Explicitly separate Login credential validation from new-password creation
policy.

Login credential validation:

- Applies to existing credentials.
- Blocks empty email/password and malformed email through existing Login
  validation.
- Does not apply Register/Change Password creation complexity to existing
  Login passwords.

New-password creation policy:

- Applies to Register password.
- Applies to Change Password `newPassword`.
- Must match the verified backend policy:
  `^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!])(?=\S+$).{8,72}$`

Change Password field rules:

- `oldPassword`: required only.
- `newPassword`: required and backend-compatible creation policy.
- `confirmPassword`: required and exact match with `newPassword`.

Do not apply new-password complexity rules to `oldPassword`. Do not silently
tighten Login validation.

## Token Ownership

`TokenManager` is the single owner of active and persisted `TokenPair` state.

No component may introduce:

- a second token cache;
- feature-local token storage;
- direct secure-storage access from UI/BLoC.

Login persistence:

```text
login response
-> validated AuthSession/TokenPair
-> TokenManager.writeTokenPair
-> Login success
```

Token storage writes must preserve this invariant for successful writes:

```text
in-memory token state == durable secure-storage token state
```

A normal non-refresh token write must follow this observable behavior:

```text
secure storage write succeeds
-> commit TokenPair to active in-memory state
-> report success
```

If secure storage write fails:

```text
do not commit the new TokenPair to active memory
-> propagate/map the storage failure
```

Refresh writes are revision-guarded. The implementation must preserve
stale-session protection across asynchronous durable writes by re-checking or
guarding the session revision so a logout/session change during storage I/O
cannot commit stale refreshed credentials afterward. Write and clear operations
must be synchronized or guarded so neither stale memory tokens nor stale durable
refresh tokens can resurrect a cleared session.

For `clear()`, distinguish immediate in-memory revocation from durable storage
deletion. Local durable-storage clear failure is a security/local-storage
failure, not the same as remote logout failure.

Preserve session revision or equivalent stale-session protection around token
write, refresh, restore, and clear operations.

## Refresh Ownership

Critical rule: refresh HTTP fetch/mapping does not persist tokens.

Required flow:

```text
refresh HTTP operation
-> validate response
-> return TokenPair without persisting
-> TokenRefreshCoordinator.refreshOnce()
-> TokenManager.writeTokenPairFromRefresh(
     tokenPair,
     expectedRevision: capturedRevision
   )
```

`TokenRefreshCoordinator` is the only refresh-result commit point. Do not
persist in the repository refresh operation and then persist again in the
coordinator.

The operation used by `TokenRefreshCoordinator` to call the backend refresh
endpoint returns a validated `TokenPair` and does not persist it. Conceptually:

```text
Future<TokenPair> fetchRefreshedTokenPair(String refreshToken)
```

or an equivalent `Result`-based boundary. The exact method name is an
implementation-plan decision, but the semantics are not optional:

```text
refresh backend operation
-> map/validate TokenPair
-> return it
-> no TokenManager.write* call
```

Refresh must preserve:

- single-flight behavior for concurrent 401s;
- stale-session revision checks;
- refresh-token rotation;
- one retry maximum for the original protected request;
- recursion prevention for refresh requests.

When refresh succeeds, always store both returned tokens after the coordinator
commit. Do not keep the previous refresh token after a rotated response.

## Session Restore

Authoritative startup restore flow:

```text
SessionRestorationRequested
-> TokenManager.restore()
-> no TokenPair: unauthenticated
-> GET /me using authenticated Dio
-> AuthInterceptor attaches current access token
-> TokenRefreshInterceptor may refresh and retry /me
-> /me success
-> read TokenManager.currentTokenPair after /me
-> require current token pair
-> verify restore still belongs to same session revision
-> AuthSession(current user, current token pair)
-> SessionBloc authenticated
```

The `AuthSession` created after `/me` must use the current token pair after the
request completes, not the stale pair captured before the request.

Example race to handle:

```text
token pair A
-> /me
-> 401
-> refresh succeeds with token pair B
-> retry /me succeeds
-> AuthSession must use B
```

Also prevent stale restore completion:

```text
restore /me in flight
-> logout/clear/session revision changes
-> old /me returns late
-> stale result must not reauthenticate
```

If the current token pair disappeared because of logout/session clear, treat
restore as stale/unauthenticated. Do not manufacture tokens from `/me`.

## Two-Dio Network Topology

Approved topology:

```text
                    NetworkConfig
                         |
               +---------+---------+
               |                   |
       PublicBackendDio     AuthenticatedBackendDio
               |                   |
          RequestId             RequestId
          SafeLogging           SafeLogging
                                    |
                              AuthInterceptor
                                    |
                         TokenRefreshInterceptor
                                    |
                         TokenRefreshCoordinator
                                    |
                            refresh operation
                                    |
                             PublicBackendDio
```

`PublicBackendDio` is used for:

- Login.
- Register.
- Refresh token.

`AuthenticatedBackendDio` is used for:

- `/me`.
- Change Password.
- Logout, using the verified `refreshToken` query parameter with auth attached
  when available, token refresh skipped, and no retry.
- Normal protected app APIs.

Both Dio instances share:

- `DioFactory`.
- `NetworkConfig`.
- Base URL strategy.
- Request ID policy.
- Safe logging policy.

Use explicit DI qualifiers or names so auth APIs cannot accidentally receive
the wrong Dio instance. Do not create two unrelated networking systems.

Do not hardcode the Render URL. Use the existing `BuildConfig` /
`NetworkConfig` base URL strategy, including the existing `API_BASE_URL` /
`BACKEND_BASE_URL` configuration path.

## DI Cycle Prevention

The authenticated Dio must be constructed without a generated-DI cycle.

`TokenRefreshInterceptor` needs the authenticated Dio to retry the original
request. `TokenRefreshCoordinator` refreshes tokens through the public Dio.

Use staged/configuration construction conceptually like:

```text
authenticatedDio = DioFactory.create(config)
refreshCoordinator = TokenRefreshCoordinator(
  tokenManager: tokenManager,
  refresh: refreshUsingPublicClient,
)
authInterceptor = AuthInterceptor(tokenManager)
tokenRefreshInterceptor = TokenRefreshInterceptor(
  dio: authenticatedDio,
  tokenManager: tokenManager,
  refreshCoordinator: refreshCoordinator,
)
authenticatedDio.interceptors.addAll([
  requestId,
  safeLogging,
  authInterceptor,
  tokenRefreshInterceptor,
])
```

The implementation plan must avoid an unresolved constructor cycle such as:

```text
AuthenticatedDio
-> TokenRefreshInterceptor
-> AuthenticatedDio constructor dependency
```

## Request Metadata And Retry Safety

Preserve existing request metadata as defense in depth:

- `skipAuthentication`
- `skipTokenRefresh`
- `hasBeenRetried`
- `allowTokenRefreshRetry`

Do not rely only on path-name checks in interceptors.

Public auth calls must skip normal auth headers and recursive refresh handling.
Refresh requests must not trigger refresh if they fail.

Logout uses `AuthenticatedBackendDio` but must be marked to skip token-refresh
handling. It must not auto-refresh the access token, must not recursively
refresh, and must not retry the logout `POST`. Logout remains best-effort
remotely and mandatory locally.

Automatic retry rules:

- Idempotent methods may use the existing approved retry behavior.
- Unsafe `POST` requests require explicit opt-in plus verified idempotency key
  support.
- Change Password is an unsafe `POST` and must not be marked for automatic
  retry after 401 in this increment.

Protected original requests retry at most once after successful refresh.

## Logout

Normal logout flow:

```text
capture current refresh token
-> POST /api/v1/auth/logout?refreshToken=...
   through AuthenticatedBackendDio
-> attach current access token when available
-> mark request to skip token-refresh handling
-> do not auto-refresh
-> do not retry the logout POST
-> regardless of remote result, local TokenManager revokes/clears
-> SessionBloc unauthenticated
-> Login
```

Logout deliberately uses `AuthenticatedBackendDio` to respect the OpenAPI
global bearer-security ambiguity, but it does not use automatic token refresh
merely to make remote logout succeed.

Remote failures must not keep the protected local session active:

- timeout;
- offline;
- invalid token;
- HTTP 401;
- other 4xx;
- 5xx.

TokenManager local logout/revocation begins by:

- incrementing or changing the session revision;
- clearing active in-memory `TokenPair` immediately.

Then it attempts durable secure-storage deletion.

If durable deletion succeeds, logout completes normally.

If durable deletion fails:

- in-memory session remains revoked;
- stale refresh/restore cannot re-establish that session;
- protected UI must still become unauthenticated;
- `SessionBloc` must not remain authenticated merely because durable cleanup
  threw;
- surface/map serious local persistence failure through the narrow existing
  architecture;
- record or expose the durable local-storage failure separately for diagnostics
  or existing error handling;
- do not claim durable credentials were successfully deleted.

Remote logout failure and durable local-clear failure have different diagnostic
semantics, but neither may leave the current process exposing the authenticated
shell. The implementation must not preserve a pattern where `await logout`
throws before `SessionBloc` can emit unauthenticated.

## Change Password

Entry point:

- Add one small localized Change Password/account-security action to the
  existing `SettingsPage`.
- Do not build a broad account-management feature.
- Do not assume a Profile entry point for this increment.

Flow:

```text
Settings
-> Change Password
-> validate old/new/confirm
-> ChangePasswordUseCase
-> POST /api/v1/auth/change-password
-> success
-> pop true
-> Settings displays localized success feedback
```

Conceptually, Settings can await a typed/simple success result:

```text
final changed = await context.push<bool>(changePasswordRoute);
if (changed == true) show localized success feedback;
```

Avoid showing success feedback on a route immediately before disposing it.

On success:

- clear/discard password controller contents;
- return to Settings;
- preserve current `SessionBloc`;
- preserve current `TokenPair`;
- do not force logout.

Do not pass password values through navigation params, route state, logs, or
SnackBars.

401 on Change Password:

- map through the approved error mapping;
- do not automatically replay the unsafe `POST`;
- do not assume the old password is incorrect;
- do not force logout solely from an undocumented raw 401 response.

Actual unusable session state is handled by refresh/session-expiration
architecture, not by guessing from one Change Password response.

## Error Mapping

Keep the current `AppErrorCode` taxonomy.

Approved mapping:

| Condition | AppErrorCode |
| --- | --- |
| HTTP 400 | `validation` |
| HTTP 401 | `unauthorized` |
| HTTP 403 | `unauthorized` |
| HTTP 409 | `validation` |
| HTTP 422 | `validation` |
| HTTP 429 | `server` |
| HTTP 5xx | `server` |
| timeout | `timeout` |
| network unavailable | `networkUnavailable` |
| malformed/invalid contract | `parsing` |
| other unsupported condition | `unknown` |

Do not add theoretical enum values such as conflict, rate limit, or forbidden
unless a later product need requires them.

HTTP 200 with `success == false` maps to `AppFailure`. HTTP 200 with
`success == true` but missing required domain/auth data maps to
parsing/contract failure.

Raw backend messages are not automatically user-facing. Flutter owns safe
localized copy:

- Login uses generic failure copy.
- Register uses safe localized validation/register failure copy.
- Change Password uses safe generic failure copy.
- Network and timeout failures use existing/general localized copy.

Do not expose stack traces, raw exception details, backend internals, tokens, or
passwords in UI.

## Session Expiration

Refresh failure or an unusable authenticated session should notify the existing
session-expiration path, such as `SessionExpirationNotifier` leading to
`SessionExpiredDetected`, rather than each feature making its own logout
decision.

Do not interpret every raw HTTP 401 as definitive session expiration. A verified
refresh failure or missing/unusable session state is what transitions the app
out of authenticated state.

Stale session races must be guarded so that refresh, restore, or late protected
responses cannot reauthenticate after logout/session clear.

## Safe Logging And Security

Preserve full URI query stripping. Do not re-enable query values in logs.

Add recursive, case-insensitive redaction for structured data. Redact at
minimum:

- `authorization`
- `accessToken`
- `refreshToken`
- `password`
- `oldPassword`
- `newPassword`
- `confirmPassword`
- `token`

Cover:

- request body;
- response body;
- error response body;
- headers;
- `FormData`;
- query values;
- exception/log metadata.

Do not log complete URLs that contain secret query parameters. Auth values must
not appear in app logs, BLoC logs, navigation state, SnackBars, exception
display copy, or test diagnostics intended for normal output.

Because refresh and logout pass `refreshToken` as a query parameter, those
requests need especially careful logging tests.

## Localization And UX

All new or changed user-facing auth copy must use the existing localization
system and generated localizations.

Login:

- Remove production demo credential hint/action copy.
- Keep generic auth failure wording.
- Preserve truthful validation/loading/failure boundaries.

Register:

- Show localized success feedback after backend registration succeeds.
- Return to Login with a clean auth stack.
- Preserve local validation and existing terms checkbox behavior.
- Do not introduce phone copy.
- Do not navigate to OTP.

Change Password:

- Add localized Settings entry.
- Add localized form labels, validation messages, loading state, success
  feedback, and safe generic failure copy.
- Keep old/new/confirm password validation boundaries distinct.
- Preserve responsive, large-text, keyboard, and accessibility-safe layout.

Accessibility:

- Dynamic errors must be visually and semantically discoverable.
- Form controls need clear labels and appropriate input actions.
- Password values must not be exposed through semantics, logs, route values, or
  feedback copy.
- Removing unsupported routes/actions must remove them from the accessibility
  tree as well as the visual UI.

## Product Source-Of-Truth Updates

Update only the focused source-of-truth docs whose current statements become
stale:

- `docs/product/PRODUCT.md`
- `docs/product/USER_FLOWS.md`

Document clearly:

- demo auth is no longer production runtime authentication;
- production runtime uses real backend auth for Login, Register, Refresh,
  Logout, `/me`, and Change Password;
- Register succeeds without OTP and returns to Login;
- OTP/email verification is not the current production auth contract;
- session restore uses secure token state plus `/me`;
- refresh/session expiration behavior;
- remote logout is best-effort while local revocation is mandatory;
- Change Password is available from Settings;
- password recovery, reset password, reset deep links, and app links are
  deferred.

Do not rewrite unrelated product history, pronunciation docs, Learning docs,
Profile docs, or broad Settings documentation.

## Testing Strategy

Use TDD with fake/mock HTTP infrastructure. CI must not depend on the live
Render production backend or live mutation calls.

### API And DTO Tests

Cover:

- exact auth API paths;
- request method, body, and query shapes;
- public call metadata for Login, Register, and Refresh;
- authenticated call metadata for `/me` and Change Password;
- logout request shape and mandatory local cleanup behavior;
- `ApiResponse` envelope application failure;
- malformed success contract;
- missing required token/user data;
- Register phone omitted when absent;
- no terms field serialized to backend.

### Repository And Data Source Tests

Cover:

- Login real backend mapping writes one token pair on success.
- Login failure maps through `AppFailure`.
- Register returns `Result<void>` on valid `ApiResponse<UserResponse>`.
- Register invalid local input does not call repository.
- Refresh fetch returns `TokenPair` without persisting.
- `/me` maps user response without manufacturing tokens.
- Change Password success maps `ApiResponseVoid`.
- HTTP 200 envelope failure maps failure.
- HTTP 200 missing auth data maps parsing.
- Approved HTTP/network/timeout error taxonomy.

### Token And Refresh Tests

Cover:

- token write consistency between memory and secure storage;
- secure-storage write failure cannot leave silently active memory token;
- normal token write commits memory only after durable storage succeeds;
- refresh write re-checks or guards session revision across storage I/O;
- logout/session clear during token write cannot leave stale memory or durable
  refresh tokens that resurrect the session;
- refresh HTTP operation does not persist tokens;
- coordinator persists refresh result exactly once;
- concurrent 401s share one refresh;
- rotated refresh token replaces previous token;
- stale refresh after logout cannot restore tokens;
- `/me` after successful refresh creates session using current token pair;
- stale `/me` completion after session clear cannot reauthenticate;
- refresh request never recursively refreshes;
- protected request retries at most once;
- unsafe POST retry requires opt-in plus idempotency key;
- Change Password is not auto-replayed.

### Network And Logging Tests

Cover:

- `PublicBackendDio` has request ID and safe logging but no auth or refresh
  interceptors.
- `AuthenticatedBackendDio` has request ID, safe logging, auth interceptor, and
  token refresh interceptor exactly once.
- Logout uses `AuthenticatedBackendDio`, sends the verified refresh-token query,
  attaches auth when available, skips refresh handling, and is not retried.
- request metadata is honored.
- auth header is attached only to authenticated calls.
- refresh failures notify session expiration through the approved path.
- sensitive values are absent from request, response, error, header, query, and
  `FormData` logs.

### UI, BLoC, Router, And Session Tests

Cover:

- Login contains no demo credential hint/action.
- Valid Login flows through `LoginBloc -> LoginUseCase -> repository`.
- Login success updates `SessionBloc`; router/session redirect reaches Home.
- Login does not navigate directly to Home.
- Register local invalid input does not call registration.
- Register success shows localized feedback and ends at Login.
- Register success does not authenticate `SessionBloc`.
- Register success never navigates to OTP.
- `/verify-otp` is not reachable as a production auth route.
- Production dependencies/bootstrap do not require `VerifyOtpUseCase` or
  `ResendOtpUseCase`.
- Existing Register/router tests are rewritten to the real Register contract.
- Settings has exactly one Change Password entry.
- Unauthenticated navigation to Change Password redirects to Login.
- Change Password `oldPassword` empty blocks repository call.
- `oldPassword` is not rejected by new-password complexity.
- `newPassword` follows backend-compatible creation policy.
- `confirmPassword` must match exactly.
- Register and Change Password share new-password policy if contracts match.
- Login is not tightened by new-password policy.
- Change Password duplicate submit is blocked while loading.
- Change Password success calls repository once, preserves session, returns to
  Settings, and Settings displays success.
- Change Password failure remains on page.
- Password values never appear in navigation/logging/user-visible failure copy.
- 401 on Change Password does not claim old password is wrong and does not
  auto-replay the unsafe POST.
- remote logout failure still makes the current process unauthenticated.
- durable secure-storage clear failure still makes the current process
  unauthenticated.
- durable clear failure removes the active in-memory token, changes session
  revision, prevents late refresh/restore resurrection, and remains separately
  observable or recorded.
- Responsive and large-text Login/Register/Change Password states have no
  Flutter layout errors.

## Rendered-State Review

Where practical, review representative rendered widget states:

- Login after demo UI removal.
- Login validation, loading, generic auth failure, and success handoff.
- Register normal, validation failure, backend failure, loading, and success
  feedback to Login.
- Settings with Change Password entry.
- Change Password normal, validation errors, loading, generic failure, and
  success-return state.
- Narrow phone width around `320x568`.
- Large text around `TextScaler 1.6`.
- Tablet width around `1024x768`.

If no live emulator/device target is available, record that limitation and cite
the strongest widget-rendered evidence. Do not claim live visual correctness
without live rendered evidence.

## Expected File Impact

This list is expected, not prescriptive. The implementation plan must inspect
actual references before naming exact edits or deleting source files.

Likely areas:

- `lib/bootstrap.dart`
- `lib/app/app_dependencies.dart`
- `lib/app/router/app_router.dart`
- DI/network modules and generated DI files
- `lib/core/auth/token_manager.dart`
- network interceptors and safe logging
- authentication API, DTOs, remote data source, repository, use cases
- Login/Register BLoCs and pages
- Settings and Change Password presentation
- localization ARB and generated localization files
- focused auth/network/session/router/widget tests
- `docs/product/PRODUCT.md`
- `docs/product/USER_FLOWS.md`

Generated outputs such as Retrofit files, Injectable files, and Flutter
localization files must be regenerated with the repository's normal generators.
Do not hand-edit generated output as the source of truth.

Before deleting OTP source files, inspect references. Delete only fully dead,
scoped source files when deletion reduces complexity and does not disturb test
or historical fixtures that are intentionally retained.

## Risks / Constraints

- OpenAPI declares global bearer security but auth endpoints lack
  operation-level security overrides, so client request metadata must make
  public/authenticated behavior explicit.
- Refresh and logout use `refreshToken` as a query parameter, increasing the
  importance of query stripping and redaction.
- Token write/clear failures can create security-sensitive memory/storage
  inconsistencies if not handled deliberately.
- Refresh, restore, logout, and session expiration have race conditions that
  need revision guards.
- Change Password is an unsafe `POST`; automatic retry after refresh could
  replay a mutation without verified idempotency support.
- Register currently has legacy OTP expectations in runtime/tests/docs that
  must be retired without broad auth redesign.
- Backend error schemas are undocumented, so user-facing error copy must stay
  safe and generic unless stronger evidence appears later.
- Live production mutation tests are not allowed without explicit approval.

## Acceptance Criteria

- Runtime auth uses the real backend data source for current-cycle auth calls.
- Production Login no longer exposes demo credentials or bypasses real auth.
- Login succeeds through repository/use case/session/token flow and router
  redirect, not direct page navigation.
- Register calls backend, returns `Result<void>`, shows localized success, and
  replaces/goes to Login without authentication or OTP.
- OTP is removed from production router/runtime/dependency/auth contracts.
- Register does not add phone UI and omits `phone` when absent.
- Terms acceptance, if present, remains local validation only.
- `/me` session restore uses current token pair after any refresh.
- Stale restore/refresh results cannot reauthenticate after logout/session
  clear.
- Refresh fetch does not persist tokens; coordinator persists refresh results
  exactly once with stale-revision protection.
- TokenManager write/clear behavior preserves the approved security invariants.
- Public and authenticated Dio clients are wired with explicit qualifiers and
  no construction cycle.
- Public auth calls skip auth headers and recursive refresh.
- Protected calls attach auth headers and use refresh handling where allowed.
- Logout uses `AuthenticatedBackendDio`, skips refresh handling, is not retried,
  and always revokes local authenticated state in the current process.
- Durable secure-storage clear failure cannot keep `SessionBloc` authenticated
  or leave protected UI exposed.
- Change Password is available from Settings, uses real backend auth, returns
  success to Settings, preserves session, and is not auto-replayed after 401.
- Logout always revokes local authenticated state even if remote logout fails.
- Safe logging redacts all approved sensitive keys and query values.
- Error mapping follows the approved existing `AppErrorCode` taxonomy.
- Product docs are narrowly updated for real backend auth behavior and deferred
  reset/OTP scope.
- Automated tests cover the approved matrix using fake/mock network
  infrastructure.

## Final Verification Requirements

Before implementation completion, run the repository's normal verification for
the changed scope, including:

- code generation for Retrofit/Injectable/localization when affected;
- generated-file freshness checks where applicable;
- formatter;
- `fvm flutter analyze`;
- focused auth/network/session/router/widget tests;
- full `fvm flutter test`;
- `git diff --check`;
- rendered-state review for applicable UI states;
- Android build where practical and required by the implementation plan;
- `git status --short`.

The generation command must leave generated files current. The final working
tree must be clean except for any explicitly identified pre-existing local
files that are outside the committed implementation scope.
