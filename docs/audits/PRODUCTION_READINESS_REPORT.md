# Nexlingo Production Readiness Audit

Date: 2026-10-30. Base: `main-dev` at `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05`.
Audit branch: `audit/owasp-mobile-production`. Audit only; no implementation changes.

## Assessment

**Not ready for an unconditional production sign-off.** The existing architecture and local test results are encouraging, but the account-isolation findings SEC-001/SEC-002 need remediation. Credential transport and sensitive-content cleanup also require resolution. OAuth, platform backup, backend controls and the actual signed artifact need independent verification. Passing widget/unit tests is not a Play release acceptance test or a performance measurement.

This report separates confirmed reliability gaps from potential performance/configuration risks. Security findings are defined once in [SECURITY_AUDIT_REPORT.md](SECURITY_AUDIT_REPORT.md) and are not recounted as additional defects here.

## Actual Project Structure

| Area | Observed implementation | Evidence |
| --- | --- | --- |
| Toolchain | Flutter 3.44.2, Dart 3.12.2; matched installed SDK, not assumed from README | `.fvmrc:2`; executed `flutter --version` |
| Architecture | Feature-first presentation/domain/data; shared core, design system, app composition | `lib/`, `docs/architecture-boundaries.md` |
| State | flutter_bloc/Cubit, selective droppable events, generation guards, stream subscriptions | `login_bloc.dart:18-38`; `home_overview_cubit.dart:28-75` |
| Routing | go_router stateful shell, session-driven redirects, feature routes and notification targets | `lib/app/router/app_router.dart:139-148,313-331,726-750` |
| DI | get_it/injectable graph plus manual app composition | `lib/app/di/injection.config.dart:98-312`; `lib/bootstrap.dart:83-160` |
| Network | Dio/Retrofit, public/authenticated clients, timeouts, exception mapping, refresh coordinator | `lib/app/di/modules/network_module.dart:168-247`; `lib/core/network/dio_factory.dart:7-20` |
| Auth | Real backend login, email OTP registration/reset, browser OAuth, secure session restoration/logout | `authentication_repository_impl.dart:96-217`; auth API |
| Storage | Secure token envelope; preferences for settings, SWR snapshots, drafts and recovery metadata; speaking support files | `secure_storage_service.dart`; `cache_storage.dart`; `speaking_journal_impl.dart` |
| Native | Android development/staging/production flavors; iOS Runner scheme, Podfile and Swift Package integration | `android/app/build.gradle.kts:49-106`; `ios/Podfile`; `ios/Runner.xcodeproj/project.pbxproj:167-168,629-639` |
| SDKs | Firebase push, Play Billing, recording/audio, Rive native renderer, ML Kit translation, URL launcher | `pubspec.yaml:39-71`; implementation entry points inspected |
| Release | CI validation/profile smoke build; trusted main-staging CD builds production AAB and uploads a draft; main preflight does not publish | `.github/workflows/ci.yml`; `cd-closed-testing.yml`; `cd-production.yml` |

No server implementation was identified in this Flutter repository. Demo auth exists as a fixture/factory, but runtime DI uses the API data source. Do not infer current product behavior from the older README demo section.

## Findings and Risks

### PR-001: Startup Failure Has No Recoverable User-Facing Shell

- **Type:** Confirmed reliability gap. **Severity:** Medium. **Confidence:** High.
- **Evidence:** `lib/bootstrap.dart:57-83,109,162-174`; `lib/core/config/build_config.dart:15-28`.
- **Behavior:** `runApp` is reached only after platform setup, preferences and dependency initialization. A failure before that point is presented through `FlutterError.presentError`; the outer handler does not install a fallback widget, retry action or diagnostic code. Build configuration can also throw before bootstrap is invoked.
- **Impact:** Users can be left without a usable app screen following an initialization/platform-storage/configuration failure. Frequency on devices was not measured.
- **Minimal recommendation:** Introduce a small safe startup error surface that does not depend on the failed services. Keep configuration validation explicit; separate retryable initialization from invalid build configuration. Retain sanitized reporting and do not repeatedly initialize global listeners on retry.
- **Regression risk / verification:** Medium. Fake platform/preferences initialization failures and verify deterministic UI, a working retry where supported, and no duplicate subscriptions. No release build is needed for those regression tests.

