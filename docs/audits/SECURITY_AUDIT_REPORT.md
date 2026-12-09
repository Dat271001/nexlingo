# Nexlingo Security Audit

Audit date: 2026-10-30. Mode: source inspection and existing local tests only.

- Base: `main-dev`, `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05`.
- Audit branch: `audit/owasp-mobile-production`.
- The explicitly requested base overrides the attachment's dev/main fallback.
- No application fixes, dependency changes, live application API calls, release builds, commits, pushes, or deployments were performed.
- Line references below refer to this base revision. Findings are source-confirmed unless explicitly described otherwise; no live exploit was attempted.

## A. Executive Summary

The project has useful security foundations: secure token storage, serialized token mutations, single-flight refresh, selective retry, protected routes, account-scoped SWR caching, backend-owned purchase verification, and release-disabled HTTP logging. Those controls do not establish end-to-end security by themselves.

**Four distinct security findings were confirmed: 0 Critical, 1 High, 3 Medium, 0 Low.** Seven additional review items remain unresolved. Production release should be held pending account-isolation fixes and the release-gate evidence listed below. Existing passing tests do not cover all identified failure sequences.

| ID | Severity | Confirmed issue | Primary category |
| --- | --- | --- | --- |
| SEC-001 | High | Pronunciation singleton returns previous account's personal cache | M9 |
| SEC-002 | Medium | Delayed 401 can retry an old request using a different session | M3 |
| SEC-003 | Medium | Refresh credentials are put into request URLs | M1 |
| SEC-004 | Medium | Pending speaking recordings/text survive logout and accepted deletion | M6 |

No backend source was identified in the inspected Flutter repository. Server-side authorization, OTP enforcement, OAuth redemption binding, token revocation, purchase validation, storage, and deletion are **unverified**, not presumed absent. This is not a penetration test, MASVS certification, or an assurance that unreviewed code is safe.

## B. OWASP Mobile Top 10 (2024)

