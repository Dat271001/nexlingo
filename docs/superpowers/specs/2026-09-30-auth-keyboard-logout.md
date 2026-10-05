# Auth Keyboard And Immediate Logout

Approved by the user's quick-fix request. Preserve current work, routes and
authentication contracts. No tests or builds requested for this change.

## Journey And States

- Login/Register: raise the shared card anchor by 28 logical pixels using the
  existing 48-pixel bottom spacing token. Keep natural height and scrolling.
- Keyboard focus: constrain the scroll viewport, but keep the scroll content's
  original minimum height. Let EditableText reveal only the focused field.
  Apply the viewport inset immediately so caret reveal sees final constraints;
  do not animate the entire card upward. Background and SafeArea stay fixed.
- Profile -> logout dialog: retain cancellation and duplicate-dialog guards;
  use the shared destructive (red) confirmation action.
- Confirm -> Login: revoke in-memory credentials and invalidate pending session
  resolution before emitting unauthenticated. Do not wait for persistence or API.
- Background revocation: capture both tokens from the old session, use its
  explicit bearer header and disable token injection/refresh on that request.
  Catch remote failures; never clear a newer session after a late response.
- Keep serialized token/cache persistence and account-deletion exclusion.

## Implementation And Verification

Reuse AuthScaffold, the shared dialog, SessionBloc, LogoutUseCase and the existing
repository/API boundary. No endpoint, payload, onboarding or login rule changes.
Update the existing card-anchor expectation and remote datasource test doubles.
Format changed Dart files, run static analysis and check whitespace. Tests,
builds and rendered/device verification are explicitly skipped for this request.
Manual follow-up: focus first/last fields on a small phone and confirm Logout
returns to Login with a slow/offline API.

Completed: 14 changed Dart files formatted; `fvm flutter analyze --no-pub`
reported no issues; `git diff --check` passed. Updated the datasource fixture to
assert the captured authorization header and both interceptor bypass flags.
No tests, builds or rendered UI checks were run for this change.

## October 4: Explicit Submit And Email Focus

User-approved follow-up: keyboard Done on Login password / Register confirmation
only finishes editing and dismisses the keyboard. Remove the submit callbacks;
explicit submit buttons retain validation, loading locks and existing API calls.
Next still advances between fields; Change Password behavior is outside scope.

Login owns an email FocusNode. AuthScaffold accepts an optional keyboard-only
20px card lift, applied only while that email field is focused and the keyboard
is visible. Other fields/Register, background geometry, safe areas, scrolling
and default unfocused positions remain unchanged. No auth/session rule changes.

Plan: remove Done submission, add scoped focus lift, update focused keyboard
tests and render narrow/normal viewport fixtures, format/analyze/diff check.
No build or physical-device run.

Verified: seven focused keyboard/widget checks pass, including no API on Done,
explicit-button submission, Next focus traversal, 20px email lift on a normal
viewport and reachable fields at 320px. Scoped analyzer and formatter are clean;
diff check passes. Inspected 390px/320px keyboard-inset captures under
`.dart_tool/auth-email-keyboard/`; keyboard area is simulated, not a native IME.

Follow-up: increase Login's keyboard-only lift to 40px and apply it to both
email and password focus. Keep the lift during Next traversal, remove it on
unfocus, and leave Register and the fixed backdrop unchanged.
