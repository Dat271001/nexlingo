# Truthful Demo Login Alignment Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Align the visible Login surface with the existing demo authentication pipeline so users authenticate through `LoginBloc` / `LoginUseCase` / repository / session flow, with truthful localized demo guidance and validated submission.

**Architecture:** Keep the existing auth page composition and session/router architecture. `LoginPage` owns email/password controllers and local validation display, `LoginBloc` owns presentation submission state, `LoginUseCase` and `AuthenticationRepositoryImpl.demo` own authentication, `SessionBloc` owns authenticated session state, and the existing router redirect moves authenticated users into the Home shell. Add only narrow presentation-state events and a tiny `AuthTextField` compatibility hook for current Login behavior.

**Tech Stack:** Flutter 3.44.2 via FVM, Dart 3.12.2, `flutter_bloc`, `bloc_concurrency`, `bloc_test`, `go_router`, Flutter gen-l10n ARB, Material widgets, existing auth widgets, existing `AppColors`, `AppSpacing`, `AppRadius`, `AuthenticationRepositoryImpl.demo`, `DemoAuthenticationRemoteDataSource`, `TokenManager`, and current widget/router test helpers.

**Spec:** `docs/superpowers/specs/2026-08-18-truthful-demo-login-alignment-design.md`

## Global Constraints

- Do not change backend/auth contracts, repository interfaces, remote data source interfaces, DTO/API contracts, token/session models, router contracts, Register, or OTP behavior.
- Do not add password recovery, social login, a second demo login route, a demo mode, or production authentication policy.
- `LoginPage` must not directly navigate to Home; Login success hands the authenticated user to `SessionBloc`, and the existing router/session redirect handles Home shell routing.
- Invalid local email/password input must never dispatch `LoginSubmitted` and must never call authentication.
- `LoginBloc` must retain the real repository/use-case `AppFailure` in `LoginState.failure`; the UI renders approved generic localized Login failure copy regardless of underlying failure detail.
- Email/password values remain `TextEditingController`-owned in Login presentation; do not move credentials into `LoginBloc` solely for validation.
- Before first explicit submit, field validation stays quiet. After validation activation, field validation updates live as controllers change.
- Empty email uses existing `requiredField`; invalid non-empty email uses existing `invalidEmail`; empty password uses new `passwordRequired`; invalid non-empty password uses existing `invalidPassword` and the existing `PasswordValidator` rules.
- While `LoginStatus.loading`, prevent duplicate Login button submit, keyboard done submit, email editing, password editing, and `Use demo credentials` autofill.
- Preserve `AuthBackground`, auth header, header icon, auth animations, `AuthCard`, Create account navigation, and the shared auth component family.
- Remove unsupported forgot-password affordance from the Login visual UI and accessibility tree.
- All user-facing Login copy must use ARB localization and generated `AppLocalizations`.
- Use existing `AppColors`, `AppSpacing`, `AppRadius`, `Theme.of(context)`, Material widgets, and current responsive patterns. Do not create a new shared design-system/auth component for the demo hint.
- Update only the stale Login/Auth statements in `docs/product/PRODUCT.md` and the Auth/Session section of `docs/product/USER_FLOWS.md`.
- Do not create golden-test, Widgetbook, screenshot infrastructure, packages, or new tooling.

---

## Execution Setup Requirement

Before creating or starting the implementation worktree, record the immutable
implementation base SHA from the expected `main` base:

```bash
IMPLEMENTATION_BASE="$(git rev-parse main)"
printf 'Implementation base: %s\n' "$IMPLEMENTATION_BASE"
```

Keep that value available through execution. Final diff hygiene in Task 7 must
compare the completed branch against this recorded base instead of relying on a
moving branch name alone.

## Current Implementation Map

### Production Files Expected To Change

- `lib/features/authentication/presentation/pages/login_page.dart`
  - Current `_submit` bypasses `LoginBloc` and dispatches `SessionAuthenticatedDetected` with `_temporaryLoginBypassUser`.
  - Current `_LoginForm` is `StatelessWidget`, derives errors from `state.wasSubmitted`, maps all email errors to `invalidEmail`, maps all password errors to `invalidPassword`, shows forgot password, and has no demo guidance.
  - Will remove `_temporaryLoginBypassUser`, add a shared validated submit path, add private demo constants, add private `_DemoCredentialHint`, keep credentials in controllers, and keep session handoff only in the existing `BlocListener` for `LoginStatus.success`.
- `lib/features/authentication/presentation/bloc/login/login_event.dart`
  - Current events: `LoginSubmitted`, `LoginPasswordVisibilityToggled`.
  - Will add `LoginValidationActivated` and `LoginFailureCleared`.
- `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
  - Current handlers: password visibility toggle, droppable `LoginSubmitted`.
  - Will add handlers for validation activation and failure clearing, preserving `LoginSubmitted` success/failure semantics.
- `lib/features/authentication/presentation/widgets/auth_text_field.dart`
  - Current API: `fieldKey`, `controller`, `label`, `prefixIcon`, `errorText`, `keyboardType`, `autofillHints`, `textInputAction`, `obscureText`, `suffixIcon`, `onSubmitted`.
  - Will add optional `enabled = true` and optional `onChanged` and pass them to `TextField`.
- `lib/l10n/arb/app_en.arb`
  - Add `loginDemoCredentialsTitle`, `loginDemoCredentialsDescription`, `useDemoCredentials`, `passwordRequired`.
  - Revise `loginFailed` to `Login failed. Check your credentials and try again.`
- `lib/l10n/arb/app_vi.arb`
  - Add Vietnamese translations for the same new keys.
  - Revise `loginFailed` to `Đăng nhập không thành công. Vui lòng kiểm tra thông tin đăng nhập và thử lại.`
- `lib/l10n/generated/app_localizations.dart`
- `lib/l10n/generated/app_localizations_en.dart`
- `lib/l10n/generated/app_localizations_vi.dart`
  - Regenerate only through `fvm flutter gen-l10n`.
- `docs/product/PRODUCT.md`
  - Replace stale temporary Login bypass statement with verified demo-auth-flow wording.
- `docs/product/USER_FLOWS.md`
  - Update only Auth/Session flow and alternatives.

### Test Files Expected To Change

- `test/features/authentication/presentation/login_page_test.dart`
  - Replace old bypass expectations and add Login widget behavior, validation, loading, rendered-state, and accessibility coverage.
- `test/features/authentication/presentation/bloc/login_bloc_test.dart`
  - New file for focused `LoginValidationActivated`, `LoginFailureCleared`, and Login success/failure regression coverage.
- `test/app/router/app_router_test.dart`
  - Add one focused unauthenticated Login -> real demo credentials -> `LoginBloc` / session -> Home shell proof.

### Interfaces Confirmed From Repository Inspection

- `EmailValidator.validate(String value) -> EmailValidationError?`
  - Errors: `EmailValidationError.empty`, `EmailValidationError.invalid`.
- `PasswordValidator.validate(String value) -> PasswordValidationError?`
  - Errors: `PasswordValidationError.empty`, `tooShort`, `missingLetter`, `missingNumber`.
- `LoginStatus` values: `initial`, `loading`, `success`, `failure`.
- `LoginState.copyWith({LoginStatus? status, bool? obscurePassword, bool? wasSubmitted, AppFailure? failure, AuthenticatedUser? user, bool clearFailure = false, bool clearUser = false})`.
- `LoginSubmitted({required String email, required String password})`.
- `AuthenticationRepository.login({required String email, required String password}) -> Future<Result<AuthSession>>`.
- Demo credentials are `DemoAuthenticationRemoteDataSource.demoEmail == 'demo@nexlingo.app'` and `DemoAuthenticationRemoteDataSource.demoPassword == 'English1'`.
- `AuthenticationRepositoryImpl.login` writes tokens through `TokenManager.writeTokenPair`.
- `LoginPage` already listens for `LoginStatus.success` and dispatches `SessionAuthenticatedDetected(user)` to `SessionBloc`.
- `AppRoutes.login == '/login'`, `AppRoutes.home == '/home'`.
- Router redirect sends `SessionAuthenticated` away from auth routes/splash/onboarding to `AppRoutes.home`.
- `AuthPrimaryButton` already disables `FilledButton.onPressed` when `isLoading` is true.
- `AuthTextField` needs the small `enabled` and `onChanged` compatibility additions for approved loading lock and live validation.

## Task 1: Restore Real Login Submission And Validation Activation

**Files:**
- Modify: `lib/features/authentication/presentation/pages/login_page.dart`
- Modify: `lib/features/authentication/presentation/bloc/login/login_event.dart`
- Modify: `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Regenerate: `lib/l10n/generated/app_localizations.dart`
- Regenerate: `lib/l10n/generated/app_localizations_en.dart`
- Regenerate: `lib/l10n/generated/app_localizations_vi.dart`
- Modify: `test/features/authentication/presentation/login_page_test.dart`
- Modify: `test/app/router/app_router_test.dart`

