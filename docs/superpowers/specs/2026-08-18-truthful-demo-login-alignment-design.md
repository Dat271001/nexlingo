# Truthful Demo Login Alignment Design

Date: 2026-08-18

## Context / Problem

Nexlingo currently has a complete demo authentication foundation, but the
visible Login surface is not aligned with it.

Verified repository behavior:

- Runtime bootstrap wires `LoginUseCase`, `AuthenticationRepositoryImpl`,
  `DemoAuthenticationRemoteDataSource`, secure token storage, and
  `SessionBloc`.
- The demo data source accepts documented demo credentials:
  `demo@nexlingo.app` / `English1`.
- `LoginBloc` already submits through `LoginUseCase` and emits loading,
  success, and failure states.
- `LoginPage` currently bypasses `LoginBloc` submission and dispatches a
  hard-coded temporary user directly into `SessionBloc`.
- Product docs explicitly treat the temporary login bypass and demo auth as
  implementation state, not permanent production authentication policy.

The next increment should make the visible Login path truthful by using the
existing LoginBloc/LoginUseCase/auth repository/session flow while keeping
production authentication policy unresolved.

## Recommended Approach

Use **Minimal Login Alignment**.

Restore real Login submission through the existing Login architecture, add
truthful localized demo credential guidance, add focused presentation-state
events for validation activation and stale failure clearing, remove the
unsupported forgot-password affordance, update focused tests, and update stale
product source-of-truth docs.

This approach resolves the largest auth truth gap without expanding into
Register, OTP, password recovery, backend contracts, or a broader auth UI
redesign.

## Goals

- Make the visible Login flow require the existing documented demo credentials.
- Submit Login through `LoginBloc`, `LoginUseCase`, `AuthenticationRepository`,
  and the current demo authentication data source.
- Establish authenticated session state through the existing token/session
  pipeline on successful Login.
- Let the existing router/session redirect move the authenticated user into
  the Home shell.
- Keep email and password fields empty by default.
- Show compact localized demo/test credential guidance.
- Provide a secondary `Use demo credentials` action that only populates form
  fields.
- Run local validation before authentication submission.
- Show generic form-level authentication failure for repository/auth failures.
- Prevent duplicate submission and credential editing while Login is loading.
- Remove the unsupported forgot-password affordance.
- Preserve the existing Create account navigation.
- Update only stale Login/Auth product source-of-truth docs.

## Non-Goals

- Do not redesign Register.
- Do not harden or redesign OTP in this increment.
- Do not change RegisterBloc, RegisterUseCase, register-to-OTP routing, or OTP
  behavior.
- Do not add password recovery, password reset routes, recovery APIs, or
  placeholder screens.
- Do not add social login.
- Do not add a parallel demo-login route, `Continue as demo learner` path, or
  demo mode.
- Do not change production authentication policy.
- Do not change auth/backend contracts.
- Do not change repository, remote-data-source, DTO/API, token, session,
  router, Register, or OTP contracts.
- Do not change `AuthenticatedUser` or session models.
- Do not move email/password credential values into `LoginBloc` solely for
  validation.
- Do not create shared design-system or auth components for the demo hint.
- Do not broadly rewrite product docs.

## UX / User Flow

Unauthenticated users arrive on Login through the existing auth route and
router/session state.

The Login form card keeps this order:

1. Login title.
2. Login form description.
3. Compact demo credential hint/card.
4. Email field.
5. Password field.
6. Generic form-level authentication failure, when present.
7. Primary Login button.
8. Existing Create account navigation.

The email and password fields are empty by default.

The demo hint/card remains visible at all times. It clearly labels the
credentials as demo/test account information for the current demo build, not
production credentials or permanent product policy. It shows:

- Email: `demo@nexlingo.app`
- Password: `English1`

The `Use demo credentials` action overwrites both fields with those values. It
must not submit automatically, authenticate automatically, lock either field,
create a demo mode, or require a confirmation dialog. If the user edits either
field afterward, the edited value is respected.