### PR-002: Release Failures Lack App-Owned Remote Observability

- **Type:** Confirmed operational gap, not a demonstrated security exploit. **Severity:** Medium. **Confidence:** High.
- **Evidence:** `lib/bootstrap.dart:69,75-81,170-174`; `lib/app/di/modules/network_module.dart:142-144`; `lib/core/logging/app_bloc_observer.dart:5-32`; `pubspec.yaml`.
- **Behavior:** Global Flutter/platform errors are presented locally; the BLoC observer uses a no-op logger and the release network/application logger is no-op. No app-owned crash/error reporting sink was found in inspected startup/DI/dependencies.
- **Impact:** Production Dart/nonfatal failures and affected flows are difficult to diagnose. Google Play/OS crash telemetry may provide partial coverage, but its configuration and completeness were not verified.
- **Minimal recommendation:** Choose an approved privacy-aware error sink, reuse current logger boundaries, and report sanitized fatal/nonfatal events with release/commit and request correlation metadata. Do not re-enable full HTTP bodies in release. Establish retention, access controls and symbol retention before rollout.
- **Regression risk / verification:** Medium. Test offline/error-sink failures, token/OTP/purchase/voice redaction, duplicate reporting, and build-mode gating. Verify one synthetic failure through a non-production environment after approval.

### PR-003: OAuth Authorization Host Can Diverge From API Environment

- **Type:** Confirmed configuration inconsistency; deployed mismatch not established. **Severity:** Medium potential impact. **Confidence:** High for source, unknown for deployed configuration.
- **Evidence:** `lib/bootstrap.dart:62-64` hardcodes the OAuth host, while `lib/app/di/modules/network_module.dart:133-136` takes the API base URL from `BuildConfig` and code exchange uses that API client.
- **Impact:** Builds using another approved backend may launch authentication against one environment and redeem the code against another, causing failed login or unintended environment crossing. Current secret environment values were deliberately not opened, so this report does not assert that production presently has a mismatch.
- **Recommendation:** Establish an explicit validated OAuth/API origin contract; derive the authorization host from the configured backend only if that is the backend's intended architecture. Add a flavor/configuration consistency test. Coordinate with UR-001; do not invent a new auth protocol.
- **Regression risk / verification:** Low to medium. Test authorized matching and intentionally separate origins with fake browser/API clients across all flavors.

### PR-004: SWR Persistence Performs Repeated Whole-Snapshot Work

- **Type:** Potential performance risk, **not measured jank**. **Severity:** Low pending profiling.
- **Evidence:** `lib/core/cache/swr_cache.dart:123-174,284-299`; `lib/core/cache/cache_storage.dart:19-26`.
- **Behavior:** Cache updates encode values for equality/size checks, `_trim` may repeatedly encode the retained disk map, and each `_persist` queues a snapshot that preferences JSON-encodes again. Per-entry and aggregate bounds already exist; this is not an unbounded-cache claim.
- **Impact:** Bursts of large cached updates may consume UI-isolate CPU and queue redundant preference writes. Actual frame cost, queue depth and device impact were not measured.
- **Recommendation:** Profile a near-capacity cache on a lower-end Android device first. If measurable, coalesce redundant writes while keeping session-clear barriers, and avoid repeated whole-map size calculation. Do not introduce an isolate/database or a broad rewrite without measurements.
- **Regression risk / verification:** Medium due to persistence ordering and account boundaries. Record frame times/write counts; rerun SWR freshness, cancellation, logout and delayed-write tests.

### PR-005: Native Dependency and Release Evidence Is Incomplete

- **Type:** Configuration/reproducibility concern. **Severity:** Low for observed source gaps; release sign-off remains gated on evidence.
- **Evidence:** `android/gradle/wrapper/gradle-wrapper.properties:1-5` pins the distribution URL but lacks a distribution checksum; tracked-file inventory has no native Gradle lock/verification metadata, Podfile.lock or Package.resolved. `.github/workflows/ci.yml:48-57` runs dependency resolution/codegen then checks Git diff. `cd-closed-testing.yml:179-183,244-260` repeats resolution and keeps the AAB for three days.
- **Controls already present:** Dart lockfile with hosted hashes, exact Flutter version, action commit SHAs, trusted CI SHA checks and generated-diff validation. Do not claim unconstrained Dart dependency drift silently passes CI: the Git diff gate checks tracked changes.
- **Recommendation:** Add wrapper integrity verification and define native dependency-resolution records for the actual chosen iOS/Android build pipelines. Retain approved release hashes, native dependency inventory and symbols for the support lifetime. An `--enforce-lockfile` check can fail earlier, but should complement existing validation rather than trigger a dependency upgrade.
- **Regression risk / verification:** Low to medium. Reproduce the same resolved dependency graph in two clean approved runners; inspect signed candidate metadata without publishing. No dependency downloads/builds were performed in this audit.