**Interfaces:**
- Consumes: current `LoginPage(loginBloc: LoginBloc, onRegisterPressed: VoidCallback?)`, `EmailValidator.validate`, `PasswordValidator.validate`, `LoginBloc.add(LoginEvent)`, `LoginSubmitted`, `SessionBloc.state`, `FakeTokenStorage.writeCount`.
- Produces: `LoginValidationActivated extends LoginEvent`, real `_submit(BuildContext, LoginState)` path, `_emailValidationMessage`, `_passwordValidationMessage`, and Login widget/router tests that later tasks extend.

- [ ] **Step 1: Replace the bypass widget test with compiling behavioral RED coverage**

Replace the current `authenticates immediately without field validation` test in `test/features/authentication/presentation/login_page_test.dart` with:

```dart
testWidgets('empty submit activates validation without authenticating', (
  tester,
) async {
  final fixture = await _pumpLoginPage(tester);

  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  expect(find.text('This field is required.'), findsOneWidget);
  expect(find.text('Password is required.'), findsOneWidget);
  expect(fixture.loginBloc.state.wasSubmitted, isTrue);
  expect(fixture.loginBloc.state.status, LoginStatus.initial);
  expect(fixture.loginBloc.state.failure, isNull);
  expect(fixture.storage.writeCount, 0);
  expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
});

testWidgets('valid demo credentials authenticate through LoginBloc', (
  tester,
) async {
  final fixture = await _pumpLoginPage(tester);

  await tester.enterText(
    find.byKey(const Key('loginEmailField')),
    DemoAuthenticationRemoteDataSource.demoEmail,
  );
  await tester.enterText(
    find.byKey(const Key('loginPasswordField')),
    DemoAuthenticationRemoteDataSource.demoPassword,
  );
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  expect(fixture.storage.writeCount, 1);
  expect(fixture.sessionBloc.state, isA<SessionAuthenticated>());
  final state = fixture.sessionBloc.state as SessionAuthenticated;
  expect(state.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
});

testWidgets('password done submits through the same validated path', (
  tester,
) async {
  final fixture = await _pumpLoginPage(tester);

  await tester.enterText(
    find.byKey(const Key('loginEmailField')),
    DemoAuthenticationRemoteDataSource.demoEmail,
  );
  await tester.enterText(
    find.byKey(const Key('loginPasswordField')),
    DemoAuthenticationRemoteDataSource.demoPassword,
  );
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();

  expect(fixture.storage.writeCount, 1);
  expect(fixture.sessionBloc.state, isA<SessionAuthenticated>());
  final state = fixture.sessionBloc.state as SessionAuthenticated;
  expect(state.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
});
```

Change the test helper return type from `Future<SessionBloc>` to `Future<_LoginPageFixture>` and add:

```dart
final class _LoginPageFixture {
  const _LoginPageFixture({
    required this.sessionBloc,
    required this.loginBloc,
    required this.storage,
  });

  final SessionBloc sessionBloc;
  final LoginBloc loginBloc;
  final FakeTokenStorage storage;
}
```

Create the `LoginBloc` in the helper as a local variable:

```dart
final loginBloc = LoginBloc(login: LoginUseCase(repository));
addTearDown(loginBloc.close);
```

Pass that `loginBloc` into `LoginPage`, and return:

```dart
return _LoginPageFixture(
  sessionBloc: sessionBloc,
  loginBloc: loginBloc,
  storage: storage,
);
```

Add the missing import used by these tests:

```dart
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
```

Remove the old `keeps login button enabled during temporary auth bypass` test. Its asserted bypass behavior is the defect this increment removes, and loading/duplicate-submit behavior is covered by Task 4.

- [ ] **Step 2: Add router-level RED proof for real Login -> session -> Home**

In `test/app/router/app_router_test.dart`, add this test near the other router tests:

```dart
testWidgets('demo Login submits through auth flow and reaches Home shell', (
  tester,
) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final storage = FakeTokenStorage();
  final repository = AuthenticationRepositoryImpl.demo(storage);
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  addTearDown(sessionBloc.close);
  addTearDown(themeCubit.close);
  addTearDown(localeCubit.close);
  final dependencies = AppDependencies(
    sessionBloc: sessionBloc,
    themeCubit: themeCubit,
    localeCubit: localeCubit,
    loginUseCase: LoginUseCase(repository),
    registerUseCase: RegisterUseCase(repository),
    verifyOtpUseCase: VerifyOtpUseCase(repository),
    resendOtpUseCase: ResendOtpUseCase(repository),
    logoutUseCase: LogoutUseCase(repository),
    restoreSessionUseCase: RestoreSessionUseCase(repository),
  );
  final router = createAppRouter(dependencies);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    BlocProvider<SessionBloc>.value(
      value: sessionBloc,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  sessionBloc.add(const SessionRestorationRequested());
  await tester.pumpAndSettle();

  expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
  expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
  expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
  expect(
    tester.widget<TextField>(find.byKey(const Key('loginEmailField'))).controller?.text,
    isEmpty,
  );
  expect(
    tester.widget<TextField>(find.byKey(const Key('loginPasswordField'))).controller?.text,
    isEmpty,
  );

  await tester.enterText(
    find.byKey(const Key('loginEmailField')),
    DemoAuthenticationRemoteDataSource.demoEmail,
  );
  await tester.enterText(
    find.byKey(const Key('loginPasswordField')),
    DemoAuthenticationRemoteDataSource.demoPassword,
  );
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  expect(storage.writeCount, 1);
  expect(sessionBloc.state, isA<SessionAuthenticated>());
  final state = sessionBloc.state as SessionAuthenticated;
  expect(state.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
  expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
});
```

