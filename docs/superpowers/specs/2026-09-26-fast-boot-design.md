# Fast Boot And Authoritative Login Snapshot

Approved requirements: latest user brief, new AuthResponse includes nullable
onboardingCompleted/nextStep. Supersedes the preceding status-after-login brief
and the old generic synchronization destination. No specialist skill available.

## Journey And State Contract

- Fresh login: POST login -> atomic secure tokens/identity snapshot -> central
  routing from that response. No status or me request for a known destination.
- Restored session: local secure identity + account-keyed latest routing hint ->
  destination; after its first frame, one background status reconciliation.
- Missing/unknown routing: existing lightweight transition -> one recovery GET ->
  resolved step or existing read-only setup hub with Check again/logout. Never
  infer completion or reopen a completed form. No generic sync/error page.
- Known incomplete hint: same feature step, no blocking refresh overlay. Cached
  placement session ID may select the existing resume behavior. Login has no
  active session ID, so uses the existing placement entry, without inventing one.
- Mutation -> existing status revalidation -> cache update, no new business rules.
- Roadmap generation retains its real waiting/polling UX. No automatic mutation.
- Background errors preserve visible content; central resolver deduplicates GETs.
  Logout/account changes invalidate late results and remove the active boot hint.

## Storage And Safety

Extend existing secure token envelope with a small typed session snapshot (id,
name, email, role/provider/avatar, optional routing fields and timestamp). Atomic
storage binds identity to credentials; no token duplication or new storage SDK.
AccountSetupCache stores authoritative route hints, not whole roadmap/domain
data; corrupted data is ignored. Refresh retains identity when fields are absent,
and updates the snapshot only from fields actually returned by backend.

Legacy tokens without identity cannot unlock another account from preferences.
Use existing refresh operation for identity recovery if available, not users/me.
Transient refresh errors must retain credentials; only authoritative auth rejection
expires the session. No altered Placement/Speaking/Payment mutations.

Router remains synchronous and side-effect-free. SessionBloc owns orchestration;
UI reports first destination frame to start cached-session reconciliation. Home
and profile/SWR owners keep independent lazy data loads. DEBUG markers include
only fixed event labels and elapsed milliseconds, no identity or credentials.

## Plan

- [x] Inspect session/login/resolver/cache/router and approved prior setup flows.
- [x] Add snapshot parsing/persistence and local restoration, safe refresh errors.
- [x] Centralize login/cache/status routing; remove generic synchronization UI.
- [x] Add deterministic auth/session/router/recovery/cache regression coverage.
- [x] Format, analyzer, focused tests, rendered transition/hub review, diff check.

No full suite, APK, profile, physical device or git publication. Request-order
evidence comes from tests/code; real startup latency remains manual QA.

## Verification And Limits (September 27)

- Auth/core-token/logging/bootstrap/session/router/setup focused selection:
  342 passed. Home/onboarding selection: 120 passed. No full suite.
- Render selection: 18 passed, 51 captures. Inspected Vietnamese recovery at
  320/1.6, dark roadmap waiting at 430/1.6, lightweight login recovery, and Home
  with a deliberately pending status GET. Capture fixtures use local fake data
  and reduced motion; they are not physical latency or live backend evidence.
- Analyzer: no issues. Formatter: 34 task Dart source/test files, zero remaining
  changes. `git diff --check`: pass; existing LF/CRLF advisory messages only.
- Earlier exploratory runs are not PASS evidence: the added event transformer
  hung widget teardown, so restoration now uses the existing busy-guard pattern;
  an overlapping formatter/fix edit caused temporary syntax errors, repaired
  before clean gates; obsolete sync-screen assertions were updated to the hub.
- Cached-session render-test markers (elapsed ms, not a benchmark):
  `local_session_ready: 0`, `boot_snapshot_ready: 3`, `route_resolved: 4`,
  `destination_mounted: 398`, `background_reconcile_start: 405`.
- No verified FCM/analytics/payment/speaking eager startup request was found.
  Home feature requests remain owned by mounted features and existing SWR.
