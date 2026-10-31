# Security Remediation Result

Updated: 2026-10-31; remediation began 2026-10-30.
Working branch: `fix/owasp-mobile-production`.

Latest continuation: the authorized Firebase CLI configuration created the missing
staging app and downloaded its official config. Earlier missing-client/BLOCKED
entries below are historical. See **Automatic Firebase Configuration (2026-10-31)**
for current validation; device/dashboard and production privacy approval remain open.

## Scope And Revision

Original audit/base: `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05` on
`audit/owasp-mobile-production`. The user committed the initial remediation and
merged main-dev; this continuation started from clean `ddcb07a`. The latest user
instruction for that phase authorized a follow-up local commit and confirmed
refresh JSON-body support. That phase was committed as `63facd7`. The new
2026-10-31 prompt explicitly authorizes Crashlytics and confirms logout body
support, but prohibits commits, pushes and deployment. No live backend call is
performed in this continuation.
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

### SEC-003: Refresh And Logout JSON Body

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

The 2026-10-31 prompt confirms POST `/api/v1/auth/logout` accepts the same JSON
body. Retrofit source/caller/generated transport now send it with JSON content
type, an empty credential query and the captured session's bearer. There is no
query fallback, token injection from a new session or automatic refresh/replay.
Response envelopes and local cleanup on revocation failure are unchanged.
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
and per-attempt cubits/subscriptions are disposed before retry. Reporting now
attaches asynchronously after the existing Firebase initialization; no additional
Firebase initialization or startup network request is introduced solely for
telemetry. Successful routing is unchanged.

Widget tests inject initialization failures and verify retry/duplicate prevention,
normal handoff, unrecoverable configuration and 320px layout with enlarged text.
These synthetic failure stages do not emulate every native plugin failure in
the production composition; physical-device startup fault injection is pending.

### Safe Hardening

- PR-007: README auth/OTP/session/refresh guidance now reflects runtime wiring;
  the older production checklist is explicitly marked historical.
- PR-003: build URL validation rejects invalid origins and non-HTTPS release
  environments; OAuth/API origin equivalence is not assumed or invented.
- PR-002: the newly approved SDK is integrated with default-off collection;
  production policy approval remains external. Release logging stays protected.
- PR-004: no speculative SWR rewrite; a device profiling plan is documented.
- PR-005/006 and UR-001..007: required backend, privacy, native dependency,
  device and signed-artifact evidence is documented separately.

## Previous Phase Verification (Commit 63facd7)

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

## Crashlytics And Logout Continuation (2026-10-31)

### Scope And Files

- Auth: `authentication_api.dart`, regenerated `authentication_api.g.dart`,
  `api_authentication_remote_data_source.dart`, API/source/interceptor tests and
  logout success/error log-redaction tests.
- Reporting: new `core/logging/crash_reporting.dart`, `crash_error_handlers.dart`
  and `firebase_crash_sink.dart`; existing bootstrap, StartupApp, BLoC observer,
  exception mapper and speaking storage error boundaries.
- Firebase: existing `firebase_push_gateway.dart` initialization is single-flight
  and attaches reporting without awaiting it. FCM behavior/routes are unchanged.
- Native/dependencies: pubspec/lock, Android settings/app Gradle and main
  manifest, new `NexlingoApplication.kt`, iOS Info.plist, generated macOS plugin
  registrant. Flutter tooling also regenerates ignored iOS plugin registration.
- Documentation: README, this result, backend checklist and
  [approved task-local spec](../superpowers/specs/2026-10-31-crashlytics-secure-logout.md).

Added `firebase_crashlytics 5.4.0` and its platform interface `3.9.0` only.
Existing Firebase Core `4.15.0`, Messaging `16.7.0` and all other locked
dependencies are unchanged. No Analytics dependency is added.

### Handler And Privacy Design