Add imports if they are missing: `SessionRestorationRequested`, `ThemeCubit`, `ThemeModeStorage`, `LocaleCubit`, `LocaleStorage`, `FakeTokenStorage`, `FakeOnboardingRepository`, `AuthenticationRepositoryImpl`, `LoginUseCase`, `RegisterUseCase`, `VerifyOtpUseCase`, `ResendOtpUseCase`, `LogoutUseCase`, `RestoreSessionUseCase`, `DemoAuthenticationRemoteDataSource`, `AppTheme`, `AppLocalizations`, `SharedPreferences`.

- [ ] **Step 3: Run RED tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "empty submit activates validation without authenticating"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "valid demo credentials authenticate through LoginBloc"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "password done submits through the same validated path"
fvm flutter test test/app/router/app_router_test.dart --plain-name "demo Login submits through auth flow and reaches Home shell"
```

Expected behavioral RED:

- The empty-submit test fails because the current `_submit` bypass authenticates a temporary local user and never activates validation.
- The valid-demo test fails because `FakeTokenStorage.writeCount` stays `0` and the session user is `temporary@nexlingo.local`.
- The password-done test fails for the same reason as the valid-demo button test: the current bypass authenticates without writing the demo-auth token/session through `LoginBloc`.
- The router proof fails because the router may reach Home through the bypass, but storage is not written and the authenticated user is not the demo auth user.

- [ ] **Step 4: Add localization required for validation**

In `lib/l10n/arb/app_en.arb`, add:

```json
"passwordRequired": "Password is required."
```

In `lib/l10n/arb/app_vi.arb`, add:

```json
"passwordRequired": "Vui lòng nhập mật khẩu."
```

Run:

```bash
fvm flutter gen-l10n
```

Expected: generated `AppLocalizations.passwordRequired` exists in `app_localizations.dart`, `app_localizations_en.dart`, and `app_localizations_vi.dart`.

- [ ] **Step 5: Add validation activation event**

In `login_event.dart`, add:

```dart
final class LoginValidationActivated extends LoginEvent {
  const LoginValidationActivated();
}
```

In `login_bloc.dart`, register and implement:

```dart
on<LoginValidationActivated>(_onValidationActivated);
```

```dart
void _onValidationActivated(
  LoginValidationActivated event,
  Emitter<LoginState> emit,
) {
  if (state.wasSubmitted) {
    return;
  }
  emit(state.copyWith(wasSubmitted: true));
}
```

Keep `LoginSubmitted` setting `wasSubmitted: true` defensively.

- [ ] **Step 6: Replace the temporary bypass with shared validated submission**

In `login_page.dart`:

- Remove the `AuthenticatedUser` import.
- Remove `_temporaryLoginBypassUser`.
- Remove the direct `SessionBloc` dispatch from `_submit`.
- Change password `onSubmitted` and Login button `onPressed` to call the same submit helper with the current `LoginState`.

Add private helpers inside `_LoginForm`:

```dart
String? _emailValidationMessage(BuildContext context, LoginState state) {
  if (!state.wasSubmitted) {
    return null;
  }
  return switch (EmailValidator.validate(emailController.text)) {
    EmailValidationError.empty => context.l10n.requiredField,
    EmailValidationError.invalid => context.l10n.invalidEmail,
    null => null,
  };
}

String? _passwordValidationMessage(BuildContext context, LoginState state) {
  if (!state.wasSubmitted) {
    return null;
  }
  return switch (PasswordValidator.validate(passwordController.text)) {
    PasswordValidationError.empty => context.l10n.passwordRequired,
    PasswordValidationError.tooShort ||
    PasswordValidationError.missingLetter ||
    PasswordValidationError.missingNumber => context.l10n.invalidPassword,
    null => null,
  };
}

void _submit(BuildContext context, LoginState state) {
  if (state.status == LoginStatus.loading) {
    return;
  }

  final loginBloc = context.read<LoginBloc>()
    ..add(const LoginValidationActivated());
  final emailError = EmailValidator.validate(emailController.text);
  final passwordError = PasswordValidator.validate(passwordController.text);
  if (emailError != null || passwordError != null) {
    return;
  }

  loginBloc.add(
    LoginSubmitted(
      email: emailController.text,
      password: passwordController.text,
    ),
  );
}
```

Use those helpers for `AuthTextField.errorText`.

- [ ] **Step 7: Run GREEN verification for Task 1**

Run:

```bash
fvm dart format lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/bloc/login/login_event.dart lib/features/authentication/presentation/bloc/login/login_bloc.dart test/features/authentication/presentation/login_page_test.dart test/app/router/app_router_test.dart
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "empty submit activates validation without authenticating"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "valid demo credentials authenticate through LoginBloc"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "password done submits through the same validated path"
fvm flutter test test/app/router/app_router_test.dart --plain-name "demo Login submits through auth flow and reaches Home shell"
```

Expected PASS:

- Empty submit shows `requiredField` and `passwordRequired`.
- Invalid submit leaves `LoginBloc` at `LoginStatus.initial` with `wasSubmitted == true`, `failure == null`, no token write, and no authenticated session.
- Valid demo credentials write tokens and authenticate `demo@nexlingo.app`.
- Password keyboard done writes tokens and authenticates `demo@nexlingo.app` through the same submit path.
- Router reaches `AppRoutes.home` through session state, not direct LoginPage navigation.

- [ ] **Step 8: Commit Task 1**

```bash
git add lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/bloc/login/login_event.dart lib/features/authentication/presentation/bloc/login/login_bloc.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/login_page_test.dart test/app/router/app_router_test.dart
git commit -m "feat: route login through auth flow"
```

## Task 2: Add Truthful Demo Credential Guidance And Remove Unsupported Forgot Password

**Files:**
- Modify: `lib/features/authentication/presentation/pages/login_page.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Regenerate: `lib/l10n/generated/app_localizations.dart`
- Regenerate: `lib/l10n/generated/app_localizations_en.dart`
- Regenerate: `lib/l10n/generated/app_localizations_vi.dart`
- Modify: `test/features/authentication/presentation/login_page_test.dart`

**Interfaces:**
- Consumes: Task 1 `_LoginForm`, current controllers, `AuthPrimaryButton`, existing Create account callback.
- Produces: private `_DemoCredentialHint`, keys `loginDemoCredentialHint` and `useDemoCredentialsButton`, private `_useDemoCredentials` action, ARB keys `loginDemoCredentialsTitle`, `loginDemoCredentialsDescription`, `useDemoCredentials`.

- [ ] **Step 1: Write RED tests for demo hint, autofill, and forgot-password absence**

In `login_page_test.dart`, add:

