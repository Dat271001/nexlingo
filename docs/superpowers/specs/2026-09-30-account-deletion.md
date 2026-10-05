# Account Deletion

## Contract Update (2026-10-04)

The user's latest Swagger screenshot supersedes the original DELETE contract
below. Use authenticated POST `/api/v1/users/me/deletion-request` with JSON
`{"confirmation":"DELETE","refreshToken":"<current refresh token>"}` and no
query parameters. Reuse the existing envelope success check; returned request
metadata (requestId/status/timestamps) is not needed by an existing screen.

Preserve the confirmed Profile -> request -> accepted -> local sign-out -> Login
journey, duplicate/stale-session guards, explicit retry and banner errors. A
`PENDING` response acknowledges the request, not completed account erasure.
Update EN/VI confirmation/error copy accordingly. Do not invent deletion timing,
polling, cancellation, or a new screen. No real account deletion is tested.

Plan: update API/body and generated client; update copy/generated localization;
verify contract, failure/no replay, session guards and diff. This is the explicit
user-approved contract migration, not a new destructive capability.

Verified: API client/localizations regenerated, formatter and scoped analyzer
passed; 43 account-deletion/session tests and 3 Profile deletion tests passed.
The contract test checks POST, exact path/body, empty query, bearer auth, PENDING
acceptance, token redaction and no replay. Inspected the 320px / 1.6 confirmation
capture under `artifacts/ui-review/account-deletion-request-2026-10-04/`.
`git diff --check` passed. No real API request, app build, commit or push.

## Original Contract

Approved capability: the user explicitly requested a Delete account action below
Logout and supplied DELETE /api/v1/users/me, authenticated, with refreshToken in
the query and a 200 success envelope. No applicable specialist skill is installed.

## Journey And State Contract

Profile -> Delete account -> shared destructive confirmation -> explicit confirm
-> SessionBloc/use case/repository/data source/API. Cancel, Back or dismissal
never sends a request. No new route. Success clears the account session/cache and
setup hint, then the existing auth router opens Login. Do not call remote logout
after deletion. Local intro/theme/language preferences remain unchanged.

Use a low-emphasis red icon/text button below Logout, a button-local spinner and
disabled logout/delete while submitting. Failure retains Profile with shared
localized notification; another attempt requires confirmation. Do not expose
server diagnostics. Duplicate requests are guarded in application state. Session
generation/revision guards prevent a late result from clearing another account.

Never auto-replay DELETE. A 401 may use the existing refresh coordinator to recover
credentials, but the user explicitly retries deletion. A timeout is not success.
The UI does not claim data retention rules, refunds or server-side permanence
beyond the supplied API. No real deletion is executed during verification.

## Plan

- [x] Inspect product, Profile, shared confirmation, auth/session and token flow.
- [x] Add endpoint, repository/use case and guarded session operation.
- [x] Add localized Profile confirmation/loading/error presentation.
- [x] Test contract, failure/success, duplicate/stale session and UI navigation.
- [x] Generate, format, analyze, focused tests, rendered review and diff check.

Preserve the existing uncommitted Vocabulary UI work. No commit or push.

## Implementation Notes

- AuthenticationApi (Retrofit) -> existing remote source -> auth repository ->
  DeleteAccountUseCase -> SessionBloc. UI only confirms/dispatches and listens for
  localized AppNotification errors. The router remains unchanged.
- SessionAuthenticated retains identity while exposing deletion pending/failure;
  old Profile refresh results cannot reset the pending guard. Both logout and
  duplicate delete events are ignored while deletion is pending.
- Local cleanup errors after confirmed server success must not invite a second
  destructive request. TokenManager revokes its in-memory session and restoration
  access before awaiting storage; accepted deletion still returns to Login.
- SessionBloc now requires the use case in its constructor; existing test
  fixtures and the ignored local mascot diagnostic fixture received mechanical
  dependency updates. Demo deletion is explicitly unsupported, not fake success.
- Generated Retrofit/Freezed/localization files were regenerated with tooling.

## Verification

- Formatter and `fvm flutter analyze`: passed, no issues.
- Auth, Profile, Settings and fast-boot focused regression run: 279 tests passed.
- New router case: 1 passed, confirmed Login with no protected Back stack.
- Profile capture run: 29 passed; inspected the new action under Logout and
  confirmation at 320px / 1.6 in light and dark mode. Evidence is local under
  `artifacts/ui-review/account-deletion-2026-09-30/`.
- Final repository/session rerun: 43 passed, including setup-hint cleanup.
- `git diff --check`: passed. Earlier Vocabulary UI work remains untouched.
- Backend request shape, auth/query, logging redaction, no automatic replay,
  success/failure, stale session, duplicate tap and confirmation are covered with
  fakes. No real account was deleted, no full suite/device/build/profile ran.
- Remaining manual check: verify the deployed endpoint on an explicitly approved
  disposable test account; the supplied Swagger contract is the integration source.
