# Final Production Setup Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Complete the approved final production setup flow after authentication: local App Onboarding, secure session restore, account setup resolution, contract-gated placement entry/result, truthful Goal Survey handling, settings, congratulations, and Home entry.

**Architecture:** Keep `SessionBloc` as the router-facing gate. Move post-auth setup interpretation and account-scoped cache policy into focused app-level account setup classes. Establish the approved physical feature boundaries: local intro UI in `lib/features/app_onboarding/`, placement test question/result business state in `lib/features/placement_test/`, and Goal Survey presentation/state/request mapping in `lib/features/goal_survey/`. Keep router redirects free of storage/API/business work, preserve backend endpoint paths, and preserve existing real backend auth, token manager, token refresh, Dio, repository, and shell navigation architecture.

**Tech Stack:** Flutter, Dart, flutter_bloc, Freezed for `SessionState`, go_router, Retrofit/Dio, shared_preferences, flutter_secure_storage, ARB localization, flutter_test, bloc_test, get_it/injectable.

**Spec:** `docs/superpowers/specs/2026-08-29-bootstrap-session-onboarding-stabilization-design.md`

## Global Constraints

- Execute from the approved design branch and create the implementation branch from that history so the approved spec and this plan travel with the feature.
- Do not implement directly on `main`.
- Execution must follow `superpowers:subagent-driven-development`: use or verify an isolated worktree/workspace through that workflow, maintain its progress ledger, never implement directly on `main`, and keep the approved spec/plan commits reachable from the implementation branch.
- Do not rebuild authentication, token refresh, Dio, secure storage, router, placement, or Goal Survey from scratch.
- Do not introduce a second token manager, refresh coordinator, Dio contract, or auth repository.
- Do not store access tokens, refresh tokens, passwords, auth headers, or sensitive session data in `SharedPreferences`.
- Do not persist backend onboarding truth as authoritative local state. Account-scoped cached copies are allowed only under the `AccountSetupCache` policy and remain non-authoritative.
- Do not call `SharedPreferences` or `FlutterSecureStorage` from widgets or router redirects.
- Use `GET /api/v1/onboarding/status` as the authoritative backend account setup source of truth.
- Physical Flutter feature ownership must move toward:
  - `lib/features/app_onboarding/`: local mobile intro only;
  - `lib/features/placement_test/`: placement intro, start/skip/resume gating, `PlacementTestBloc`, questions, audio/pronunciation interaction, completion, and Placement Result;
  - `lib/features/goal_survey/`: local predefined option catalog, Goal Survey presentation/state, request mapping, validation, and retry.
- `lib/app/account_setup/` may contain the account setup resolver, cache, destination, and a small host/page that composes destinations; it must not own Placement Test or Goal Survey business state.
- Preserve backend endpoint paths such as `/api/v1/onboarding/placement-test/*`; backend API namespace does not determine Flutter feature ownership.
- Do not invent backend fields, enum values, session identifiers, endpoints, or resume semantics.
- Unknown `nextStep` or internally inconsistent onboarding status resolves to a recoverable unsupported/ambiguous state with raw backend evidence and Retry.
- `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` alone must not be treated as verified `NOT_STARTED`.
- If the backend cannot distinguish placement not-started from in-progress, do not show Skip, do not assume Start is safe, do not automatically call `/start`, do not invent a session id, and do not use deprecated `/next-question` without verified state.
- Start and Skip are available only when the latest verified backend contract provides trustworthy not-started evidence.
- Resume is available only when a verified resume-safe contract exists.
- Goal Survey Other/custom text is blocked until the backend exposes a verified custom/free-text field; do not display a TextField that the app cannot truthfully submit.
- Keep existing predefined local Goal Survey options working when verified evidence for those options exists; do not invent a new option catalog.
- The product owner has confirmed predefined Goal Survey answers already exist locally in the mobile implementation. Before declaring them missing, execution must search current implementation work, current design work, `origin/main`, all reachable refs/history, tests, docs, artifacts, and stable option-code/model files.
- LoginPage must not directly navigate to Home; authenticated session state drives routing.
- Router redirects must not perform storage reads, token refresh, `/auth/me`, `/onboarding/status`, placement start, placement skip, or Goal Survey submission.
- Keep public App Onboarding and authenticated backend account setup as separate concepts.
- Logout must clear secure auth state through the existing logout path and must not clear `hasSeenAppIntro`.
- Use existing `DESIGN.md` tokens/components and responsive helpers; do not add packages, Widgetbook, golden-test infrastructure, analytics, offline semantics, or new learning/progress rules.

---

## Current Implementation Evidence

- `lib/bootstrap.dart` already creates `SharedPreferencesAppPreferences`, real backend auth repository dependencies, `OnboardingStatusResolver`, and `SessionBloc`.
- `lib/app/router/app_router.dart` already has `/intro`, `/onboarding`, auth routes, protected shell routes, and redirects from `SessionState` without direct API/storage calls.
- `lib/core/preferences/app_preferences.dart` already owns `hasSeenAppIntro`.
- `lib/features/authentication/presentation/bloc/session/session_bloc.dart` already gates App Intro before auth restore and resolves authenticated users through `OnboardingStatusResolver`.
- `lib/features/onboarding/domain/onboarding_status_resolver.dart` currently treats `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` as `placementIntro`; the approved spec now requires this to be ambiguous unless verified not-started evidence exists.
- `lib/features/onboarding/presentation/app_intro_page.dart` is still a single intro page under `features/onboarding`; the approved boundary is `features/app_onboarding` with Welcome plus exactly three slides.
- `lib/features/onboarding/presentation/onboarding_page.dart` still hosts placement, Goal Survey, settings, and completion concerns in one large page; the plan must split that production ownership into an account setup host plus `features/placement_test` and `features/goal_survey`.
- `lib/features/onboarding/presentation/bloc/placement_test_bloc.dart` already owns placement start, answer selection, recording, submit, completion, and result state, but it must move to `features/placement_test` and make result explicitly backend-backed through `GET /placement-test/result`.
- `lib/features/onboarding/data/api/onboarding_api.dart` has status/start/submit/pronunciation/complete/result/goal/settings/complete endpoints but no skip method yet.
- `lib/features/onboarding/domain/onboarding_repository.dart` still includes older `isOnboardingCompleted`, `setOnboardingCompleted`, and `resetOnboardingCompleted` compatibility methods.
- Planning-time search of current `main` found no reusable predefined Goal Survey option catalog, while the product owner confirmed such answers exist locally in the mobile implementation. Execution must perform the deeper reference/history search defined in Task 7 before treating the catalog as missing.
- Brand asset evidence: `pubspec.yaml` currently registers only pronunciation exercise data, while Android/iOS launcher icon assets exist. Execution must reuse/expose a real Nexlingo brand/logo asset if usable, or stop with a concrete UI asset blocker; do not substitute a generic Material icon as the app logo.
- Cached OpenAPI evidence from 2026-08-30 confirms `/placement-test/skip` exists, status has no placement `NOT_STARTED` / `IN_PROGRESS` discriminator and no active placement session id, and `GoalSurveyRequest` has no custom/free-text Other field.

## File Structure

Create:

- `lib/app/account_setup/account_setup_cache.dart`: account-scoped, non-authoritative setup cache backed by `SharedPreferences`.
- `lib/app/account_setup/account_setup_destination.dart`: typed post-auth setup destination consumed by `SessionBloc`, router, and setup pages.
- `lib/app/account_setup/account_setup_resolver.dart`: fetches `/onboarding/status`, consults cache policy, maps status to destinations, and preserves raw evidence for unsupported states.
- `lib/app/account_setup/account_setup_page.dart`: small authenticated setup host that composes feature-owned placement, goal survey, settings, unsupported, and congratulations destinations without owning placement or goal survey business state.
- `lib/features/app_onboarding/presentation/app_onboarding_page.dart`: local App Onboarding Welcome plus exactly three slides.
- `lib/features/placement_test/domain/entities/placement_question.dart`: moved placement question entities.
- `lib/features/placement_test/domain/entities/placement_result.dart`: moved placement result entity.
- `lib/features/placement_test/domain/repositories/placement_test_repository.dart`: feature-owned placement repository contract using existing backend endpoints.
- `lib/features/placement_test/data/placement_test_repository_impl.dart`: feature-owned placement request mapping and repository implementation.
- `lib/features/placement_test/presentation/bloc/placement_test_bloc.dart`: moved placement state owner.
- `lib/features/placement_test/presentation/placement_test_view.dart`: placement intro/question/result UI extracted from the current onboarding page.
- `lib/features/goal_survey/domain/entities/goal_survey_submission.dart`: Goal Survey submission entity moved from onboarding submissions.
- `lib/features/goal_survey/domain/goal_survey_option_catalog.dart`: verified local predefined option catalog, if found by Task 7.
- `lib/features/goal_survey/domain/repositories/goal_survey_repository.dart`: feature-owned Goal Survey repository contract.
- `lib/features/goal_survey/data/goal_survey_repository_impl.dart`: feature-owned Goal Survey request mapping and repository implementation.
- `lib/features/goal_survey/presentation/goal_survey_view.dart`: Goal Survey UI/state extracted from the current onboarding page.
- `test/app/account_setup/account_setup_cache_test.dart`: cache keying, account isolation, non-authoritative behavior.
- `test/app/account_setup/account_setup_resolver_test.dart`: backend status mapping, cache fast path, ambiguity guard.
- `test/features/app_onboarding/presentation/app_onboarding_page_test.dart`: Welcome, Start, slides, Skip, completion, responsive/large text.
- `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`: moved placement BLoC tests.
- `test/features/placement_test/presentation/placement_test_view_test.dart`: placement intro/question/result widget tests.
- `test/features/goal_survey/domain/goal_survey_option_catalog_test.dart`: verified predefined option catalog tests if a catalog is found.
- `test/features/goal_survey/presentation/goal_survey_view_test.dart`: Goal Survey UI/state tests.

Modify:

