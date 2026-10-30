# Auth Email Flows

Superseded October 28 by the user request and Swagger 6 OTP contract:
[Email OTP auth](2026-10-28-auth-email-otp.md). The no-verification/email-link
behavior below is historical, not current product behavior.

## Latest User Override: No Registration Verification

The user now explicitly removes registration email verification. Successful
register POST returns to Login with registration-success copy; remove verification
instructions and unused receipt copy. Keep validation, inline failures, duplicate
guards, Retry-After and backend-authorized Login. No session is created by register.
Forgot Password remains unchanged. This Flutter repository cannot change any
server-side activation policy; it adds no client bypass of backend Login checks.
Earlier verification requirements below are historical and superseded.

## Registration Presentation Amendment

Latest user instruction supersedes the registration receipt below: accepted POST
returns directly to Login and shows one success notification with the email-link
reminder. It does not authenticate or assert email verification. Failure remains
on Register with inline localized feedback (network, timeout, rate limit or safe
fallback), retains input and allows manual retry. Duplicate-submit and server
Retry-After guards remain. Forgot Password and backend/web verification do not
change. No new API or business state is inferred.

Plan: remove registration receipt, rename accepted BLoC state, reuse Login route
and app notification; update router/widget/BLoC regressions; format/analyze and
review responsive form/error renders. This narrowly scoped behavior is explicitly
approved by the user; existing auth components/theme remain authoritative.

Amendment verified: 162 tests across RegisterBloc, email pages, auth layout and
app router pass. Scoped analyzer reports no issues; five touched Dart files
pass formatting. Reviewed rendered inline network error and Vietnamese 2x form
in `artifacts/ui-review/register-return-2026-10-26/`. No release build, remote CI
or live registration/email request was performed.

## Approved Scope

The user requests backend-owned email-link registration and password recovery,
and confirms register sends a verification link to the submitted email. A 200
registration response is only request acceptance, never proof of verification.
This supersedes the earlier immediate registration-success/Login presentation.

Inspected `D:/api-docs (5).json` and the read-only live `/v3/api-docs` on October
26. Both expose POST register (UserResponse), POST forgot-password with query
email (Void), and POST reset-password with token/newPassword. Neither describes
a register verification/resend endpoint, email callback URI, token expiry, error
codes or rate-limit policy. Do not guess these or add mobile deep-link handlers.
Email links remain backend/web owned; native reset/verification routes require
the actual link contract first. No production registration/email writes in tests.

## Journey And State Contract

Login -> Register -> submit once -> check-email state -> open backend link in
mail -> Login. Never authenticate, show registration-completed feedback, consume
tokens locally or infer verification from returning to the app. No verification
polling and no automatic repeat register call or invented resend endpoint.

Login -> Forgot Password -> validated email -> one public POST -> neutral
check-email state -> follow email link -> Login. Do not reveal account existence,
show raw backend error content, or treat request acceptance as password changed.

| State | Behavior |
| --- | --- |
| Invalid input | Local existing validation, no request |
| Submitting | Frozen input, loading, duplicate-submit lock |
| Accepted | Replace form with email guidance and explicit Login exit |
| Failure | Retain input; explicit retry, never automatic POST retry |
| HTTP 429 | Localized rate-limit feedback; honor valid Retry-After when supplied |
| Back/disposal | No late navigation, dispose timers/controllers/BLoCs |
| Small/large text/keyboard | Reuse AuthScaffold/Card/buttons; natural-height scroll |

Client guards only prevent accidental duplicate requests. Backend must enforce
IP/email limits, token expiry/single-use, account activation and generic recovery
responses. No new client quota, CAPTCHA, offline persistence or backend policy.
Keep existing login/session/Google auth, API payloads and password validation.
Use existing theme/localization and auth imagery. No applicable installed
Superpowers/UI specialist skill; follow repo UX/component rules.

## Verification

API/repository tests: public endpoint/query/metadata, envelope rejection, no
session writes, 429 mapping. BLoC/widget tests: pending registration, duplicate
requests, recovery receipt, retry, keyboard and localized responsive rendering.
Router tests: no automatic success redirect, explicit Login, public recovery.
Formatter, analyzer and focused auth/router tests; no release build or live email.

## Verification Result

- Generated Retrofit/localization using the repository toolchain.
- `fvm dart format --output=none --set-exit-if-changed lib test`: 746 files,
  no formatting changes.
- `fvm flutter analyze --no-pub lib test`: no issues.
- Auth feature, safe logging, app router and premium design-system tests:
  433 passed together. Covers neutral receipt, no session writes, duplicate
  submission, 429 delta/date/malformed headers, disposal, explicit Login and
  preserving the typed Login email across recovery navigation.
- Separate 7-test render run passed with Vietnamese/English, 390x844 and 320x640
  at 1x/2x text scale, plus keyboard/dark-mode coverage. Inspected actual rendered
  Vietnamese recovery form, registration receipt and scrolled 2x recovery receipt
  in `artifacts/ui-review/auth-email-2026-10-26/`. Normal-size actions fit; large
  text scrolls naturally and the Login action remains reachable.
- No release build or remote CI run. No live email was requested; delivery,
  activation, reset web destination and token expiry/single-use still need a real
  email-link end-to-end check. Native callback and resend remain out of scope
  until their backend contracts are supplied.
