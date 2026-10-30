# Registration Success And OTP Cells

Explicit user direction supersedes automatic login after registration verification.
Journey: Register -> six-digit OTP -> Registration successful -> explicit Login
button -> existing credential login -> backend-directed account setup/placement.
Verification still uses the existing backend endpoint and validates its response,
but returned credentials must not be persisted, activated or exposed to UI state.
Existing sessions must not be cleared as a side effect of registration verification.
Success replaces the OTP view within the public registration route; Back goes to
Login, never to a consumed OTP. Duplicate verify/register/resend is blocked after
success. No new persistence, API, placement rule or automatic login is introduced.

Both registration/recovery OTP surfaces show six distinct boxes using Pinput's
established editing, selection, paste and autofill behavior. Numeric input preserves
leading zero, filters non-digits and limits to six. Focus remains on the code until
the user submits or taps outside; completing input does not automatically POST.
Successful resend clears the old code and restores focus; failed resend retains it.
Busy/expired states disable editing/submit. Local invalid-input feedback remains
under the code; API errors remain shared Material banners. Dispose controllers,
focus and timers. Use existing auth scenery, typography, color and spacing.

Only the OTP validity has a countdown. A text-only Resend action sits immediately
below the six cells, always labeled Resend, disabled during backend cooldown,
rate limits or in-flight calls. Removing its countdown does not remove throttling.
Small screens, keyboard, large text, dark mode and long email remain scroll-safe.
No installed Superpowers/UI specialist skill applies; use repository UX rules.

Plan: adjust repository/use-case/BLoC success contract and route wiring; add
success view and OTP cells; update localization, docs, contract/navigation/editing
tests; format/analyze, run scoped tests and inspect rendered mobile captures.

## Verification

Implemented with Pinput 6.0.2, matching the app's Flutter Material imports; the
7.x Material UI migration is deliberately outside this change. Only this one
dependency was added to the lockfile. Registration verification returns Result<void>
and never persists/activates its backend credentials. Success removes the OTP
widget and offers Login; tested native Back also returns to Login.

All 405 authentication and router tests passed. Targeted analyzer is clean and
formatter/diff whitespace checks pass. Editing tests cover six visible digits,
leading zero, filtered paste, deletion/replacement, no automatic verification,
Done dismissal, resend clearing/focus, failed resend retention and expiry.
Inspected Vietnamese empty/filled OTP and success renders at normal and 2x text
in `artifacts/ui-review/registration-success-otp-2026-10-28/`; four VI/EN capture
tests passed again after switching their verification to real UI taps. API error
banners are dismissed on a new attempt and on leaving their owning screen.
No live email/backend request, physical-device keyboard check, build or remote CI.
