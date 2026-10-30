# Nexlingo Remediation Roadmap

Date: 2026-10-30. Base: `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05`.

**Planning only. No fix is implemented or approved by this report.** P0 means release-blocking priority, not necessarily Critical severity. Findings and unresolved questions are separated in [Security](SECURITY_AUDIT_REPORT.md) and [Production Readiness](PRODUCTION_READINESS_REPORT.md).

## P0 - Critical Production Blockers

### 1. Isolate Pronunciation Personal State

- **Finding:** SEC-001, High.
- **Problem:** Long-lived IPA personal caches can disclose another account's history/mastery/bookmarks.
- **Solution:** Bind personal cache reads/writes to account/session generation, clear on all session-ending transitions and reject late prior-session results. Preserve independently public catalog caches.
- **Likely files:** `pronunciation_learning_repository_impl.dart`, `network_module.dart`, auth/session cleanup and IPA repository tests. Regenerate DI only if constructor wiring changes; never manually patch generated DI.
- **Complexity:** Medium. **Regression risk:** Medium.
- **Verification:** A/B switch, logout, expiry and deletion with cached and delayed reads; assert no old result can be rendered or reinserted. Repeat existing IPA/SWR/session tests.
- **Dependencies:** None. Agree cache ownership behavior before implementing; no backend contract change required.

### 2. Preserve Originating Session Through Transport Retries

- **Finding:** SEC-002, Medium.
- **Problem:** A delayed old-session 401 can refresh/replay under the new account.
- **Solution:** Stamp request ownership once and validate it before refresh and before retry. Keep retry-once, public-request exclusions and idempotency policy. Consider rejecting late successful responses consistently.
- **Likely files:** `auth_interceptor.dart`, `token_refresh_interceptor.dart`, request-extra keys, interceptor/coordinator tests.
- **Complexity:** Medium. **Regression risk:** Medium because this is shared networking.
- **Verification:** Fake-adapter races for A -> logout -> B; delayed 401 after logout alone; queued requests; concurrent same-session refresh; change during refresh. Confirm no new-session expiry caused by old traffic.
- **Dependencies:** Coordinate with SEC-001's ownership semantics, but independently releasable fixes are possible.

### 3. Resolve the OAuth Release Gate

- **Finding:** UR-001 (unverified), related PR-003.
- **Problem:** Source accepts unsolicited custom-scheme callbacks; backend exchange binding is unknown.
- **Solution:** Obtain/document the backend security contract and prove short-lived one-use redemption and initiating-client correlation. If absent, agree a state/PKCE-equivalent protocol or claimed-link design with backend owners. Do not change endpoints speculatively.
- **Likely files/components:** OAuth browser/parser/login flow, backend authorization/exchange, Android/iOS link registration and tests.
- **Complexity:** Investigation Medium; implementation depends on backend. **Regression risk:** High for uncoordinated protocol changes.
- **Verification:** Approved staging tests for valid/cancelled/cold/warm/duplicate/unsolicited callbacks, wrong client/nonce, expired/reused code and custom-scheme interception assumptions.
- **Dependencies:** Backend participation; PR-003 environment contract. This is an unresolved sign-off gate, not an additional confirmed vulnerability.

## P1 - High Priority

### 4. Remove Refresh Credentials From URLs

- **Finding:** SEC-003, Medium.
- **Problem:** Refresh/logout query strings expose credential-bearing request targets to infrastructure logging.
- **Solution:** Agree compatible backend body-based endpoints; update mobile API annotations and generated client; inspect/redact upstream URL logging. Rotate/revoke credentials only if exposure is established and separately authorized.
- **Likely files/components:** `authentication_api.dart`, generated Retrofit output, refresh/logout contract tests, backend gateway/log/APM policy.
- **Complexity:** Medium. **Regression risk:** Medium.
- **Verification:** URI contains no synthetic token; body matches new contract; refresh/logout remain functional; server logs mask credentials.
- **Dependencies:** Backend rollout and deprecation plan. Do not silently break the current API.

### 5. Purge Account-Owned Speaking Recovery Data

- **Finding:** SEC-004, Medium; related UR-003.
- **Problem:** Pending recordings/text and metadata can remain after logout/deletion.
- **Solution:** Add an account-bound cleanup lifecycle and reject late writes; remove orphaned files under a bounded retention policy; preserve active-session retry behavior. Include journal, report and autoplay keys where appropriate.
- **Likely files:** `speaking_journal_impl.dart`, session cleanup composition, speaking recovery tests.
- **Complexity:** Medium. **Regression risk:** Medium.
- **Verification:** Temporary-directory tests for failure/purge/races/relogin; no deletion outside the exact owned directory; accepted-input and legitimate recovery still work.
- **Dependencies:** Explicit product decision for any retention beyond active account; align with SEC-001/002 ownership rules.

### 6. Make Startup Failure Recoverable and Observable

- **Findings:** PR-001 and PR-002, Medium operational gaps.
- **Problem:** Early initialization failures have no fallback UI; release failures lack app-owned remote diagnostics.
- **Solution:** Minimal independent startup error screen plus approved sanitized reporting through existing logging boundaries. Keep user-facing failure copy separate from technical causes.
- **Likely files/components:** `bootstrap.dart`, app entrypoints/configuration, logger DI, bootstrap tests; observability service only after approval.
- **Complexity:** Medium. **Regression risk:** Medium.
- **Verification:** Inject service initialization failures; verify retry without duplicate listeners; test reporter failure/offline behavior and redaction. Check synthetic non-production event end-to-end after approval.
- **Dependencies:** Privacy/retention approval for any new telemetry SDK. No package installation is authorized by this roadmap.

