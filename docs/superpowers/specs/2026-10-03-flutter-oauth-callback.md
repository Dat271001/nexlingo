# Flutter-Owned OAuth Callback

Approved scope: the user's Flutter-first callback brief. This supersedes the
native bridge section of the September 27 Google auth spec. No applicable
Superpowers specialist skill is installed. Existing auth/session contracts apply.

## Journey And State Contract

Login -> existing HTTPS Google authorization -> englishapp://oauth2/redirect ->
LoginBloc exchange -> SessionBloc -> AccountSetupResolver -> router redirect.
Completed onboarding opens Home; incomplete onboarding resolves server status.
No direct callback navigation to Home, credential persistence changes or new API.

| State | Behavior |
| --- | --- |
| Cold callback | Buffer before startup awaits; skip ordinary session restoration |
| Warm callback | Same Flutter handler, consumed before go_router sees the URL |
| Duplicate code | Silently consume before exchange or session events |
| Missing/invalid code | Existing safe Login error; never exchange |
| Unrelated URI | Leave to normal routing |
| Browser return without callback | Cancel silently after a short delivery grace |
| Network/exchange error | Existing recoverable error; a fresh Google sign-in only |
| Login page recreation | App-owned LoginBloc retains the attempt and completion |
| Disposal | Remove binding observer, cancel timers/listeners, release pending wait |

No app_links/uni_links dependency exists. Reuse Flutter built-in route delivery
and installed url_launcher. Register one observer before startup awaits/router;
both defaultRouteName and route information call handleIncomingOAuthUri. Keep
the code ledger in this app-lifetime adapter, not on a page. Keep one app-level
callback signal subscription and one authentication completion listener.

Remove obsolete native OAuth bridges (no new native business logic). MainActivity
owns the only matching intent filter, uses singleTask and default task affinity.
iOS keeps one englishapp scheme and enables built-in Flutter deep linking.

## Plan

- [x] Inspect native delivery, Flutter auth, session, routing and existing tests.
- [x] Replace native bridge delivery with one Flutter observer and browser adapter.
- [x] Move LoginBloc/completion ownership above routes; preserve session routing.
- [x] Add focused callback/lifecycle/deduplication/router regressions.
- [x] Run format, analyze, focused tests and diff check. No builds/devices/commits.

Native runtime behavior still needs manual Android/iOS QA; Dart tests cannot
prove OS task reuse or browser callback delivery. Reference:
https://docs.flutter.dev/ui/navigation/deep-linking

## Verification Follow-Up

The Home destination test exposed an existing Flutter semantics assertion:
homeMasteryProgress supplied a localized sentence as a numeric progress value.
Move that sentence into semanticsLabel and retain the default numeric value.
This is an accessibility-only correction required to verify OAuth -> Home.

## Task File Manifest

Pre-existing dirty changes in these files are preserved; this list describes only
the callback task, not the entire worktree.

- `lib/app/app.dart`, new `lib/app/authentication_flow.dart`,
  `lib/app/router/app_router.dart`, `lib/bootstrap.dart`.
- `lib/features/authentication/data/data_sources/system_oauth_browser.dart`.
- `lib/features/authentication/domain/entities/oauth_callback.dart`,
  `lib/features/authentication/domain/repositories/oauth_browser.dart`.
- `lib/features/authentication/presentation/bloc/login/login_bloc.dart`,
  `login_event.dart` in the same directory, and `presentation/pages/login_page.dart`.
- `lib/features/home/presentation/home_page.dart`: semantics fix above only,
  plus formatter normalization.
- `test/features/authentication/oauth_flow_test.dart`, new
  `oauth_callback_delivery_test.dart`, `presentation/login_page_test.dart`.
- `test/app/router/app_router_test.dart`, `test/helpers/fakes/fake_oauth_browser.dart`.
- `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`;
  MainActivity restored to plain FlutterActivity and OAuthBrowserActivity removed.
- `ios/Runner/Info.plist`, `AppDelegate.swift`, `SceneDelegate.swift`: enable Flutter
  delivery and remove custom OAuth source while retaining normal plugin registration.
- `README.md` and this spec.

## Results

- Changed Dart formatter: passed.
- OAuth delivery, OAuth integration and Login widget tests: 76 passed.
- Real router cold/warm callbacks across four auth destinations: 8 passed;
  includes single navigation, no back stack and duplicates after success.
- Bootstrap, LoginBloc, SessionBloc, resolver and fast-boot regressions: 86 passed.
- `fvm flutter analyze`: no findings in callback-task files. Exit 1 due to eight
  existing info lints outside scope: seven avoid_dynamic_calls in
  `test/features/profile/profile_external_links_test.dart`, one directives_ordering
  in `test/features/roadmap/presentation/roadmap_page_test.dart`.
- Additional Home tests: 14 passed, 70 failed against obsolete UI expectations
  (removed Rive mascot, homeContentSheet/homeBrand keys and prior stats layout).
  These tests were not rewritten as part of the OAuth task.
- `git diff --check`: passed. Native configuration diffs inspected: one Android
  callback filter on singleTask MainActivity; one iOS scheme with Flutter delivery.
- No builds, emulator, physical device, live OAuth requests, commits or pushes.
  Native task reuse/browser return still requires Android/iOS manual verification.
