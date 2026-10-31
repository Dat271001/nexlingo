# Nexlingo Audit Handoff

> Historical audit at `50faa7c9`. Implementation was subsequently authorized;
> see [Security Remediation Result](SECURITY_REMEDIATION_RESULT.md) for current
> changes, verification and remaining release gates. Findings below describe
> the original audited revision.

Date: 2026-10-30. **Audit only. Await explicit approval before implementing fixes.**

## Revision and Scope

- Base explicitly requested by user: `main-dev`.
- Base/HEAD SHA: `50faa7c9cf0b832b009ee5bdcbb49e6a9cfc0d05`.
- Audit branch: `audit/owasp-mobile-production`, created in the preceding branch-creation step; worktree was clean when audit began.
- Local `main-dev` and locally recorded `origin/main-dev` matched HEAD. No fetch was performed; remote freshness beyond that tracking ref is not asserted.
- Only four requested Markdown reports were added. No source/config/lockfile changes, fixes, new tests, commits, pushes or deployments.
- Scope: mobile auth/session/OAuth/OTP, API and retry layer, cache/storage, speaking recovery, notifications, billing, selected routing/UI lifecycle, Android/iOS configuration, dependencies and CI/CD. This is a bounded source audit, not exhaustive path coverage or a live penetration test.

## Architecture

Flutter **3.44.2**, Dart **3.12.2** verified with the installed SDK. Feature-first presentation/domain/data, flutter_bloc/Cubit, go_router stateful shell, get_it/injectable, Dio/Retrofit, secure token envelope, preferences-backed account-scoped SWR and recovery storage. Android has three flavors. iOS has Runner plus CocoaPods/Swift Package integration but no verified release lane. Real API auth is wired at runtime; demo auth is a fixture/factory. Firebase push is Android-only; Google billing entitlements are backend-verified. No backend implementation was identified in the inspected repository.

## Findings

**Confirmed security findings: 0 Critical / 1 High / 3 Medium / 0 Low. Seven unverified security review items, UR-001 through UR-007.** Severity counts exclude production-readiness gaps and optional hardening; overlapping OWASP mappings do not add to the four unique findings.

| ID | Severity | Essential evidence / consequence |
| --- | --- | --- |
| SEC-001 | High | `pronunciation_learning_repository_impl.dart:26-41,109-155`: singleton personal cache is not account-scoped or cleared at logout; A's mastery/history/bookmarks can appear to B |
| SEC-002 | Medium | `token_refresh_interceptor.dart:24-47`: delayed A request's 401 can refresh/replay with current B credentials; no originating revision stamp |
| SEC-003 | Medium | `authentication_api.dart:54-58,66-71`: refresh token in refresh/logout URL query; infrastructure log exposure surface, actual log retention unknown |
| SEC-004 | Medium | `speaking_journal_impl.dart:155-213,256-260` and `network_module.dart:152-164`: pending voice/text/recovery metadata not purged on sign-out/deletion |

Five most important established issues across security and operations: the four above plus **PR-001**, no user-facing fallback when startup initialization fails before `runApp` (`bootstrap.dart:57-83,162-174`). PR-002 additionally identifies missing app-owned remote release error reporting. All security exploitation scenarios are source-derived; none was exercised against a real server/account/device.

**Release assessment:** Hold unconditional production sign-off. Resolve account isolation first, coordinate credential/body transport and sensitive-data cleanup, and obtain OAuth/backend/artifact evidence. Local tests passing is necessary, not sufficient.

Performance: SWR repeatedly encodes/queues whole snapshots (`swr_cache.dart:123-174,284-299`); profile before optimizing. Home already starts reads concurrently and coalesces refresh. Main artwork uses decode-size limits. No measured jank/memory leak/startup regression is claimed; no broad architectural rewrite recommended.

## Validation Commands and Results

Commands ran from `D:\Flutter_Projects\nexlingo` using the existing SDK at `C:\Users\HP\fvm\versions\3.44.2\bin`. In the commands below, `flutter` and `dart` mean those SDK binaries, not the older binaries on system PATH.