- SharedPreferences hints are account-keyed, optional and serialized for writes
  and logout clears. Absent backend flags remain absent, not invented completion
  facts. Refresh without routing preserves the older routing timestamp so it
  cannot outrank a newer status hint. Legacy credential-only installs need a
  refresh recovery; only a safely restorable identity gets zero-network boot.
- Background status cannot remount a placement intro into resume mid-task.
  Explicit mutation/status refresh supersedes a pending background read; stale
  account results cannot persist or route. Refresh rejection cleanup cannot
  expire a newer login while an old secure-storage clear is finishing.
- Transient failures preserve UI/credentials. Cached-session reconciliation runs
  once after mount; later explicit status recovery or relaunch can retry. Existing
  roadmap polling retains its lifecycle behavior; no new global retry timer.
- Manual QA: real Android/iOS cold-start/login latency, older-install migration,
  offline/expired-token recovery, account switch and actual backend login/refresh
  payloads. No device/APK/profile run or backend mutation in this task.

Evidence (ignored local artifacts): `artifacts/fast-boot-final-focused.log`,
`artifacts/fast-boot-home-onboarding.log`, `artifacts/fast-boot-final-analyze.log`,
`artifacts/fast-boot-rendered.log`, and
`artifacts/ui-review/fast-boot-2026-09-27/`.

## Task File Manifest

Files below include only this task's edits/regeneration. Other existing worktree
changes are preserved and are not claimed as fast-boot implementation.

+- `docs/product/PRODUCT.md`
- `docs/product/USER_FLOWS.md`
- `docs/superpowers/specs/2026-09-26-fast-boot-design.md`
- `lib/app/account_setup/account_setup_cache.dart`
- `lib/app/account_setup/account_setup_destination.dart`
- `lib/app/account_setup/account_setup_page.dart`
- `lib/app/account_setup/account_setup_recovery_view.dart`
- `lib/app/account_setup/account_setup_resolver.dart`
- `lib/app/account_setup/session_destination.dart`
- `lib/app/di/injection.config.dart`
- `lib/app/di/modules/network_module.dart`
- `lib/app/router/app_router.dart`
- `lib/bootstrap.dart`
- `lib/core/auth/session_snapshot.dart`
- `lib/core/auth/token_manager.dart`
- `lib/core/auth/token_pair.dart`
- `lib/core/auth/token_refresh_coordinator.dart`
- `lib/core/logging/boot_trace.dart`
- `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart`
- `lib/features/authentication/data/data_sources/backend_refresh_token_operation.dart`
- `lib/features/authentication/data/dto/authentication_dtos.dart`
- `lib/features/authentication/data/dto/authentication_dtos.g.dart`
- `lib/features/authentication/data/repositories/authentication_repository_impl.dart`
- `lib/features/authentication/domain/entities/authenticated_user.dart`
- `lib/features/authentication/presentation/bloc/login/login_bloc.dart`
- `lib/features/authentication/presentation/bloc/login/login_state.dart`
- `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- `lib/features/authentication/presentation/bloc/session/session_event.dart`
- `lib/features/authentication/presentation/bloc/session/session_state.dart`
- `lib/features/authentication/presentation/bloc/session/session_state.freezed.dart`
- `lib/features/authentication/presentation/pages/login_page.dart`
- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- `lib/l10n/generated/app_localizations.dart`
- `lib/l10n/generated/app_localizations_en.dart`
- `lib/l10n/generated/app_localizations_vi.dart`
- `test/app/account_setup/account_setup_page_test.dart`
- `test/app/account_setup/account_setup_recovery_view_test.dart`
- `test/app/account_setup/fast_boot_test.dart`
- `test/app/router/app_router_test.dart`
- `test/core/auth/session_snapshot_test.dart`
- `test/core/auth/token_refresh_coordinator_test.dart`
- `test/features/authentication/data/dto/authentication_dtos_test.dart`
- `test/features/authentication/data/repositories/authentication_repository_impl_test.dart`
- `test/features/authentication/presentation/bloc/session_bloc_test.dart`