One handler owner is installed outside startup retry. Flutter errors retain the
previous presentation handler; PlatformDispatcher preserves an existing handler
and its handled/unhandled return value; the existing guarded Zone reports and
presents uncaught errors. Unexpected errors are fatal only at uncaught boundaries.
Startup, repository, BLoC and storage failures are nonfatal. Early diagnostics
queue at most eight sanitized events; repeat fingerprints are deduplicated and
reporting is capped at 32 events per process. The same object seen by multiple
boundaries is not resent, and queued nonfatal events can be upgraded to fatal.

All Dio errors, offline/timeouts, known validation/auth/session conditions and
user-cancel/permission conditions are excluded. Raw messages, error objects,
request/response bodies, arbitrary contexts, local paths, speech/learning content
and identity are never passed to the sink. No Crashlytics logs, Analytics or user
identifier calls are used. Payloads use fixed category/origin/environment/platform.
App version/build and device metadata are SDK-provided, not account properties.

Raw caller stacks are intentionally discarded. The exported frame identifies
the reporting boundary, not the original throw site; this conservative choice
limits diagnostic detail and source-line grouping. No full-stack privacy or
automatic native diagnostics claim is made. SDK native crash/ANR metadata,
installation identifiers and retention need approved device/privacy review.

Reporting failures are contained without recursion or raw local logging. Sink
submission has a bounded wait and never blocks the UI or startup. No telemetry
network initialization is added before Firebase's existing push startup. If
Firebase never becomes available, the app remains usable; early errors may not
reach a dashboard. Startup fallback, retry and business handling remain intact.

### Effective Collection Policy

| Environment | Effective policy | Activation |
| --- | --- | --- |
| Development | Always OFF | Includes debug/profile/release; no activation flag |
| Staging | Automatic ON | Matching flavor/entry point and valid staging Firebase client required |
| Production | OFF until approval, then automatic ON | Reviewed `productionApprovalReference` in `lib/core/config/crashlytics_release_config.dart` |
| Unsupported platforms | OFF | No Firebase reporting initialization |

No applicable existing diagnostic-consent preference was found. No consent UI
was invented. No genuine consent choice is deleted or reset. Production approval
reference is currently empty: approval has NOT been granted by this implementation.
The reviewed release config is compiled from the exact source SHA already checked
by CI and existing CD; subsequent approved builds need no activation flags. The
Closed Testing job uses GitHub environment staging but builds flavor production,
so it follows the production approval gate, not staging collection policy.

Flutter `appFlavor` must match `BuildConfig.environment`; missing/mismatched flavor
fails closed. No `kReleaseMode` switch controls collection. Old activation flags
`CRASHLYTICS_ENABLED` and `CRASHLYTICS_PRODUCTION_APPROVED` are ignored.
Emergency-disable via reviewed `collectionSuspended=true` or the disable-only
build flag `--dart-define=CRASHLYTICS_DISABLED=true`. This requires a new build;
it cannot remotely disable already-installed versions. No network policy lookup.

Native Android manifest and iOS plist default collection OFF. Android's custom
Application resets the persisted SDK override in `attachBaseContext`, before
FirebaseInitProvider, because the SDK override takes precedence over manifest
settings. This is a startup upload lock, not a second activation policy: valid
staging and approved production automatically enable through the existing sink
after Firebase startup and backlog checks. This uses SDK-source preference keys,
which must be rechecked on upgrades. It does not change Google Services config or FCM
collection policy. Dart disables again, revokes its approval marker before
fallible SDK work, deletes backlog when the preceding policy was unapproved,
and only then enables approved collection. Enable failure rolls back the marker
and disables the SDK; failed configuration remains retryable by the reporter.

The approval marker is process-policy bookkeeping, not per-event consent proof.
Native crashes before Dart policy evaluation and SDK-controlled retention still
require physical-device verification; do not claim comprehensive privacy
compliance from these controls alone. In particular, if an installed stricter
build crashes before Dart can revoke the previous marker, then a later approved
build cannot distinguish that pre-Dart native report from an approved report.
The SDK may retain reports locally even with upload disabled. This gap is NOT
solved by the marker; include it in privacy approval/device verification. Do not
approve production if policy requires per-event consent proof or zero local
native retention. No production approval was enabled here.

