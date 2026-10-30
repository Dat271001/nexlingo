# Auth OTP And Notification Entry

Explicit user-approved scope: plain Login recovery link; identical registration
and recovery OTP layout; right-aligned Resend; keyboard Done dismisses only;
notification assignments open the verified destination without an intermediate
Assignments loader. Existing backend/authentication/submission rules are retained.

## Screen Contracts And States

- Login: recovery remains a semantic text button with a touch target, no outline,
  background, or pressed overlay. Existing email handoff and busy lock remain.
- Both OTP flows: shared six-cell component and copy, common spacing/expiry;
  right-aligned text Resend retains cooldown and duplicate-request prevention.
  Paste/autofill never submit; Done only unfocuses; Verify explicitly sends code.
  Invalid input, expiry, resend retention/reset and API banners stay unchanged.
  Recovery email and new-password Done actions also dismiss without API calls.
- Inbox/system push: resolve assignment metadata using the existing paginated
  course API before navigation. Inbox shows a fixed-size indicator on the tapped
  row and blocks duplicate opens. Preserve course/assignment IDs and submission
  restrictions. Submitted work opens the existing result route; unsupported
  modules retain the detail route with its resolved snapshot.
- Failed/missing target stays on source with the shared error banner; next tap
  retries. A disposed source, changed route, or account change discards late work.
  Back returns to source, without an intermediate assignment-loading route.
- Tab roots and course-only/legacy destinations retain existing behavior.

## Plan

Update shared OTP/link presentation and regression tests; resolve notification
assignment navigation for both entry points; cover delayed/error/pagination,
duplicate taps and stale navigation; format, analyze, run scoped tests and inspect
mobile OTP captures. Repository design principles apply; no suitable installed
Superpowers/UI specialist skill or unresolved product decision blocks this work.

## Verification

- Scoped analyzer and formatter pass; changed-file whitespace checks are clean.
- 152 initial auth/notification tests and all 112 router tests pass. After also
  making recovery email/password Done dismiss-only, all 31 affected widget tests
  and the actual recovery router journey pass again.
- Regression coverage includes six digits, paste/editing, no keyboard POST,
  identical registration/recovery element bounds in VI/EN at 1x/2x text, resend
  alignment/cooldown, plain recovery-link Material, all assignment module routes,
  graded/submitted guards, pagination/identity, missing/error/stale responses,
  pending-row feedback, duplicate taps, retry, and Back to inbox.
- Inspected OTP, plain Login link and pending notification mobile PNGs in
  `artifacts/ui-review/auth-notification-entry-2026-10-29/`. Large-text auth
  remains scrollable; no overlap in the inspected captures.
- No live backend/email request, physical-device verification, release build or
  remote CI execution was performed.