The normal Login button remains the primary authentication action. The password
keyboard "done" action uses the same validated submit path as the Login button.

Successful Login establishes authenticated session state. `LoginPage` must not
directly navigate to Home after successful Login. The existing router/session
redirect reacts to the authenticated session and moves the user into the
authenticated Home shell.

The existing Create account link remains visible and functional unchanged. The
forgot-password affordance is removed because no recovery contract exists.

## Login Form / Component Structure

Visual and structural changes are scoped to the Login form card content.

Preserve:

- `AuthBackground`
- existing header title/subtitle
- existing header icon
- existing header animation
- existing card entrance animation
- current overall auth page composition
- existing shared auth component family

The demo credential hint/card should be private to
`lib/features/authentication/presentation/pages/login_page.dart`, for example
as `_DemoCredentialHint` if that improves readability.

Use existing Material primitives and tokens:

- `Material`, `Ink`, `Container`, or `DecoratedBox` where appropriate
- `Theme.of(context)`
- existing `AppColors` / app color scheme values
- `AppSpacing`
- `AppRadius`
- existing typography from `ThemeData`
- `Icon`, `Text`, and `TextButton` or similarly lightweight Material controls

Do not modify `AuthCard`, `AuthBackground`, `AuthTextField`, or
`AuthPrimaryButton` unless a tiny compatibility change is genuinely required
for the approved Login behavior. Do not add new tokens unless existing tokens
cannot express the approved layout.

The demo hint must remain visually secondary to the Login form and primary
Login action, and must not compete with the existing Create account secondary
navigation. Do not encode arbitrary fixed heights for the hint. Localized text,
credential values, and actions must wrap safely for Vietnamese and large text.

## Demo Credential Guidance / Autofill

Demo credential guidance is visible, localized, and compact.

The card must:

- clearly identify the shown credentials as demo/test credentials;
- show both the demo email and password visibly;
- keep `Use demo credentials` inside or directly associated with the hint;
- keep the credentials informational unless the user taps autofill;
- remain visible after typing, validation, failure, or submission states;
- remain subordinate to the Login form and primary Login action.

Do not add:

- dedicated copy buttons;
- clipboard feedback;
- copy icons;
- special selectable-text behavior;
- collapse/expand behavior;
- animation;
- persistence;
- extra demo-card state.

Autofill behavior:

- overwrites both form fields;
- does not submit;
- does not authenticate;
- does not bypass validation;
- does not bypass `LoginBloc` / `LoginUseCase`;
- is disabled while Login is loading.

## State And Data Flow

This increment uses the existing auth architecture rather than adding a new
auth path.

Primary Login submission flow:

```text
Login button / password keyboard done
-> LoginValidationActivated
-> local validation of controller values
-> invalid input: stop, no LoginSubmitted
-> valid input: LoginSubmitted
-> LoginUseCase
-> AuthenticationRepository
-> DemoAuthenticationRemoteDataSource
-> TokenManager writes TokenPair
-> LoginBloc success
-> LoginPage BlocListener dispatches SessionAuthenticatedDetected
-> SessionBloc authenticated state
-> existing router/session redirect moves user into authenticated Home shell
```

`LoginPage` must no longer dispatch `SessionAuthenticatedDetected` directly
with a hard-coded temporary user from the submit handler. The temporary bypass
user constant should be removed.

Credential values remain controller-owned. Do not move email/password into
`LoginBloc` solely for validation.

`LoginState` retains its existing status values: `initial`, `loading`,
`success`, and `failure`. It also retains its existing presentation fields,
including `failure`, `user`, `obscurePassword`, and `wasSubmitted`.

## LoginValidationActivated

Add a small presentation-state event such as `LoginValidationActivated`.

Behavior:

- The shared Login submit handler dispatches it before validating current
  controller values.
- It sets `LoginState.wasSubmitted = true`.
- It does not change credentials.
- It does not call `LoginUseCase` or the repository.
- It does not touch `SessionBloc`.
- It does not change password visibility.
- It does not create loading, success, or failure authentication state.

