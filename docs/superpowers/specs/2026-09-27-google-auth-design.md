# Mobile Google OAuth And Login

Approved scope: user's September 27 brief and supplied OAuth integration guide.
No suitable Superpowers/UI specialist skill is installed. Existing product,
component and fast-boot contracts were inspected. This spec implements that
approved journey, without adding password recovery or changing account setup.

## Screen And State Contract

Login is a keyboard-safe, constrained single-column form. Password remains primary;
Google is outlined secondary. Reuse AuthTextField, AuthPrimaryButton and
NexLingoNotice. One small existing static NexLingoMascot (no native Rive loading),
neutral surfaces, no entry animation, gradient or nested card. No fake Google logo. Register remains the
existing non-authenticating flow. Password recovery has no API, so no fake button.

Idle -> openingBrowser -> waitingForCallback -> exchangingCode -> success/failure.
Cancel is silent. Fields and visibility remain usable during Google auth;
password submission retains its existing field lock. Competing submit/register
actions are disabled. Both methods use the same repository persistence and Login
success listener into SessionBloc/AccountSetupResolver. Known routing never needs
me/status. Unknown routing retains the form while the existing one GET resolves.
Errors remain localized near actions; retry starts a fresh Google flow, never
automatically replays the single-use exchange. Small/large text can scroll.

## Platform And Security

No existing browser/deep-link package exists. Use official AndroidX Custom Tabs
with a small private activity and iOS ASWebAuthenticationSession, exposed through
one feature-owned MethodChannel adapter. No WebView, new OAuth client credentials,
new session repository or overlapping Flutter plugins. Android callback filter
matches englishapp/oauth2/redirect exactly; iOS registers the scheme and validates
host/path before delivery. Flutter router never sees callback query strings.

The native bridge keeps callback only in memory and consumes it once. A boolean
pending-browser marker survives process death (not tokens/code/user data); cold
callback opens Login instead of starting ordinary session restoration. Cancellation
clears the marker. Dart validates URI and UUID and deduplicates callbacks. The
brief's `code=abc` test shorthand is malformed under the official UUID contract.
Backend owns Google state validation; the custom scheme cannot provide universal
link ownership or additional PKCE/state guarantees absent from this API.

Public exchange uses existing auth Dio/extras and shared AuthResponse mapping.
Both documented code=1000 and current success=true envelopes are accepted;
explicit success=false always rejects. Error bodies and codes are never logged.
Tokens/identity/route snapshot retain existing atomic secure persistence and
account-scoped SWR behavior. No stored OAuth code or automatic exchange retry.

## Plan

- [x] Inspect contract, product, auth/session/router/native setup and components.
- [x] Add public exchange/shared completion and secure log coverage.
- [x] Add system-browser bridge, cold callback delivery and explicit Login states.
- [x] Polish Login/localization and add focused responsive/interaction tests.
- [x] Format, analyze, focused auth/router/bootstrap tests, render review/diff check.

No full suite, APK, profile, device test, backend change or git publication.
Native browser behavior and real Google/backend accounts require manual Android
and iOS QA. Documentation references: Android Custom Tabs
https://developer.chrome.com/docs/android/custom-tabs/guide-get-started and Apple
https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession.

## Task File Manifest

The branch already contained unrelated UI/fast-boot work. This is the OAuth task
scope, not a claim that every dirty file belongs to this task. Existing changes
in shared files remain intact.