| Check | Result |
| --- | --- |
| `git status --short --branch` | Clean audit branch at start; only `docs/audits/` added at completion |
| `git rev-parse HEAD main-dev origin/main-dev` | All three returned the base SHA above |
| `flutter --version` | Flutter 3.44.2 / Dart 3.12.2 |
| Initial `.\.fvm\flutter_sdk\bin\flutter.bat analyze --no-pub` | Could not launch: workspace SDK path was unavailable; used existing versioned SDK without installing/configuring anything |
| `flutter analyze --no-pub` | Exit 1: four diagnostics only in ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart` at 21, 69, 86, 219 |
| `git check-ignore artifacts/ui-review/rive-mascot/profile_fixture.dart` | Confirmed ignored local fixture; not reported as a tracked CI defect |
| `flutter analyze --no-pub lib test` | Exit 0, no issues |
| `dart format --output=none --set-exit-if-changed lib test` | Exit 0, 761 files, zero changes |
| Test group A below | Exit 0, **467 passed** |
| Test group B below | Exit 0, **482 passed** |
| `git diff --check` | Exit 0 |
| Limited tracked secret-pattern scan, filenames only | No candidate paths for private-key/AWS/GitHub/Slack-token patterns; not a complete/history scan |
| Dependency/config inventory and primary-source advisory check | No applicable verified CVE asserted; the reviewed Dio HTTP/2 adapter advisory does not apply to the installed dependency graph |

Exact test groups (existing tests only, using fake adapters/repositories/platforms):

```text
flutter test --no-pub --reporter compact test/core test/features/authentication/data test/features/authentication/domain test/features/authentication/presentation/bloc test/features/authentication/oauth_flow_test.dart test/features/authentication/oauth_callback_delivery_test.dart test/features/premium/billing_repository_test.dart test/features/premium/billing_cubit_test.dart test/features/notifications/fcm_service_test.dart test/features/notifications/notification_repository_test.dart test/features/speaking/data

flutter test --no-pub --reporter expanded test/app/router/app_router_test.dart test/bootstrap_test.dart test/features/pronunciation/data test/features/pronunciation/presentation/bloc test/features/home/presentation/home_page_test.dart test/features/vocabulary/presentation/learning_overview_test.dart test/features/notifications/notification_navigation_test.dart test/features/notifications/notification_target_test.dart test/features/speaking/presentation/speaking_lifecycle_test.dart test/features/speaking/presentation/speaking_active_session_test.dart
```

Total: **949 tests passed** across these disjoint groups. This is not the full repository suite. No dedicated regression test for the newly identified vulnerabilities was added or run. File/source inspection used CodeGraph first, then targeted `rg`, `Get-Content` and Git queries for missing details/configuration. Public OWASP/RFC/Android/package/advisory sources were consulted; no live Nexlingo API was contacted.

## Unverified Controls and Skipped Checks

1. **UR-001:** Backend OAuth UUID redemption binding/state/PKCE-equivalent protection and custom-scheme interception. Client accepts unsolicited callbacks; end-to-end exploitability unverified.
2. **UR-002:** Backend OTP limits/expiry/reuse, reset/refresh revocation, authorization, purchase validation and account deletion completion.
3. **UR-003:** Actual device backup contents, Keychain/Keystore/file protection and recovery cleanup policy.
4. **UR-004:** Deployed TLS, manual-build URL policy, origin/redirect/media URL restrictions.
5. **UR-005:** Exhaustive transitive/native advisory matching and historical secret scanning.
6. **UR-006:** Signed artifact/merged manifests/debug flags/native compatibility, external CI protections/secrets permissions, Play/iOS release configuration.
7. **UR-007:** Privacy consent/retention/disclosures, real-user debug logging, third-party processing, offline sign-out push behavior.

Skipped by safety/scope: release/native builds, package installation/upgrade/resolution, code generation, deployment, device penetration/backup tests, real purchases, live API/OTP abuse tests, remote GitHub/Play inspection, full test suite and physical-device visual/performance review. iOS device/build verification requires macOS. Secrets, keystores, private logs and user recordings were not opened. No generated binary was used as proof of this revision's release behavior.

False positives deliberately avoided: absence of explicit app-level minify flags (Flutter plugin enables shrinking), missing Podfile microphone macro (SPM can derive it from Info.plist), custom-scheme existence alone proving takeover, absent certificate pinning proving insecurity, demo credentials implying runtime backdoor, and unrelated `dio_http2_adapter` advisory implying Dio 5.9.2 is vulnerable.

## Next Review Order

SEC-001 -> SEC-002 -> resolve UR-001 with backend -> SEC-003/004 -> startup/observability -> artifact/backend/privacy verification -> measured optimizations/provenance -> optional hardening/docs. Keep changes small and account-bound; no wholesale refactor or blind dependency upgrade.

- [Security report and detailed evidence](SECURITY_AUDIT_REPORT.md)
- [Production readiness and CI/CD review](PRODUCTION_READINESS_REPORT.md)
- [Prioritized remediation roadmap](REMEDIATION_ROADMAP.md)

**STOP: reports complete. Implementation requires explicit approval.**
