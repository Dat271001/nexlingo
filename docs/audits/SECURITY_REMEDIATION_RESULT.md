# Security Remediation Result

Updated: 2026-10-31; remediation began 2026-10-30.
Working branch: `fix/owasp-mobile-production`.

## Scope And Revision

Original audit/base: `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05` on
`audit/owasp-mobile-production`. The user committed the initial remediation and
merged main-dev; this continuation started from clean `ddcb07a`. The latest user
instruction authorizes a follow-up local commit and confirms refresh JSON-body
support. No push, deployment, store operation or live backend call is performed.
Original audit reports remain historical evidence, not the current fix status.

## Implementation

### SEC-001: Personal IPA Cache Ownership

`pronunciation_learning_repository_impl.dart` now requires the existing
`TokenManager`. Personal history, mastery and bookmarks are guarded by the
logical session revision before and after asynchronous work. A changed revision
invalidates old personal cache access and prevents late responses from filling
the next session's cache. Public catalog/detail caches remain shared. Normal
refresh does not invalidate the revision or discard valid personal cache.
Injectable registration was regenerated from source.

Regression coverage includes logout, expiry, accepted deletion, replacement,
same-account re-login, late responses, ordinary cache hits and token rotation.
Memory invalidation is lazy on access, not a forensic memory-erasure guarantee.

### SEC-002: Originating Request Ownership

`auth_interceptor.dart` stamps the session revision once; request dispatch,
successful response delivery and `token_refresh_interceptor.dart` reject stale
work. Ownership is checked before refresh and again before retry. An old request
cannot refresh/replay under a new account or expire the new session. Existing
single-flight, retry-once, public exclusions and idempotency rules are preserved.

Stale work returns a Dio cancellation with a safe typed `AppException`.
`exception_mapper.dart` preserves that auth classification instead of presenting
an unknown transport failure. Ordinary cancellation is not classified as expired
authentication. This does not emit session-expiration events. Existing inactive
route/banner guards and feature lifecycle guards remain in use; a device-wide
absence of all possible notification races has not been established.

Tests cover delayed 200/401/500 after logout/replacement, account switch during
refresh, pre-stamped queued requests, public requests, same-session refresh and
non-idempotent vocabulary submissions. Router fixtures now supply the actual
session/storage dependencies required by the speaking entry point; assertions
were not removed or relaxed.

### SEC-004: Sensitive Speaking Recovery Cleanup

`speaking_recovery_storage.dart` serializes feature-local disk operations and
account cleanup, not independent HTTP requests. `speaking_journal_impl.dart`
checks revision and account ownership before/after queued work. TokenManager
hooks in `network_module.dart` purge pending audio/text, journal/report/autoplay
metadata at logout, expiry, accepted deletion and replacement. Explicit new
login cannot revive interrupted old recovery. Secure session restoration keeps
the active account's legitimate recovery and reconciles inactive orphan data.

Paths, account directory identity and filenames are checked; symlinks/unexpected
entries are rejected. Files are individually deleted and directories removed
non-recursively. A persistent cleanup marker blocks recovery until interrupted
or failed cleanup can be completed. Failures propagate and use fixed-label
logging without voice content, tokens or identities. Credential clearing runs
even when feature cleanup fails; expiry notification is still delivered unless
a newer session has superseded it.

Tests cover pending audio/text, termination variants, late writes, separate
account keys, failed deletion/retry, inactive orphans and unexpected entries.
OS deletion failure can leave inaccessible residual files until retry; this is
not secure erasure or proof against a compromised OS/filesystem race. Native
backup and file-protection behavior still require device evidence.

### SEC-003: Refresh Body, Logout Pending

The user supplied the updated Swagger on 2026-10-30:

```http
POST /api/v1/auth/refresh-token
Content-Type: application/json

{"refreshToken":"SYNTHETIC_TEST_VALUE_ONLY"}
```