| Area | Files (relative to repository root) |
| --- | --- |
| Auth API | `lib/features/authentication/data/api/authentication_api.dart`, generated `.g.dart`, `authentication_api_envelopes.dart` |
| Sources | `lib/features/authentication/data/data_sources/authentication_remote_data_source.dart`, `api_authentication_remote_data_source.dart`, `demo_authentication_remote_data_source.dart`, new `system_oauth_browser.dart` |
| Domain/repository | `lib/features/authentication/data/repositories/authentication_repository_impl.dart`, `domain/repositories/authentication_repository.dart`, new `domain/repositories/oauth_browser.dart`, `domain/entities/oauth_callback.dart`, `domain/entities/oauth_failure.dart`, `domain/use_cases/exchange_oauth_code_use_case.dart` (domain paths under `lib/features/authentication/`) |
| Login | `lib/features/authentication/presentation/bloc/login/login_bloc.dart`, `login_event.dart`, `login_state.dart`; `presentation/pages/login_page.dart`; `presentation/widgets/auth_primary_button.dart` |
| Session/bootstrap | `lib/features/authentication/presentation/bloc/session/session_bloc.dart`, `session_event.dart`; `lib/app/app_dependencies.dart`, `lib/app/router/app_router.dart`, `lib/bootstrap.dart` |
| Shared UI/logs | `lib/shared/widgets/nexlingo_primary_button.dart`, `lib/core/network/interceptors/safe_logging_interceptor.dart` |
| Localization | `lib/l10n/arb/app_en.arb`, `app_vi.arb`; `lib/l10n/generated/app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_vi.dart` |
| Android | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/app/nexlingo/MainActivity.kt`, new `OAuthBrowserActivity.kt` |
| iOS | `ios/Runner/AppDelegate.swift`, `SceneDelegate.swift`, `Info.plist` |
| Tests | new `test/features/authentication/oauth_flow_test.dart`, new `test/helpers/fakes/fake_oauth_browser.dart`; `test/features/authentication/presentation/login_page_test.dart`, `change_password_page_test.dart`; `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`; `test/app/router/app_router_test.dart`; `test/core/network/safe_logging_interceptor_test.dart`; `test/helpers/fakes/fake_authentication_repository.dart`; `test/helpers/widget_test_app.dart` |
| Docs | `README.md`, `docs/product/PRODUCT.md`, `docs/product/USER_FLOWS.md`, this spec |

Only AndroidX Browser 1.8.0 is added, to use official Custom Tabs. No Flutter
dependency/lockfile change is needed. The browser adapter remains app-lifetime;
LoginBloc is route-owned and its callback subscription is disposed with the route.

## Final Verification (September 27, 2026)

- `fvm flutter analyze`: PASS, no issues (20.8s).
- Focused selection: PASS 304/304 (1m16s): authentication, router, bootstrap,
  fast-boot, safe logging and shared design-system controls.
- After the final test-only brace/lint correction: OAuth flow PASS 22/22.
- Render selection: PASS 24/24, widths 320/360/390/430, scales 1.0/1.3/1.6,
  English/Vietnamese; 48 top/bottom PNG captures. Samples visually inspected:
  390/1.0 Vietnamese light, 320/1.6 Vietnamese bottom, 430/1.6 Vietnamese dark.
  No clipping or overlap observed in these samples; large text wraps/scrolls.
  Captures use the test font loader and do not certify physical-device typography.
- Changed Dart files formatted; `git diff --check` passed.
- Evidence (ignored): `artifacts/oauth-final-analyze.log`,
  `artifacts/oauth-final-focused.log`, `artifacts/oauth-final-flow-rerun.log`,
  `artifacts/oauth-final-rendered.log`,
  `artifacts/ui-review/google-auth-2026-09-27/`.

The callback/parser/channel tests simulate platform delivery; they are not native
browser integration tests. No Android/iOS compilation, real Google login, APK,
full suite, profiling, physical-device testing or live auth mutation was performed.

## Manual Release Checks

- Confirm backend mobile redirect configuration is exactly
  `englishapp://oauth2/redirect` and HTTPS authorization/exchange are reachable.
- Android: rebuild native app; open Custom Tab/account selector, callback closes
  browser and returns to app, Back/close cancels silently; unavailable browser is
  recoverable. Check warm, background and process-death callback delivery.
- iOS: compile on macOS and verify auth-session presentation, callback dismissal,
  cancellation and cold URL scene delivery. OS termination may end the browser
  session; verify a fresh login remains available instead of assuming it survives.
- Both: existing/new Google accounts, all documented onboarding destinations and
  completed-to-Home, locked/expired codes, network loss, repeated taps/callbacks,
  account switch and normal logout. Never capture codes/tokens in QA logs.
- Check keyboard Next/Done, screen-reader labels/loading announcement, large text,
  light/dark and real system SafeArea. Native lifecycle/build correctness remains
  a release gate, not something the Dart tests prove.
