# Direct Intro Completion Transition

Historical design: completion-time restoration below is superseded by the
explicit Oct 9 follow-up in [Onboarding Presentation Stability](2026-10-09-onboarding-smooth-transitions.md).
Finish/Skip now opens Login immediately; normal startup restoration is unchanged.

Approved scope: the user's intro-to-login performance brief. Presentation and
router only; SessionBloc, auth repositories, persistence and routing outcomes
remain unchanged. No applicable Superpowers/UI specialist skill is available.

## Journey And Async Classification

Welcome -> Start (persist seen flag) -> three slides -> Finish/Skip -> existing
SessionBloc restoration -> Login without credentials, or existing authenticated
destination. Startup restoration still uses Splash.

- Required: local seen write if not already started; secure session restoration
  and, when routing information is missing, existing account-setup resolution.
  These determine the destination and must not be bypassed by forcing Login.
- Background: no non-critical completion work exists in the inspected path.
  Do not invent tasks, unawaited persistence or speculative asset preloads.
- Root-owned: restoration/resolution already belong to SessionBloc; keep them
  there without modifying events, state, token handling or backend requests.

## Screen Contract

| State | Presentation |
| --- | --- |
| Startup/restore | Existing Splash and root recovery |
| Intro idle | Existing Welcome/slides/actions |
| Intro completion pending | Retain current slide and its CTA-local busy state |
| No session | Direct replacement with Login; no Intro/Splash back entry |
| Valid session | Existing Home/setup destination, no temporary Login |
| Restoration failure | Existing root recovery with retry/logout |
| Login/OAuth/register | Existing local loading and route ownership unchanged |

Freeze intro rendering at its last SessionAppIntroRequired state while the root
resolves the destination. Preserve the existing SessionBloc duplicate guard and
disabled CTA; no page-level navigation or second state-management mechanism.

## Plan

- [x] Inspect root gates, completion/persistence, startup and existing tests.
- [x] Add delayed-restore regression tests and confirm old redirect fails.
- [x] Keep intro stable through restoration/resolution; preserve other gates.
- [x] Format, analyze, focused tests, rendered transition review, diff check.

Existing auth/onboarding visual edits and native branding assets are preserved.
No full suite, device/APK/profile run, commits or pushes.

## Verification

- Regression first failed with actual `/splash` instead of `/intro` during a
  deliberately pending secure-storage read. Finish and Skip now pass, including
  repeated taps, disabled actions, retained slide, direct Login route history,
  no back entry and persistence reread on restoration.
- Delayed authenticated status resolution retains intro, then opens Home without
  exposing Login or clearing credentials. Restoration failures retain the root
  retry/logout recovery. Existing startup Splash tests still pass.
- Focused selection: 180 passed across app_onboarding_page_test.dart,
  app_router_test.dart, session_bloc_test.dart, login_page_test.dart and
  register_page_test.dart using `fvm flutter test ... --reporter expanded --no-pub`.
- Two pre-existing onboarding test failures were obsolete visual expectations:
  Welcome is edge-to-edge while slides remain constrained, and the logo is now
  nexlingo_splash_logo.png. Updated assertions without changing presentation.
- Three changed Dart files formatted with `fvm dart format`.
- `fvm flutter analyze`: no issues after fixing a test-only missing brace.
- Render selection: two tests passed with NAVIGATION_CAPTURE; four captures in
  `artifacts/ui-review/intro-login-transition-2026-09-29/`. Inspected Vietnamese
  Finish/Skip pending and Login at 390x844. These are reduced-motion widget-test
  renders, not device latency/animation measurements.
- `git diff --check`: passed; only pre-existing native-file line-ending notices.

No non-critical work was found or moved to the background. Required session
resolution remains awaited centrally, with intro action-local feedback instead
of a loading route. Actual Android/iOS cold-start timing and transitions remain
manual QA; no measured latency claim is made.

Task files: lib/app/router/app_router.dart, test/app/router/app_router_test.dart,
test/features/app_onboarding/presentation/app_onboarding_page_test.dart, and this
spec. Existing loader edits in the router and other pending work are preserved.
