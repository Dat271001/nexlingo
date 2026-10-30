# Compatibility Implementation

1. [x] Update pagination and password token rotation with regression tests.
2. [x] Update speaking terminal states, retries and assignment error handling.
3. [x] Update RLG assignment recovery and current-version lookup.
4. [x] Wire structured inbox/push notification targets to supported routes.
5. [x] Generate, format, analyze, test and record verification.

## Verification

- Full Flutter suite: 2,442 passing tests.
- Final targeted rerun after the last token guard and UI test: 92 passing tests.
- `fvm flutter analyze --no-pub lib test`: no issues.
- `fvm dart format --output=none --set-exit-if-changed lib test`:
  734 files, zero changes.
- Repeated build_runner generation: generated source hashes unchanged.
- `git diff --check`: no whitespace errors.
- Rendered assignment notice at 320x640 with 1.4 text scale; inspected the PNG
  and confirmed the notice, content and footer fit without overlap.
- No APK build, deployment or authenticated live-backend mutation performed.

Logs are local ignored artifacts under `artifacts/backend-*.log`. The rendered
review is `artifacts/ui-review/bottom-navigation-2026-09-19/rendered/backend-assignment-first-attempt.png`.

## Backend Authority

Assignment history selection uses the earliest submitted result after the server's
assignment creation time, not attempt number or highest score. The API does not
expose a dedicated content-eligibility epoch; do not reinterpret `updatedAt`.
The submit endpoint remains authoritative for changed content and result reuse,
and its 4001/9016 message is retained. Practice version recovery uses `/current`;
assigned exercises are never silently switched to a different version.

## Follow-Up: Device Push Logout

The user explicitly requested device FCM removal during logout. Keep the existing
`beforeLogout` hook and authenticated `DELETE /api/v1/notifications/token` call.
Read the latest SDK token alongside pending registration; deduplicate it with
locally known tokens. SDK lookup failure still permits known-token cleanup.
Startup lookup never requests notification permission. Account replacement or
the three-second logout deadline stops any not-yet-issued cleanup request.
No Firebase token deletion, new backend contract or UI change is introduced.

Verification: 127 notification/session/profile tests passed; all 20 FCM-service
tests passed again after strengthening the late-registration timeout test.
Scoped notification/session analysis reported no issues. No live logout was sent.