Taxonomy: [OWASP Mobile Top 10 2024](https://owasp.github.io/www-project-mobile-top-10/). PASS requires positive verification of applicable requirements; absence of a finding in this bounded review is not PASS. Counts in this table overlap because one issue can affect several categories; the unique total remains four.

| Category | Status | Confirmed findings | Highest severity | Evidence and remaining scope |
| --- | --- | ---: | --- | --- |
| M1 Improper Credential Usage | FAIL | 1 | Medium | SEC-003; secure storage and redaction verified in source, Git history not exhaustively scanned |
| M2 Inadequate Supply Chain Security | NEEDS REVIEW | 0 | - | `pubspec.lock`; pinned workflow actions; UR-005, PR-005 |
| M3 Insecure Authentication/Authorization | FAIL | 1 | Medium | SEC-002; UR-001 and UR-002 remain unresolved |
| M4 Insufficient Input/Output Validation | NEEDS REVIEW | 0 | - | Strict OAuth shape, typed failures, billing identity checks; backend and media URL validation still require review |
| M5 Insecure Communication | FAIL | 1 | Medium | SEC-003 URL credential exposure; TLS deployment and configuration in UR-004 |
| M6 Inadequate Privacy Controls | FAIL | 1 | Medium | SEC-004; consent, debug PII, push retention in UR-007 |
| M7 Insufficient Binary Protections | NEEDS REVIEW | 0 | - | Flutter release shrinking defaults inspected; no final binary analyzed; UR-006 |
| M8 Security Misconfiguration | NEEDS REVIEW | 0 | - | Android backup omission, runtime URL policy, iOS/release verification in UR-003/004/006 |
| M9 Insecure Data Storage | FAIL | 2 | High | SEC-001 and SEC-004; device backup and encryption verification in UR-003 |
| M10 Insufficient Cryptography | NEEDS REVIEW | 0 | - | Platform secure storage used; no custom security cipher found in inspected application paths; platform keys/artifact not tested |

### Verified Controls, With Boundaries

- `lib/core/storage/secure_storage_service.dart:14-33` stores the token envelope using `FlutterSecureStorage`, not SharedPreferences. `lib/core/auth/token_manager.dart:34-140` serializes mutations and rejects stale refresh writes. Platform extraction resistance was not tested.
- `lib/core/auth/token_refresh_coordinator.dart:42-105` shares refresh work within a session revision, refuses stale completions, and retains credentials on transient refresh failures. This does not fix the request-level race in SEC-002.
- `lib/core/network/interceptors/token_refresh_interceptor.dart:26-74` limits retries to once, skips public requests, and requires explicit opt-in plus an idempotency key for non-idempotent methods. No generic automatic POST replay was found here.
- `lib/app/router/app_router.dart:726-750` redirects unauthenticated and expired sessions to auth routes. UI guards are not substitutes for server authorization.
- `lib/features/authentication/domain/entities/oauth_callback.dart:13-45` checks scheme, host, path, duplicate code parameters, UUID shape, port, user info and fragment. Correlation to the initiating device is a separate question: UR-001.
- `lib/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart:60-261` blocks duplicate work, validates six-digit OTP input, keeps reset grants in memory and disposes timers. Registration verification deliberately does not activate the returned tokens (`authentication_repository_impl.dart:199-206`). Server TTL/rate limits remain UR-002.
- `lib/features/premium/data/billing_repository_impl.dart:22-97` binds requests to a session revision, checks it before/after transport and avoids retaining raw purchase exceptions; `:136-176` verifies through backend endpoints and reads backend entitlements. It is a useful local pattern for SEC-002, not evidence that the server validates receipts correctly.
- `lib/features/notifications/application/fcm_service.dart:137-177` attempts token removal before logout with bounded waits. Signed-out cold push taps are reduced to inbox-only navigation (`:188-201`). Failure to remove a server token remains a backend/privacy review item.
- Release omits `SafeLoggingInterceptor` and selects `NoopAppLogger` (`lib/app/di/modules/network_module.dart:142-148,168-205`). The formatter masks credential keys, echoed secrets, JWTs, cookies, payment credentials and multipart filenames (`lib/core/network/network_log_formatter.dart:12-78,115-267`). Debug/profile intentionally include ordinary PII: UR-007.
- Inspected transport uses Dio's ordinary adapter without a certificate-accept-all override (`lib/core/network/dio_factory.dart:7-20`). Absence of pinning is not automatically a vulnerability.
- Limited tracked-file private-key/token-pattern scanning returned no candidate paths. Local `.env*`, signing files and logs were not opened. Firebase client configuration is not, by itself, a server credential. This does not certify the repository's full history or all secrets safe.

## C. Detailed Findings

### SEC-001: Personal Pronunciation Cache Is Shared Across Accounts

- **Classification:** Confirmed client-side data-isolation vulnerability.
- **OWASP:** M9; related M3/M6. **Severity:** High. **Confidence:** High.
- **Evidence:** `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart:26-41,109-155,282-293`; `lib/app/di/injection.config.dart:307-312`; `lib/app/di/modules/network_module.dart:152-164`; `lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart:32`; `lib/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart:29-48`.
- **Source behavior:** The repository is registered as a lazy singleton. `_historyCache` is keyed only by phoneme ID; `_bookmarksCache` and `_masteryCache` are single values. Cache hits return immediately without checking account or session. Logout clears SWR/exercise drafts, not these fields. The repository has no account-generation guard on in-flight cache fills.
- **Scenario:** Account A opens mastery/history/bookmarks, signs out, and account B signs in without terminating the process. B opens the same surfaces and receives A's cached personal results without a backend read. An old A read completing after logout can also populate the singleton.
- **Impact:** Cross-account disclosure of learning history and incorrect progress shown on shared devices. No claim of token theft or server authorization bypass.
- **Minimal fix:** Bind personal caches and in-flight responses to an account/session revision; clear them synchronously on logout, expiry, deletion and account replacement. Reuse the established SWR/session-generation approach, or introduce a narrowly scoped reset mechanism. Do not rely only on rebuilding screens. Public phoneme catalog caching can remain shared if its contract is genuinely public.
- **Regression risk:** Medium: over-clearing could increase API traffic; under-scoping leaves delayed-response contamination.
- **Verification after fixing:** Mock A/B users with distinct mastery/history/bookmarks. Read as A, logout/login B, and assert no A cache hit. Complete a delayed A read after B activation and ensure it cannot update B's cache. Repeat for expiry/deletion and same-account relogin. Existing repository tests passed but do not establish this cross-account scenario is safe.

### SEC-002: Generic Refresh Retry Does Not Preserve the Request's Session

- **Classification:** Confirmed client-side session-isolation weakness; downstream effects depend on the endpoint.
- **OWASP:** M3. **Severity:** Medium. **Confidence:** High.
- **Evidence:** `lib/core/network/interceptors/auth_interceptor.dart:11-21`; `lib/core/network/interceptors/token_refresh_interceptor.dart:24-50`; `lib/core/auth/token_refresh_coordinator.dart:42-74`; `lib/app/di/modules/network_module.dart:182-205`; `lib/features/onboarding/data/api/onboarding_api.dart:12-22`.
- **Source behavior:** The auth interceptor attaches the current access token but does not stamp the originating session revision. On 401, the refresh interceptor starts/joins refresh for the *current* session, then explicitly selects the latest access token before replaying the original request.
- **Scenario:** A request starts under A. A logs out and B signs in. The old request's delayed 401 arrives and is retried under B. Alternatively, a delayed 401 after logout can enter missing-token expiration handling. Refresh completion guards only protect changes *during that refresh*, not a request that already belonged to an earlier session.
- **Impact:** Cross-session request execution and response delivery, possible stale-screen/cache contamination or spurious session-expiration UI. Generic code allows PUT/DELETE retries, but this audit did not establish a live destructive endpoint exploit; that broader impact is not counted as confirmed.
- **Minimal fix:** Capture an immutable originating revision when the first authenticated request is issued; reject stale errors before refresh and check again before retry. Do not overwrite the original revision on replay. Consider discarding stale success responses as well. Preserve same-session single-flight behavior and reuse the billing repository's demonstrated revision checks.
- **Regression risk:** Medium: cancellation must not become a visible error storm or break same-account refresh.
- **Verification after fixing:** Use the existing fake Dio adapter with a delayed 401; logout/login B before delivery; assert zero refresh/replay for the stale request. Also cover logout without relogin, queued requests, same-session concurrent 401, and changes during refresh. Existing tests verify concurrent refresh and retry-once, not every originating-request identity boundary.

### SEC-003: Refresh Tokens Travel in Query Strings

- **Classification:** Confirmed credential exposure surface; actual infrastructure logging is unverified.
- **OWASP:** M1/M5. **Severity:** Medium. **Confidence:** High.
- **Evidence:** `lib/features/authentication/data/api/authentication_api.dart:54-58,66-71` declares `@Query('refreshToken')` for refresh and logout. `lib/features/authentication/data/repositories/authentication_repository_impl.dart:143-167` invokes remote revocation using the captured credential.
- **Source behavior:** POST does not move query parameters into the request body. The credential is part of the URL delivered to the backend and any terminating proxy/APM/access-log infrastructure.
- **Scenario:** A reverse proxy records the request target using an ordinary access-log format. Staff or a compromised log collector may obtain refresh credentials from retained URLs. HTTPS protects transit, not logs at the receiving endpoint. No such production log was accessed or demonstrated.
- **Impact:** Increased credential exposure/retention beyond the authentication store, potentially permitting token redemption if the server still accepts the token. Client logger redaction does not sanitize server/proxy logs.
- **Minimal fix:** Coordinate a backend contract change to accept refresh credentials in the POST body, then change both client endpoints and generated adapters. Audit/redact existing infrastructure URL logging and review token invalidation if exposure is established. Do not unilaterally change the mobile contract.
- **Regression risk:** Medium; requires a compatible backend rollout and logout/refresh contract tests.
- **Verification after fixing:** Fake-adapter tests assert no credential in `RequestOptions.uri` and verify the expected body. Backend owners validate proxy/APM redaction with synthetic credentials; do not test with real user tokens.

### SEC-004: Pending Speaking Content Is Not Purged at the Account Boundary

- **Classification:** Confirmed sensitive-data retention gap, not demonstrated cross-account UI access.
- **OWASP:** M6/M9. **Severity:** Medium. **Confidence:** High.
- **Evidence:** `lib/features/speaking/data/storage/speaking_journal_impl.dart:26-29,155-183,195-213,238-260`; `lib/features/speaking/presentation/bloc/speaking_session_cubit.dart:2318-2326`; `lib/app/di/modules/network_module.dart:152-164`; `lib/features/authentication/data/repositories/authentication_repository_impl.dart:56-92,143-156`.
- **Source behavior:** Pending voice is copied and pending typed speech is written as plaintext into application-support `speaking_uploads/<account>`. Journal/report/autoplay keys live in preferences. The journal's `clear()` removes only its main preference key. Normal accepted-input paths release owned files, but logout/deletion only clear tokens, SWR and exercise drafts; closing the speaking cubit cancels work without purging this storage.
- **Scenario:** A speaking upload fails or the app exits before acknowledgement. The user later signs out or submits an accepted deletion request. Retained recording/text and related recovery metadata are left on disk. They may survive indefinitely if the account/session is never reopened.
- **Impact:** Personal voice/text remains after the user leaves the account. Account-keyed directories mitigate accidental UI mixing, but not disk retention, backup inclusion or device extraction. Backend deletion completion is a separate process and is not assumed immediate.
- **Minimal fix:** Define and implement an account-scoped purge at logout/expiry/deletion, with session-generation checks preventing late file writes from resurrecting data. Preserve deliberate recovery while the same account is active. Add bounded cleanup for orphaned recovery files and corresponding metadata. Review backup policy separately in UR-003.
- **Regression risk:** Medium: premature deletion can destroy a legitimate retry; avoid deleting another active account's files.
- **Verification after fixing:** Use temporary test directories. Retain pending audio/text, perform logout/deletion, and assert account-owned files and keys are gone. Test accepted-input cleanup, failed purge, interrupted writes, and account replacement. No real recordings were opened during this audit.

## D. Unverified Security Concerns

These **seven review items are not included in the four confirmed-finding count**. Missing evidence or a configuration concern is not proof of exploitation.

### UR-001: OAuth Callback Binding and Scheme Interception

`system_oauth_browser.dart:32-65` opens a fixed authorization path and accepts matching callbacks even without an outstanding browser request. `lib/app/authentication_flow.dart:43-58` resumes pending callbacks and initiates a login transition. `login_bloc.dart:68-77` exchanges the UUID; `api_authentication_remote_data_source.dart:35-40` sends only `code`. No mobile-generated state/PKCE verifier is visible in this flow. Android and iOS register a custom scheme, not a claimed HTTPS link.

The client-side lack of correlation is established; successful login injection/interception depends on the backend's exchange-code binding and redemption rules, which were unavailable. Obtain proof of one-use, short TTL, intended client/device binding and handling of unsolicited callbacks. Review a mobile transaction nonce/PKCE-equivalent backend exchange design and verified links before claiming protection. RFC 8252 explains the interception risk of custom-scheme callbacks; the app's backend-issued UUID must be assessed as its own protocol, not assumed equivalent to Google's authorization code. [RFC 8252](https://www.rfc-editor.org/info/rfc8252/)

### UR-002: Backend Security Controls

Verify OTP attempt limits and 10-minute expiry, resend invalidation, anti-enumeration/rate limiting, password-reset grant one-use/expiry, refresh rotation/reuse detection, logout revocation, account locking/deletion, authorization on every resource ID, and Google receipt/account binding. Client evidence: auth API, billing repository and notification targets. No live API calls or server audits were performed. Client guards and tests cannot prove these controls.

### UR-003: Platform Storage and Backup Policy

`android/app/src/main/AndroidManifest.xml:5-8` has no explicit backup policy; no application backup XML was found. Speaking support files and ordinary preferences contain personal state. Android's documented defaults include preferences/internal files; actual backup contents depend on the merged artifact and device settings. Verify exclusions, cloud/device-transfer behavior, iOS backup/file protection, and Keychain accessibility/migration. Do not treat a missing explicit flag as proof that tokens were extracted. [Android backup defaults](https://developer.android.com/identity/data/autobackup), [MASWE-0006](https://mas.owasp.org/MASWE/MASVS-STORAGE/MASWE-0006/), [MASTG backup test](https://mas.owasp.org/MASTG/tests/android/MASVS-STORAGE/MASTG-TEST-0009/)

### UR-004: Deployed Transport and URL Trust Policy

`lib/core/config/build_config.dart:15-28` accepts a nonempty build-time URL without enforcing HTTPS/no-user-info. Closed Testing CI validates HTTPS before building, mitigating that path, but manual builds can bypass the workflow. `AuthInterceptor` does not independently restrict credential attachment by origin. No attacker-controlled absolute authenticated request path was established. Pronunciation `_usableUrl` only trims media URLs (`pronunciation_learning_repository_impl.dart:464-466`), but its direct audio player does not attach bearer credentials. Verify backend-provided URL schemes/hosts, production TLS, redirect behavior and manually produced binaries; do not report pinning absence as an exploit.

### UR-005: Dependency and Historical Secret Assurance

`pubspec.lock` pins hosted dependencies with hashes; inspected versions include Dio 5.9.2, secure storage 10.3.1, go_router 17.3.0, billing Android 0.5.4, Firebase Messaging 16.7.0, just_audio 0.9.46 and rive_native 0.1.11. A bounded primary-source advisory check found [GHSA-cr65-55v9-xhvv](https://github.com/cfug/dio/security/advisories/GHSA-cr65-55v9-xhvv), which concerns **dio_http2_adapter**, absent from this lockfile and runtime factory. It is not a Nexlingo vulnerability finding.

No exhaustive transitive/native vulnerability database scan or Git-history secret scan was run. No package is declared vulnerability-free or unmaintained. Obtain a resolved native dependency inventory/SBOM and authoritative advisory matching before recommending specific upgrades. Do not upgrade secure storage blindly; migration is security-sensitive. [Versioned secure-storage documentation](https://pub.dev/packages/flutter_secure_storage/versions/10.3.1)

### UR-006: Release Artifact and External Configuration

Review merged release manifests, signing identity/Play key ownership, debug flags, native library compatibility, final permissions/privacy manifests, exported dependency components and iOS entitlements on actual artifacts. Inspect GitHub branch protections, required environment approvals and Play service-account permissions without exposing secrets. These cannot be established from YAML alone. Dart obfuscation is absent from the checked-in release command; it is optional defense-in-depth, not evidence of a vulnerability. Flutter 3.44.2's Gradle plugin enables release minification/shrinking by default; absence of those settings in app Gradle is not a confirmed hardening failure.

### UR-007: Privacy, Diagnostic Data and Push After Sign-Out

Debug/profile HTTP logging intentionally preserves ordinary JSON such as names/emails/learning content (`safe_logging_interceptor.dart:28,44-99`; `network_log_formatter.dart:12-78`). This follows current product requirements and is not reported as a release credential leak. Restrict real-user debugging and log sharing; confirm consent and retention requirements with product/legal owners.

FCM cleanup is best-effort and SDK token deletion is not part of `beforeLogout`; verify backend reassignment/revocation and notification payload privacy when removal fails/offline. Firebase initialization is Android-only (`firebase_push_gateway.dart:27-37`). Also verify disclosed processing of voice/AI content, privacy policy/Data Safety statements, deletion completion and third-party processor retention. No compliance violation is asserted without those external facts.

## E. Standards and Verification Boundary

Storage review uses [MASVS-STORAGE-1](https://mas.owasp.org/MASVS/controls/MASVS-STORAGE-1/) as a control reference; the [MASVS standard](https://mas.owasp.org/MASVS/02-Frontispiece/) and MASTG guide follow-up verification. MASTG procedures were referenced, not executed against a device. Relevant mappings are guidance, not a certification claim.

Existing tests passed in two groups: 467 and 482, total **949**. `flutter analyze --no-pub lib test` passed. Root analysis reported only four diagnostics in a Git-ignored local visual fixture. No new regression tests or exploit scripts were added because the authorized output is reports only. Exact commands and limitations are recorded in [AUDIT_SUMMARY.md](AUDIT_SUMMARY.md).