```dart
testWidgets('shows empty fields and localized demo credential guidance', (
  tester,
) async {
  await _pumpLoginPage(tester);

  expect(
    tester.widget<TextField>(find.byKey(const Key('loginEmailField'))).controller?.text,
    isEmpty,
  );
  expect(
    tester.widget<TextField>(find.byKey(const Key('loginPasswordField'))).controller?.text,
    isEmpty,
  );
  expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
  expect(find.text('Demo test account'), findsOneWidget);
  expect(find.textContaining(DemoAuthenticationRemoteDataSource.demoEmail), findsOneWidget);
  expect(find.textContaining(DemoAuthenticationRemoteDataSource.demoPassword), findsOneWidget);
  expect(find.byKey(const Key('useDemoCredentialsButton')), findsOneWidget);
  expect(find.text('Forgot password?'), findsNothing);
});

testWidgets('Use demo credentials overwrites fields without authenticating', (
  tester,
) async {
  final fixture = await _pumpLoginPage(tester);

  await tester.enterText(find.byKey(const Key('loginEmailField')), 'edited@example.com');
  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'Edited123');
  await tester.tap(find.byKey(const Key('useDemoCredentialsButton')));
  await tester.pump();

  expect(
    tester.widget<TextField>(find.byKey(const Key('loginEmailField'))).controller?.text,
    DemoAuthenticationRemoteDataSource.demoEmail,
  );
  expect(
    tester.widget<TextField>(find.byKey(const Key('loginPasswordField'))).controller?.text,
    DemoAuthenticationRemoteDataSource.demoPassword,
  );
  expect(fixture.storage.writeCount, 0);
  expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
});
```

Keep the existing Create account test and update it to still tap `Create an account`.

- [ ] **Step 2: Run RED tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "shows empty fields and localized demo credential guidance"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "Use demo credentials overwrites fields without authenticating"
```

Expected behavioral RED:

- Demo hint and autofill button are absent.
- Forgot password is still present.

- [ ] **Step 3: Add localized demo guidance keys**

In `app_en.arb`, add:

```json
"loginDemoCredentialsTitle": "Demo test account",
"loginDemoCredentialsDescription": "This build uses demo authentication. Use the demo account below to sign in.",
"useDemoCredentials": "Use demo credentials"
```

In `app_vi.arb`, add:

```json
"loginDemoCredentialsTitle": "Tài khoản thử nghiệm",
"loginDemoCredentialsDescription": "Bản dựng này dùng xác thực demo. Hãy dùng tài khoản demo bên dưới để đăng nhập.",
"useDemoCredentials": "Dùng thông tin demo"
```

Run:

```bash
fvm flutter gen-l10n
```

- [ ] **Step 4: Implement the private demo hint**

In `login_page.dart`, add private constants near the top:

```dart
const String _demoEmail = 'demo@nexlingo.app';
const String _demoPassword = 'English1';
```

Add `_DemoCredentialHint` in the same file:

```dart
final class _DemoCredentialHint extends StatelessWidget {
  const _DemoCredentialHint({required this.onUseDemoCredentials});

  final VoidCallback? onUseDemoCredentials;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return DecoratedBox(
      key: const Key('loginDemoCredentialHint'),
      decoration: BoxDecoration(
        color: AppColors.informationBackground,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.information.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.info_outline, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    context.l10n.loginDemoCredentialsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              context.l10n.loginDemoCredentialsDescription,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text('${context.l10n.emailLabel}: $_demoEmail', style: theme.textTheme.bodySmall),
            Text('${context.l10n.passwordLabel}: $_demoPassword', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.space2),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('useDemoCredentialsButton'),
                onPressed: onUseDemoCredentials,
                child: Text(context.l10n.useDemoCredentials),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

In `_LoginForm`, insert it after `loginFormDescription` and before email:

```dart
const SizedBox(height: AppSpacing.space4),
_DemoCredentialHint(
  onUseDemoCredentials: () => _useDemoCredentials(),
),
const SizedBox(height: AppSpacing.space6),
```

Add `_useDemoCredentials`:

```dart
void _useDemoCredentials() {
  emailController.text = _demoEmail;
  passwordController.text = _demoPassword;
}
```

Remove the forgot-password `Align` / `TextButton` block entirely.

- [ ] **Step 5: Run GREEN verification for Task 2**

Run:

```bash
fvm dart format lib/features/authentication/presentation/pages/login_page.dart test/features/authentication/presentation/login_page_test.dart
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "shows empty fields and localized demo credential guidance"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "Use demo credentials overwrites fields without authenticating"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "renders redesigned login fields without social login"
```

Expected PASS:

- Demo guidance is visible.
- Demo values are visible.
- Autofill overwrites both fields and does not authenticate.
- Forgot password is absent.
- Create account callback remains functional in the existing test.

- [ ] **Step 6: Commit Task 2**

```bash
git add lib/features/authentication/presentation/pages/login_page.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/login_page_test.dart
git commit -m "feat: add demo login guidance"
```

## Task 3: Add Live Validation Rebuilds

**Files:**
- Modify: `lib/features/authentication/presentation/pages/login_page.dart`
- Modify: `lib/features/authentication/presentation/widgets/auth_text_field.dart`
- Modify: `test/features/authentication/presentation/login_page_test.dart`

**Interfaces:**
- Consumes: `LoginValidationActivated`, controller-owned credentials, `EmailValidator`, `PasswordValidator`, Task 2 demo hint.
- Produces: `AuthTextField.onChanged`, stateful `_LoginForm`, and live validation after first submit attempt.

- [ ] **Step 1: Write RED tests for quiet-before-submit and live validation**

Add to `login_page_test.dart`:

```dart
testWidgets('keeps validation quiet until first submit then updates live', (
  tester,
) async {
  await _pumpLoginPage(tester);

  await tester.enterText(find.byKey(const Key('loginEmailField')), 'bad');
  await tester.enterText(find.byKey(const Key('loginPasswordField')), '');
  await tester.pump();
  expect(find.text('Enter a valid email address.'), findsNothing);
  expect(find.text('Password is required.'), findsNothing);

  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();
  expect(find.text('Enter a valid email address.'), findsOneWidget);
  expect(find.text('Password is required.'), findsOneWidget);

  await tester.enterText(find.byKey(const Key('loginEmailField')), 'demo@nexlingo.app');
  await tester.pump();
  expect(find.text('Enter a valid email address.'), findsNothing);

  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'short1');
  await tester.pump();
  expect(
    find.text('Use at least 8 characters with letters and numbers.'),
    findsOneWidget,
  );

  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'English1');
  await tester.pump();
  expect(find.text('Password is required.'), findsNothing);
  expect(
    find.text('Use at least 8 characters with letters and numbers.'),
    findsNothing,
  );
});
```

- [ ] **Step 2: Run RED tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps validation quiet until first submit then updates live"
```

Expected behavioral RED:

- Live validation does not update after controller edits because `_LoginForm` is stateless and `AuthTextField` has no edit callback.

- [ ] **Step 3: Add `onChanged` to `AuthTextField`**

In `auth_text_field.dart`, add:

```dart
this.onChanged,
```

Add field:

```dart
final ValueChanged<String>? onChanged;
```

Pass to `TextField`:

```dart
onChanged: onChanged,
```

- [ ] **Step 4: Make `_LoginForm` stateful for local rebuilds**

In `login_page.dart`, change `_LoginForm extends StatelessWidget` to a `StatefulWidget` plus `_LoginFormState`.

Move the existing controller/callback fields onto `widget` inside the state. Add:

```dart
void _onCredentialEdited(BuildContext context) {
  if (context.read<LoginBloc>().state.wasSubmitted) {
    setState(() {});
  }
}
```

Pass to both fields:

```dart
onChanged: (_) => _onCredentialEdited(context),
```

Keep credential values in `widget.emailController` and `widget.passwordController`. Do not store email/password in `LoginBloc`.

- [ ] **Step 5: Run GREEN verification for Task 3**

Run:

```bash
fvm dart format lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/widgets/auth_text_field.dart test/features/authentication/presentation/login_page_test.dart
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps validation quiet until first submit then updates live"
```

Expected PASS:

- Validation remains quiet before first submit.
- Validation activates on submit and updates live.

- [ ] **Step 6: Commit Task 3**

```bash
git add lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/widgets/auth_text_field.dart test/features/authentication/presentation/login_page_test.dart
git commit -m "feat: validate login form live after submit"
```

## Task 4: Preserve Failure Semantics And Lock Credentials While Loading

**Files:**
- Modify: `lib/features/authentication/presentation/bloc/login/login_event.dart`
- Modify: `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
- Modify: `lib/features/authentication/presentation/pages/login_page.dart`
- Modify: `lib/features/authentication/presentation/widgets/auth_text_field.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Regenerate: `lib/l10n/generated/app_localizations.dart`
- Regenerate: `lib/l10n/generated/app_localizations_en.dart`
- Regenerate: `lib/l10n/generated/app_localizations_vi.dart`
- Modify: `test/features/authentication/presentation/login_page_test.dart`
- Create: `test/features/authentication/presentation/bloc/login_bloc_test.dart`

**Interfaces:**
- Consumes: `LoginState.failure`, `LoginStatus.failure`, `LoginStatus.loading`, `LoginState.copyWith(clearFailure: true)`, Task 3 `AuthTextField.onChanged`.
- Produces: `LoginFailureCleared`, `AuthTextField.enabled`, generic localized failure copy, loading edit/autofill lock, focused LoginBloc regression tests.

- [ ] **Step 1: Write RED widget tests for generic failure clearing and loading lock**

Add to `login_page_test.dart`:

```dart
testWidgets('generic authentication failure clears when credentials change', (
  tester,
) async {
  await _pumpLoginPage(tester);

  await tester.enterText(find.byKey(const Key('loginEmailField')), 'demo@nexlingo.app');
  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'Wrong123');
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  expect(
    find.text('Login failed. Check your credentials and try again.'),
    findsOneWidget,
  );
  expect(find.textContaining('Invalid credentials'), findsNothing);

  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'English1');
  await tester.pump();

  expect(
    find.text('Login failed. Check your credentials and try again.'),
    findsNothing,
  );
});

testWidgets('loading prevents duplicate submit, editing, and demo autofill', (
  tester,
) async {
  final repository = _PendingLoginRepository();
  await _pumpLoginPage(tester, repository: repository);

  await tester.enterText(
    find.byKey(const Key('loginEmailField')),
    DemoAuthenticationRemoteDataSource.demoEmail,
  );
  await tester.enterText(
    find.byKey(const Key('loginPasswordField')),
    DemoAuthenticationRemoteDataSource.demoPassword,
  );
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pump();

  expect(repository.loginCount, 1);
  expect(
    tester.widget<FilledButton>(find.byKey(const Key('loginSubmitButton'))).onPressed,
    isNull,
  );
  expect(tester.widget<TextField>(find.byKey(const Key('loginEmailField'))).enabled, isFalse);
  expect(tester.widget<TextField>(find.byKey(const Key('loginPasswordField'))).enabled, isFalse);
  expect(tester.widget<TextButton>(find.byKey(const Key('useDemoCredentialsButton'))).onPressed, isNull);

  await tester.tap(find.byKey(const Key('loginSubmitButton')), warnIfMissed: false);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.tap(find.byKey(const Key('useDemoCredentialsButton')), warnIfMissed: false);
  await tester.pump();

  expect(repository.loginCount, 1);
  expect(
    tester.widget<TextField>(find.byKey(const Key('loginEmailField'))).controller?.text,
    DemoAuthenticationRemoteDataSource.demoEmail,
  );

  repository.completeSuccess();
  await tester.pumpAndSettle();
});
```

Add these exact imports to `login_page_test.dart` for the pending repository
fixture, unless a previous task already added the same import:

```dart
import 'dart:async';

import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
```

`DemoAuthenticatedUsers` is available from the
`demo_authentication_remote_data_source.dart` import added in Task 1.

Add this test-only repository in the same file:

```dart
final class _PendingLoginRepository implements AuthenticationRepository {
  final Completer<Result<AuthSession>> _loginCompleter =
      Completer<Result<AuthSession>>();
  int loginCount = 0;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    loginCount += 1;
    return _loginCompleter.future;
  }