- `lib/core/constants/storage_keys.dart`: add account setup cache prefix; remove `onboardingCompleted` only after reference analysis proves it is dead.
- `lib/bootstrap.dart`: construct and pass `AccountSetupCache` / `AccountSetupResolver`.
- `lib/app/app_dependencies.dart`: carry only the dependencies the router/setup pages need after the resolver/cache split.
- `lib/app/router/app_router.dart`: import App Onboarding from the new feature, project account setup states to `/onboarding`, keep redirects state-only, and route `/verify-otp` nowhere.
- `lib/features/authentication/presentation/bloc/session/session_event.dart`: add focused App Onboarding Start and account setup acknowledgement events.
- `lib/features/authentication/presentation/bloc/session/session_state.dart`: replace onboarding destination type with account setup destination and carry App Onboarding started/loading flags.
- `lib/features/authentication/presentation/bloc/session/session_state.freezed.dart`: regenerated after `session_state.dart` changes.
- `lib/features/authentication/presentation/bloc/session/session_bloc.dart`: coordinate App Onboarding Start/completion, auth restore, account setup resolver/cache, retry, completion acknowledgement, logout, and stale-session protection.
- `lib/features/onboarding/domain/onboarding_status_resolver.dart`: delete or convert to a compatibility wrapper only if references require it; do not leave a second production status interpreter.
- `lib/features/onboarding/domain/entities/onboarding_destination.dart`: delete or convert to a compatibility wrapper only if references require it.
- `lib/features/onboarding/domain/onboarding_repository.dart`: narrow to account setup/status/settings/complete responsibilities after placement and Goal Survey contracts are owned by their features; retain compatibility methods only if reference analysis requires them.
- `lib/features/onboarding/data/api/onboarding_api.dart`: add `POST /api/v1/onboarding/placement-test/skip`.
- `lib/features/onboarding/data/api/onboarding_api.g.dart`: regenerated by Retrofit.
- `lib/features/onboarding/data/data_sources/onboarding_remote_data_source.dart`: add skip.
- `lib/features/onboarding/data/dto/onboarding_dtos.dart`: keep schema fields aligned with OpenAPI; do not add Goal Survey custom text.
- `lib/features/onboarding/data/dto/onboarding_dtos.g.dart`: regenerated if DTO inputs change.
- `lib/features/onboarding/data/onboarding_repository_impl.dart`: narrow to account setup/status/settings/complete responsibilities after placement and Goal Survey implementations move to feature ownership.
- `lib/features/onboarding/domain/entities/placement_question.dart`: delete after moving imports to `features/placement_test`, or leave only a temporary compatibility export if reference analysis proves it is needed inside this branch.
- `lib/features/onboarding/domain/entities/placement_result.dart`: delete after moving imports to `features/placement_test`, or leave only a temporary compatibility export if reference analysis proves it is needed inside this branch.
- `lib/features/onboarding/domain/entities/onboarding_submissions.dart`: split `GoalSurveySubmission` into `features/goal_survey`; keep `OnboardingSettingsSubmission` in account setup/onboarding only if settings remains there.
- `lib/features/onboarding/presentation/bloc/placement_test_bloc.dart`: move to `features/placement_test`; old path must not remain the production owner.
- `lib/features/onboarding/presentation/onboarding_page.dart`: replace with or delegate to `AccountSetupPage`; it must not remain a giant page owning placement and Goal Survey business state.
- `pubspec.yaml`: add an existing real Nexlingo logo/launcher source as a Flutter asset only if Task 3 brand audit proves that is the correct reusable asset path. Do not add new packages.
- `lib/l10n/arb/app_en.arb`: add or revise only approved setup-flow copy.
- `lib/l10n/arb/app_vi.arb`: add or revise Vietnamese setup-flow copy.
- `lib/l10n/generated/app_localizations.dart`: regenerated by `fvm flutter gen-l10n`.
- `lib/l10n/generated/app_localizations_en.dart`: regenerated by `fvm flutter gen-l10n`.
- `lib/l10n/generated/app_localizations_vi.dart`: regenerated by `fvm flutter gen-l10n`.
- `docs/product/PRODUCT.md`: narrow source-of-truth update for App Onboarding, account setup cache, placement ambiguity, Goal Survey Other blocker, final flow.
- `docs/product/USER_FLOWS.md`: narrow Auth/Session/App Onboarding/Account Setup flow update.
- `test/core/preferences/app_preferences_test.dart`: extend if account cache storage-key assertions need coverage.
- `test/bootstrap_test.dart`: verify runtime graph has account setup resolver/cache and no production OTP dependencies.
- `test/app/router/app_router_test.dart`: App Onboarding/router/cache/no-flash/unsupported/completion route tests.
- `test/features/authentication/presentation/bloc/session_bloc_test.dart`: App Onboarding Start semantics, secure-token preservation, account setup cache/resolver, completion acknowledgement, stale-session protection.
- `test/features/onboarding/domain/onboarding_status_resolver_test.dart`: replace with account setup resolver tests or keep only as compatibility tests if wrapper remains.
- `test/features/onboarding/presentation/app_intro_page_test.dart`: move/replace with App Onboarding tests.
- `test/features/onboarding/presentation/onboarding_page_test.dart`: replace with account setup host compatibility coverage only if the legacy filename remains; placement and Goal Survey behavior must move to their feature test directories.
- `test/features/onboarding/presentation/bloc/placement_test_bloc_test.dart`: move to `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`.
- `test/features/onboarding/data/api/onboarding_api_test.dart`: skip/result/contract tests.
- `test/features/onboarding/data/onboarding_repository_impl_test.dart`: keep account setup/status/settings/complete tests after placement and Goal Survey repository mapping move.
- `test/features/placement_test/data/placement_test_repository_impl_test.dart`: skip/start/submit/complete/result mapping tests.
- `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`: backend-supported Goal Survey request mapping tests.
- `test/helpers/fakes/fake_onboarding_repository.dart`: keep only account setup/status/settings/complete controls after feature split.
- `test/helpers/fakes/fake_placement_test_repository.dart`: placement start/skip/result/status call-counter controls.
- `test/helpers/fakes/fake_goal_survey_repository.dart`: Goal Survey submission call-counter controls.

---

### Task 0: Execution Setup And Contract Evidence

**Files:**
- Modify: no repository files.
- Test: no Dart tests.

**Interfaces:**
- Consumes: approved spec at `docs/superpowers/specs/2026-08-29-bootstrap-session-onboarding-stabilization-design.md`.
- Produces: SDD implementation workspace, implementation branch, immutable base SHA, progress ledger, and current backend contract evidence for later task reviews.

- [ ] **Step 1: Confirm approved design branch and clean tree**

```powershell
git fetch origin
git branch --show-current
git rev-parse HEAD
git status --short
```

Expected: branch is `design/final-production-flow`; status prints no output.

- [ ] **Step 2: Record immutable base and create SDD implementation workspace**

```powershell
$env:IMPLEMENTATION_BASE = (git rev-parse main)
git worktree add D:\Flutter_Projects\nexlingo_worktrees\final-production-setup-flow -b refactor/final-production-setup-flow HEAD
Set-Location D:\Flutter_Projects\nexlingo_worktrees\final-production-setup-flow
git rev-parse HEAD
git branch --show-current
git status --short
```

Expected: the isolated SDD workspace is on `refactor/final-production-setup-flow`, starts from the approved design/plan history, and status prints no output. If the `superpowers:subagent-driven-development` skill chooses an equivalent isolated workspace path, record that exact path in the SDD progress ledger before Task 1.

- [ ] **Step 2a: Initialize SDD progress tracking**

Create or update the progress ledger required by `superpowers:subagent-driven-development` in the implementation workspace. Record:

- implementation branch `refactor/final-production-setup-flow`;
- immutable base SHA from `$env:IMPLEMENTATION_BASE`;
- approved spec path;
- approved plan path;
- task list from this plan;
- rule that each task uses a fresh implementer subagent and task-level review before the next dependent task.

- [ ] **Step 3: Fetch latest OpenAPI when available**

```powershell
$openApiPath = Join-Path $env:TEMP 'nexlingo-openapi-final-production-setup.json'
curl.exe -L --max-time 90 -s -o $openApiPath https://english-app-backend-production.onrender.com/v3/api-docs
if ($LASTEXITCODE -ne 0) { throw "OpenAPI fetch failed with exit code $LASTEXITCODE" }
if ((Get-Item $openApiPath).Length -le 0) { throw "OpenAPI file is empty" }
```

Expected: fetch succeeds. If Render is unavailable, use the cached `C:\Users\HP\AppData\Local\Temp\nexlingo-openapi-2026-08-30.json` only for comparison and record the live fetch failure in the task review.

- [ ] **Step 4: Verify status and Goal Survey schemas**

```powershell
$json = Get-Content $openApiPath -Raw | ConvertFrom-Json
$json.paths.PSObject.Properties.Name |
  Where-Object { $_ -match '/api/v1/onboarding' } |
  Sort-Object
$json.components.schemas.OnboardingStatusResponse.properties | ConvertTo-Json -Depth 20
$json.components.schemas.GoalSurveyRequest | ConvertTo-Json -Depth 20
```

Expected evidence:

- `/api/v1/onboarding/placement-test/skip` is present.
- `OnboardingStatusResponse` does not contain `placementSessionId`, `placementStatus`, `NOT_STARTED`, or `IN_PROGRESS`.
- `GoalSurveyRequest` does not contain a custom/free-text Other field.

- [ ] **Step 5: Commit**

No commit is created by Task 0.

---

### Task 1: Account Setup Cache And Resolver

**Files:**
- Create: `lib/app/account_setup/account_setup_cache.dart`
- Create: `lib/app/account_setup/account_setup_destination.dart`
- Create: `lib/app/account_setup/account_setup_resolver.dart`
- Create: `test/app/account_setup/account_setup_cache_test.dart`
- Create: `test/app/account_setup/account_setup_resolver_test.dart`
- Modify: `lib/core/constants/storage_keys.dart`
- Modify: `test/features/onboarding/domain/onboarding_status_resolver_test.dart`

**Interfaces:**
- Consumes: `AuthenticatedUser`, `OnboardingRepository.getStatus()`, `OnboardingStatus`, `AppFailure`, `Result`.
- Produces:
  - `AccountSetupCache.accountKeyFor(AuthenticatedUser user)` returning `String?`
  - `AccountSetupSnapshot`
  - `SharedPreferencesAccountSetupCache`
  - `AccountSetupDestination`
  - `AccountSetupDestinationKind`
  - `AccountSetupResolver.resolve(AuthenticatedUser user)`
  - `AccountSetupResolver.revalidate(AuthenticatedUser user)`

- [ ] **Step 1: Write cache tests first**

If account setup cache classes do not exist yet, first create minimal compilable shells with the planned names and deliberately incomplete behavior. Do not implement the approved cache semantics until after behavioral RED is observed.

Create `test/app/account_setup/account_setup_cache_test.dart` with tests named:

```dart
test('missing account setup cache reads as null', () async {});
test('complete cache is account-scoped by authenticated user id', () async {});
test('cache for one account is never returned for another account', () async {});
test('incomplete cache is retained as evidence but is not a complete fast path', () async {});
test('empty authenticated user id disables cache key instead of using raw email', () async {});
test('completion acknowledgement never fabricates backend completion fields', () async {});
test('cache stores no token or auth header keys', () async {});
```

The tests must use `SharedPreferences.setMockInitialValues(<String, Object>{});` and `DemoAuthenticatedUsers.learner` or explicit `AuthenticatedUser` values. Assert that `SharedPreferences` does not contain `StorageKeys.tokenPair` after writing account setup cache and that persisted keys do not contain raw email addresses.

- [ ] **Step 2: Run RED for cache tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_cache_test.dart
```

Expected RED: before changing implementation behavior, create a minimal compilable `AccountSetupCache` shape if necessary so the tests compile; failures must be behavioral, such as raw email fallback, missing completion acknowledgement storage, or fabricated backend completion fields.

- [ ] **Step 3: Implement account setup cache**

Add `StorageKeys.accountSetupCachePrefix` in `lib/core/constants/storage_keys.dart`:

```dart
static const String accountSetupCachePrefix = 'account_setup.cache.';
```

Create `lib/app/account_setup/account_setup_cache.dart` with:

```dart
import 'dart:convert';

import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class AccountSetupSnapshot {
  const AccountSetupSnapshot({
    required this.backendOnboardingCompleted,
    required this.placementCompleted,
    required this.goalCompleted,
    required this.settingsCompleted,
    required this.completionAcknowledged,
    required this.cachedAt,
  });

  final bool backendOnboardingCompleted;
  final bool placementCompleted;
  final bool goalCompleted;
  final bool settingsCompleted;
  final bool completionAcknowledged;
  final DateTime cachedAt;

  bool get isHomeFastPathEligible =>
      backendOnboardingCompleted && completionAcknowledged;

  Map<String, Object> toJson() => <String, Object>{
    'backendOnboardingCompleted': backendOnboardingCompleted,
    'placementCompleted': placementCompleted,
    'goalCompleted': goalCompleted,
    'settingsCompleted': settingsCompleted,
    'completionAcknowledged': completionAcknowledged,
    'cachedAt': cachedAt.toIso8601String(),
  };

  static AccountSetupSnapshot? fromJson(Map<String, Object?> json) {
    final cachedAtRaw = json['cachedAt'];
    final cachedAt = cachedAtRaw is String ? DateTime.tryParse(cachedAtRaw) : null;
    if (cachedAt == null) return null;
    return AccountSetupSnapshot(
      backendOnboardingCompleted: json['backendOnboardingCompleted'] == true,
      placementCompleted: json['placementCompleted'] == true,
      goalCompleted: json['goalCompleted'] == true,
      settingsCompleted: json['settingsCompleted'] == true,
      completionAcknowledged: json['completionAcknowledged'] == true,
      cachedAt: cachedAt,
    );
  }
}

abstract interface class AccountSetupCache {
  static String? accountKeyFor(AuthenticatedUser user) {
    final id = user.id.trim();
    if (id.isNotEmpty) return 'id:$id';
    return null;
  }

