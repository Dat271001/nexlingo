# Authoritative Authentication And Onboarding Flow

Source: user's October 3 production-fast brief and local `D:/backend_new.json`.
This supersedes the login-nextStep/cache-first and read-only Back-review designs.
No applicable Superpowers/UI specialist skill is installed. Existing components,
Clean Architecture, SessionBloc and go_router remain in use.

## Journey And Ownership

AccountSetupResolver is the single coordinator. SessionBloc publishes its typed
destination; synchronous router redirects render it without networking. Login and
restoration use the same resolution method. Auth has only onboardingCompleted:
true goes Home without status; false reads status; explicit null does not require
onboarding and preserves current authenticated access (no additional mobile role
gate was found). Legacy snapshots lacking authoritative aggregate metadata use
the existing credential refresh before resolving. Never route from stored steps.

| Backend state | Surface | Action/recovery | Back |
| --- | --- | --- | --- |
| GOAL_SURVEY | Existing goal form | Typed codes, 1-3 skills; submit then status | Only unsaved form substeps |
| PLACEMENT_TEST | Intro or start-based resume | Stable attempt UUID; error-specific retry/resync | Confirm exit to intro; no server reset |
| ROADMAP_GENERATING | Existing shimmer waiting | Screen-scoped roadmap/status, bounded backoff | No previous committed step |
| ROADMAP_FAILED | Existing retry view | Explicit retry mutation then status | No previous committed step |
| SETTINGS | Roadmap and daily XP | Only supported XP, save then status | Unsaved settings substeps only |
| COMPLETE | Final confirmation | Idempotent complete then status | No committed settings/result |
| COMPLETED | Home root | No verification status call after aggregate true | No onboarding history |
| Unknown/read error | Existing recovery hub | Localized retry/logout | No guessed destination |

Roadmap READY fetches roadmap then central onboarding/status; FAILED stops polling.
Pending backend retryAfterMs is respected, missing delays back off 2s to 10s.
No global timer, auto mutation, or route decision based on completion booleans.
Late results are generation-guarded and status reads are single-flight.

## Boundaries

- Preserve credentials, OAuth, account switching and remote session semantics.
- Keep backend completion/progress authoritative; question count never completes
  a test locally. Ignore deprecated previousCorrectAnswer.
- No new free-text UI is needed for optional otherGoalText; support its validated
  request field. Environment/experience remain existing strings per schema.
- User approved retaining Skip when supported. The local OpenAPI still exposes
  POST placement-test/skip. Retain intro-only Skip, then resolve status; an active
  test never ends early based on client question count.
- No device/emulator/profile/build, commits, pushes, merges or backend changes.

## Plan

1. Update auth snapshot and central resolution; remove obsolete routing paths.
2. Update typed survey and placement contracts/error handling/idempotency.
3. Add roadmap-status data path and lifecycle-scoped scheduling.
4. Remove committed-step Back reviews; guard settings/completion transitions.
5. Regenerate serializers, format, analyze, focused tests and diff check.

Verification is code/static/widget-test only per request. No manual device or
rendered visual correctness claim will be made.

## Implementation

All five plan steps are implemented. Auth DTO/generated serializers and secure
snapshots no longer store nextStep. A snapshot contract version distinguishes old
missing metadata from explicit null; existing refresh recovery migrates it.
AccountSetupResolver owns the sole nextStep mapping and single-flight status
reads. SessionBloc publishes destinations with account-generation guards.
SessionDestination only records a first-frame trace; it no longer reconciles.

Removed the unused combined OnboardingPage and OnboardingDestination, duplicate
survey/placement methods and mappers from OnboardingRepository, old cached route
branches, destination-mount reconciliation events, committed-step review stack,
unused settings review-only mode and deprecated next-question API.

Goal requests use typed enums, 1-3 skills, optional 5-120 minutes and optional
200-character custom text. No free-text editor or new business policy was added.
Placement consumes the backend completion flag and embedded result, never its
local counter. Same retries reuse UUID and complete payload; new answers or
recordings use new UUIDs. 5021 retries once after one second; 5020 requires
resync, not a blind new UUID. Start/skip/submit business errors request the
central flow refresh. Skip remains intro-only, as approved.

Roadmap polling uses backend retryAfterMs or 2/4/8/10-second backoff and stops
when hidden, backgrounded, disposed, READY or FAILED. Terminal inconsistent
responses open recovery rather than restarting the loop. READY loads roadmap
once and passes it to Settings after central status resolution.
Settings accepts only 10/20/30/50 XP; saved choices cannot be edited or reopened.
Complete is explicit, single-flight and idempotent; successful POST followed by
failed GET retries only GET. COMPLETED replaces onboarding with the Home root.

### Changed Areas

- lib/app/account_setup/: resolver, destination, recovery scheduler, page and
  first-frame wrapper; lib/app/router/app_router.dart and lib/bootstrap.dart.
- lib/core/auth/session_snapshot.dart and token_manager.dart.
- lib/features/authentication/: DTO/generated serializers, restore repository,
  SessionBloc/events; constructor call sites updated without unrelated changes.
- lib/features/goal_survey/: typed submission/catalog, repository and view.
- lib/features/onboarding/: API/generated serializers, remote source, envelopes,
  repository, failure mapping, roadmap-status types, settings and old flow removal.
- lib/features/placement_test/: DTO-to-domain mapping, question model, Bloc/view.
- lib/l10n/: English/Vietnamese error/exit copy and generated localizations.
- Focused auth, account-setup, goal, placement, settings and router tests/fakes.
- docs/product/PRODUCT.md and USER_FLOWS.md updated to remove conflicting guidance.

### Intentionally Retained

- AccountSetupCache legacy schema/utilities support cleanup of existing local
  data and migration fixtures. Active routing never reads/writes these hints.
- Placement complete/result API wrappers remain for their documented standalone
  contracts and existing repository tests; the active flow never calls them
  after submission or uses them as an alternative completion sequence.
- Individual status completion booleans remain display metadata for recovery,
  not routing authority. testCompleted and isTestCompleted are both present in
  the supplied OpenAPI and supported explicitly.

## Verification

### Follow-Up: Compact Ready Screen

User-requested polish keeps the ready-screen check icon and title in one Row,
uses titleLarge/bodyMedium tokens, and equalizes the two metric cards through
an intrinsic-height stretched Row with equal Expanded widths. Text may wrap and
the cards grow with system text scaling; no fixed height or truncation is used.
The preceding daily-goal screen no longer exposes Review Roadmap, and its
system-Back handler cannot rewind to the roadmap overview, even before save.
This supersedes the unsaved Settings Back behavior above; Goal Survey is unchanged.
Primary Continue/Finish, loaded data, submission/error/retry behavior and API
contracts remain unchanged. Follow-up verification is formatter/diff-check only;
no build, tests or rendered review for this quick user-requested edit.

### Previous Flow Verification

- Formatted task Dart files.
- Full `fvm flutter analyze`: no issues.
- Focused auth/account-setup/snapshot/goal/placement/onboarding tests: 368 passed.
- Selected router journey tests: 5 passed, 2 failed solely at the existing Home
  semantics assertion. Home passes localized "0 / 4 mastered" as the numeric
  progress semanticsValue (lib/features/home/presentation/home_page.dart:560).
  Both failures occur on entering Home; this unrelated Home change is untouched.
- `git diff --check`: passed (Git prints existing LF/CRLF conversion warnings).
- No full-suite run, device/emulator, manual render review, build, commit, push,
  merge or backend modification. No rendered visual-correctness claim.
