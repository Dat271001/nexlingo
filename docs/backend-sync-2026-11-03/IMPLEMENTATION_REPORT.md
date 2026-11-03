# Backend sync implementation report — 2026-11-03

## Baseline

- Clean `main-dev`, fetched `origin/main-dev`, both at `067a1aaaef81869c9681fbb9250c6b707e9f7d7c`.
- Working branch: `feature/nexlingo-backend-sync-2026-11-03`, created from origin/main-dev. No push/merge/deploy/version changes authorized or performed.
- Supplied Big Update v2, OpenAPI 10, all five dated mobile changelogs, notification and classroom guides inspected.
- CodeGraph is available and used for source/call-path/impact inspection. Installed Superpowers/UI specialist skills were not found; use repository product/design/spec workflow. No skill execution is claimed.
- Flutter/Dart: explicit FVM SDK `C:/Users/HP/fvm/versions/3.44.2/bin/`; local `.fvm/flutter_sdk` directory is unusable and PATH points to another SDK.

## Scope and progress

See [AUDIT_MATRIX.md](AUDIT_MATRIX.md). Matrix created before application edits. Existing aligned features will be preserved. User confirmed automatic login after registration OTP, superseding the earlier success-card/login flow.

Planned coherent phases: auth/session; final report/options/error recovery; pronunciation details/TTS/rate limits; verified remaining contract gaps; regression/analyzer/production compile and local commits.

## Phase B — authentication

- Verified registration now uses the same guarded token/session establishment as login/OAuth and routes using the returned onboarding snapshot. Registration/resend remain anonymous. Existing six-cell OTP is reused.
- Email-only errors 1006, 1012–1017, 2002/2003 have typed localized recovery. JSON `data.retryAfterSeconds` supplements Retry-After. Expired pending registration permits registering again; a revoked reset grant cannot be reused. Resend countdown is visible. Successful password recovery returns the verified email to Login.
- `flutter pub get`: passed with SDK 3.44.2, no dependency changes.
- Initial authentication/network/router run: 487 passed, two old assertions expected a bare Resend label; updated them for the required countdown. Focused auth rerun: 36 passed. Router registration/reset rerun (`--name 'registration|Register verifies|Forgot password'`): 3 passed. Additional revoked-grant/expired-registration tests and auth render run: 22 passed.
- Render command: `flutter test --no-pub test/features/authentication/presentation/bloc/email_otp_flow_test.dart test/features/authentication/presentation/forgot_password_page_test.dart --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/backend-sync-2026-11-03/auth`. Inspected Vietnamese 320px/2x OTP render: wrapping email, countdown, controls readable without overflow. Live email delivery not exercised.
- Changed Dart formatted only. Analyzer/final regression/build results continue below as phases finish.