`LoginSubmitted` may continue setting `wasSubmitted = true` defensively, but
validation activation must not depend on reaching authentication submission.

After `wasSubmitted` is true, the Login presentation layer must trigger the
necessary rebuilds on controller edits once validation has been activated. The
implementation may keep that mechanism local to `LoginPage` / `_LoginForm`;
credential values must not be moved into `LoginBloc` solely for validation.

## Local Validation

Local validation runs before authentication submission.

Before the first submit attempt:

- do not show field validation errors while the user is simply typing;
- keep the form quiet.

After validation has been activated:

- field validation updates live as the user edits;
- a field's error clears immediately once its current value becomes valid;
- an invalid edited value shows the appropriate validation error immediately;
- no automatic resubmission occurs.

Validation order:

- Empty email: use existing localized `requiredField`.
- Non-empty invalid email: use existing localized invalid-email message.
- Empty password: use new localized `passwordRequired`.
- Non-empty invalid password: use existing password validation message and the
  current password validator/domain rule only.

Invalid local input must never dispatch `LoginSubmitted` and must never call
the repository.

Do not invent new password complexity rules, account-not-found distinctions,
backend validation contracts, or repository error semantics.

## LoginSubmitted Authentication Boundary

`LoginSubmitted` is dispatched only after local validation passes.

It continues to represent the authentication boundary:

- set Login status to loading;
- call `LoginUseCase`;
- rely on `AuthenticationRepository` and current demo auth implementation;
- emit success with user on successful auth;
- emit `LoginStatus.failure` while retaining the existing repository/use-case
  failure in `LoginState.failure`;
- render that failure state in the Login presentation using the approved
  generic localized form-level Login failure copy regardless of the underlying
  failure detail;
- do not replace, reinterpret, or expose the underlying `AppFailure` solely to
  produce the user-facing Login message.

No authentication event should be dispatched from field edits or from the
`Use demo credentials` action.

## LoginFailureCleared

Add a small presentation-state event such as `LoginFailureCleared`.

Dispatch it when either email or password changes and the current Login state
actually contains a visible/stored form-level authentication failure.

Behavior:

- clear stored `LoginState.failure`;
- change `LoginStatus.failure` back to `LoginStatus.initial`;
- preserve `wasSubmitted`;
- preserve `obscurePassword`;
- clear no credentials;
- trigger no authentication;
- touch no repository/domain state;
- touch no `SessionBloc`.

This keeps stale authentication failure visibility inside the same `LoginBloc`
state that owns the failure.

## Authentication Failure

Repository/authentication failures are form-level failures, not field
validation errors.

Use generic localized copy:

- EN: "Login failed. Check your credentials and try again."
- VI: "Đăng nhập không thành công. Vui lòng kiểm tra thông tin đăng nhập và
  thử lại."

Do not:

- reveal whether the email or password was wrong;
- say the account does not exist;
- say the demo credentials are invalid;
- expose backend/internal error details;
- assume every `LoginBloc` failure is caused by incorrect credentials;
- mention demo-account context inside the failure message.

The demo-account context belongs to the persistent demo credential hint/card.

## Loading And Credential Editing

While `LoginStatus.loading`:

- prevent duplicate submission from both the Login button and keyboard done;
- prevent editing the email field;
- prevent editing the password field;
- disable the `Use demo credentials` autofill action;
- keep loading clearly represented on the primary action.

Password visibility may remain as currently supported if it does not mutate
credential values or trigger another submission.

After success/failure leaves loading, normal field interaction becomes
available again.

Use the smallest mechanism compatible with existing auth widgets. Do not
introduce a broader shared-component redesign solely for loading edit-lock
behavior.

## Accessibility

- Prefer the existing localized visible `Use demo credentials` button label as
  the accessible name when the Material control exposes it correctly.
- Add explicit semantics for that action only if rendered semantics or tests
  show it is necessary.
- Avoid duplicate screen-reader announcements from wrapping a labeled Material
  control with an identical semantic label.
