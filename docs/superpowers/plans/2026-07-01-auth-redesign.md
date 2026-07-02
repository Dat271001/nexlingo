# Auth Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign Login and Register into a premium multilingual auth experience with an indigo header, large rounded auth card, deliberate entrance animation, and preserved authentication behavior.

**Architecture:** Keep business behavior in the existing BLoCs and use cases. Add focused auth presentation widgets under `lib/features/authentication/presentation/widgets/`, update only visual token foundations needed by `docs/design.md`, and update ARB copy for English/Vietnamese. Tests verify behavior, localization, responsive safety, and absence of unsupported social login.

**Tech Stack:** Flutter, Material 3, flutter_bloc, go_router, gen_l10n, widget tests.

---

## File Structure

- Modify `lib/design_system/foundations/app_colors.dart`: add documented color token names while preserving old aliases.
- Modify `lib/design_system/foundations/app_spacing.dart`: add `space*` and screen padding token aliases.
- Modify `lib/design_system/foundations/app_radius.dart`: add documented radius token aliases.
- Modify `lib/design_system/theme/app_theme.dart`: use primary seed and larger button/input radius/height.
- Modify `lib/l10n/arb/app_en.arb` and `lib/l10n/arb/app_vi.arb`: add auth redesign copy.
- Regenerate `lib/l10n/generated/app_localizations*.dart`.
- Create `lib/features/authentication/presentation/widgets/auth_background.dart`: reusable auth page shell.
- Create `lib/features/authentication/presentation/widgets/auth_header.dart`: animated learning header.
- Create `lib/features/authentication/presentation/widgets/auth_card.dart`: animated rounded auth card.
- Create `lib/features/authentication/presentation/widgets/auth_text_field.dart`: tokenized auth input.
- Create `lib/features/authentication/presentation/widgets/auth_primary_button.dart`: tokenized loading primary button.
- Create `lib/features/authentication/presentation/widgets/auth_navigation_prompt.dart`: localized prompt and action.
- Modify `lib/features/authentication/presentation/pages/login_page.dart`: use auth shell/widgets and keep existing LoginBloc behavior.
- Modify `lib/features/authentication/presentation/pages/register_page.dart`: use auth shell/widgets and keep existing RegisterBloc behavior.
- Modify `test/features/authentication/presentation/login_page_test.dart`: add/redesign coverage.
- Modify `test/features/authentication/presentation/register_page_test.dart`: add/redesign coverage.

## Task 1: Red Tests for Login Redesign

**Files:**
- Modify: `test/features/authentication/presentation/login_page_test.dart`

- [ ] **Step 1: Add tests for required fields, prompt, unsupported social login, loading disablement, large text, and keyboard inset.**

Use existing `_pumpLoginPage` and add callback support:

```dart
testWidgets('renders redesigned login fields without social login', (tester) async {
  var registerPressed = false;
  await _pumpLoginPage(tester, onRegisterPressed: () => registerPressed = true);

  expect(find.text('Hello!'), findsOneWidget);
  expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
  expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
  expect(find.text('Continue your English learning path.'), findsWidgets);
  expect(find.text('Or login with'), findsNothing);

  await tester.tap(find.text('Create an account'));
  expect(registerPressed, isTrue);
});
```

Add loading test:

```dart
testWidgets('disables login button while loading', (tester) async {
  await _pumpLoginPage(tester);
  await tester.enterText(find.byKey(const Key('loginEmailField')), 'demo@nexlingo.app');
  await tester.enterText(find.byKey(const Key('loginPasswordField')), 'English1');
  await tester.tap(find.byKey(const Key('loginSubmitButton')));
  await tester.pump();

  final button = tester.widget<FilledButton>(find.byKey(const Key('loginSubmitButton')));
  expect(button.onPressed, isNull);
});
```

Add large text / keyboard-style viewport to responsive sizes list:

```dart
await _pumpLoginPage(
  tester,
  textScaler: const TextScaler.linear(1.6),
  viewInsets: const EdgeInsets.only(bottom: 280),
);
```

- [ ] **Step 2: Run login tests to verify RED.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test test/features/authentication/presentation/login_page_test.dart`

Expected: fail because the new header text/auth shell/social-login absence assertions are not implemented yet or helper signature needs update.

## Task 2: Red Tests for Register Redesign

**Files:**
- Modify: `test/features/authentication/presentation/register_page_test.dart`

- [ ] **Step 1: Add tests for API-supported fields, navigation prompt, terms, and no social login.**

```dart
testWidgets('renders redesigned register fields supported by API only', (tester) async {
  var loginPressed = false;
  await _pumpRegisterPage(tester, onLoginPressed: () => loginPressed = true);

  expect(find.text('Start learning today'), findsOneWidget);
  expect(find.text('Create your account'), findsOneWidget);
  expect(find.text('Full name'), findsOneWidget);
  expect(find.text('Email'), findsOneWidget);
  expect(find.text('Password'), findsOneWidget);
  expect(find.text('Confirm password'), findsOneWidget);
  expect(find.text('I agree to the terms'), findsOneWidget);
  expect(find.text('Or sign up with'), findsNothing);

  await tester.tap(find.text('Already have an account?'));
  expect(loginPressed, isTrue);
});
```

- [ ] **Step 2: Run register tests to verify RED.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test test/features/authentication/presentation/register_page_test.dart`

Expected: fail because the new header text/auth shell is not implemented yet or helper signature needs update.