### PR-006: iOS Readiness Is Not Established by the Android Lane

- **Type:** Platform scope/verification gap. **Severity:** Informational until iOS release is scheduled.
- **Evidence:** `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`; `ios/Podfile:5-9,32-42`; `lib/features/notifications/data/firebase_push_gateway.dart:27-37`; `.github/workflows/ci.yml:75-76`.
- **Behavior:** Inspected CI only builds Android; FCM implementation explicitly returns unsupported on non-Android. No flavor-specific iOS release lane or checked-in push entitlements were found. These are not automatically bugs if Android is the release target.
- **Important false-positive check:** Podfile has no `PERMISSION_MICROPHONE` define, but Xcode includes `FlutterGeneratedPluginSwiftPackage` and installed `permission_handler_apple` 9.4.10's `Package.swift:103-105` enables microphone from Info.plist. Therefore a definite microphone failure is **not** asserted. CocoaPods fallback and actual build settings need macOS verification.
- **Recommendation / verification:** Declare release platform scope. Before any iOS release, validate flavor/configuration selection, microphone consent, Keychain behavior, notification capability if promised, privacy manifests and signing on macOS/device. Verify native permission behavior rather than adding macros speculatively.

### PR-007: Setup Documentation Contradicts Current Runtime

- **Type:** Confirmed documentation defect. **Severity:** Low. **Confidence:** High.
- **Evidence:** README's `Demo Auth` section describes a backend-free runtime, while `lib/app/di/modules/network_module.dart:250-275` and `lib/bootstrap.dart:84` select the real API repository. README's refresh section broadly says refresh failure clears tokens, while `token_refresh_coordinator.dart:81-93` expires only rejected credentials. `docs/production_readiness_checklist.md` is a June historical assessment, not the current runtime inventory.
- **Impact:** Developers/QA can use wrong credentials/expectations or misdiagnose outages and release readiness.
- **Recommendation:** Update only those stale sections after approval; label historical audits explicitly and point to current contracts. Keep demo fixtures for tests.
- **Regression risk / verification:** Low; reconcile docs with runtime DI and relevant auth tests. No docs outside the four requested audit reports were changed here.

## Performance and Lifecycle Review

Positive source evidence:

- Home starts independent reads before awaiting and publishes a coordinated snapshot; `_request` coalesces refresh (`home_overview_cubit.dart:70-131`). This does not serialize the APIs, and atomic reveal is an explicit product requirement, not an optimization defect.
- Home refresh on resume is gated by tab/route visibility, and observers/cubits are disposed (`home_page.dart:81-95`). Home has a short fixed section list; its `SingleChildScrollView` is not by itself a list-rendering problem.
- SWR has freshness policy, account epochs, in-flight deduplication and bounded disk entries. The separate IPA singleton is the exception covered by SEC-001.
- Practice images use decode widths (`practice_page.dart:243-247,497-501`); onboarding preloads resized images (`app_onboarding_page.dart:78-79,736-741`); seasonal artwork uses resized preloading. Large source PNGs exist (largest inspected was approximately 2.4 MiB), but a large compressed asset alone is not proof of excessive decoded memory or jank.
- Speaking cubits cancel timers/requests on close and use generation checks (`speaking_session_cubit.dart:981-991,2318-2326`; `speaking_audio_cubit.dart:214-221`). Native media and background-device behavior still require profiling/manual QA.
- FCM work is bounded and subscriptions are cancelled (`fcm_service.dart:137-177,210-218`). Normal logout prioritizes local sign-out over remote revocation (`authentication_repository_impl.dart:143-167`).