- The demo hint should read as informational demo/test account guidance, not a
  second authentication route.
- Form fields retain appropriate keyboard types, text input actions, autofill
  hints, password visibility tooltip, and focus behavior.
- Removing forgot password must remove the unsupported action from both the
  visual UI and accessibility tree.
- Field validation errors should remain associated with fields through normal
  Flutter `InputDecoration.errorText`.
- The form-level authentication failure must remain visually and semantically
  distinct from field validation errors.
- Because form-level authentication failure can appear asynchronously after
  submission, ensure it is discoverable by assistive technology when it
  appears. Prefer existing Flutter/Material semantics when sufficient. Add a
  focused live-region/error semantic only if rendered semantics verification
  shows it is needed; avoid duplicate announcements.

## Localization

All new or revised user-facing Login copy must use the existing localization
system:

- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- generated `AppLocalizations`

Required localized copy includes:

- demo/test credential hint title/body;
- visible demo email/password labels if needed;
- `Use demo credentials`;
- `passwordRequired`;
- generic Login failure copy if current `loginFailed` is revised.

Do not add an email-required key unless the existing `requiredField` wording is
genuinely unsuitable. Prefer reusing existing keys where they already express
the approved meaning.

## Product Source-Of-Truth Updates

Update product docs after implementation makes the current statements stale.

### `docs/product/PRODUCT.md`

Remove or revise the stale statement that `LoginPage` comments out backend
submission and authenticates a hard-coded temporary local user.

Replace it with concise truth:

- current runtime still uses deterministic demo authentication;
- `LoginPage` submits through the existing `LoginBloc` / `LoginUseCase` /
  repository flow;
- successful Login establishes the existing authenticated session;
- documented demo credentials are implementation/demo behavior, not permanent
  production authentication policy.

Preserve the unresolved boundary that production authentication policy remains
unresolved.

### `docs/product/USER_FLOWS.md`

Update only the Auth/Session section as needed:

```text
Unauthenticated Login
-> local validation activation
-> local field validation
-> LoginBloc/LoginUseCase submission
-> authentication success
-> authenticated session
-> existing router/session redirect to authenticated Home shell
```

Record applicable alternatives at the appropriate level:

- local validation failure;
- authentication failure;
- loading/submission;
- stale authentication failure cleared by credential edit.

Do not document demo credentials as permanent business requirements. Do not
revise unrelated pronunciation, Learning, Profile, Settings, OTP, or Register
documentation.

## Testing Strategy

Use behavioral TDD. RED should be an intentional behavioral test failure
against compiling tests, not missing symbols, imports for events that do not
exist yet, compile errors, or broken scaffolding.

Structure implementation tasks so tests fail because old behavior remains:

- Login widget test proves the temporary bypass violates the desired validated
  Login flow.
- Validation tests fail because invalid input currently bypasses validation and
  authentication boundaries.
- Failure-clear tests should be introduced in an implementation order where
  they compile against the current or just-added API and fail for the intended
  behavior.

### Login Widget Tests

Cover:

- fields are empty on initial render;
- localized demo hint/card is rendered;
- documented demo email/password are visible;
- `Use demo credentials` is present and overwrites both fields;
- autofill does not submit, authenticate, or create a second auth route;
- local validation activation;
- button and password keyboard done use the same validated submit path;
- invalid local input does not dispatch `LoginSubmitted`;
- validation updates live after first submit attempt;
- empty email uses existing `requiredField`;
- invalid email uses existing invalid-email message;
- empty password uses new `passwordRequired`;
- invalid non-empty password uses existing password validation message;
- locally valid but wrong credentials show generic form-level failure;
- editing either credential clears stale form-level failure;
- loading prevents duplicate submit;
- loading prevents email/password editing;
- loading disables `Use demo credentials`;
- password visibility behavior remains safe if kept enabled;
- forgot-password affordance is absent;
- Create account remains visible and functional.