`authentication_api.dart` and `backend_refresh_token_operation.dart` now send
this body. Retrofit is generated, not hand-edited. The auth response envelope,
public-auth metadata and rotation behavior are unchanged. Contract tests assert
POST, JSON content type, exact body, empty URI query and no token in the URL.
There is no query fallback after a body error. Existing logger tests cover
refresh-token body redaction.

Logout still uses its prior query contract because body support was not
confirmed for that endpoint. SEC-003 is therefore only partially resolved.
Gateway/APM body/query redaction and staging rollout remain external gates.

### PR-001: Recoverable Startup

`bootstrap.dart` mounts `StartupApp` before fallible asynchronous initialization.
The fallback uses existing light-theme tokens and concise Vietnamese text,
without DI/router/preferences dependencies. Explicit retry is locked while work
is pending; there is no automatic retry loop. Invalid staging/production URL
configuration is non-retryable and exposes no raw error details. Entry-point
configuration creation occurs inside the protected initializer.

The OAuth callback owner/global handlers are installed once. Dependency graph
registration is retained across retry, partial registration scopes are removed,
and per-attempt cubits/subscriptions are disposed before retry. No new telemetry
service or network request is introduced. Successful routing is unchanged.

Widget tests inject initialization failures and verify retry/duplicate prevention,
normal handoff, unrecoverable configuration and 320px layout with enlarged text.
These synthetic failure stages do not emulate every native plugin failure in
the production composition; physical-device startup fault injection is pending.

### Safe Hardening

- PR-007: README auth/OTP/session/refresh guidance now reflects runtime wiring;
  the older production checklist is explicitly marked historical.
- PR-003: build URL validation rejects invalid origins and non-HTTPS release
  environments; OAuth/API origin equivalence is not assumed or invented.
- PR-002: no unapproved telemetry SDK; existing release logging protection kept.
- PR-004: no speculative SWR rewrite; a device profiling plan is documented.
- PR-005/006 and UR-001..007: required backend, privacy, native dependency,
  device and signed-artifact evidence is documented separately.

## Verification

Use the existing SDK at `C:\Users\HP\fvm\versions\3.44.2\bin`; commands below
refer to those `flutter.bat` and `dart.bat` binaries, not the older system PATH.

Commands executed from `D:\Flutter_Projects\nexlingo`:

```text
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub lib test
flutter test --no-pub --reporter expanded test/core/auth test/core/network test/core/error test/features/authentication/data test/features/pronunciation/data test/features/speaking/data test/features/vocabulary/data/vocabulary_auth_recovery_test.dart test/app/router/app_router_test.dart test/app/startup_app_test.dart test/bootstrap_test.dart
```

- Focused regression group: **457 passed, 0 failed, 0 skipped**.
- Formatter: **767 files, 0 changes**, exit 0.
- Analyzer: no issues, exit 0, including the final rerun after the button-style
  adjustment (116.7 seconds).
- Code generation: source annotations generated successfully. A second run
  produced **0 outputs**, with SHA-256 unchanged for all **17 tracked generated
  files**. The existing Injectable warning about AppConfig is expected because
  bootstrap explicitly registers it before generated configuration; the DI test
  passes. Only the refresh transport has a semantic generated-code change in
  this continuation.
- Startup capture rerun: **9 passed**, with
  `$env:NEXLINGO_CAPTURE_STARTUP = '1'` followed by
  `flutter test --no-pub --reporter expanded test/app/startup_app_test.dart`.
  Inspected PNGs at `artifacts/ui-review/security-startup-{1.0,1.6,2.0}.png`:
  320x568 logical viewport, normal/1.6x/2x text, readable retry button and no
  observed overflow. Button text explicitly inherits the resolved app theme;
  the initial test render had fallback-font block glyphs. Captures are ignored
  local artifacts, not device screenshots or committed binaries.
- `git diff --check`: passed. No dependency, signing or CI configuration changes.

The earlier full-suite attempt (before this continuation) had **2683 passed and
4 failures**: two router fixtures lacked the newly required speaking session/
storage dependencies, and two vocabulary tests received an unknown failure for
stale-session cancellation. Both causes were corrected and their unchanged
behavioral assertions pass in the focused group. One subsequent full-suite run
was interrupted to finish the startup typography adjustment; it is not counted
as a successful validation.