  void completeSuccess() {
    _loginCompleter.complete(
      const Result<AuthSession>.success(
        AuthSession(
          user: DemoAuthenticatedUsers.learner,
          tokenPair: TokenPair(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
  }

  @override
  Future<void> logout() async {}

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    throw UnimplementedError('register is not used by LoginPage tests.');
  }

  @override
  Future<Result<OtpChallenge>> resendOtp({required String challengeId}) {
    throw UnimplementedError('resendOtp is not used by LoginPage tests.');
  }

  @override
  Future<Result<AuthSession?>> restoreSession() {
    throw UnimplementedError('restoreSession is not used by LoginPage tests.');
  }

  @override
  Future<Result<AuthSession>> refreshSession(String refreshToken) {
    throw UnimplementedError('refreshSession is not used by LoginPage tests.');
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  }) {
    throw UnimplementedError('verifyOtp is not used by LoginPage tests.');
  }
}
```

Update `_pumpLoginPage` to accept `AuthenticationRepository? repository` and use this exact effective-repository pattern:

```dart
final storage = FakeTokenStorage();
final authRepository =
    repository ?? AuthenticationRepositoryImpl.demo(storage);
final loginBloc = LoginBloc(login: LoginUseCase(authRepository));
addTearDown(loginBloc.close);
final sessionBloc = SessionBloc(
  restoreSession: RestoreSessionUseCase(authRepository),
  logout: LogoutUseCase(authRepository),
  onboardingRepository: FakeOnboardingRepository(),
  sessionExpirationNotifier: SessionExpirationNotifier(),
);
```

Pass `loginBloc` into `LoginPage`, keep returning it through `_LoginPageFixture`, and keep returning `storage` for default demo-auth assertions.

Dependency invariant:

- Default helper path: `AuthenticationRepositoryImpl.demo(storage)` is used by both `LoginUseCase` and the `SessionBloc` restore/logout dependencies.
- Injected helper path: the supplied `AuthenticationRepository` is used by both `LoginUseCase` and the `SessionBloc` restore/logout dependencies.

Do not pass nullable `repository` directly into `RestoreSessionUseCase`, `LogoutUseCase`, or `LoginUseCase`; resolve one non-null `authRepository` and use that same instance across the complete auth/session test fixture.

- [ ] **Step 2: Run RED widget tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "generic authentication failure clears when credentials change"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "loading prevents duplicate submit, editing, and demo autofill"
```

Expected behavioral RED:

- Current `loginFailed` copy differs from the approved generic copy.
- Editing fields does not clear `LoginState.failure`.
- `AuthTextField` does not expose `enabled`, so fields remain editable during loading after the compatibility hook is added to the test expectation.
- `Use demo credentials` remains enabled during loading until production locks it.
- Duplicate Login button submission may already be prevented by the existing `AuthPrimaryButton` loading behavior; if that assertion passes before implementation, keep it as regression coverage while the editable fields and enabled demo autofill provide the Task 4 loading-lock RED.

- [ ] **Step 3: Add generic failure copy**

In `app_en.arb`, replace `loginFailed` with:

```json
"loginFailed": "Login failed. Check your credentials and try again."
```

In `app_vi.arb`, replace `loginFailed` with:

```json
"loginFailed": "Đăng nhập không thành công. Vui lòng kiểm tra thông tin đăng nhập và thử lại."
```

Run:

```bash
fvm flutter gen-l10n
```

- [ ] **Step 4: Add `LoginFailureCleared` and preserve AppFailure semantics**

In `login_event.dart`, add:

```dart
final class LoginFailureCleared extends LoginEvent {
  const LoginFailureCleared();
}
```

In `login_bloc.dart`, register:

```dart
on<LoginFailureCleared>(_onFailureCleared);
```

Add:

```dart
void _onFailureCleared(
  LoginFailureCleared event,
  Emitter<LoginState> emit,
) {
  if (state.status != LoginStatus.failure && state.failure == null) {
    return;
  }
  emit(state.copyWith(status: LoginStatus.initial, clearFailure: true));
}
```

Do not alter `_onSubmitted` failure mapping beyond keeping:

```dart
emit(
  state.copyWith(
    status: LoginStatus.failure,
    failure: failure,
    clearUser: true,
  ),
);
```

- [ ] **Step 5: Add loading lock support to `AuthTextField`**

In `auth_text_field.dart`, add:

```dart
this.enabled = true,
```

Add field:

```dart
final bool enabled;
```

Pass to `TextField`:

```dart
enabled: enabled,
```

- [ ] **Step 6: Wire failure clear and loading locks in LoginPage**

In `_LoginFormState`, update credential edit handling:

```dart
void _onCredentialEdited(BuildContext context) {
  final loginBloc = context.read<LoginBloc>();
  final state = loginBloc.state;
  if (state.status == LoginStatus.failure || state.failure != null) {
    loginBloc.add(const LoginFailureCleared());
  }
  if (state.wasSubmitted) {
    setState(() {});
  }
}
```

In `_useDemoCredentials`, accept `BuildContext context` and clear failure once:

```dart
void _useDemoCredentials(BuildContext context) {
  final loginBloc = context.read<LoginBloc>();
  final state = loginBloc.state;
  if (state.status == LoginStatus.failure || state.failure != null) {
    loginBloc.add(const LoginFailureCleared());
  }
  emailController.text = _demoEmail;
  passwordController.text = _demoPassword;
  if (state.wasSubmitted) {
    setState(() {});
  }
}
```

Set loading state once in the builder:

```dart
final isLoading = state.status == LoginStatus.loading;
```

Pass to email/password fields:

```dart
enabled: !isLoading,
```

Before passing loading state to the demo hint, extend `_DemoCredentialHint`:

```dart
const _DemoCredentialHint({
  required this.onUseDemoCredentials,
  required this.enabled,
});

final VoidCallback? onUseDemoCredentials;
final bool enabled;
```

and update its button:

```dart
onPressed: enabled ? onUseDemoCredentials : null,
```

Pass to demo hint:

```dart
enabled: !isLoading,
onUseDemoCredentials: () => _useDemoCredentials(context),
```

Keep password visibility toggle enabled only if it does not edit credential values or dispatch submit events.

- [ ] **Step 7: Add focused LoginBloc regression tests after the events exist**

Create `test/features/authentication/presentation/bloc/login_bloc_test.dart`:

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('LoginBloc', () {
    blocTest<LoginBloc, LoginState>(
      'LoginValidationActivated sets wasSubmitted without authentication state',
      build: () => LoginBloc(
        login: LoginUseCase(AuthenticationRepositoryImpl.demo(FakeTokenStorage())),
      ),
      act: (bloc) => bloc.add(const LoginValidationActivated()),
      expect: () => <LoginState>[
        const LoginState.initial().copyWith(wasSubmitted: true),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginFailureCleared clears stored failure and preserves validation state',
      build: () => LoginBloc(
        login: LoginUseCase(AuthenticationRepositoryImpl.demo(FakeTokenStorage())),
      ),
      seed: () => const LoginState.initial().copyWith(
        status: LoginStatus.failure,
        wasSubmitted: true,
        obscurePassword: false,
        failure: AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Invalid credentials',
        ),
      ),
      act: (bloc) => bloc.add(const LoginFailureCleared()),
      expect: () => <LoginState>[
        const LoginState.initial().copyWith(
          wasSubmitted: true,
          obscurePassword: false,
        ),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginSubmitted succeeds through LoginUseCase',
      build: () => LoginBloc(
        login: LoginUseCase(AuthenticationRepositoryImpl.demo(FakeTokenStorage())),
      ),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          email: DemoAuthenticationRemoteDataSource.demoEmail,
          password: DemoAuthenticationRemoteDataSource.demoPassword,
        ),
      ),
      expect: () => <Matcher>[
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.loading)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue),
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.success)
            .having((state) => state.user?.email, 'user.email', DemoAuthenticationRemoteDataSource.demoEmail),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginSubmitted stores repository failure without replacing AppFailure',
      build: () => LoginBloc(
        login: LoginUseCase(AuthenticationRepositoryImpl.demo(FakeTokenStorage())),
      ),
      act: (bloc) => bloc.add(
        const LoginSubmitted(email: 'demo@nexlingo.app', password: 'Wrong123'),
      ),
      expect: () => <Matcher>[
        isA<LoginState>().having((state) => state.status, 'status', LoginStatus.loading),
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.failure)
            .having((state) => state.failure?.code, 'failure.code', AppErrorCode.unauthorized)
            .having((state) => state.failure?.message, 'failure.message', 'Invalid credentials'),
      ],
    );
  });
}
```

- [ ] **Step 8: Run GREEN verification for Task 4**

Run:

```bash
fvm dart format lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/bloc/login/login_event.dart lib/features/authentication/presentation/bloc/login/login_bloc.dart lib/features/authentication/presentation/widgets/auth_text_field.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "generic authentication failure clears when credentials change"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "loading prevents duplicate submit, editing, and demo autofill"
fvm flutter test test/features/authentication/presentation/bloc/login_bloc_test.dart
```

Expected PASS:

- UI uses generic localized `loginFailed` copy.
- Underlying `AppFailure` remains in `LoginState.failure`.
- Editing a credential clears stale form-level failure.
- Loading disables duplicate submit, email/password editing, and demo autofill.
- LoginBloc event tests pass.

- [ ] **Step 9: Commit Task 4**

```bash
git add lib/features/authentication/presentation/pages/login_page.dart lib/features/authentication/presentation/bloc/login/login_event.dart lib/features/authentication/presentation/bloc/login/login_bloc.dart lib/features/authentication/presentation/widgets/auth_text_field.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/bloc/login_bloc_test.dart
git commit -m "feat: handle login failure and loading states"
```

## Task 5: Add Rendered-State, Responsive, And Accessibility Coverage

**Files:**
- Modify: `test/features/authentication/presentation/login_page_test.dart`
- Modify: `lib/features/authentication/presentation/pages/login_page.dart` only if semantics verification shows the form-level failure is not discoverable or is duplicated.

**Interfaces:**
- Consumes: Task 2 demo hint, Task 3 live validation, Task 4 loading/failure states.
- Produces: widget-rendered verification for normal, validation, auth failure, loading, narrow phone, large text, tablet width, and semantics/accessibility.

- [ ] **Step 1: Add rendered-state tests that compile against current test helpers**

Add to `login_page_test.dart`:

```dart
testWidgets('renders normal Login state without unsupported affordances', (
  tester,
) async {
  await _pumpLoginPage(tester, viewSize: const Size(390, 844));

  expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
  expect(find.byKey(const Key('useDemoCredentialsButton')), findsOneWidget);
  expect(find.byKey(const Key('loginSubmitButton')), findsOneWidget);
  expect(find.text('Create an account'), findsOneWidget);
  expect(find.text('Forgot password?'), findsNothing);
});

