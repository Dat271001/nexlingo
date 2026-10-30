# Backend Email OTP Authentication

Update: automatic registration login and the single visual OTP field below are
superseded by [Registration success and OTP cells](2026-10-28-registration-success-otp-cells.md).
The backend contract remains unchanged; Mobile does not activate verify tokens.

Supersedes the October 26 email-link/no-verification behavior per the user's
explicit request and local Swagger `D:/api-docs (6).json` inspected October 28.

## Verified Journey

- Register POST sends email/fullName/password and returns email,
  expiresInSeconds/resendAfterSeconds, without creating an account. Show six-digit
  OTP entry. POST register/verify with email/otp returns AuthResponse, creates the
  account and authenticates through the existing token/session/setup pipeline.
- Registration resend POST register/resend-otp has email query, no body. Use its
  returned timing. Never replay register to resend an existing challenge.
- Forgot POST forgot-password has email query and Void response. User confirms
  six-digit OTP lifetime is 10 minutes. Show neutral email guidance. Verify POST
  verify-reset-otp with email/otp returns resetToken/expiresInSeconds. Keep that
  token only in the route-owned controller; POST reset-password sends token and
  newPassword (no confirmation field). Accepted reset returns to Login, not an
  authenticated session. Resend uses the same forgot-password endpoint; no
  separate reset-resend endpoint exists.

## Screen And State Contract

Forms -> OTP -> authenticated session (register) or new-password form (forgot).
Step changes remain inside their existing public route, so no sensitive route
parameters or orphan verification pages. Native Back/edit-email returns to the
originating form when idle. Block exits/duplicate actions while a request is in
flight. No password/OTP/reset-token persistence and no automatic POST retries.

OTP accepts exactly six ASCII digits including leading zeroes, supports paste and
one-time-code autofill, numeric keyboard, Done submission and outside dismissal.
Display absolute-expiry countdown, recomputed after backgrounding; cancel UI
timers on disposal. Local expiry blocks submission, not authoritative backend
validation. Only successful resend replaces expiry/cooldown and clears old input.
Failed resend retains existing challenge. Wrong/expired/reused codes retain input
and offer explicit resend/change email; unknown server codes are not guessed.
429 honors Retry-After. Forgot has no timing metadata: 600 seconds validity per
user and a 60-second local resend UX throttle, not a fabricated server quota.

Reset uses the verified grant's expiry, password policy already matching Swagger
(8-72 chars, upper/lower/digit/specified special, no whitespace), confirmation
locally only, visibility controls, frozen submission and clear errors. Expired
grant offers explicit fresh OTP/email restart. Never claim success before the
final endpoint accepts. Cold links cannot invent pending challenges.

Use existing auth scenery/card/buttons, compact readable typography, safe areas,
scroll/keyboard handling, localization and accessible status/error text. No new
illustration library or per-digit focus maze. Remove obsolete email-link copy.
Auth payload logging must redact credentials on every new endpoint, including
resetToken, while preserving ordinary debug diagnostics.

## Plan

Update typed domain/API/remote/repository contracts and use cases, then route-owned
registration/recovery state machines and shared OTP presentation. Connect verified
registration to existing SessionBloc/setup resolver. Update fakes and regressions,
generate Retrofit/localizations, format/analyze and run auth/network/router tests.
Inspect rendered OTP/reset/error layouts on small/large-text screens. No live
registration/email mutation, release build or remote CI run. No material contract
unknown blocks implementation; undocumented error codes remain generic.

## Verification

All API failures in registration and password recovery, including OTP verification,
resend and password reset, use the existing app Material banner. Show localized
guidance once per failed attempt, with no retry action or duplicate inline error.
Retain form/code and existing submit controls; local field validation and expiry
guidance remain in context. Suppress banners while the originating route is hidden.

Retrofit generated successfully for the new endpoints; both localizations were
generated and affected Dart files formatted. All 439 tests across authentication,
safe logging and app router suites passed. Coverage includes public request
metadata/body/query, mandatory timing validation, identity mismatch, no token
write before registration verification, reset without authentication, leading-zero
codes, deadline/cooldown/Retry-After, failed resend retention, duplicate locks,
recovery/back handling, and backend onboarding=false after verification.

All production `lib` and `test` analyzer checks pass. Whole-directory analysis was
also attempted: it finds an existing ignored artifact fixture
`artifacts/ui-review/rive-mascot/profile_fixture.dart:219` missing Home's required
progressRepository. That unrelated local fixture is left unchanged; it is ignored
by Git. No auth/source analyzer issue remains.

Inspected rendered Vietnamese normal/2x-small OTP, reset form, invalid-code and
expired-code states in `artifacts/ui-review/auth-email-otp-2026-10-28/`. Shortened
the OTP hint to avoid large-text clipping. Final OTP/recovery UI suite (11 tests)
and focused registration/onboarding/reset router regressions were rerun after
copy/loading polish. No live backend/email, release build, device or remote CI
verification was performed. Actual delivery latency and server anti-spam policy
still require a real-device/backend check.