No measured startup latency, frame-time percentile, memory leak, OOM, ANR, native hang or animation-jank claim is made. Do not use debug-mode test duration as a device performance benchmark. Future approved profiling should cover cold login/token restore, warm Home, rapid tab changes, long speaking sessions and cache bursts, on a lower-end device with representative data.

## Architecture Review

The existing domain interfaces, repository mapping, DI and session ownership are adequate for localized fixes. No broad architectural migration is recommended. The highest-value architecture repair is consistent account ownership for every cache and request, not extracting more abstractions.

Home's coordinating cubit owns/subscribes to child cubits (`home_overview_cubit.dart:28-47,134-141`), despite a stricter generic documentation rule against BLoC-to-BLoC coupling. It has explicit ownership/disposal and passing tests; this alone does not justify a refactor. Likewise, `ExceptionMapper` retains technical causes (`exception_mapper.dart:41-96`), while billing deliberately strips purchase-sensitive causes. Preserve sanitized UI/logging and consider a consistent failure policy only when touching affected paths.

## Release and CI/CD Review

| Control | Source result | Evidence / limit |
| --- | --- | --- |
| Release signing | Fail-closed signing validation, no debug-key fallback in release | `android/app/build.gradle.kts:20-46,86-103`; secrets/certificate not opened |
| Android flavors | Separate development/staging IDs, production ID retained | `android/app/build.gradle.kts:64-83` |
| Debug/release logging | HTTP diagnostics excluded in release | `network_module.dart:142-148,168-205` |
| Native shrinking | Installed Flutter Gradle plugin enables release minification/resource shrinking | SDK `FlutterPlugin.kt:216-217`; final R8 output not built/inspected |
| Dart obfuscation | Not in current AAB command | `cd-closed-testing.yml:248-252`; optional defense-in-depth, not a mandatory vulnerability fix |
| Workflow supply chain | All inspected action references pinned to commit SHA | All three workflows; pin provenance was not exhaustively verified |
| Trusted CD input | Same repository/workflow/push/main-staging/current SHA verified, rechecked before upload | `cd-closed-testing.yml:44-70,262-276` |
| Privileged cache | Flutter/pub action caches disabled in deployment job | `cd-closed-testing.yml:176-177` |
| Credentials | Temporary signing/config files, restrictive file modes, always cleanup; no credential echo in inspected scripts | `cd-closed-testing.yml:186-236,292-296`; actual secret values untouched |
| Publication | Closed track is draft; production workflow is a preflight only | `cd-closed-testing.yml:279-289`; `cd-production.yml:25-53` |
| Quality gates | Format, analyzer, tests and profile Android build are configured | `ci.yml:51-76`; remote run/branch protections unverified |
| Reproducibility | Strong Dart/SDK/action pinning, incomplete native provenance | PR-005; not a claim of artifact byte-for-byte identity |
| Store readiness | Cannot establish target/device compatibility, native page alignment, policy declarations, signing/upload entitlement from source alone | Require actual approved candidate and Play Console review, UR-006/007 |

No confirmed Google Play rejection is asserted. Billing source uses backend verification and the installed Android plugin declares Billing Client 8.0.0; policy eligibility still needs an actual candidate/console check. Production publication being disabled is intentional, not a defect to automatically remove.

## Validation Results

- Flutter 3.44.2 / Dart 3.12.2 confirmed through the already-installed SDK.
- `flutter analyze --no-pub`: **exit 1**, four diagnostics in Git-ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart` only (unused import at 21, unused fields at 69/86, const hint at 219). This is local workspace noise, not an established clean-checkout CI failure.
- `flutter analyze --no-pub lib test`: **exit 0**, no issues.
- `dart format --output=none --set-exit-if-changed lib test`: **exit 0**, 761 files checked, zero changed.
- Selected security/data/auth tests: **467 passed**, exit 0.
- Selected routing/widget/pronunciation/lifecycle tests: **482 passed**, exit 0.
- Total executed in these disjoint groups: **949 passed**. Full repository suite, integration/device tests, native analyzer, release builds and deployment were not run.
- Source inspection and tests do not prove rendered visual correctness. No device screenshot review or release frame profiling was performed for this audit-only request.

See [AUDIT_SUMMARY.md](AUDIT_SUMMARY.md) for exact commands and [REMEDIATION_ROADMAP.md](REMEDIATION_ROADMAP.md) for ordered, localized work requiring approval.