testWidgets('renders validation and authentication failure states accessibly', (
  tester,
) async {
  final semantics = tester.ensureSemantics();
  addTearDown(semantics.dispose);
  await _pumpLoginPage(tester);

  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();
  expect(find.text('This field is required.'), findsOneWidget);
  expect(find.text('Password is required.'), findsOneWidget);

  await tester.enterText(find.byKey(const Key('loginEmailField')), 'demo@nexlingo.app');
  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'Wrong123');
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  expect(
    find.text('Login failed. Check your credentials and try again.'),
    findsOneWidget,
  );
  expect(
    find.bySemanticsLabel('Login failed. Check your credentials and try again.'),
    findsOneWidget,
  );
});

testWidgets('does not emit Flutter errors on narrow Login states', (
  tester,
) async {
  final errors = <FlutterErrorDetails>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = previousOnError);

  await _pumpLoginPage(tester, viewSize: const Size(320, 568));
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
  await tester.ensureVisible(find.text('Create an account'));

  expect(errors, isEmpty);
});

testWidgets('keeps Login usable with large text scale', (tester) async {
  final errors = <FlutterErrorDetails>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = previousOnError);

  await _pumpLoginPage(
    tester,
    viewSize: const Size(390, 844),
    textScaler: const TextScaler.linear(1.6),
  );

  await tester.ensureVisible(find.byKey(const Key('loginDemoCredentialHint')));
  await tester.ensureVisible(find.byKey(const Key('useDemoCredentialsButton')));
  await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
  await tester.ensureVisible(find.text('Create an account'));

  expect(errors, isEmpty);
});