A later interrupted full-suite attempt exposed a local native-runtime issue:
the real-Rive placement test could not open `rive_native.dll`. An isolated run
reproduced it. The workspace test runtime directory was absent while the exact
locked `rive_native-0.1.11` Windows binaries existed in Pub cache. Copied that
package's `windows/bin` into the previously absent
`build/rive_native/native/build/windows/bin`, following the installed setup
script's test-library layout. Source/target debug DLL SHA-256 matched:
`1F98481FAEAF4748B7BCA96E5D79EB5D5456916C0A656628FCDB4F8359D53004`.
No download, dependency upgrade, native build or CI change was needed. CI already
prepares the Linux runtime before tests. The unchanged isolated test then passed:

```text
flutter test --no-pub --reporter expanded test/features/placement_test/presentation/placement_test_view_test.dart --plain-name "one real Rive controller survives answer selection and next question"
```

Result: **1 passed, 0 failed** after local runtime restoration. This is local
test-runtime recovery, not native dependency provenance or release verification.

### Final Full-Suite Result

```text
flutter test --no-pub --reporter expanded
```

**2692 passed, 0 failed, 0 skipped; exit 0, 4m32s.** This completed run includes
all four original regression cases, the added cleanup/mapping tests and the
unchanged native-Rive test with its local runtime restored. Local output was
captured in ignored `artifacts/security-remediation-full-tests-verified.log`;
no test-output artifact is committed or uploaded. Final formatter and analyzer
checks also passed. The mobile changes are ready for further backend/device/
release validation, not unconditional production sign-off.

## Security Status

| Finding | Status | Evidence / remaining limitation |
| --- | --- | --- |
| SEC-001 | FIXED | Repository/session regression coverage; logical invalidation, not memory erasure |
| SEC-002 | FIXED | Stale dispatch/response/retry tests and existing auth/idempotency tests pass |
| SEC-003 | PARTIALLY FIXED | Refresh JSON contract verified locally; logout backend support still blocked |
| SEC-004 | FIXED | Account-bound cleanup, late-write, interruption and failure tests pass; OS erasure/backup not established |
| PR-001 | FIXED | Independent fallback, retry/state/config tests and rendered compact layouts; native fault injection pending |
| PR-002 | BLOCKED | Remote telemetry/privacy infrastructure needs approval |
| PR-003 | NEEDS VERIFICATION | URL validation tested; OAuth/API origin contract remains external |
| PR-004 | NOT CHANGED | Measure SWR persistence before changing ordering/barriers |
| PR-005 / PR-006 | NEEDS VERIFICATION | Dependency provenance, signed artifacts and native devices |
| PR-007 | FIXED | Runtime documentation corrected; historical reports identified |
| UR-001..007 | NEEDS VERIFICATION | Backend, OAuth, storage, TLS, dependency, artifact and privacy evidence absent |

FIXED refers only to the implemented mobile control and the specified local
checks. It is not a claim of backend security, physical secure erasure, release
artifact safety or overall production certification.

## Remaining Gates

Do not grant unconditional production sign-off. Prioritize:

1. Confirm/migrate logout body and verify both endpoints on authorized staging,
   including infrastructure log redaction and old-client migration policy.
2. Obtain OAuth transaction binding/origin and backend OTP, rotation/revocation,
   ownership and purchase-validation evidence.
3. Exercise cleanup failure/restart and startup recovery on actual devices;
   inspect backup/file protection, privacy and offline FCM retention behavior.
4. Approve production error reporting infrastructure/redaction and complete
   signed Android artifact/store tests; validate iOS on macOS/devices separately.
5. Profile SWR/startup on representative devices before claiming performance
   improvements. No performance improvement is claimed here.

See [backend and external verification checklist](BACKEND_SECURITY_CHANGES_REQUIRED.md).