### 7. Establish Platform and Backend Release Evidence

- **Findings:** UR-002, UR-003, UR-006, UR-007; PR-006 if shipping iOS.
- **Problem:** Source-only review cannot verify backend enforcement, backup contents, final manifests, signing, permissions or store compliance.
- **Solution:** Define target platforms and a release evidence checklist; inspect an approved artifact and server security controls. Configure minimal backup exclusions based on actual storage policy. Verify FCM behavior after offline sign-out and account deletion.
- **Likely files/components:** Android manifest/backup rules; iOS capabilities/privacy/Keychain; backend auth/authorization/FCM/deletion; GitHub/Play environment configuration.
- **Complexity:** Medium to High depending on platform. **Regression risk:** Medium, particularly backup migration.
- **Verification:** Synthetic OTP abuse/expiry and ownership tests in authorized staging; backup/restore on devices; signed-artifact debug/permission inspection; Play license-testing purchase and account switch. Never run against real users without authorization.
- **Dependencies:** SEC-001 through SEC-004; backend and release-owner access. Actual deployment requires separate authorization.

## P2 - Improvements

### 8. Validate Environment Origins Centrally

- **Findings:** PR-003, UR-004.
- **Problem:** Hardcoded OAuth origin can differ from configured API; manual builds bypass CI's HTTPS validation.
- **Solution:** Document allowed origin relationships; enforce HTTPS/no-user-info for staging/production in build configuration; restrict authenticated absolute URLs if supported. Keep explicitly approved development loopback behavior.
- **Files:** `bootstrap.dart`, `build_config.dart`, `network_module.dart`, tests.
- **Complexity:** Low to Medium. **Regression risk:** Medium for staging/custom environments.
- **Verification:** Configuration matrix and fake browser/API host checks; no live endpoint probing needed.
- **Dependencies:** UR-001/backend contract; use a small validation change, not networking replacement.

### 9. Measure Before Optimizing Persistence or Rendering

- **Finding:** PR-004; unmeasured device performance.
- **Problem:** Whole-cache encoding/write queues may cost frame time; native media/startup costs are unmeasured.
- **Solution:** Profile representative cold/warm startup, Home refresh, tab transitions, cache bursts and speaking. Coalesce redundant writes only if justified; preserve clearing barriers.
- **Files:** `swr_cache.dart`, `cache_storage.dart`, focused cache tests; existing image/media paths only if profiling identifies them.
- **Complexity:** Measurement Low to Medium; fix Medium. **Regression risk:** Medium.
- **Verification:** Compare frame-time percentiles, memory plateau, write counts and cache/session tests on the same device/dataset.
- **Dependencies:** SEC-001/002 first. Do not weaken atomic Home presentation or remove accessibility behavior to improve a benchmark.

### 10. Strengthen Dependency and Artifact Provenance

- **Findings:** PR-005, UR-005/006.
- **Problem:** Native resolution and vulnerability assurance are incomplete; short-lived AAB storage is not a long-term release evidence archive.
- **Solution:** Wrapper checksum, resolved native dependency inventory, advisory matching/SBOM and durable approved artifact hash/symbol metadata. Add lockfile enforcement where compatible. Keep action SHA pins and trusted-SHA deployment checks.
- **Files/components:** Gradle wrapper, native resolution files, workflows, approved artifact storage.
- **Complexity:** Medium. **Regression risk:** Low to Medium.
- **Verification:** Repeated clean-run graph comparison and dependency advisory review. Reject unrelated advisory matches such as the absent `dio_http2_adapter` package.
- **Dependencies:** Release-owner policy; no blanket package upgrades.

## P3 - Optional Enhancements

### 11. Correct Stale Developer Documentation

- **Finding:** PR-007, Low.
- **Problem:** README demo/refresh descriptions disagree with runtime.
- **Solution:** Correct bounded sections and label historical checklists.
- **Files:** README and relevant historical/current documentation links.
- **Complexity / regression risk:** Low / Low.
- **Verification:** Cross-check with DI and passing auth contract tests.
- **Dependencies:** None.

### 12. Evaluate Threat-Model-Driven Hardening

- **Finding:** UR-006/M7, no confirmed binary vulnerability.
- **Problem:** Final binary has not been reviewed; Dart obfuscation is not configured.
- **Solution:** After threat-model review, consider Dart obfuscation with retained symbols and any justified integrity controls. Do not treat root detection, screenshot blocking or certificate pinning as universally required, and never place secrets in the client assuming obfuscation protects them.
- **Files/components:** Release workflow, symbols storage and native configuration only where justified.
- **Complexity:** Low to High by measure. **Regression risk:** Medium; platform/network hardening can lock out legitimate users.
- **Verification:** Artifact inspection, symbolicated synthetic crash, accessibility/network compatibility and recovery behavior.
- **Dependencies:** PR-002/005 observability/provenance and explicit approval of the threat model.

## Exit Criteria

1. Approved fixes for SEC-001/002 have targeted account-switch regression tests and relevant existing suites passing.
2. SEC-003/004 are resolved or explicitly risk-accepted by owners with supporting backend/privacy evidence.
3. UR-001/002/003/006 release gates have documented results; unresolved items are not labelled PASS.
4. Formatter/analyzer and full CI pass from a clean checkout; the local ignored fixture is not mistaken for tracked CI source.
5. Approved artifacts are checked on target devices, with performance/permission/billing/backup evidence and a rollback owner.
6. Reviewers approve implementation and deployment separately. The audit itself ends with these four reports.