testWidgets('keeps Login card constrained on tablet width', (tester) async {
  await _pumpLoginPage(tester, viewSize: const Size(1024, 768));

  final buttonSize = tester.getSize(find.byKey(const Key('loginSubmitButton')));
  expect(buttonSize.width, lessThanOrEqualTo(520));
  expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
});
```

Update `_pumpLoginPage` to accept `Size? viewSize`. When supplied, set:

```dart
tester.view.physicalSize = viewSize;
tester.view.devicePixelRatio = 1;
addTearDown(tester.view.resetPhysicalSize);
addTearDown(tester.view.resetDevicePixelRatio);
```

- [ ] **Step 2: Run rendered-state verification tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "renders normal Login state without unsupported affordances"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "renders validation and authentication failure states accessibly"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "does not emit Flutter errors on narrow Login states"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps Login usable with large text scale"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps Login card constrained on tablet width"
```

Expected result:

- These verification tests may PASS immediately if Tasks 1-4 already satisfy the rendered-state requirements.
- If a visual, responsive, or layout assertion fails, inspect the failure and make the smallest scoped correction inside approved Login behavior.
- If only `find.bySemanticsLabel('Login failed. Check your credentials and try again.')` fails, treat that specific failure as the behavioral RED for the minimal semantics/live-region correction in Step 3.
- Do not describe passing verification coverage as a behavioral RED.

- [ ] **Step 3: Add focused semantics only if the semantics assertion fails**

If the rendered-state tests otherwise pass but `find.bySemanticsLabel('Login failed. Check your credentials and try again.')` fails, wrap only the form-level failure text in:

```dart
Semantics(
  liveRegion: true,
  child: Text(
    context.l10n.loginFailed,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  ),
)
```

If the test already passes with one semantic node from `Text`, leave production code unchanged to avoid duplicate announcements.

- [ ] **Step 4: Run GREEN verification for Task 5**

Run:

```bash
fvm dart format lib/features/authentication/presentation/pages/login_page.dart test/features/authentication/presentation/login_page_test.dart
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "renders normal Login state without unsupported affordances"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "renders validation and authentication failure states accessibly"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "does not emit Flutter errors on narrow Login states"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps Login usable with large text scale"
fvm flutter test test/features/authentication/presentation/login_page_test.dart --plain-name "keeps Login card constrained on tablet width"
```

Expected PASS:

- Normal, validation, auth failure, narrow phone, large text, and tablet states render without framework/layout errors.
- Forgot password remains absent.
- Failure copy appears visually and in the semantics tree once.

- [ ] **Step 5: Commit Task 5**

```bash
git add test/features/authentication/presentation/login_page_test.dart lib/features/authentication/presentation/pages/login_page.dart
git commit -m "test: cover login rendered states"
```

If `login_page.dart` was not changed in this task, omit it from `git add`.

## Task 6: Narrow Product Source-Of-Truth Updates

**Files:**
- Modify: `docs/product/PRODUCT.md`
- Modify: `docs/product/USER_FLOWS.md`

**Interfaces:**
- Consumes: verified behavior from Tasks 1-5.
- Produces: updated product docs that no longer claim `LoginPage` comments out backend submission or authenticates a hard-coded temporary local user.

- [ ] **Step 1: Run documentation RED check**

Run:

```bash
rg -n "comments out backend submission|hard-coded temporary local user|temporary login bypass" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
```

Expected documentation RED: `docs/product/PRODUCT.md` still contains the stale temporary bypass statement.

- [ ] **Step 2: Update `PRODUCT.md` narrowly**

Replace the current line:

```md
- Authentication currently has two implementation layers: a deterministic demo authentication backend/data source exists, while `LoginPage` currently comments out backend submission and authenticates a hard-coded temporary local user. Both are implementation state, not permanent production authentication policy.
```

with:

```md
- Authentication currently uses a deterministic demo authentication implementation. `LoginPage` submits through the existing `LoginBloc` / `LoginUseCase` / repository flow, successful Login establishes the existing authenticated session, and the documented demo credentials are implementation/demo behavior rather than permanent production authentication policy.
```

Keep the existing Product Ambiguity line:

```md
- Treat the current demo authentication backend as implementation state, not permanent production authentication policy.
```

- [ ] **Step 3: Update only Auth/Session in `USER_FLOWS.md`**

Replace the Auth/Session flow block with:

```md
Flow:
App launch -> splash/session restoration -> onboarding when required -> auth route when unauthenticated -> Login local validation -> LoginBloc/LoginUseCase submission -> authentication success -> authenticated session -> router/session redirect to authenticated shell -> logout returns to auth flow.

Applicable alternatives: session restoring, onboarding completion in progress, session expired, unknown route, local Login validation failure, Login loading/submission, Login authentication failure, stale Login authentication failure cleared by credential edit.
```