## Task 3: Design Tokens and Localization

**Files:**
- Modify: `lib/design_system/foundations/app_colors.dart`
- Modify: `lib/design_system/foundations/app_spacing.dart`
- Modify: `lib/design_system/foundations/app_radius.dart`
- Modify: `lib/design_system/theme/app_theme.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Regenerate: `lib/l10n/generated/app_localizations.dart`
- Regenerate: `lib/l10n/generated/app_localizations_en.dart`
- Regenerate: `lib/l10n/generated/app_localizations_vi.dart`

- [ ] **Step 1: Add token aliases and theme defaults.**

Add color names from `docs/design.md`, keep existing aliases, and switch theme seed to `AppColors.primary`. Add spacing/radius token aliases without removing old names.

- [ ] **Step 2: Add ARB keys.**

Add keys:

```json
"loginHeaderTitle": "Hello!",
"loginHeaderSubtitle": "Welcome back to your learning journey.",
"loginFormDescription": "Continue your English learning path.",
"registerHeaderTitle": "Start learning today",
"registerHeaderSubtitle": "Build your English skills one lesson at a time.",
"registerFormDescription": "Create your secure profile and continue to email verification.",
"showPassword": "Show password",
"hidePassword": "Hide password",
"dontHaveAccountPrompt": "Don't have an account?",
"alreadyHaveAccountPrompt": "Already have an account?"
```

Vietnamese equivalents:

```json
"loginHeaderTitle": "Xin chao!",
"loginHeaderSubtitle": "Chao mung ban quay lai voi hanh trinh hoc tap.",
"loginFormDescription": "Tiep tuc lo trinh hoc tieng Anh cua ban.",
"registerHeaderTitle": "Bat dau hoc hom nay",
"registerHeaderSubtitle": "Xay dung ky nang tieng Anh tung bai mot.",
"registerFormDescription": "Tao ho so bao mat va tiep tuc xac minh email.",
"showPassword": "Hien mat khau",
"hidePassword": "An mat khau",
"dontHaveAccountPrompt": "Chua co tai khoan?",
"alreadyHaveAccountPrompt": "Da co tai khoan?"
```

- [ ] **Step 3: Regenerate localization.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat gen-l10n`

Expected: generated localization getters include all new keys.

## Task 4: Auth Presentation Widgets

**Files:**
- Create: `lib/features/authentication/presentation/widgets/auth_background.dart`
- Create: `lib/features/authentication/presentation/widgets/auth_header.dart`
- Create: `lib/features/authentication/presentation/widgets/auth_card.dart`
- Create: `lib/features/authentication/presentation/widgets/auth_text_field.dart`
- Create: `lib/features/authentication/presentation/widgets/auth_primary_button.dart`
- Create: `lib/features/authentication/presentation/widgets/auth_navigation_prompt.dart`

- [ ] **Step 1: Implement focused widgets.**

Use a single page animation passed into `AuthHeader` and `AuthCard`. `AuthTextField` wraps `TextField` with persistent `labelText`, prefix icon, minimum height 54, and optional suffix icon. `AuthPrimaryButton` uses a `FilledButton` with stable loading size.

- [ ] **Step 2: Run tests after widget creation.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test test/features/authentication/presentation/login_page_test.dart test/features/authentication/presentation/register_page_test.dart`

Expected: still fail until pages use widgets.

## Task 5: Redesign Login Page

**Files:**
- Modify: `lib/features/authentication/presentation/pages/login_page.dart`

- [ ] **Step 1: Replace compact/wide old layout with the auth shell.**

Keep `_LoginPageState` controllers and `BlocListener`. Add one `AnimationController`, dispose it, and build `AuthBackground` with localized header and `_LoginForm`.

- [ ] **Step 2: Update `_LoginForm` UI only.**

Use `AuthTextField`, `AuthPrimaryButton`, right-aligned forgot password text button, and `AuthNavigationPrompt`. Keep existing validation, `LoginSubmitted`, password visibility event, and success listener.

- [ ] **Step 3: Run login tests to verify GREEN.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test test/features/authentication/presentation/login_page_test.dart`

Expected: all login page tests pass.

## Task 6: Redesign Register Page

**Files:**
- Modify: `lib/features/authentication/presentation/pages/register_page.dart`

- [ ] **Step 1: Replace old centered form with auth shell.**

Keep controllers, terms state, register listener, and submit event. Add one `AnimationController`, dispose it, and build `AuthBackground`.

- [ ] **Step 2: Update form fields and button.**

Use supported fields only: full name, email, password, confirm password, terms, and primary register button. Keep validation and OTP challenge behavior.

- [ ] **Step 3: Run register tests to verify GREEN.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test test/features/authentication/presentation/register_page_test.dart`

Expected: all register page tests pass.

## Task 7: Verification

**Files:**
- All modified files.

- [ ] **Step 1: Format.**

Run: `.\.fvm\flutter_sdk\bin\dart.bat format .`

Expected: formatter completes successfully.

- [ ] **Step 2: Analyze.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat analyze`

Expected: no analysis errors.

- [ ] **Step 3: Test.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat test`

Expected: all tests pass.

- [ ] **Step 4: Run app.**

Run: `.\.fvm\flutter_sdk\bin\flutter.bat run --flavor development -t lib/main_development.dart`

Expected: app launches. If no device is connected, report that run verification could not be completed.
