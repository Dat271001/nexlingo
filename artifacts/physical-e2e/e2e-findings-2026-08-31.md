# Nexlingo Physical Device E2E Findings - 2026-08-31

## Environment

- Device: RMX1973, Android 11 / API 30, ADB id `2b93bb2f`
- Package: `app.nexlingo.dev`
- Flavor: `development`
- Entrypoint: `lib/main_development.dart`
- Backend: `https://english-app-backend-production.onrender.com`
- Git branch during fixes: `fix/physical-e2e-auth-setup`
- Fix commit: `3fb05a66132071c431ddb8abb44b105cf0d5a837`

## PASS

- App Onboarding appears on true first install/reinstall and persists `hasSeenAppIntro` at Start.
- Force-stop after reaching App Onboarding slide does not show Welcome/slides again on relaunch.
- No-session cold launch routes to Login without Home flash.
- Invalid Login stays on Login, preserves input, stops loading, and shows generic localized failure.
- Register screen is reachable; successful register calls real backend and returns to Login.
- Real Login succeeds through backend, restores authenticated session, and resolves account setup without Home flash.
- Placement Intro does not auto-start placement before user CTA.
- Rapid Start tapping produced one visible `/placement-test/start` request.
- Multiple-choice placement answer selection updates immediately and submit advances.
- Pronunciation recording permission, recording, stop, and submit flow worked for the tested prompt.
- Placement Skip from a new not-started account called `/placement-test/skip`, then re-resolved `/onboarding/status`.
- Goal Survey rendered predefined options only, submitted stable codes, and did not expose unsupported Other text input.

## FAIL Fixed In This Branch

### Session restore used wrong current-user endpoint

- Evidence: live OpenAPI exposes `GET /api/v1/users/me`; app was calling `GET /api/v1/auth/me`.
- Physical result before fix: cold restore with a valid session returned 404 from `/api/v1/auth/me` and routed back to Login.
- Fix: changed `AuthenticationApi.me()` and generated Retrofit output to `/api/v1/users/me`.
- Tests updated: API, remote data source, network topology.
- Post-fix evidence: cold restore called `/api/v1/users/me` and received 200.
- Request id after fix: `req-1788171223353377`.

### Goal Survey destination was blocked by early settings-complete backend state

- Backend after Skip: `placementTestCompleted=true`, `goalSurveyCompleted=false`, `settingsCompleted=true`, `onboardingCompleted=false`, `nextStep=GOAL_SURVEY`.
- UI before fix: unsupported setup state.
- Fix: resolver now treats `settingsCompleted=true` as inconsistent only when placement is not complete.
- Test added: `goal survey backend state tolerates settings already complete`.

## Blocked / Needs Product Or Backend Confirmation

### Backend returns `nextStep=SETTINGS` while settings is already complete

- Backend after Goal Survey: `goalSurveyCompleted=true`, `placementTestCompleted=true`, `settingsCompleted=true`, `onboardingCompleted=false`, `nextStep=SETTINGS`.
- UI: recoverable unsupported setup state with raw backend evidence.
- Request id: `req-1788171224285887`.
- Not fixed: choosing Settings, `/onboarding/complete`, Congratulations, or Home would change product/backend semantics. Needs explicit decision.

### Placement in-progress resume is not contract-safe

- Backend status after partial placement still lacked active session id and explicit in-progress discriminator.
- App cannot safely resume the exact active session, and should not auto-call `/start`.
- Not fixed: requires verified resume-safe backend contract or product-approved fallback.

### Pronunciation placement continuation uses deprecated next-question endpoint

- After pronunciation audio submit succeeded, app called deprecated `/api/v1/onboarding/placement-test/next-question`.
- Request ids: audio submit `req-1788170380722046`, next-question `req-1788170385001153`.
- Not fixed: current backend contract does not expose a safer active-session continuation in the observed response.

### Pronunciation prompt metadata missing can still appear for malformed backend question payloads

- User screenshot showed `Pronunciation prompt metadata is missing.`
- Not reproduced for the tested `cat` prompt, but code will show it if backend returns pronunciation question content without required prompt metadata.
- Needs backend payload sample/request id when it occurs again.

### Password validation copy mismatch

- Register password `BcdBcd12` failed local validation; `BcdBcd12!` passed.
- Current Vietnamese helper copy says letters and numbers, while validator requires special character.
- Not fixed in this E2E slice because it is a localized product-copy/policy alignment decision.

## Not Fully Executed

- Placement Result, Congratulations, completed-account fast Home path: blocked by backend/account state progression ending in ambiguous `nextStep=SETTINGS`.
- Refresh-token expiry path: not safely forced against production backend in this pass.
- Profile/performance measured pass: no separate profile-mode performance measurement was run.

## Verification

- `fvm dart run build_runner build --delete-conflicting-outputs`: wrote 0 outputs after fix.
- Focused auth/session/resolver/router/network tests: 85/85 passed.
- `fvm flutter analyze`: no issues found.
- `fvm flutter test`: 557/557 passed.
- `git diff --check`: passed.

## Artifact Notes

- Screenshots and UI XML dumps from the device are stored in `artifacts/physical-e2e/`.
- Artifact files are intentionally untracked and were not committed.