Do not add demo credentials as permanent business requirements.

- [ ] **Step 4: Run documentation GREEN check**

Run:

```bash
if rg -n "comments out backend submission|hard-coded temporary local user|temporary login bypass" docs/product/PRODUCT.md docs/product/USER_FLOWS.md; then
  echo "Stale Login bypass wording is still present." >&2
  exit 1
else
  status=$?
  [ "$status" -eq 1 ] || exit "$status"
fi

rg -n "LoginBloc/LoginUseCase|Login local validation|authentication failure" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
```

Expected PASS:

- The absence check exits 0 only when stale Login bypass wording has no matches.
- Second command finds the updated Login flow/product wording.

- [ ] **Step 5: Commit Task 6**

```bash
git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md
git commit -m "docs: update verified login product flow"
```

## Task 7: Final Verification And Whole-Branch Review

**Files:**
- Review all changed files from Tasks 1-6.
- No source file changes should be made in this task unless verification exposes a defect in approved scope.

**Interfaces:**
- Consumes: completed implementation and docs tasks.
- Produces: verified branch ready for `superpowers:finishing-a-development-branch`.

- [ ] **Step 1: Verify localization generation**

Run:

```bash
fvm flutter gen-l10n
git diff --exit-code -- lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart
```

Expected PASS: generation leaves generated localization files unchanged after committed ARB updates.

- [ ] **Step 2: Verify generated files are current**

Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
git diff --exit-code
```

Expected PASS: build_runner does not modify generated files. If this command changes unrelated generated files, inspect whether the change is inherited/generated drift before touching anything outside approved Login scope.

- [ ] **Step 3: Verify formatting**

Run:

```bash
fvm dart format --output=none --set-exit-if-changed .
```

Expected PASS: no formatting changes required.

- [ ] **Step 4: Verify analyzer**

Run:

```bash
fvm flutter analyze
```

Expected PASS: analyzer reports no issues.

- [ ] **Step 5: Verify focused tests**

Run:

```bash
fvm flutter test test/features/authentication/presentation/login_page_test.dart
fvm flutter test test/features/authentication/presentation/bloc/login_bloc_test.dart
fvm flutter test test/app/router/app_router_test.dart --plain-name "demo Login submits through auth flow and reaches Home shell"
```

Expected PASS: Login widget tests, LoginBloc tests, and router Login proof pass.

- [ ] **Step 6: Verify full test suite**

Run:

```bash
fvm flutter test
```

Expected PASS: full Flutter test suite passes.

- [ ] **Step 7: Verify diff hygiene**

Run:

```bash
test -n "$IMPLEMENTATION_BASE"
git merge-base --is-ancestor "$IMPLEMENTATION_BASE" HEAD
git diff --name-only "$IMPLEMENTATION_BASE"...HEAD
git diff --check "$IMPLEMENTATION_BASE"...HEAD
git diff --check
git status --short
```

Expected PASS:

- `IMPLEMENTATION_BASE` is set to the SHA recorded before implementation work began.
- The recorded base is an ancestor of `HEAD`.
- The changed-file list is limited to the approved Login implementation, Login tests, Login-related localization/generated localization, and the two approved product docs.
- The committed implementation range since `IMPLEMENTATION_BASE` contains no whitespace errors.
- No unrelated Register, OTP, backend/API, token/session model, router contract, package, workflow, platform, or pronunciation files appear.
- The current working-tree diff contains no whitespace errors.
- `git status --short` is clean after all commits.

- [ ] **Step 8: Perform rendered-state review**

Record results from widget-rendered evidence:

- normal Login at `390x844`;
- local validation state;
- auth failure state;
- loading/submitting state from `_PendingLoginRepository`;
- narrow phone at approximately `320x568`;
- large text with `TextScaler.linear(1.6)`;
- tablet at approximately `1024x768`.

If no live emulator/device target is available, report that limitation and cite widget-rendered tests instead. Do not claim live visual correctness without live rendered evidence.

- [ ] **Step 9: Whole-branch review checklist**

Review the final diff against the approved spec:

- Login fields empty by default.
- Login no longer bypasses `LoginBloc`.
- Valid demo credentials go through `LoginBloc`, `LoginUseCase`, `AuthenticationRepositoryImpl.demo`, token write, `SessionBloc`, and router redirect.
- Invalid local input does not dispatch `LoginSubmitted`.
- `LoginState.failure` retains repository/use-case `AppFailure`.
- UI renders generic localized Login failure copy.
- Demo hint is localized, visible, secondary, and does not submit.
- Forgot password is absent.
- Create account remains functional.
- Register, OTP, repository interfaces, DTO/API contracts, token/session models, and router contracts are unchanged.
- Product docs changed only in approved Auth/Login areas.

- [ ] **Step 10: Handle verification defects without placeholder fixes**

If final verification discovers a scoped defect, stop normal completion and
invoke `superpowers:systematic-debugging`.

Use systematic debugging to identify:

- the root cause;
- the exact affected files;
- the owning implementation task or the precise corrective action;
- the exact failed verification command;
- the exact impacted focused tests.

Then return to the owning implementation task, or define a concrete corrective
step using exact file paths and exact impacted tests. Re-run the failed
verification and all impacted focused tests.

Only after the correction is verified may a concrete commit be created using
the actual affected file paths. If final verification finds no defect, Task 7
creates no commit.

## Plan Self-Review Checklist

- Spec coverage: Tasks 1-7 cover real Login submission, validation activation, controller-owned credentials, generic failure UI with preserved `AppFailure`, failure clearing, loading locks, demo guidance/autofill, forgot-password removal, router/session redirect proof, localization, rendered-state review, product docs, and final verification.
- Placeholder scan: The plan contains concrete file paths, commands, event names, key names, test names, expected RED reasons, implementation snippets, and commit messages.
- Type/interface consistency: Event names, `LoginState` fields, validator enum names, repository/use-case names, route names, widget keys, ARB key names, and test helper names match inspected repository interfaces or are introduced explicitly by earlier tasks.
- Task order consistency: Tests that reference missing production events are introduced only after a compiling higher-level RED has driven those events into production code. Lower-level `LoginBloc` regression tests are added after `LoginValidationActivated` and `LoginFailureCleared` exist.
- Boundary ownership: Task 1 owns shared Login button and password keyboard done submission; Task 3 owns only live validation rebuilds; Task 4 owns loading locks for credential fields and demo autofill.
- RED validity: Every claimed RED has a concrete behavioral reason. Task 5 is framed as verification coverage, with only a failing form-level failure semantics assertion treated as a targeted behavioral RED.
- Compile readiness: Test snippets include the imports and interfaces needed for the introduced fixtures, including the pending Login repository helper.
- Boundary proof: Invalid local submit coverage checks `LoginBloc.state.wasSubmitted == true`, `LoginStatus.initial`, `failure == null`, no token write, and no authenticated session so it proves `LoginSubmitted` was not reached.
- Diff hygiene: The plan records `IMPLEMENTATION_BASE="$(git rev-parse main)"` before implementation and verifies final changes against that immutable base.
- Scope control: No task adds packages, backend/API contracts, auth/session model fields, Register/OTP changes, password recovery, social login, shared demo-card component extraction, golden infrastructure, or broad product-doc rewrites.