### Native Configuration And Manual Gates

Crashlytics Gradle plugin `3.0.8` is pinned and applied to the existing app/flavors.
Symbol upload tasks are disabled to prevent a local build publishing data;
approved release symbol publication must be configured separately. No signing
identity, application ID, project ID or Google Services file was changed.

Existing config covers production `app.nexlingo` and development
`app.nexlingo.dev` in project `englishapp-97a3e`. No matching
`app.nexlingo.staging` client/config exists locally; obtain the approved config
for that existing flavor before device verification. Do not copy a production
client under the wrong package. FlutterFire configure was not run because it
could overwrite flavor config or require console/project changes.

iOS Firebase setup is still absent/unsupported by the existing push gateway.
Only the native default-off guard was added. No iOS readiness claim: a macOS
build, correct GoogleService-Info.plist, native symbol/dSYM configuration,
privacy review and device testing remain required.

No dashboard event was sent, no production crash was forced and no release was
built/published. Validate a sanitized synthetic staging event in the intended
dashboard, duplicate/disabled behavior, early-startup native collection, FCM
foreground/background/restart and startup fault recovery on real devices.

Implementation guidance:
[Flutter setup](https://firebase.google.com/docs/crashlytics/flutter/get-started),
[collection and error handling](https://firebase.google.com/docs/crashlytics/flutter/customize-crash-reports),
[Android Gradle setup](https://firebase.google.com/docs/crashlytics/android/get-started),
[SDK collection override precedence](https://github.com/firebase/firebase-android-sdk/blob/master/firebase-crashlytics/src/main/java/com/google/firebase/crashlytics/internal/common/DataCollectionArbiter.java).

### Initial Integration Verification (Before Environment Update)

- `flutter pub get`: success; exactly two added dependencies, no existing upgrades.
- `dart run build_runner build`: success; only logout has a changed tracked Dart
  generated output. Generated code was not manually edited.
- Focused auth/network/error/storage/FCM/bootstrap/startup/reporting group:
  **354 passed, 0 failed**.
- Complete suite: **2711 passed, 0 failed, 0 skipped**, exit 0, 6m11s;
  `artifacts/crashlytics-full-tests.log` (ignored local evidence).
- `flutter analyze --no-pub lib test`: **no issues**, exit 0 (106.8s).
- `dart format --output=none --set-exit-if-changed lib test`: **772 files,
  0 changed**, exit 0. `git diff --check` passes.
- Final repeat generation: **0 outputs**, exit 0 (3s); only the expected logout
  Dart generated transport and Flutter-generated macOS plugin registration differ.
- Android Gradle development/production debug Google Services processing and
  merged main manifests: **BUILD SUCCESSFUL**. Parsed both manifests: original
  package IDs retained, `app.nexlingo.NexlingoApplication` registered and
  `firebase_crashlytics_collection_enabled=false`. Gradle plugin integration
  and mapping-ID generation execute successfully; no symbol upload is run.
- Staging Google Services validation: **blocked**, confirmed
  `No matching client found for package name 'app.nexlingo.staging'`.
  This pre-existing configuration gap was not bypassed or replaced.
- Development Kotlin compilation: **BUILD SUCCESSFUL**, exit 0 (1m30s),
  including the new Application privacy guard, Crashlytics and Firebase Core/
  Messaging plugins. Existing dependency Kotlin/Gradle deprecation warnings remain;
  no dependency sources were modified or upgraded to suppress them.
- JDK uses the installed Android Studio3 JBR 21. No release signing operation,
  APK/AAB publication, Firebase Console call or native device crash was performed.

Commands for this continuation (same pinned SDK):

```text
flutter pub get
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub lib test
flutter test --no-pub test/core/logging test/core/network test/core/auth test/core/error test/features/authentication/data test/features/speaking/data test/features/notifications test/bootstrap_test.dart test/app/startup_app_test.dart
flutter test --no-pub
gradlew :app:processDevelopmentDebugMainManifest :app:processProductionDebugMainManifest :app:processDevelopmentDebugGoogleServices :app:processProductionDebugGoogleServices
gradlew :app:processStagingDebugGoogleServices
gradlew :app:compileDevelopmentDebugKotlin -Ptarget=lib/main_development.dart
```

No UI layout changed in this continuation; existing widget/layout tests pass.
No new rendered UI or physical-device review is claimed. The earlier startup
screenshots belong to the previous remediation phase. No commit or push made.

## Environment Configuration Follow-Up

Scope: the subsequent environment-policy prompt only. Previous secure logout and
reporting integration changes remain intact. No UI/auth/dependency changes in
this follow-up; no commit, push, deployment or artifact publication.

### Files And Release Source

- Added `lib/core/config/crashlytics_release_config.dart`: reviewed approval
  reference (empty), repository emergency stop, disable-only build override.
- Updated `lib/core/logging/crash_reporting.dart`: automatic staging, production
  approval gate, actual-flavor/entry-point match, development always disabled.
- Updated `lib/core/logging/firebase_crash_sink.dart`: revoke approval before
  fallible transitions, rollback failed enable, retain sanitized payloads.
- Added/updated `test/core/logging/*` and
  `test/features/notifications/firebase_push_gateway_test.dart`: flavor policy,
  compiled defines, rollback, concurrent Firebase failure/retry and privacy.
- Added `android/app/src/staging/README.md` with required client setup. Updated
  README, this report, backend checklist and the environment spec. Existing
  native guards/manifests, Gradle flavor IDs and Firebase clients are unchanged.

Production approval belongs to the reviewed release source, not `.env` secrets
or an ordinary activation flag. The approved privacy review must cover native
crash/ANR data, SDK installation/device metadata, retention/access/deletion,
app-store disclosure, opt-out/consent requirements and the pre-Dart retention gap
above. Record the real approval reference in a reviewed commit only after these
are resolved; normal local and CI production builds then enable automatically.
Do not add a fake reference just to make a test or release collect diagnostics.

### Firebase Console Steps (Historical Blocker, Now Resolved Below)

Current project is `englishapp-97a3e`; no project or application IDs changed:

| Flavor | Package | Google Services source | Status |
| --- | --- | --- | --- |
| Development | `app.nexlingo.dev` | `android/app/src/development/google-services.json` | Existing client |
| Staging | `app.nexlingo.staging` | `android/app/src/staging/google-services.json` | MISSING / BLOCKED |
| Production | `app.nexlingo` | `android/app/google-services.json` | Existing client |

1. An authorized owner opens Firebase Console > project `englishapp-97a3e` >
   Project settings > General > Your apps. Select the staging Android app if it
   already exists; otherwise add an Android app for `app.nexlingo.staging`.
2. Download its unmodified `google-services.json` into the staging source path
   above. Do not edit the production JSON's package name or fabricate client IDs.
3. Confirm Crashlytics is available/enabled for that Android app. Re-run
   `gradlew :app:processStagingDebugGoogleServices` without bypasses.
4. Build/run with `--flavor staging -t lib/main_staging.dart` and the approved
   staging API config. No Crashlytics activation flag is necessary. The current
   Closed Testing pipeline builds production and does not exercise this client.

At this earlier phase no Console change, dashboard event, native crash or device
verification was performed. The missing client was subsequently resolved by the
authorized CLI configuration continuation below; device/dashboard checks remain.

### Safe Device Verification

Obtain explicit approval before sending any synthetic event to live Firebase.
Use a dedicated test device/account, the confirmed staging application and a
temporary local integration-test harness (do not ship a crash button). After the
existing Firebase startup completes, issue only synthetic diagnostics through
`CrashReporting.instance.record`: `StateError('synthetic')` with repository origin
for nonfatal, and `FormatException('synthetic')` with zone origin and `fatal:true`
for a fatal-classified event. Guard the harness with `appFlavor == 'staging'`.
This does not intentionally terminate the process or crash production.

Restart staging if needed for SDK nonfatal delivery. In the **staging Android
app's** dashboard verify fixed categories, environment=staging/platform=android,
fatal/nonfatal classification and no raw message, token, email, content or path.
Repeat the same error object to check app deduplication. Native events may lack
Dart custom keys before initialization; Firebase app/package is authoritative.

On the test device, exercise development debug AND release and confirm no
Crashlytics uploads (do not confuse normal FCM traffic with reports). Install a
staging emergency-disabled build over an enabled build, preserving app data, and
verify a persisted SDK=true is reset before providers and no report uploads.
Test unapproved production only without forced crashes. Check offline/restart,
failed startup/retry and foreground/background/open-notification flows. Re-enable
only an approved staging build and inspect backlog behavior, including the native
pre-Dart limitation. These physical-device checks remain **NOT VERIFIED**.

Collection OFF prevents upload, not necessarily native SDK disk retention. The
Android guard resets only the SDK collection override, not user consent data or
FCM permission/token state. Dart policy marker is internal bookkeeping, not consent.

### Follow-Up Verification

Pinned Flutter 3.44.2/Dart and Android Studio3 JBR 21; no dependency changes, so
no additional pub get/code generation was necessary for this follow-up.

- Focused reporting/startup/bootstrap/notifications suite: **111 passed**.
- Compiled policy matrix using `flutter test --flavor`: development, staging,
  unapproved production and staging emergency-disabled, **3 passed each**.
  Old activation flags cannot enable development or unapproved production.
- `flutter analyze --no-pub lib test`: **no issues**, exit 0 (182.3s).
- Formatter: **775 files, 0 changes**, exit 0. `git diff --check` passes.
- Google Services development/production debug and merged main manifests:
  **BUILD SUCCESSFUL**. Development AND production release main manifests also
  succeed, without APK/AAB packaging or upload. Parsed current
  `merged_manifest/*/process*MainManifest/AndroidManifest.xml` outputs: original
  package IDs, custom Application guard and collection=false in all four variants.
- Staging validation: **BLOCKED**, `No matching client found for package name
  'app.nexlingo.staging'`. Its main manifest task also depends on this validation;
  no bypass or fabricated client was used.
- Initial full-suite attempt overlapped a flavor test invocation and failed
  three widget tests with missing AssetManifest/shader data from shared test asset
  regeneration. No application test was disabled or changed. A separate full
  rerun is required as final evidence; see the isolated-run result below.

Full-suite isolated-run result: **2719 passed, 0 failed**, exit 0. All three
previous asset-related failures pass without code/test changes when no other
Flutter test command regenerates the shared assets concurrently.

Ignored local logs: `artifacts/crashlytics-env-focused.log`,
`crashlytics-env-*-policy.log`, `crashlytics-env-analyze.log`,
`crashlytics-env-format.log`, `crashlytics-env-android.log` (staging failure),
`crashlytics-env-android-valid.log`,
`crashlytics-env-production-release-manifest.log`, and
`crashlytics-env-full-isolated.log`. Earlier integration results above are
historical, not evidence of this policy run. No rendered UI claim: no UI changed.

Commands (SDK binaries resolved to the pinned installation):

```text
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub lib test
flutter test --no-pub test/core/logging test/features/notifications test/bootstrap_test.dart test/app/startup_app_test.dart
flutter test --no-pub --flavor development --dart-define=CRASHLYTICS_ENABLED=true --dart-define=CRASHLYTICS_PRODUCTION_APPROVED=true test/core/logging/crash_collection_build_test.dart
flutter test --no-pub --flavor staging test/core/logging/crash_collection_build_test.dart
flutter test --no-pub --flavor production --dart-define=CRASHLYTICS_PRODUCTION_APPROVED=true test/core/logging/crash_collection_build_test.dart
flutter test --no-pub --flavor staging --dart-define=CRASHLYTICS_DISABLED=true test/core/logging/crash_collection_build_test.dart
flutter test --no-pub
gradlew :app:processDevelopmentDebugGoogleServices :app:processProductionDebugGoogleServices :app:processDevelopmentDebugMainManifest :app:processProductionDebugMainManifest :app:processStagingDebugMainManifest :app:processDevelopmentReleaseMainManifest -Ptarget=lib/main_development.dart
gradlew :app:processDevelopmentDebugGoogleServices :app:processProductionDebugGoogleServices :app:processDevelopmentDebugMainManifest :app:processProductionDebugMainManifest :app:processDevelopmentReleaseMainManifest -Ptarget=lib/main_development.dart
gradlew :app:processProductionReleaseMainManifest -Ptarget=lib/main_production.dart
```

Flutter correctly rejected an initial attempt to supply its reserved
`FLUTTER_APP_FLAVOR` through `--dart-define`; the successful matrix uses the
supported `--flavor` option. Native device upload/retention, actual development
release execution and Firebase dashboard visibility still require the manual
checks above. No production build was installed or deliberately crashed.

## Automatic Firebase Configuration (2026-10-31)

User authorized only creation of the missing `app.nexlingo.staging` Android app
in existing project `englishapp-97a3e`. Firebase CLI 15.32.1 authenticated access
was verified with projects:list and apps:list. No login, credential extraction,
IAM changes, new projects, app deletion or unrelated product activation.

### Registered Applications

Before creation the project contained these apps:

| Platform/package | Firebase App ID | Action |
| --- | --- | --- |
| Android `app.nexlingo.dev` | `1:644463890163:android:589025dcb5e8a52354f186` | Preserved |
| Android `app.nexlingo` | `1:644463890163:android:955ad9d3f6b04a8d54f186` | Preserved |
| iOS `com.example.nexlingo` | `1:644463890163:ios:79f77a8717e5675454f186` | Untouched; no iOS readiness claim |

No staging Android app existed. Created exactly one **NexLingo Staging**, package
`app.nexlingo.staging`, Firebase App ID
`1:644463890163:android:f080b437fde6699054f186`. Downloaded the official SDK config
without modifying identifiers/keys to
`android/app/src/staging/google-services.json`. Parsed JSON and asserted project,
package and App ID against the registration response. Existing Gradle flavor
selection needs no changes; development/production files are preserved.

Firebase client API keys follow the existing repository client-config convention.
No full config/keys or CLI credentials were printed. No server-side key
restrictions were changed; the owner should review restrictions in Console.

### Policy And Scope

No Dart/native implementation changes in this continuation. Existing single-flight
Firebase initialization, idempotent global handlers, async bounded reporting,
privacy filtering and FCM ownership were inspected and preserved. Development
remains OFF in every mode. Staging automatically enables after the native startup
lock and Dart policy/backlog check. Production stays OFF until reviewed privacy
approval; emergency disable is unchanged. No consent/approval was fabricated.

Files changed for this continuation: official staging JSON, staging README,
root README, backend checklist and this report. Prior uncommitted changes on
`fix/owasp-mobile-production` remain untouched. No commit/push/merge/deploy.

### Commands And Verification

```text
firebase --version
firebase projects:list --json
firebase apps:list --project englishapp-97a3e --json
firebase apps:create --help
firebase apps:sdkconfig --help
firebase apps:create ANDROID "NexLingo Staging" --package-name app.nexlingo.staging --project englishapp-97a3e --non-interactive --json
firebase apps:sdkconfig ANDROID 1:644463890163:android:f080b437fde6699054f186 --project englishapp-97a3e --out android/app/src/staging/google-services.json --non-interactive
firebase apps:list ANDROID --project englishapp-97a3e --json
flutter pub get
flutter analyze --no-pub lib test
gradlew :app:processDevelopmentDebugGoogleServices :app:processStagingDebugGoogleServices :app:processProductionDebugGoogleServices :app:processDevelopmentDebugMainManifest :app:processStagingDebugMainManifest :app:processProductionDebugMainManifest :app:compileStagingDebugKotlin -Ptarget=lib/main_staging.dart
flutter test --no-pub
```

Verified registration list after creation: exactly one staging Android app and
the original development/production Android apps. The platform-filtered CLI
response exposes `packageName` (the unfiltered list used `namespace`); both were
handled without altering metadata.

`flutter pub get` succeeded without additional dependency upgrades. Existing
development/production JSON SHA-256 values are unchanged before/after setup:

- Production: `8ADEF1EFB2E63655A1215492869865146DDA190EA0D22210EFD6951510D6BDC5`
- Development: `061D956FBEF04A3D82168DCA4C47EB379D1D926CD4DAF11629FD4BD741F0CF0E`

Parsed generated `build/app/generated/res/process*DebugGoogleServices/values/values.xml`:
all three project IDs are `englishapp-97a3e`, and all three `google_app_id` values
match their registered apps. Parsed merged main manifests: correct three package
names, `app.nexlingo.NexlingoApplication`, native startup collection=false in each.
This false value is the pre-Dart upload lock; staging's existing Dart policy
enables automatically after validation, while development/unapproved production
remain disabled. No native environment activation override was added.

- Android Google Services/main manifests for all three debug flavors and staging
  Kotlin compilation: **BUILD SUCCESSFUL**, exit 0, 4m26s (238 tasks).
  Existing Kotlin/Gradle deprecation warnings remain; no dependency changes were
  made to hide them. No release signing, APK/AAB deployment or symbol upload.
- `flutter analyze --no-pub lib test`: **no issues**, exit 0 (265.7s).
- Full-suite result: **2719 passed, 0 failed**, exit 0. It includes existing reporting,
  native-channel Firebase failure/retry, FCM and startup regression tests.

Local evidence: `artifacts/firebase-config-pub-get.log`,
`artifacts/firebase-config-android.log`, `artifacts/firebase-config-analyze.log`,
`artifacts/firebase-config-full-tests.log`. CLI output was captured to ignored
local `.log` files rather than printing configuration payloads. `git diff --check`
passes. No source formatting changes were needed for this config/docs-only task.

`adb devices` found **0 ready devices**. No app was installed/launched, no native
crash forced, and no live diagnostic event sent. Runtime initialization and FCM
delivery cannot be claimed from configuration/build checks alone.

### Remaining Device / Dashboard Checklist

- Use a dedicated staging test device/account and the staging entry point/flavor;
  verify startup, Firebase initialization and notification permission/token flows.
- Verify foreground/background/open-notification behavior and restart/retry.
- Confirm staging collection ON, development OFF and unapproved production OFF;
  test persisted overrides/emergency-disable without forcing a crash.
- Ask for approval before transmitting a synthetic event using the procedure
  above; inspect it under the new **staging** Firebase app. No event was sent here.
- Review Firebase API key restrictions and native diagnostics/retention privacy;
  production approval remains a separate owner decision.

Config registration is not proof of FCM delivery or Crashlytics dashboard receipt.
Do not label end-to-end Firebase/device verification complete without evidence.

## Security Status

| Finding | Status | Evidence / remaining limitation |
| --- | --- | --- |
| SEC-001 | FIXED | Repository/session regression coverage; logical invalidation, not memory erasure |
| SEC-002 | FIXED | Stale dispatch/response/retry tests and existing auth/idempotency tests pass |
| SEC-003 | FIXED | Both confirmed JSON contracts implemented; URI/body/local-cleanup/log-redaction tests pass; live backend remains external |
| SEC-004 | FIXED | Account-bound cleanup, late-write, interruption and failure tests pass; OS erasure/backup not established |
| PR-001 | FIXED | Independent fallback, retry/state/config tests and rendered compact layouts; native fault injection pending |
| PR-002 | IMPLEMENTED | Application integration and focused tests pass; NOT end-to-end verified; dashboard/device/privacy gates remain |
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

1. Verify both confirmed body endpoints on authorized staging,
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