  Future<AccountSetupSnapshot?> read(String accountKey);

  Future<void> write(String accountKey, AccountSetupSnapshot snapshot);

  Future<void> markCompletionAcknowledged(String accountKey);

  Future<void> clear(String accountKey);
}

final class SharedPreferencesAccountSetupCache implements AccountSetupCache {
  const SharedPreferencesAccountSetupCache(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<AccountSetupSnapshot?> read(String accountKey) async {
    final raw = _preferences.getString(_storageKey(accountKey));
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return null;
    return AccountSetupSnapshot.fromJson(decoded);
  }

  @override
  Future<void> write(String accountKey, AccountSetupSnapshot snapshot) {
    return _preferences.setString(
      _storageKey(accountKey),
      jsonEncode(snapshot.toJson()),
    );
  }

  @override
  Future<void> markCompletionAcknowledged(String accountKey) async {
    final current = await read(accountKey);
    if (current == null || !current.backendOnboardingCompleted) return;
    return write(
      accountKey,
      AccountSetupSnapshot(
        backendOnboardingCompleted: current.backendOnboardingCompleted,
        placementCompleted: current.placementCompleted,
        goalCompleted: current.goalCompleted,
        settingsCompleted: current.settingsCompleted,
        completionAcknowledged: true,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<void> clear(String accountKey) {
    return _preferences.remove(_storageKey(accountKey));
  }

  String _storageKey(String accountKey) {
    return '${StorageKeys.accountSetupCachePrefix}$accountKey';
  }
}
```

- [ ] **Step 4: Run GREEN for cache tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_cache_test.dart
```

Expected: PASS.

- [ ] **Step 5: Write resolver tests first**

If account setup destination/resolver classes do not exist yet, first create minimal compilable shells with the planned names and deliberately incomplete behavior. Do not implement the approved resolver semantics until after behavioral RED is observed.

Create `test/app/account_setup/account_setup_resolver_test.dart` with tests named:

```dart
test('complete backend status without complete cache resolves to completion pending', () async {});
test('complete acknowledged account cache resolves to main app fast path and still supports revalidation', () async {});
test('complete backend cache without local acknowledgement resolves through backend status', () async {});
test('placement incomplete with only PLACEMENT_TEST is recoverable ambiguous unsupported', () async {});
test('goal survey backend state resolves to goal survey', () async {});
test('settings backend state resolves to settings', () async {});
test('unknown nextStep preserves raw evidence in unsupported destination', () async {});
test('internally inconsistent status preserves raw evidence in unsupported destination', () async {});
test('unsupported backend evidence is a successful destination, not request failure', () async {});
test('repository failure passes through as recoverable setup failure', () async {});
```

For the placement ambiguity test, assert:

```dart
expect(destination.kind, AccountSetupDestinationKind.unsupported);
expect(destination.status?.nextStep.rawValue, 'PLACEMENT_TEST');
expect(destination.failure?.code, AppErrorCode.parsing);
expect(repository.startPlacementCallCount, 0);
```

- [ ] **Step 6: Run RED for resolver tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_resolver_test.dart
```

Expected RED: use minimal compilable destination/resolver shapes first if needed; failures must be behavioral, such as ambiguous placement resolving to placement intro, complete-but-unacknowledged cache routing straight to Home, or unsupported backend evidence being surfaced as request failure.

- [ ] **Step 7: Implement destination and resolver**

Create `lib/app/account_setup/account_setup_destination.dart`:

```dart
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

enum AccountSetupDestinationKind {
  placementIntro,
  placementResume,
  goalSurvey,
  settings,
  completionPending,
  mainApp,
  unsupported,
}

final class AccountSetupDestination {
  const AccountSetupDestination({
    required this.kind,
    this.status,
    this.failure,
    this.fromCompleteCache = false,
  });

  final AccountSetupDestinationKind kind;
  final OnboardingStatus? status;
  final AppFailure? failure;
  final bool fromCompleteCache;
}
```

Create `lib/app/account_setup/account_setup_resolver.dart`:

```dart
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class AccountSetupResolver {
  const AccountSetupResolver({
    required OnboardingRepository repository,
    required AccountSetupCache cache,
  }) : _repository = repository,
       _cache = cache;

  final OnboardingRepository _repository;
  final AccountSetupCache _cache;

  Future<Result<AccountSetupDestination>> resolve(
    AuthenticatedUser user,
  ) async {
    final accountKey = AccountSetupCache.accountKeyFor(user);
    final cached = accountKey == null ? null : await _cache.read(accountKey);
    if (cached != null && cached.isHomeFastPathEligible) {
      return const Result<AccountSetupDestination>.success(
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.mainApp,
          fromCompleteCache: true,
        ),
      );
    }
    return revalidate(user);
  }

  Future<Result<AccountSetupDestination>> revalidate(
    AuthenticatedUser user,
  ) async {
    final result = await _repository.getStatus();
    switch (result) {
      case Success<OnboardingStatus>(:final data):
        final status = data;
        await _writeStatusEvidence(user, status);
        return Result<AccountSetupDestination>.success(_destinationFor(status));
      case Failure<OnboardingStatus>(:final failure):
        return Result<AccountSetupDestination>.failure(failure);
    }
  }

  Future<void> _writeStatusEvidence(
    AuthenticatedUser user,
    OnboardingStatus status,
  ) async {
    final accountKey = AccountSetupCache.accountKeyFor(user);
    if (accountKey == null) return;
    final existing = await _cache.read(accountKey);
    return _cache.write(
      accountKey,
      AccountSetupSnapshot(
        backendOnboardingCompleted: status.onboardingCompleted,
        placementCompleted: status.placementTestCompleted,
        goalCompleted: status.goalSurveyCompleted,
        settingsCompleted: status.settingsCompleted,
        completionAcknowledged: existing?.completionAcknowledged == true &&
            status.onboardingCompleted,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  AccountSetupDestination _destinationFor(OnboardingStatus status) {
    if (_isInternallyInconsistent(status)) {
      return _unsupported(status, 'Inconsistent onboarding status.');
    }
    final rawNextStep = status.nextStep.rawValue;
    if (status.onboardingCompleted &&
        status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        status.settingsCompleted &&
        status.nextStep.kind == OnboardingStepKind.complete) {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.completionPending,
        status: status,
      );
    }
    if (!status.placementTestCompleted && rawNextStep == 'PLACEMENT_TEST') {
      return _unsupported(
        status,
        'Ambiguous placement state: backend did not identify not-started or in-progress placement.',
      );
    }
    if (status.placementTestCompleted &&
        !status.goalSurveyCompleted &&
        rawNextStep == 'GOAL_SURVEY') {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.goalSurvey,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        !status.settingsCompleted &&
        rawNextStep == 'SETTINGS') {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.settings,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        status.settingsCompleted &&
        status.nextStep.kind == OnboardingStepKind.complete) {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.completionPending,
        status: status,
      );
    }
    return _unsupported(status, 'Unsupported onboarding next step.');
  }

  bool _isInternallyInconsistent(OnboardingStatus status) {
    if (status.goalSurveyCompleted && !status.placementTestCompleted) {
      return true;
    }
    if (status.settingsCompleted &&
        (!status.placementTestCompleted || !status.goalSurveyCompleted)) {
      return true;
    }
    if (status.onboardingCompleted) {
      return !status.placementTestCompleted ||
          !status.goalSurveyCompleted ||
          !status.settingsCompleted;
    }
    return false;
  }

  AccountSetupDestination _unsupported(
    OnboardingStatus status,
    String message,
  ) {
    return AccountSetupDestination(
      kind: AccountSetupDestinationKind.unsupported,
      status: status,
      failure: AppFailure(
        code: AppErrorCode.parsing,
        message: message,
        cause: status,
      ),
    );
  }
}
```

- [ ] **Step 8: Replace old resolver tests with account setup resolver tests**

Update `test/features/onboarding/domain/onboarding_status_resolver_test.dart` so it either imports and tests `AccountSetupResolver`, or delete it if all resolver coverage now lives in `test/app/account_setup/account_setup_resolver_test.dart` and no stale production resolver remains. Keep the test file only if it compiles and describes the current production owner.

- [ ] **Step 9: Run focused tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_cache_test.dart
fvm flutter test test/app/account_setup/account_setup_resolver_test.dart
fvm flutter test test/features/onboarding/domain/onboarding_status_resolver_test.dart
```

Expected: PASS. If the old resolver test file was deleted, replace the third command with:

```powershell
fvm flutter test test/app/account_setup
```

- [ ] **Step 10: Commit**

```powershell
git add lib/app/account_setup/account_setup_cache.dart lib/app/account_setup/account_setup_destination.dart lib/app/account_setup/account_setup_resolver.dart lib/core/constants/storage_keys.dart test/app/account_setup/account_setup_cache_test.dart test/app/account_setup/account_setup_resolver_test.dart test/features/onboarding/domain/onboarding_status_resolver_test.dart
git commit -m "feat(app): add account setup resolver and cache"
```

If `test/features/onboarding/domain/onboarding_status_resolver_test.dart` is deleted, use:

```powershell
git add lib/app/account_setup/account_setup_cache.dart lib/app/account_setup/account_setup_destination.dart lib/app/account_setup/account_setup_resolver.dart lib/core/constants/storage_keys.dart test/app/account_setup/account_setup_cache_test.dart test/app/account_setup/account_setup_resolver_test.dart
git add -u test/features/onboarding/domain/onboarding_status_resolver_test.dart
git commit -m "feat(app): add account setup resolver and cache"
```

---

### Task 2: SessionBloc And Router Account Setup Gate

**Files:**
- Modify: `lib/bootstrap.dart`
- Modify: `lib/app/app_dependencies.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/features/authentication/presentation/bloc/session/session_event.dart`
- Modify: `lib/features/authentication/presentation/bloc/session/session_state.dart`
- Modify: `lib/features/authentication/presentation/bloc/session/session_state.freezed.dart`
- Modify: `lib/features/authentication/presentation/bloc/session/session_bloc.dart`
- Modify: `test/bootstrap_test.dart`
- Modify: `test/app/router/app_router_test.dart`
- Modify: `test/features/authentication/presentation/bloc/session_bloc_test.dart`
- Modify: `test/helpers/fakes/fake_onboarding_repository.dart`

**Interfaces:**
- Consumes: `AccountSetupResolver.resolve(user)`, `AccountSetupResolver.revalidate(user)`, nullable `AccountSetupCache.accountKeyFor(user)`, `SharedPreferencesAccountSetupCache`.
- Produces:
  - `SessionAppIntroStarted`
  - `SessionAccountSetupAcknowledged`
  - `SessionState.appIntroRequired(hasStarted, isStarting, isCompleting)`
  - `SessionState.onboardingRequired(destination: AccountSetupDestination)`
  - cache-backed authenticated fast path with background revalidation.

- [ ] **Step 1: Write failing SessionBloc tests for App Onboarding Start**

In `test/features/authentication/presentation/bloc/session_bloc_test.dart`, add tests named:

```dart
blocTest<SessionBloc, SessionState>(
  'starting App Onboarding persists hasSeenAppIntro and opens slide flow without restoring auth',
);

blocTest<SessionBloc, SessionState>(
  'App Onboarding completion after Start preserves secure session and restores auth',
);
```

Expected state sequence for the first test:

```dart
const <SessionState>[
  SessionState.restoring(),
  SessionState.appIntroRequired(),
  SessionState.appIntroRequired(isStarting: true),
  SessionState.appIntroRequired(hasStarted: true),
]
```

Assert the fake app preferences `markSeenCount` is `1` and fake auth repository `restoreSessionCallCount` is `0` before completion.

- [ ] **Step 2: Write failing account setup session tests**

Add tests named:

```dart
blocTest<SessionBloc, SessionState>(
  'complete backend setup without complete cache routes to completion pending before Home',
);

blocTest<SessionBloc, SessionState>(
  'complete acknowledged account setup cache fast paths authenticated users to Home only after auth restore',
);

blocTest<SessionBloc, SessionState>(
  'acknowledging completion marks local acknowledgement without fabricating backend evidence',
);

blocTest<SessionBloc, SessionState>(
  'ambiguous placement backend status resolves to unsupported setup destination, not request failure',
);
```

The ambiguous placement test must seed status:

```dart
_status(
  placementTestCompleted: false,
  goalSurveyCompleted: false,
  settingsCompleted: false,
  onboardingCompleted: false,
  nextStep: 'PLACEMENT_TEST',
)
```

and assert `SessionOnboardingRequired` with `destination.kind == AccountSetupDestinationKind.unsupported`, not `SessionOnboardingStatusFailure`. Reserve `SessionOnboardingStatusFailure` for actual repository/API failure where no useful status destination can be constructed.

- [ ] **Step 3: Run RED for SessionBloc changes**

```powershell
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
```

Expected: behavioral failures against current App Intro completion and old resolver behavior.

- [ ] **Step 4: Implement Session events and state**

Update `session_event.dart`:

```dart
final class SessionAppIntroStarted extends SessionEvent {
  const SessionAppIntroStarted();
}

final class SessionAccountSetupAcknowledged extends SessionEvent {
  const SessionAccountSetupAcknowledged();
}
```

Update `session_state.dart` imports to use `AccountSetupDestination`, and update App Intro state:

```dart
const factory SessionState.appIntroRequired({
  @Default(false) bool hasStarted,
  @Default(false) bool isStarting,
  @Default(false) bool isCompleting,
}) = SessionAppIntroRequired;
```

Update onboarding state:

```dart
const factory SessionState.onboardingRequired({
  required AuthenticatedUser user,
  required AccountSetupDestination destination,
  @Default(false) bool isCompleting,
}) = SessionOnboardingRequired;
```

- [ ] **Step 5: Implement SessionBloc resolver/cache orchestration**

Change constructor dependencies:

```dart
SessionBloc({
  required AppPreferences appPreferences,
  required RestoreSessionUseCase restoreSession,
  required LogoutUseCase logout,
  required AccountSetupResolver accountSetupResolver,
  required AccountSetupCache accountSetupCache,
  required this.sessionExpirationNotifier,
})
```

Add handlers:

```dart
on<SessionAppIntroStarted>(_onAppIntroStarted);
on<SessionAccountSetupAcknowledged>(_onAccountSetupAcknowledged);
```

Implement Start semantics:

```dart
Future<void> _onAppIntroStarted(
  SessionAppIntroStarted event,
  Emitter<SessionState> emit,
) async {
  final currentState = state;
  if (currentState is! SessionAppIntroRequired ||
      currentState.hasStarted ||
      currentState.isStarting ||
      currentState.isCompleting) {
    return;
  }
  final generation = _sessionGeneration;
  emit(currentState.copyWith(isStarting: true));
  await _appPreferences.markAppIntroSeen();
  if (!_isCurrentSession(generation)) return;
  emit(currentState.copyWith(hasStarted: true));
}
```

Update completion so it restores auth and only marks intro seen defensively if Start was not recorded:

```dart
if (!currentState.hasStarted) {
  await _appPreferences.markAppIntroSeen();
}
emit(const SessionState.restoring());
await _restoreAuthenticatedSession(emit, generation);
```

Update authenticated destination resolution:

```dart
final result = await _accountSetupResolver.resolve(user);
```

When result is `mainApp` from acknowledged complete cache, emit authenticated and start background revalidation:

```dart
if (destination.kind == AccountSetupDestinationKind.mainApp) {
  emit(SessionState.authenticated(user: user));
  if (destination.fromCompleteCache) {
    unawaited(_revalidateAccountSetup(user, generation));
  }
  return;
}
```

Background revalidation behavior:

- backend still complete -> remain Home and update backend evidence in cache;
- backend explicitly says setup incomplete -> safely reconcile `SessionState` into the verified setup destination using session-generation/stale-result protection;
- backend returns unsupported/ambiguous evidence -> safely reconcile into `SessionOnboardingRequired(destination: unsupported)` when the same authenticated session is still current;
- background network/API failure -> keep the authenticated user on Home, retain safe cached state, and retry/revalidate later according to existing lifecycle triggers;
- logout/account switch/session expiration before completion -> discard stale revalidation result.

Implement completion acknowledgement:

```dart
Future<void> _onAccountSetupAcknowledged(
  SessionAccountSetupAcknowledged event,
  Emitter<SessionState> emit,
) async {
  final currentState = state;
  if (currentState is! SessionOnboardingRequired ||
      currentState.destination.kind != AccountSetupDestinationKind.completionPending ||
      currentState.isCompleting) {
    return;
  }
  emit(currentState.copyWith(isCompleting: true));
  final accountKey = AccountSetupCache.accountKeyFor(currentState.user);
  if (accountKey != null) {
    await _accountSetupCache.markCompletionAcknowledged(accountKey);
  }
  emit(SessionState.authenticated(user: currentState.user));
}
```

`markCompletionAcknowledged` must preserve the last backend-confirmed `placementCompleted`, `goalCompleted`, and `settingsCompleted` evidence. It must not fabricate backend facts. If the authenticated user has no stable non-sensitive id, no fast-path cache entry is written and future launches fall back to backend status resolution.

Preserve `_sessionGeneration` stale-session protection on restore, logout, expiration, resolver completion, and background revalidation.

- [ ] **Step 6: Regenerate Freezed**

```powershell
fvm dart run build_runner build --delete-conflicting-outputs
```

Expected: `session_state.freezed.dart` is updated. No unrelated generated files remain changed.

- [ ] **Step 7: Wire bootstrap and dependencies**

In `lib/bootstrap.dart`:

```dart
final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
final accountSetupResolver = AccountSetupResolver(
  repository: onboardingRepository,
  cache: accountSetupCache,
);
```

Pass both to `SessionBloc`. Remove direct `OnboardingStatusResolver` construction from bootstrap.

In `lib/app/app_dependencies.dart`, add only fields still required by router/page constructors. Do not expose `AccountSetupCache` to widgets unless the router/page genuinely needs it.

- [ ] **Step 8: Update router projection**

Update imports in `app_router.dart` from old onboarding destination types to `AccountSetupDestination`. In the `/onboarding` route builder:

- render `AccountSetupPage` for `SessionOnboardingRequired`, passing the current `AccountSetupDestination`, account setup retry callback, completion acknowledgement callback, logout callback, and feature repository dependencies explicitly from existing app dependencies;
- render a recoverable request-failure setup state only for `SessionOnboardingStatusFailure`;
- do not convert typed unsupported destinations into request failures.

Keep `_redirect` state-only. It must not call the resolver, cache, preferences, token storage, or repository.

- [ ] **Step 9: Update tests and fakes**

Update `_createDependencies` helpers in router/session tests to construct:

```dart
final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
final accountSetupResolver = AccountSetupResolver(
  repository: resolvedOnboardingRepository,
  cache: accountSetupCache,
);
```

Update `FakeOnboardingRepository` to expose `statusCallCount`, `completeStatus`, and placement/goal/settings mutation call counters needed by later tasks.

- [ ] **Step 10: Run focused tests**

```powershell
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
fvm flutter test test/app/router/app_router_test.dart
fvm flutter test test/bootstrap_test.dart
```

Expected: PASS.

- [ ] **Step 11: Commit**

```powershell
git add lib/bootstrap.dart lib/app/app_dependencies.dart lib/app/router/app_router.dart lib/features/authentication/presentation/bloc/session/session_event.dart lib/features/authentication/presentation/bloc/session/session_state.dart lib/features/authentication/presentation/bloc/session/session_state.freezed.dart lib/features/authentication/presentation/bloc/session/session_bloc.dart test/bootstrap_test.dart test/app/router/app_router_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart test/helpers/fakes/fake_onboarding_repository.dart
git commit -m "feat(auth): route sessions through account setup gate"
```

---

### Task 3: Local App Onboarding Feature

**Files:**
- Create: `lib/features/app_onboarding/presentation/app_onboarding_page.dart`
- Create: `test/features/app_onboarding/presentation/app_onboarding_page_test.dart`
- Modify: `pubspec.yaml` only if the brand asset audit proves an existing Nexlingo logo/icon source must be exposed as a Flutter asset.
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Modify: `test/app/router/app_router_test.dart`
- Modify: `test/features/onboarding/presentation/app_intro_page_test.dart`

**Interfaces:**
- Consumes: `SessionState.appIntroRequired(hasStarted, isStarting, isCompleting)`, `SessionAppIntroStarted`, `SessionAppIntroCompleted`.
- Produces: App Onboarding Welcome, exactly three intro slides, Start persistence trigger, Skip/final completion trigger.

- [ ] **Step 1: Write failing App Onboarding widget tests**

If `AppOnboardingPage` does not exist yet, first create a minimal compilable page shell in `lib/features/app_onboarding/presentation/app_onboarding_page.dart` that renders the old one-step intro behavior and accepts the planned constructor parameters. Do not implement the approved Welcome/three-slide behavior yet.

Create `test/features/app_onboarding/presentation/app_onboarding_page_test.dart` with tests named:

```dart
testWidgets('renders Welcome first with localized Start and no slide content', (tester) async {});
testWidgets('Start requests persistence and then renders slide 1', (tester) async {});
testWidgets('renders exactly three slides after Start', (tester) async {});
testWidgets('Skip on each slide requests session continuation', (tester) async {});
testWidgets('final slide action requests session continuation', (tester) async {});
testWidgets('supports 320x568 large text without Flutter errors', (tester) async {});
testWidgets('keeps tablet layout constrained', (tester) async {});
testWidgets('does not render unsupported progress or streak claims', (tester) async {});
testWidgets('uses verified Nexlingo brand/logo asset instead of a generic Material icon', (tester) async {});
```

Use keys:

```dart
const Key('appOnboardingWelcome');
const Key('appOnboardingStartButton');
const Key('appOnboardingSlidePageView');
const Key('appOnboardingSlide-0');
const Key('appOnboardingSlide-1');
const Key('appOnboardingSlide-2');
const Key('appOnboardingSkipButton');
const Key('appOnboardingNextButton');
const Key('appOnboardingFinishButton');
```

- [ ] **Step 2: Run RED for App Onboarding page**

```powershell
fvm flutter test test/features/app_onboarding/presentation/app_onboarding_page_test.dart
```

Expected RED: tests compile and fail behaviorally because the page still lacks the approved Welcome-first, exactly-three-slide flow and verified real Nexlingo logo/brand asset.

- [ ] **Step 3: Add localized copy**

Add only these keys if existing keys cannot express the Welcome screen clearly:

In `lib/l10n/arb/app_en.arb`:

```json
"appOnboardingWelcomeTitle": "Welcome to Nexlingo",
"appOnboardingWelcomeDescription": "Start with a short intro, then continue to sign in or restore your session.",
"appOnboardingStart": "Start"
```

In `lib/l10n/arb/app_vi.arb`:

```json
"appOnboardingWelcomeTitle": "Chào mừng đến với Nexlingo",
"appOnboardingWelcomeDescription": "Bắt đầu với phần giới thiệu ngắn, sau đó tiếp tục đăng nhập hoặc khôi phục phiên của bạn.",
"appOnboardingStart": "Bắt đầu"
```

Reuse existing `onboardingPage1Title`, `onboardingPage1Description`, `onboardingPage2Title`, `onboardingPage2Description`, `onboardingPage3Title`, `onboardingPage3Description`, `onboardingSkip`, and `onboardingNext` unless a reused string makes an unsupported progress/streak claim.

- [ ] **Step 4: Audit and expose real Nexlingo brand asset**

Inspect before implementing the visual:

```powershell
Get-ChildItem -Recurse -File assets,android\app\src,ios -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match 'logo|icon|launcher|mipmap|appicon|ic_launcher|foreground|adaptive' -or $_.Extension -match '\.(png|webp|jpg|jpeg)$' } |
  Select-Object -ExpandProperty FullName
rg -n "logo|launcher|brand|Nexlingo|app icon|assets/" pubspec.yaml README.md DESIGN.md docs lib android ios
```

Required outcome:

- reuse a real existing Nexlingo brand/logo asset;
- if the only real brand asset is an existing launcher icon source, expose that existing source as a Flutter asset according to current Flutter asset conventions;
- do not invent a new logo;
- do not use `Icons.school_rounded` as a substitute for the app logo;
- if no usable Nexlingo logo/brand asset exists anywhere in the repository, stop this task and report a concrete UI asset blocker instead of implementing a generic icon.

- [ ] **Step 5: Implement AppOnboardingPage**

Create `lib/features/app_onboarding/presentation/app_onboarding_page.dart` as a private-stateful page that accepts:

```dart
final bool hasStarted;
final bool isStarting;
final bool isCompleting;
final VoidCallback onStartPressed;
final VoidCallback onCompleted;
```

The page must:

- show Welcome when `hasStarted == false`;
- call `onStartPressed` from `appOnboardingStartButton`;
- show slide 1 when `hasStarted == true`;
- show exactly three slide models;
- call `onCompleted` from Skip on each slide and from final slide finish;
- use `SafeArea`, `SingleChildScrollView`, `ConstrainedBox(maxWidth: SharedConstraints.compactFormMaxWidth)`, `AppSpacing`, `AppRadius`, `Theme.of(context)`, and Material buttons;
- render the verified Nexlingo logo/brand asset from Step 4 with `Image.asset` or the existing branding widget if one is found;
- avoid backend/repository/token imports.

- [ ] **Step 6: Regenerate localization**

```powershell
fvm flutter gen-l10n
```

Expected: generated localization files reflect only the ARB additions/revisions.

- [ ] **Step 7: Update router**

Replace `AppIntroPage` import/usage with `AppOnboardingPage`:

```dart
return AppOnboardingPage(
  hasStarted: sessionState is SessionAppIntroRequired && sessionState.hasStarted,
  isStarting: sessionState is SessionAppIntroRequired && sessionState.isStarting,
  isCompleting: sessionState is SessionAppIntroRequired && sessionState.isCompleting,
  onStartPressed: () {
    context.read<SessionBloc>().add(const SessionAppIntroStarted());
  },
  onCompleted: () {
    context.read<SessionBloc>().add(const SessionAppIntroCompleted());
  },
);
```

- [ ] **Step 8: Update router tests for Welcome and preserved secure session**

In `test/app/router/app_router_test.dart`, update first-launch and secure-session tests to:

- assert `/intro` shows `appOnboardingWelcome`;
- tap `appOnboardingStartButton`;
- assert slide 1 appears;
- tap `appOnboardingFinishButton` or `appOnboardingSkipButton`;
- assert stored `TokenPair` remains intact;
- assert session restoration continues to setup resolution and then Home only when backend setup/cache allows it.

- [ ] **Step 9: Retire old AppIntroPage test**

Move useful assertions from `test/features/onboarding/presentation/app_intro_page_test.dart` into the new App Onboarding test. Delete the old test file if `lib/features/onboarding/presentation/app_intro_page.dart` is removed. If `AppIntroPage` remains as a compatibility wrapper, update the old test to assert it delegates to `AppOnboardingPage`.

- [ ] **Step 10: Run focused tests**

```powershell
fvm flutter test test/features/app_onboarding/presentation/app_onboarding_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
```

Expected: PASS.

- [ ] **Step 11: Commit**

```powershell
git add lib/features/app_onboarding/presentation/app_onboarding_page.dart pubspec.yaml lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/app_onboarding/presentation/app_onboarding_page_test.dart test/app/router/app_router_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart test/features/onboarding/presentation/app_intro_page_test.dart
git add -u lib/features/onboarding/presentation/app_intro_page.dart test/features/onboarding/presentation/app_intro_page_test.dart
git commit -m "feat(onboarding): add local app onboarding flow"
```

---

### Task 4: Placement And Goal Survey API/Repository Feature Ownership

**Files:**
- Move: `lib/features/onboarding/domain/entities/placement_question.dart` -> `lib/features/placement_test/domain/entities/placement_question.dart`
- Move: `lib/features/onboarding/domain/entities/placement_result.dart` -> `lib/features/placement_test/domain/entities/placement_result.dart`
- Create: `lib/features/placement_test/domain/repositories/placement_test_repository.dart`
- Create: `lib/features/placement_test/data/placement_test_repository_impl.dart`
- Create: `lib/features/goal_survey/domain/repositories/goal_survey_repository.dart`
- Create: `lib/features/goal_survey/data/goal_survey_repository_impl.dart`
- Modify: `lib/features/onboarding/data/api/onboarding_api.dart`
- Modify: `lib/features/onboarding/data/api/onboarding_api.g.dart`
- Modify: `lib/features/onboarding/data/data_sources/onboarding_remote_data_source.dart`
- Modify: `lib/features/onboarding/domain/onboarding_repository.dart`
- Modify: `lib/features/onboarding/data/onboarding_repository_impl.dart`
- Modify: `test/features/onboarding/data/api/onboarding_api_test.dart`
- Modify: `test/features/onboarding/data/onboarding_repository_impl_test.dart`
- Create: `test/features/placement_test/data/placement_test_repository_impl_test.dart`
- Create: `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`
- Modify: `test/helpers/fakes/fake_onboarding_repository.dart`
- Create: `test/helpers/fakes/fake_placement_test_repository.dart`
- Create: `test/helpers/fakes/fake_goal_survey_repository.dart`

**Interfaces:**
- Consumes: verified OpenAPI endpoints from Task 0.
- Produces:
  - `PlacementTestRepository`
  - `GoalSurveyRepository`
  - `Future<Result<void>> skipPlacementTest()`
  - generated Retrofit client method for `POST /api/v1/onboarding/placement-test/skip`
  - preserved `getPlacementResult()` mapping.
  - narrowed `OnboardingRepository` for account setup/status/settings/complete only after imports are migrated.

- [ ] **Step 1: Write failing API contract tests**

If a skip method is not yet present on the API/data-source seam, first add the smallest compilable method signature and no-op/incorrect implementation needed for tests to compile. Do not implement the approved endpoint behavior until after RED is observed.

In `test/features/onboarding/data/api/onboarding_api_test.dart`, add tests named:

```dart
test('skipPlacementTest posts to backend skip endpoint and accepts success envelope', () async {});
test('getPlacementResult uses GET result endpoint and parses nullable result fields', () async {});
```

Assert the captured request method/path:

```dart
expect(request.method, 'POST');
expect(request.path, '/api/v1/onboarding/placement-test/skip');
```

and:

```dart
expect(request.method, 'GET');
expect(request.path, '/api/v1/onboarding/placement-test/result');
```

- [ ] **Step 2: Write failing feature repository tests**

If feature-owned repository interfaces do not exist yet, create minimal compilable shells with the planned method signatures and deliberately incomplete behavior. Do not map backend responses correctly until after RED is observed.

In `test/features/placement_test/data/placement_test_repository_impl_test.dart`, add:

```dart
test('skipPlacementTest maps backend success to void and does not request placement result', () async {});
test('startPlacementTest delegates to backend start endpoint without local question fabrication', () async {});
test('completePlacementTest delegates to backend complete endpoint without local result calculation', () async {});
test('getPlacementResult maps backend result without local scoring', () async {});
```

In `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`, add:

```dart
test('GoalSurveyRequest serialization omits unsupported custom Other text', () async {});
test('submitGoalSurvey maps only backend-supported fields', () async {});
```

The Goal Survey serialization test must assert:

```dart
expect(request.toJson().containsKey('other'), false);
expect(request.toJson().containsKey('customText'), false);
expect(request.toJson().containsKey('customGoal'), false);
```

- [ ] **Step 3: Run RED for API/repository tests**

```powershell
fvm flutter test test/features/onboarding/data/api/onboarding_api_test.dart
fvm flutter test test/features/placement_test/data/placement_test_repository_impl_test.dart
fvm flutter test test/features/goal_survey/data/goal_survey_repository_impl_test.dart
```

Expected RED: create minimal compilable feature repository shells first if necessary. Failures must be behavioral, such as skip returning result data to presentation, placement result being locally calculated, or Goal Survey request mapping including unsupported custom fields.

- [ ] **Step 4: Add feature-owned repository contracts**

Create `lib/features/placement_test/domain/repositories/placement_test_repository.dart` with placement-owned methods:

```dart
Future<Result<PlacementQuestion>> startPlacementTest();
Future<Result<void>> skipPlacementTest();
Future<Result<PlacementQuestion>> submitPlacementAnswer(
  PlacementAnswerSubmission submission,
);
Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
  PlacementPronunciationSubmission submission,
);
Future<Result<void>> completePlacementTest(int sessionId);
Future<Result<PlacementResult>> getPlacementResult();
```

Create `lib/features/goal_survey/domain/repositories/goal_survey_repository.dart`:

```dart
Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission);
```

Update `OnboardingApi`:

```dart
@POST('/api/v1/onboarding/placement-test/skip')
Future<ApiResponseVoidDto> skipPlacementTest();
```

Update `OnboardingRemoteDataSource`:

```dart
Future<void> skipPlacementTest();
```

and in `ApiOnboardingRemoteDataSource`:

```dart
@override
Future<void> skipPlacementTest() async {
  final response = await _api.skipPlacementTest();
  response.requireSuccess();
}
```

If the generated Retrofit/OpenAPI shape for skip is result-shaped rather than void, keep that parsing strictly inside the API/data layer and map the feature repository result to `Result<void>`. Presentation must not treat skip as a completed placement result.

Implement `PlacementTestRepositoryImpl` using the existing `OnboardingRemoteDataSource` endpoint methods and feature-owned placement mappers. Implement `GoalSurveyRepositoryImpl` using the existing `OnboardingRemoteDataSource.submitGoalSurvey`.

After imports move, narrow `OnboardingRepository` / `OnboardingRepositoryImpl` so production account setup orchestration no longer owns placement question/result behavior or Goal Survey request mapping. Retain compatibility only if reference analysis proves a transitional import is still needed within this branch.

`PlacementTestRepositoryImpl.skipPlacementTest()` must return void success:

```dart
@override
Future<Result<void>> skipPlacementTest() {
  return _mapOnboardingCall(() async {
    await _remoteDataSource.skipPlacementTest();
  });
}
```

Update `FakeOnboardingRepository` to remove placement/goal mutation ownership after callers move. Add `FakePlacementTestRepository` with start/skip/complete/result call counters and `FakeGoalSurveyRepository` with submit call counters.

- [ ] **Step 5: Regenerate Retrofit/JSON code**

```powershell
fvm dart run build_runner build --delete-conflicting-outputs
```

Expected: `onboarding_api.g.dart` changes for skip. `onboarding_dtos.g.dart` changes only if DTO inputs changed. Restore unrelated generated output.

- [ ] **Step 6: Run focused tests**

```powershell
fvm flutter test test/features/onboarding/data/api/onboarding_api_test.dart
fvm flutter test test/features/onboarding/data/onboarding_repository_impl_test.dart
fvm flutter test test/features/placement_test/data/placement_test_repository_impl_test.dart
fvm flutter test test/features/goal_survey/data/goal_survey_repository_impl_test.dart
```

Expected: PASS.

- [ ] **Step 7: Commit**

```powershell
git add lib/features/placement_test/domain/entities/placement_question.dart lib/features/placement_test/domain/entities/placement_result.dart lib/features/placement_test/domain/repositories/placement_test_repository.dart lib/features/placement_test/data/placement_test_repository_impl.dart lib/features/goal_survey/domain/repositories/goal_survey_repository.dart lib/features/goal_survey/data/goal_survey_repository_impl.dart lib/features/onboarding/data/api/onboarding_api.dart lib/features/onboarding/data/api/onboarding_api.g.dart lib/features/onboarding/data/data_sources/onboarding_remote_data_source.dart lib/features/onboarding/domain/onboarding_repository.dart lib/features/onboarding/data/onboarding_repository_impl.dart lib/features/onboarding/data/dto/onboarding_dtos.dart lib/features/onboarding/data/dto/onboarding_dtos.g.dart test/features/onboarding/data/api/onboarding_api_test.dart test/features/onboarding/data/onboarding_repository_impl_test.dart test/features/placement_test/data/placement_test_repository_impl_test.dart test/features/goal_survey/data/goal_survey_repository_impl_test.dart test/helpers/fakes/fake_onboarding_repository.dart test/helpers/fakes/fake_placement_test_repository.dart test/helpers/fakes/fake_goal_survey_repository.dart
git add -u lib/features/onboarding/domain/entities/placement_question.dart lib/features/onboarding/domain/entities/placement_result.dart
git commit -m "feat(onboarding): split setup feature repositories"
```

---

### Task 5: Authenticated Setup Host, Unsupported State, And Congratulations

**Files:**
- Create: `lib/app/account_setup/account_setup_page.dart`
- Modify: `lib/features/onboarding/presentation/onboarding_page.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Create: `test/app/account_setup/account_setup_page_test.dart`
- Modify: `test/features/onboarding/presentation/onboarding_page_test.dart`
- Modify: `test/app/router/app_router_test.dart`
- Modify: `test/features/authentication/presentation/bloc/session_bloc_test.dart`

**Interfaces:**
- Consumes: `AccountSetupDestination`, `SessionOnboardingStatusRetryRequested`, `SessionOnboardingCompleted`, `SessionAccountSetupAcknowledged`.
- Produces: small app-level setup host that composes destination-specific feature views, shows recoverable unsupported state, and routes completion acknowledgement through `SessionBloc` without owning Placement Test or Goal Survey business state.

- [ ] **Step 1: Write failing widget tests for unsupported placement ambiguity**

If `AccountSetupPage` does not exist yet, first create a minimal compilable host shell in `lib/app/account_setup/account_setup_page.dart` that accepts the planned destination/retry/acknowledgement dependencies and delegates to the current legacy setup page. Do not implement the approved host split yet.

In `test/app/account_setup/account_setup_page_test.dart`, add:

```dart
testWidgets('ambiguous placement destination shows recoverable evidence and no Start or Skip', (tester) async {});
```

The test must pump an `AccountSetupDestination` with:

```dart
kind: AccountSetupDestinationKind.unsupported,
status: _status(
  placementTestCompleted: false,
  goalSurveyCompleted: false,
  settingsCompleted: false,
  onboardingCompleted: false,
  nextStep: 'PLACEMENT_TEST',
),
failure: const AppFailure(
  code: AppErrorCode.parsing,
  message: 'Ambiguous placement state',
),
```

Assert:

```dart
expect(find.byKey(const Key('onboardingStatusRetryButton')), findsOneWidget);
expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
expect(find.byKey(const Key('placementSkipButton')), findsNothing);
```

- [ ] **Step 2: Write failing congratulations tests**

Add:

```dart
testWidgets('completion pending renders Congratulations and does not enter Home until acknowledgement', (tester) async {});
testWidgets('Congratulations CTA delegates account setup acknowledgement to SessionBloc', (tester) async {});
```

Use keys:

```dart
const Key('accountSetupCongratulations');
const Key('accountSetupStartLearningButton');
```

- [ ] **Step 3: Run RED for setup host tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_page_test.dart
```

Expected RED: create a minimal compilable `AccountSetupPage` shell first if necessary; tests must fail behaviorally because the current setup host still auto-completes or owns feature-specific placement/Goal Survey behavior.

- [ ] **Step 4: Implement AccountSetupPage host boundary**

Create `lib/app/account_setup/account_setup_page.dart` with a small destination switch. The final branch host may render only these children:

- `features/placement_test` intro/resume/question/result view for `placementIntro` and `placementResume`;
- `features/goal_survey` view for `goalSurvey`;
- existing settings setup UI for `settings`;
- account setup Congratulations view for `completionPending`;
- account setup unsupported/retry view for `unsupported`;
- account setup unsupported view for `mainApp`, because router redirects should normally keep `mainApp` out of `/onboarding`.

Task 5 may temporarily delegate placement and Goal Survey destinations to the legacy setup page while Tasks 6 and 7 move those feature views. That temporary delegation must be removed before final verification. Constructor and private widget names must follow local conventions, but placement and Goal Survey business state must live in `features/placement_test` and `features/goal_survey` by the end of the branch. `AccountSetupPage` may own only layout chrome, destination composition, retry wiring, logout confirmation, and the Congratulations acknowledgement button.

Replace `OnboardingPage` production usage with `AccountSetupPage`. Delete `lib/features/onboarding/presentation/onboarding_page.dart` only after reference analysis proves it is dead; otherwise convert it into a thin compatibility wrapper that delegates to `AccountSetupPage` and owns no placement/goal logic.

Do not call `_completeOnboarding()` or any backend mutation from `initState` for `completionPending`.

- [ ] **Step 5: Implement congratulations UI**

Add keys and localized strings:

In `app_en.arb`:

```json
"accountSetupCongratulationsTitle": "You're ready to start",
"accountSetupCongratulationsDescription": "Your account setup is complete. Continue to Nexlingo.",
"accountSetupStartLearning": "Start learning"
```

In `app_vi.arb`:

```json
"accountSetupCongratulationsTitle": "Bạn đã sẵn sàng bắt đầu",
"accountSetupCongratulationsDescription": "Thiết lập tài khoản đã hoàn tất. Tiếp tục vào Nexlingo.",
"accountSetupStartLearning": "Bắt đầu học"
```

Render a compact card using existing design tokens/component patterns and a single `FilledButton.icon`. The button dispatches `SessionAccountSetupAcknowledged`; it must not call repository methods or token storage.

- [ ] **Step 6: Update router unsupported fallback helpers**

In `app_router.dart`, replace `_unknownOnboardingStatus()` and `_unsupportedOnboardingDestination()` return types with `AccountSetupDestination`. Keep status evidence populated for unsupported states and keep the route builder free of API/storage calls.

- [ ] **Step 7: Regenerate localization**

```powershell
fvm flutter gen-l10n
```

- [ ] **Step 8: Run focused tests**

```powershell
fvm flutter test test/app/account_setup/account_setup_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
```

Expected: PASS.

- [ ] **Step 9: Commit**

```powershell
git add lib/app/account_setup/account_setup_page.dart lib/features/onboarding/presentation/onboarding_page.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/app/account_setup/account_setup_page_test.dart test/features/onboarding/presentation/onboarding_page_test.dart test/app/router/app_router_test.dart test/features/authentication/presentation/bloc/session_bloc_test.dart
git commit -m "feat(app): compose account setup destinations"
```

---

### Task 6: Placement Entry, Skip Guard, Result Fetch, And Question Stability

**Files:**
- Create: `lib/features/placement_test/presentation/placement_test_view.dart`
- Create: `test/features/placement_test/presentation/placement_test_view_test.dart`
- Move: `lib/features/onboarding/presentation/bloc/placement_test_bloc.dart` -> `lib/features/placement_test/presentation/bloc/placement_test_bloc.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Move: `test/features/onboarding/presentation/bloc/placement_test_bloc_test.dart` -> `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`
- Modify: `test/app/account_setup/account_setup_page_test.dart`

**Interfaces:**
- Consumes: `PlacementTestRepository.startPlacementTest()`, `skipPlacementTest()`, `submitPlacementAnswer()`, `submitPlacementPronunciationAnswer()`, `completePlacementTest()`, `getPlacementResult()`.
- Produces:
  - `PlacementTestSkipped`
  - `PlacementTestAction.skip`
  - `PlacementTestStatus.skipSucceeded`
  - dedicated result fetch after completion
  - no duplicate start/skip/submit
  - no current-question blanking during submit/failure.
  - skip success effect/state that allows account setup re-resolution without rendering Placement Result.

- [ ] **Step 1: Write failing PlacementBloc tests**

Before writing tests under the new `features/placement_test` path, move or create minimal compiling placement entity/repository/BLoC shells that preserve the current behavior. Do not implement skip-success re-resolution or dedicated result-fetch changes until the behavioral RED tests have run.

In `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`, add tests named:

```dart
test('skip calls repository once and emits skip succeeded without result', () async {});
test('skip success does not call getPlacementResult', () async {});
test('rapid skip does not duplicate repository calls', () async {});
test('skip failure keeps intro failure retryable', () async {});
test('completed answer fetches dedicated placement result', () async {});
test('embedded completion result is not used as local final result when GET result succeeds', () async {});
test('submit failure keeps current question and selected answer visible', () async {});
```

For completion result-fetch tests, assert `repository.getPlacementResultCalls == 1`. For skip success, assert `repository.getPlacementResultCalls == 0` and `state.result == null`.

- [ ] **Step 2: Run RED for PlacementBloc behavior**

```powershell
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart
```

Expected: behavior failures for skip and dedicated result fetch.

- [ ] **Step 3: Implement skip and result fetch**

In `placement_test_bloc.dart`:

```dart
final class PlacementTestSkipped extends PlacementTestEvent {
  const PlacementTestSkipped();
}

enum PlacementTestAction { start, skip, submit, complete, result }
```

Add `PlacementTestStatus.skipSucceeded` to the existing status enum.
Add `bool clearResult = false` to `PlacementTestState.copyWith` so skip success can clear any stale result without fabricating a new result.

Register:

```dart
on<PlacementTestSkipped>(_onSkipped);
```

Add:

```dart
Future<void> _onSkipped(
  PlacementTestSkipped event,
  Emitter<PlacementTestState> emit,
) async {
  if (state.isBusy) return;
  emit(
    state.copyWith(
      status: PlacementTestStatus.loading,
      clearFailure: true,
      clearFailedAction: true,
      answerRequiredVisible: false,
    ),
  );
  final result = await _repository.skipPlacementTest();
  result.fold(
    onSuccess: (_) => emit(
      state.copyWith(
        status: PlacementTestStatus.skipSucceeded,
        clearResult: true,
        clearFailure: true,
        clearFailedAction: true,
        clearSelectedAnswer: true,
        clearRecordedAudio: true,
      ),
    ),
    onFailure: (failure) => emit(
      state.copyWith(
        status: PlacementTestStatus.failure,
        failure: failure,
        failedAction: PlacementTestAction.skip,
      ),
    ),
  );
}
```

Update retry switch to retry skip when `failedAction == PlacementTestAction.skip`.

Skip success must not render Placement Result and must not call `getPlacementResult`. The setup coordinator listens for the skip-succeeded state/effect, invalidates or updates non-authoritative account setup evidence through backend re-resolution, dispatches the current setup-status re-resolve event, and lets `GET /onboarding/status` determine the next destination. The backend-derived destination will normally be Goal Survey, but mobile must not hardcode that outcome.

Replace final-result emission with a helper:

```dart
Future<bool> _loadPlacementResult(
  PlacementQuestion question,
  Emitter<PlacementTestState> emit,
) async {
  final result = await _repository.getPlacementResult();
  result.fold(
    onSuccess: (placementResult) => emit(
      state.copyWith(
        status: PlacementTestStatus.result,
        question: question,
        result: placementResult,
        clearSelectedAnswer: true,
        clearFailure: true,
        clearFailedAction: true,
        clearRecordedAudio: true,
        answerRequiredVisible: false,
      ),
    ),
    onFailure: (failure) => emit(
      state.copyWith(
        status: PlacementTestStatus.question,
        question: question,
        failure: failure,
        failedAction: PlacementTestAction.result,
      ),
    ),
  );
  return result.isSuccess;
}
```

After `completePlacementTest(question.sessionId)` succeeds, call `_loadPlacementResult(question, emit)`. If `question.isCompleted && question.result != null`, call `_loadPlacementResult(question, emit)` instead of emitting the embedded result as final UI data.

- [ ] **Step 4: Preserve question UI on submit failure**

Ensure submit failures emit:

```dart
state.copyWith(
  status: PlacementTestStatus.question,
  failure: failure,
  failedAction: PlacementTestAction.submit,
)
```

For pronunciation submit failure, preserve `recordedAudio`.

- [ ] **Step 5: Write failing widget tests for placement intro, skip, and result**

In `test/features/placement_test/presentation/placement_test_view_test.dart`, add tests named:

```dart
testWidgets('verified placement intro renders Start and Skip without auto-starting', (tester) async {});
testWidgets('ambiguous placement unsupported state renders neither Start nor Skip', (tester) async {});
testWidgets('skip success requests backend setup status re-resolution without rendering Placement Result', (tester) async {});
testWidgets('skip success does not perform getPlacementResult', (tester) async {});
testWidgets('result CTA requests setup status retry instead of local Goal Survey guessing', (tester) async {});
testWidgets('placement question remains visible while submit is loading and after submit failure', (tester) async {});
```

Use `AccountSetupDestinationKind.placementIntro` only in tests that intentionally represent verified not-started evidence. The production resolver from Task 1 must not create that destination from ambiguous current status.

- [ ] **Step 6: Update placement intro UI**

Add localization:

In `app_en.arb`:

```json
"placementStartTest": "Start placement test",
"placementSkip": "Skip placement test"
```

In `app_vi.arb`:

```json
"placementStartTest": "Bắt đầu kiểm tra trình độ",
"placementSkip": "Bỏ qua bài kiểm tra"
```

Render `placementSkipButton` only for `AccountSetupDestinationKind.placementIntro`, never for `placementResume` and never for unsupported ambiguity. If `skip` is pressed, dispatch `PlacementTestSkipped`.

When `PlacementTestStatus.skipSucceeded` is observed:

- do not render Placement Result;
- do not call `getPlacementResult`;
- request account setup status re-resolution through `SessionOnboardingStatusRetryRequested` or the current account setup refresh event;
- let the backend-derived `/onboarding/status` response decide the next destination.

- [ ] **Step 7: Update result CTA behavior**

When placement result CTA is tapped, dispatch:

```dart
context.read<SessionBloc>().add(const SessionOnboardingStatusRetryRequested());
```

Do not locally set `_step = _OnboardingStep.goalSurvey` after result. The backend status response owns the next destination.

- [ ] **Step 8: Regenerate localization**

```powershell
fvm flutter gen-l10n
```

- [ ] **Step 9: Run focused tests**

```powershell
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart
fvm flutter test test/features/placement_test/presentation/placement_test_view_test.dart
fvm flutter test test/app/account_setup/account_setup_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
```

Expected: PASS.

- [ ] **Step 10: Commit**

```powershell
git add lib/features/placement_test/presentation/bloc/placement_test_bloc.dart lib/features/placement_test/presentation/placement_test_view.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart test/features/placement_test/presentation/placement_test_view_test.dart test/app/account_setup/account_setup_page_test.dart test/app/router/app_router_test.dart
git add -u lib/features/onboarding/presentation/bloc/placement_test_bloc.dart test/features/onboarding/presentation/bloc/placement_test_bloc_test.dart
git commit -m "feat(placement): split setup test flow ownership"
```

---

### Task 7: Goal Survey Contract Truthfulness

**Files:**
- Create: `lib/features/goal_survey/domain/entities/goal_survey_submission.dart`
- Create: `lib/features/goal_survey/domain/goal_survey_option_catalog.dart`
- Create: `lib/features/goal_survey/presentation/goal_survey_view.dart`
- Modify: `lib/features/onboarding/domain/entities/onboarding_submissions.dart`
- Modify: `lib/features/onboarding/data/dto/onboarding_dtos.dart`
- Modify: `lib/features/onboarding/data/dto/onboarding_dtos.g.dart`
- Modify: `lib/features/goal_survey/data/goal_survey_repository_impl.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Create: `test/features/goal_survey/domain/goal_survey_option_catalog_test.dart`
- Create: `test/features/goal_survey/presentation/goal_survey_view_test.dart`
- Modify: `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`
- Modify: `test/app/account_setup/account_setup_page_test.dart`

**Interfaces:**
- Consumes: verified local predefined Goal Survey option catalog evidence, `GoalSurveySubmission`, `GoalSurveyRequestDto`, `GoalSurveyRepository.submitGoalSurvey()`, account setup retry from `SessionBloc`.
- Produces: feature-owned Goal Survey UI/state and mapping that submit only OpenAPI-supported fields and never expose functional Other/custom text without backend support.

- [ ] **Step 1: Run reference analysis for existing predefined Goal Survey options**

```powershell
git for-each-ref --format="%(refname:short)" refs/heads refs/remotes refs/tags
git log --all --name-only --pretty=format: -- |
  Sort-Object -Unique |
  rg -n "goal|survey|onboarding|placement|option|choice|catalog"
rg -n "GoalSurvey|goal survey|learningPurpose|focusSkills|preferredEnvironment|previousExperience|Other|custom|SelectableOption|ChoiceChip|FilterChip|dailyStudyMinutes|purpose|skill|environment|experience" lib test docs artifacts
git grep -n -i "goal survey\|learningPurpose\|focusSkills\|preferredEnvironment\|previousExperience\|dailyStudyMinutes\|ChoiceChip\|FilterChip\|SelectableOption" $(git for-each-ref --format="%(objectname)" refs/heads refs/remotes) -- . 2>$null
```

Expected: identify the existing mobile predefined option catalog or the historical commit/ref that contains its stable option codes. Reuse the exact codes and localized labels from verified mobile evidence.

If the catalog genuinely cannot be found after this deep search, stop normal implementation, record a material product discrepancy/blocker, and do not invent option values. Do not silently replace the approved selectable Goal Survey UX with free-text fields. The backend Other/custom-text blocker remains unchanged.

- [ ] **Step 2: Write behavioral tests for verified predefined options and no unsupported Other/custom text**

If `features/goal_survey` does not exist yet, first create minimal compiling feature shells that preserve current behavior or delegate to the legacy form. Do not implement the verified predefined option UX until after behavioral RED is observed.

In `test/features/goal_survey/domain/goal_survey_option_catalog_test.dart`, add:

```dart
test('catalog uses verified stable option codes from existing mobile evidence', () async {});
test('catalog contains no functional Other/custom option without backend support', () async {});
```

In `test/features/goal_survey/presentation/goal_survey_view_test.dart`, add tests named:

```dart
testWidgets('Goal Survey renders verified predefined options', (tester) async {});
testWidgets('Goal Survey does not expose a functional Other custom-text option without backend field', (tester) async {});
testWidgets('Goal Survey submission failure preserves selected supported options', (tester) async {});
testWidgets('Goal Survey success requests backend status re-resolution instead of locally guessing Settings', (tester) async {});
```

Assert:

```dart
expect(find.text('Other'), findsNothing);
expect(find.text('Khác'), findsNothing);
expect(find.byKey(const Key('goalSurveyOtherTextField')), findsNothing);
```

The success test must assert a `SessionOnboardingStatusRetryRequested` effect by observing resolver/status call count instead of setting `_step` locally to settings.

- [ ] **Step 3: Write failing repository mapping tests**

In `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`, add:

```dart
test('submitGoalSurvey sends only OpenAPI-supported fields', () async {});
```

Assert request JSON keys equal:

```dart
expect(request.toJson().keys.toSet(), <String>{
  'learningPurpose',
  'focusSkills',
  'dailyStudyMinutes',
  'preferredEnvironment',
  'previousExperience',
});
```

When `dailyStudyMinutes` is null, assert the serialized payload does not include an empty string.

- [ ] **Step 4: Run RED for Goal Survey contract tests**

```powershell
fvm flutter test test/features/goal_survey/domain/goal_survey_option_catalog_test.dart
fvm flutter test test/features/goal_survey/presentation/goal_survey_view_test.dart
fvm flutter test test/features/goal_survey/data/goal_survey_repository_impl_test.dart
```

Expected RED: tests compile and fail behaviorally against the current free-text/Giant OnboardingPage implementation or missing verified option catalog wiring. Missing-symbol compile failures are not the intended RED signal.

- [ ] **Step 5: Implement feature-owned truthful Goal Survey**

Render the verified predefined option catalog with feature-local option tiles/chips and submit stable codes through `GoalSurveyRepository`. Use existing `SelectableOption<T>` only when it fits without adding a shared abstraction.

Preserve backend-supported data only:

- local validation failures do not call `submitGoalSurvey`;
- backend failure preserves selected values;
- success dispatches `SessionOnboardingStatusRetryRequested` and does not locally choose Settings or Completion;
- no unsupported request fields are added to DTOs.

- [ ] **Step 6: Add blocker copy only if visible UI needs it**

Do not add a visible “Other is blocked” note to the production form unless product copy already requires it. The blocker must be recorded in docs in Task 8. If a visible disabled Other row exists from previous code, remove it from production UI because it implies unsupported capability.

- [ ] **Step 7: Regenerate localization and DTOs when changed**

```powershell
fvm flutter gen-l10n
fvm dart run build_runner build --delete-conflicting-outputs
```

Expected: generated files change only when their inputs changed.

- [ ] **Step 8: Run focused tests**

```powershell
fvm flutter test test/features/goal_survey/domain/goal_survey_option_catalog_test.dart
fvm flutter test test/features/goal_survey/presentation/goal_survey_view_test.dart
fvm flutter test test/features/goal_survey/data/goal_survey_repository_impl_test.dart
fvm flutter test test/app/account_setup/account_setup_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
```

Expected: PASS.

- [ ] **Step 9: Commit**

```powershell
git add lib/features/goal_survey/domain/entities/goal_survey_submission.dart lib/features/goal_survey/domain/goal_survey_option_catalog.dart lib/features/goal_survey/presentation/goal_survey_view.dart lib/features/onboarding/domain/entities/onboarding_submissions.dart lib/features/onboarding/data/dto/onboarding_dtos.dart lib/features/onboarding/data/dto/onboarding_dtos.g.dart lib/features/goal_survey/data/goal_survey_repository_impl.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/goal_survey/domain/goal_survey_option_catalog_test.dart test/features/goal_survey/presentation/goal_survey_view_test.dart test/features/goal_survey/data/goal_survey_repository_impl_test.dart test/app/account_setup/account_setup_page_test.dart test/app/router/app_router_test.dart
git add -u lib/features/onboarding/domain/entities/onboarding_submissions.dart
git commit -m "feat(goal-survey): use verified setup option catalog"
```

If execution finds no verified option catalog, do not create this commit. Stop and report the material blocker with the exact refs/history searched.

---

### Task 8: Product Docs And Dead Reference Cleanup

**Files:**
- Modify: `docs/product/PRODUCT.md`
- Modify: `docs/product/USER_FLOWS.md`
- Modify: `lib/core/constants/storage_keys.dart`
- Modify: `lib/features/onboarding/data/onboarding_local_data_source.dart`
- Modify: `lib/features/onboarding/domain/onboarding_repository.dart`
- Modify: `lib/features/onboarding/data/onboarding_repository_impl.dart`
- Modify: `test/bootstrap_test.dart`
- Modify: tests that import deleted compatibility files.

**Interfaces:**
- Consumes: final implemented runtime behavior from Tasks 1-7.
- Produces: concise product source-of-truth updates and removal of dead local-onboarding-completion compatibility only when reference analysis proves it is safe.

- [ ] **Step 1: Run dead-reference analysis**

```powershell
rg -n "StorageKeys\.onboardingCompleted|onboarding\.completed|OnboardingLocalDataSource|isOnboardingCompleted|setOnboardingCompleted|resetOnboardingCompleted|OnboardingStatusResolver|OnboardingDestination" lib test
```

Expected:

- `StorageKeys.onboardingCompleted`, `OnboardingLocalDataSource`, and old repository local-completion methods are removed only if no production/test caller remains.
- Old `OnboardingStatusResolver` / `OnboardingDestination` are removed only if all production/test callers now use `AccountSetupResolver` / `AccountSetupDestination`.

- [ ] **Step 2: Remove proven-dead compatibility code**

If reference analysis shows the old local onboarding completion path is dead, delete:

- `lib/features/onboarding/data/onboarding_local_data_source.dart`

and remove these from `OnboardingRepository` / `OnboardingRepositoryImpl`:

```dart
Future<bool> isOnboardingCompleted();
Future<void> setOnboardingCompleted();
Future<void> resetOnboardingCompleted();
```

If any caller remains, keep the methods and record the remaining reference in the task review.

- [ ] **Step 3: Update `docs/product/PRODUCT.md` narrowly**

Update only the Known Authentication Runtime / Product Ambiguity sections to include:

- App Onboarding is local installation-level state stored as `hasSeenAppIntro`.
- Backend account setup is account-level and authoritative via `/api/v1/onboarding/status`.
- Account Setup Cache is account-scoped, non-authoritative, and only an authenticated performance optimization; it stores backend-confirmed evidence separately from local completion acknowledgement.
- Cache completion acknowledgement never fabricates placement, goal, or settings completion values.
- Flutter feature ownership is split across local App Onboarding, Placement Test, Goal Survey, and app-level account setup orchestration.
- Placement Start/Skip remain blocked for ambiguous `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` until backend exposes trustworthy not-started evidence.
- Placement Skip re-resolves backend account setup status and never renders Placement Result.
- Placement Result is shown only after actual Placement Test completion.
- Placement resume remains blocked until a verified resume-safe contract exists.
- Goal Survey Other/custom text remains blocked by backend contract because `GoalSurveyRequest` has no custom/free-text field.
- Goal Survey predefined options are reused from verified mobile evidence when available; if not found after deep repository/history search, the missing catalog remains a product blocker.

- [ ] **Step 4: Update `docs/product/USER_FLOWS.md` narrowly**

Update the Auth/Session/App Onboarding/Account Setup flow to:

```text
App launch -> bootstrap resolving -> local App Onboarding Welcome when
hasSeenAppIntro is missing/false -> explicit Start persists the intro flag ->
three intro slides -> Skip or finish -> auth session restoration -> Login when
unauthenticated or refresh fails -> backend account setup resolution when
authenticated -> supported setup destination, recoverable unsupported state, or
authenticated shell.
```

Add evidence-tiered alternatives for:

- valid secure session with App Onboarding not yet seen;
- complete backend status with no account cache -> Congratulations;
- complete backend-confirmed status plus local completion acknowledgement after auth -> Home fast path with safe revalidation;
- ambiguous placement state -> unsupported/retry, not Start/Skip;
- placement skip -> backend skip success -> account setup status re-resolution -> backend-derived destination, not Placement Result;
- blocked Goal Survey Other/custom text.

Do not rewrite pronunciation, Home, Learning, Profile, or Settings sections.

- [ ] **Step 5: Verify docs absence/presence with robust shell semantics**

```powershell
$stalePattern = "Do not persist backend onboarding truth locally|temporary login bypass|auto-starts Placement|functional Other/custom text|conservative"
if (rg -n $stalePattern docs/product/PRODUCT.md docs/product/USER_FLOWS.md) {
  Write-Error "Stale product wording is still present."
  exit 1
} else {
  if ($LASTEXITCODE -ne 1) { exit $LASTEXITCODE }
}

rg -n "App Onboarding|Account Setup Cache|placement Start/Skip|Goal Survey Other|recoverable unsupported" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
```

Expected: first command succeeds through the no-match path; second command finds updated evidence.

- [ ] **Step 6: Run focused tests**

```powershell
fvm flutter test test/bootstrap_test.dart
fvm flutter test test/app/account_setup
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
```

Expected: PASS.

- [ ] **Step 7: Commit**

```powershell
git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md lib/core/constants/storage_keys.dart lib/features/onboarding/data/onboarding_local_data_source.dart lib/features/onboarding/domain/onboarding_repository.dart lib/features/onboarding/data/onboarding_repository_impl.dart test/bootstrap_test.dart
git add -u lib/features/onboarding/domain/onboarding_status_resolver.dart lib/features/onboarding/domain/entities/onboarding_destination.dart test/features/onboarding/domain/onboarding_status_resolver_test.dart
git commit -m "docs(product): record final setup flow boundaries"
```

If compatibility files remain because references still exist, omit unchanged paths from `git add` and list the retained references in the task review.

---

### Task 9: Final Verification, Rendered-State Review, And Whole-Branch Review

**Files:**
- Modify: no source files when verification is already green.

**Interfaces:**
- Consumes: all completed implementation tasks.
- Produces: final verified branch ready for finishing workflow.

- [ ] **Step 1: Run generation freshness checks**

```powershell
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
git diff --exit-code -- lib/app lib/core lib/features lib/l10n
```

Expected: generation leaves the working tree unchanged after committed generated updates.

- [ ] **Step 2: Run formatter and diff hygiene**

```powershell
fvm dart format --output=none --set-exit-if-changed lib test
git diff --check
```

Expected: PASS.

- [ ] **Step 3: Run focused tests**

```powershell
fvm flutter test test/app/account_setup
fvm flutter test test/core/preferences/app_preferences_test.dart
fvm flutter test test/features/app_onboarding/presentation/app_onboarding_page_test.dart
fvm flutter test test/features/authentication/presentation/bloc/session_bloc_test.dart
fvm flutter test test/app/router/app_router_test.dart
fvm flutter test test/features/onboarding/data/api/onboarding_api_test.dart
fvm flutter test test/features/onboarding/data/onboarding_repository_impl_test.dart
fvm flutter test test/features/placement_test/data/placement_test_repository_impl_test.dart
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart
fvm flutter test test/features/placement_test/presentation/placement_test_view_test.dart
fvm flutter test test/features/goal_survey/domain/goal_survey_option_catalog_test.dart
fvm flutter test test/features/goal_survey/data/goal_survey_repository_impl_test.dart
fvm flutter test test/features/goal_survey/presentation/goal_survey_view_test.dart
fvm flutter test test/bootstrap_test.dart
```

Expected: PASS.

- [ ] **Step 4: Run analyzer and full tests**

```powershell
fvm flutter analyze
fvm flutter test
```

Expected: PASS.

- [ ] **Step 5: Perform rendered-state review through widget tests**

Use existing widget-test rendered surfaces and `tester.takeException()` checks for:

- App Onboarding Welcome at normal phone, 320x568, TextScaler 1.6, and 1024x768.
- App Onboarding slides 1, 2, and 3 at normal phone, 320x568, TextScaler 1.6, and 1024x768.
- Account setup recoverable unsupported status with long raw backend evidence.
- Placement intro at normal phone, 320x568, TextScaler 1.6, and 1024x768 when a verified not-started destination is injected.
- Ambiguous placement unsupported state with no Start or Skip.
- Placement Skip success state showing no Placement Result and triggering setup status re-resolution.
- Placement question normal, submitting, submit failure, long content, listening, and pronunciation.
- Placement result normal phone, 320x568, TextScaler 1.6, and 1024x768.
- Goal Survey normal/failure/narrow/large text/tablet with verified predefined options and only backend-supported request fields.
- Settings if backend requires it.
- Congratulations normal phone, 320x568, TextScaler 1.6, and 1024x768.
- Placement intro logout dialog.

If no live emulator/device screenshot target is available, record that limitation in the final report and cite widget-rendered evidence only. Do not claim live visual review.

- [ ] **Step 6: Whole-branch review**

```powershell
git diff --stat $env:IMPLEMENTATION_BASE..HEAD
git diff --name-only $env:IMPLEMENTATION_BASE..HEAD
git diff $env:IMPLEMENTATION_BASE..HEAD -- lib/app lib/core lib/features lib/l10n docs/product test
```

Confirm:

- no `.env.*`, secrets, local IP overrides, or unrelated `.vscode` files;
- no router storage/API/business logic;
- no new token storage, refresh coordinator, Dio contract, or auth repository;
- no tokens/backend account setup truth persisted as authoritative `SharedPreferences` state;
- physical feature ownership exists under `lib/features/app_onboarding`, `lib/features/placement_test`, and `lib/features/goal_survey` according to the approved scope;
- `lib/app/account_setup` composes destinations but does not own placement or Goal Survey business state;
- Account Setup Cache is account-scoped, authenticated, and does not use raw email keys;
- Account Setup Cache acknowledgement never fabricates backend placement/goal/settings completion values;
- one clear `/onboarding/status` interpretation owner;
- `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` alone routes to recoverable unsupported/ambiguous state;
- ambiguous successful backend status maps to typed unsupported destination, not a fake API failure;
- no automatic placement start on page entry;
- no invented placement session id or unverified resume;
- Placement Skip never renders Placement Result;
- Placement Skip re-resolves backend setup status;
- Placement Result is shown only after actual test completion;
- no functional Goal Survey Other/custom TextField without backend field;
- Goal Survey option catalog was reused from verified existing mobile evidence, or the missing-catalog blocker stopped execution and was explicitly reported;
- real Nexlingo branding is used on App Onboarding;
- RED tests were behavioral rather than missing-symbol compilation failures;
- no Home flash before setup resolution except authenticated complete-cache fast path;
- no Login flash during refresh success;
- no broad Login/Register/OTP/Home/Settings/Profile/Learning/pronunciation redesign;
- product docs match implemented verified behavior and blockers.

- [ ] **Step 7: Verification defect policy**

If final verification discovers a scoped defect, stop normal completion and use `superpowers:systematic-debugging`. Identify the root cause and exact affected files. Return to the owning implementation task or define a concrete corrective step with exact file paths and impacted tests. Re-run the failed verification and all impacted focused tests. Create a concrete commit only after the correction is verified using the actual file paths changed.

If final verification finds no defect, Task 9 creates no commit.

- [ ] **Step 8: Final status**

```powershell
git status --short
git log --oneline --decorate --max-count=20
```

Expected: working tree clean after all intended commits.

---

## Plan Self-Review

- Spec coverage: Task 1 covers account setup cache/resolver and placement ambiguity; Task 2 covers `SessionBloc`, cache fast path, completion acknowledgement, background revalidation, and router-facing state; Task 3 covers local App Onboarding Welcome plus three slides and real Nexlingo branding; Task 4 covers OpenAPI-backed feature repository contracts; Task 5 covers account setup host, unsupported state, and Congratulations; Task 6 covers placement feature ownership, skip re-resolution, dedicated result fetch after real completion, and question stability; Task 7 covers Goal Survey feature ownership and verified option catalog reuse; Task 8 covers product docs and dead reference cleanup; Task 9 covers final verification and rendered-state review.
- Contract blockers preserved: the plan does not treat `PLACEMENT_TEST` incomplete status as verified not-started, does not show Skip for ambiguous placement, does not invent resume/session id, does not add a Goal Survey custom text field, and does not persist backend truth as authoritative local state.
- Placeholder scan: no incomplete markers, generic placeholder add commands, or unspecified test commands remain.
- Type consistency: planned names are introduced before use: `AccountSetupCache`, `AccountSetupSnapshot`, `AccountSetupDestination`, `AccountSetupDestinationKind`, `AccountSetupResolver`, `SessionAppIntroStarted`, `SessionAccountSetupAcknowledged`, `PlacementTestRepository`, `GoalSurveyRepository`, and `PlacementTestStatus.skipSucceeded`.
- Scope check: plan does not rebuild auth/token/network, does not add packages/tooling, does not change backend contracts, and does not redesign unrelated product areas.
- Feature-boundary check: the final branch must establish `features/app_onboarding`, `features/placement_test`, and `features/goal_survey` as physical owners; `features/onboarding` may remain only for backend/account setup compatibility that reference analysis proves still needed.
- Cache semantics check: cache fast path requires authenticated user id, backend-confirmed onboarding completion, and local completion acknowledgement; acknowledgement never fabricates placement/goal/settings evidence and raw email is never used as a cache key.
- Skip semantics check: Placement Skip maps backend success to a re-resolution signal and never displays Placement Result or calls `getPlacementResult`.
- Goal Survey evidence check: Task 7 performs deep all-ref/history search for the product-owner-confirmed local predefined options; if the catalog genuinely cannot be found, execution stops with a material blocker rather than inventing values or claiming Goal Survey UI complete.
- TDD check: intended RED states are behavioral; where new files/types are required, minimal compilable shells are created before tests assert behavior.