For the demo credential hint/card, do not make "compact" a brittle geometry
assertion. Verify structural and behavioral facts in tests; use rendered review
for visual hierarchy, spacing, wrapping, and secondary appearance.

### LoginBloc Tests

Cover:

- `LoginValidationActivated` sets `wasSubmitted = true` without changing status
  to loading/success/failure.
- `LoginFailureCleared` clears `LoginState.failure`, changes
  `LoginStatus.failure` to `initial`, preserves `wasSubmitted`, preserves
  `obscurePassword`, and does not trigger authentication.
- Existing Login success/failure behavior continues to submit through
  `LoginUseCase`.

### Router / Integration-Style Widget Test

Add one focused proof:

1. App starts unauthenticated on Login.
2. Login fields are initially empty.
3. User enters or autofills the documented demo credentials.
4. User taps the actual rendered Login button.
5. Login goes through `LoginBloc` / `LoginUseCase`.
6. Session becomes authenticated through the existing session flow.
7. Existing router/session redirect reaches the authenticated Home shell.

Do not manually inject `SessionAuthenticatedDetected` as a substitute in this
test. Do not use direct `router.go(...)` navigation as a substitute for the
Login interaction.

Do not add a broad register -> OTP -> Login -> Home suite in this increment.

## Rendered-State Review Matrix

Review representative rendered widget states where practical:

| State | Required Review |
| --- | --- |
| Normal Login | Empty fields, demo hint visible, autofill visible, Login visible, Create account visible, forgot password absent. |
| Local validation errors | Required/invalid email and password states, controls usable and unclipped. |
| Authentication failure | Generic form-level failure visible, no email/password-specific auth disclosure, editing clears stale failure. |
| Loading/submitting | Primary action shows loading, duplicate submission prevented, credential fields and demo autofill locked, layout stable. |
| Narrow phone | Around `320x568`; content scrollable, hint/fields/errors/Login/Create account reachable, no Flutter layout errors. |
| Large text | Around `TextScaler 1.6`; hint and action wrap safely, errors readable, actions usable, no clipped important copy. |
| Tablet width | Around `1024x768`; existing auth page/header composition preserved, Login card appropriately constrained. |

Capture Flutter framework/layout errors for narrow and large-text states and
require the captured error list to be empty.

If no live emulator/device target is available, record that limitation and
cite widget-rendered evidence instead. Do not claim live visual correctness
without live rendered evidence.

## Acceptance Criteria

- The temporary hard-coded Login bypass is removed.
- Login fields are empty by default.
- Demo credential guidance is truthful, localized, visible, secondary, and
  not production policy.
- `Use demo credentials` overwrites email/password only and never submits.
- Login button and password keyboard done share one validated submit path.
- `LoginValidationActivated` activates validation before local validation.
- Invalid local input never dispatches `LoginSubmitted`.
- Field validation updates live after first submit attempt.
- `LoginSubmitted` is dispatched only for locally valid credentials.
- Successful demo Login establishes authenticated session through existing
  token/session flow.
- `LoginPage` does not directly navigate to Home; existing router/session
  redirect moves authenticated users into Home shell.
- Auth failures show only generic form-level failure copy.
- `LoginFailureCleared` clears stale auth failure on credential edit without
  auth/session/domain side effects.
- Loading prevents duplicate submission, credential editing, and demo autofill.
- Forgot password is absent.
- Create account remains unchanged.
- Register/OTP/backend/auth contracts remain unchanged.
- Product docs are narrowly updated for verified Login behavior.
- Formatter, localization generation/verification where applicable, analyzer,
  focused tests, full tests, rendered-state review, `git diff --check`, and
  clean status pass before completion.

## Final Verification Requirements

Before claiming completion in the implementation phase, run:

- localization generation or verification when ARB keys change;
- formatter;
- `fvm flutter analyze`;
- focused Login/LoginBloc/router tests;
- full `fvm flutter test`;
- `git diff --check`;
- rendered-state review for applicable states;
- `git status --short`.

Android build should be included later if the implementation plan requires it
and the local environment can run it reliably.
