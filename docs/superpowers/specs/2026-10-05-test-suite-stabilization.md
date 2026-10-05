# Test Suite Stabilization

## Final Stabilization Authorization

Latest brief supersedes batch-by-batch stopping: continue through all known
clusters using targeted tests; run the full suite only after targeted clusters
pass. If new failures appear, inventory and repair them with targeted reruns
before a final full run. Analyzer/build/run and CI weakening remain forbidden.
Preserve completed Batch 1/2 unless a verified regression requires changes.

Remaining plan: shared card contract; current Home daily-plan/suggestions layout
and read/refresh behavior (replace obsolete Rive/scenic assertions with current
behavior, retain responsive/interaction coverage); IPA compact filters; Settings
constraints; forward-only onboarding; isolated SRS/Practice tests. Real layout
bugs must be repaired, not hidden. Record each cluster below as it completes.

## Scope And Evidence

The user authorizes running tests to obtain the complete log after initially
prohibiting execution. Analyze/build/device runs remain prohibited. No CI
configuration changes, skips, deleted behavioral assertions or arbitrary delays.
Stop after each root-cause batch and list manual reruns.

Baseline: commit 722a808 on feat/speaking-conversation-ux, clean worktree.
Local Windows reproduction uses the CI Flutter 3.44.2 test command with expanded
and JSON reporters. It is not evidence that Linux CI has exactly the same errors.
Completed baseline: 1594 passed, 99 failed; exit 1, JSON done.success=false.
Raw logs: .dart_tool/ci-stabilization-baseline.log and
.dart_tool/ci-stabilization-baseline.jsonl. The complete per-test triage is in
[failure inventory](../plans/2026-10-05-test-failure-inventory.json).

## Root-Cause Batches

| Cluster | Failing tests | Classification | Work |
| --- | ---: | --- | --- |
| Missing auth/banner test hosts | 9 | D | Verified 9/9 before Batch 2 |
| Shared interactive-card elevation contract | 1 | B | Next: shared widgets |
| IPA compact filters/removed subtitles | 6 | B | Later: feature harness/finders |
| Settings vertical segmented controls | 4 | A | Later: constraint fix, retain overflow checks |
| Home current design vs old tests | 68 | B | Later: preserve behavioral coverage, update fixtures |
| Home narrow metric/action row overflow | 2 | A | Later: responsive fix plus stale test update |
| Shell navigation test contract / covered viewport | 4 | 3 B, 1 B masking A | Batch 2 verified; 19/19 targeted tests |
| Onboarding roadmap retry/finalization | 1 | B, provisional | Later: inspect state-flow fixture |
| Onboarding removed roadmap-Back action | 2 | B | Later: current step contract |
| Practice large-text hit target | 1 | B, provisional | Later: inspect scroll alignment, do not hide overflow |
| SRS pre-reveal rating test timeout | 1 | B | Later: finish controlled Future; preserve single-flight checks |

No confirmed flaky cluster: the SRS timeout is a deterministic stale contract,
not evidence that longer delays are needed. First failures can mask subsequent
assertions; later batches require their own manual reruns.

## Batch 1 Contract

The app already owns LoginBloc above routes through AuthenticationFlow and
renders operation errors via AppNotificationHost. Two inline router harnesses
omit the former; six IPA screen harnesses and Goal Survey omit the latter.
Reuse _RouterTestApp for those auth tests and one small shared notification
test helper for builder/setup/cleanup. Preserve existing themes, locales,
text scales, routes, repository spies, retry counts and selection assertions.

| State/journey | Test requirement |
| --- | --- |
| Login or protected-route rejection | Real app-lifetime LoginBloc and shared auth listener |
| Read/submit failure | Existing localized banner visible, never re-add inline panel |
| Retry | Existing explicit action calls same operation; no automatic retry |
| Goal failure | Preserve options and safe message; retry only on user tap |
| Next test / disposal | Clear owned notification timer/state; never swallow exceptions |

No production/business behavior changes, new routes, backend semantics or UI
design are approved or needed for Batch 1. No suitable installed Superpowers/UI
skill is available; repository product and component contracts govern this fix.

## Initial Batch 1 Verification Policy

Format only explicitly touched Dart files. The baseline is the only executed
test run for this batch; after edits, stop for user-run focused verification.
Do not claim any repaired tests pass until a subsequent run verifies them.

## Batch 1 Changes

- Added `test/helpers/notification_test_support.dart`: notification host builder,
  inherited text scaling, and per-test notification/timer cleanup.
- Reused `_RouterTestApp` for the Login submission and unauthenticated Change
  Password tests in `test/app/router/app_router_test.dart`.
- Updated `test/features/goal_survey/presentation/goal_survey_view_test.dart`:
  mount the host, assert the banner, dismiss it before navigating Back to inspect
  retained choices. Repository call-count and selection assertions are unchanged.
- Mounted the shared host in six existing pronunciation screen harnesses:
  `ipa_bookmarks_screen_test.dart`, `ipa_history_screen_test.dart`,
  `ipa_library_screen_test.dart`, `ipa_mastery_screen_test.dart`,
  `minimal_pairs_screen_test.dart`, and `pronunciation_rules_screen_test.dart`
  under `test/features/pronunciation/presentation/widgets/`.

No production files changed in Batch 1. No stale behavior expectations were
removed. At that batch's close, the nine targeted failures were not yet rerun
and 90 others remained open. The subsequent Batch-2 gate below verifies all nine.
No claim of visual correctness is made.

## Manual Reruns

Run the nine targeted cases first in PowerShell from the repository root:

```powershell
$inventory = Get-Content -Raw -Encoding UTF8 docs/superpowers/plans/2026-10-05-test-failure-inventory.json | ConvertFrom-Json
foreach ($failure in ($inventory.failures | Where-Object category -eq 'D')) {
  fvm flutter test --no-pub $failure.file --plain-name $failure.test
}
```

Then check shared banner behavior and the complete Goal Survey file:

```powershell
fvm flutter test --no-pub test/shared/notifications test/features/goal_survey/presentation/goal_survey_view_test.dart
```

Full router/IPA files still include unrelated baseline failures. Do not interpret
those as proof that this host repair failed; compare each named failure against
the inventory. Narrow-width/large-text cases must remain enabled when those
files are rerun.

## Commands Executed

- Baseline only: `fvm flutter test --no-pub --reporter expanded --file-reporter json:.dart_tool/ci-stabilization-baseline.jsonl`,
  with stdout/stderr redirected to the expanded log above. Exit 1: 1594 passed,
  99 failed.
- `fvm dart format` with the nine explicitly named touched Dart files: completed,
  six files formatted, no recursive formatting.
- `git diff --check`: clean for tracked changes. New helper/spec/inventory were
  also reviewed directly; inventory JSON parses and contains all 99 failures.
- Source/log inspection with `rg`, `Get-Content`, structured JSON parsing and
  Git status/diff. No post-edit tests, analyzer, build, device run or CI change.

Stop here for this root-cause batch. Next batch: the shared-card elevation
contract, followed by shared feature/IPA stale finders; production responsive
failures remain explicitly tracked rather than suppressed.

## Batch 2: Shell Navigation Test Contract

The latest user request permits targeted tests only, requires verification of
all nine Batch-1 cases first, and prioritizes remaining router/shared test
infrastructure before Home, IPA and Settings. No full suite/analyzer/build/run.

Gate passed: exactly nine Batch-1 cases ran via an anchored name filter over
their eight files, all passed (exit 0). Logs:
`.dart_tool/ci-stabilization-batch1-verification.log` and `.jsonl`.

Selected one cluster: stale main-shell/child-navigation test contracts in
`test/app/router/app_router_test.dart`. Four named cases reproduce failures
without running the full router file. The fifth provisional router failure
(onboarding roadmap retry/finalization) belongs to a separate state-flow cluster
and is not part of this increment.

| Case | Verified source/contract | Repair |
| --- | --- | --- |
| Home Pro and scroll retention | Home now has vertical page and horizontal suggestions scrolling | Select the vertical page Scrollable explicitly; retain offset/state checks |
| Localized tab labels | Profile tab uses profileNavigationTab, Vietnamese Ho so | Assert current labels within their tab keys |
| Practice to vocabulary hub | push opens /learning, hides bottom navigation, Back restores caller | Assert active router state and destination, then original Practice and selected tab on Back |
| Home vocabulary recommendation | Current key is homeRecommendationAction; zero due opens dictionary, positive due opens SRS | Explicit zero-due fixture for catalog; cover positive-due recommendation with the existing guarded-exit contract |

Source evidence: `AppShell`, `HomePage._Suggestions`, `PracticePage`,
`AppRoutes.learning`, `docs/product/USER_FLOWS.md`, and the approved
`2026-10-03-roadmap-tab-practice-hub.md` spec. Existing business behavior is
unchanged. No production/UI edits, fake learning mutations, clipping, arbitrary
delays, assertion removal or unrelated test rewrites are needed.

Plan: align the four test contracts, preserve/strengthen route, caller identity,
scroll, bottom-bar and no-mutation assertions; format the touched test file;
run the selected navigation cases plus adjacent existing Back/tab regressions;
record results and stop after this cluster. Home widget/layout, IPA, Settings,
onboarding and shared-card elevation failures remain tracked for later batches.

### Production Bug Exposed By Corrected Finder

The first targeted rerun passed 15/16 navigation tests. The Home Premium test
then reached its preserved offset assertion and exposed a real bug: 470px before
push became 398px on return (72px, the bottom-bar height). Global `state.topRoute`
changed to Premium while constructing the underlying shell, removing its bottom
bar and enlarging Home's viewport. ScrollPosition clamped near the bottom.

Repair the shared cause in `app_router.dart`: decide shell navigation visibility
from the last match inside `navigationShell.shellRouteContext.match`, not the
root navigator overlay. The installed go_router 17.3.0 public match API confirms
that this is the shell's own branch match, including imperative child matches.
No route ownership, navigation destination, auth or business behavior changes.

| State | Required outcome |
| --- | --- |
| Tab root visible | Existing bottom bar visible |
| Root Premium overlay above tab | Premium alone visible; covered shell geometry and scroll unchanged |
| Child route inside branch | Bottom bar hidden, including direct URL and query cases |
| Premium above branch child | Child stays full-screen and retains its owner on Back |
| Focused learning | Existing focus/guard behavior unchanged |

Keep the original scroll-offset assertion; add viewport/offset assertions while
Premium is open. Verify existing rotation, branch retention, direct/legacy routes,
Speaking overlay and guarded learning exits with targeted tests. Do not avoid the
edge position or change the allowed offset tolerance to make the test pass.

### Batch 2 Verification And Stop

- Gate: 9/9 Batch-1 cases passed, exit 0; no Batch-1 repairs required.
- Reproduction: 4/4 selected old shell-navigation cases failed before edits.
- After test-contract repairs: 15 passed / 1 failed; exposed the 72px production
  viewport/scroll regression, which was fixed without relaxing assertions.
- Final: 19/19 targeted navigation cases passed, exit 0, zero skips. This includes
  all four old failing cases, one new positive-due recommendation case, and
  adjacent Home, Practice, direct-route, rotation, Speaking-overlay and SRS-exit
  regressions. Logs: `.dart_tool/ci-stabilization-batch2-navigation-fixed.log`
  and `.jsonl`. These are widget/navigation runs, not device or visual reviews.
- `fvm dart format lib/app/router/app_router.dart test/app/router/app_router_test.dart`
  completed; `git diff --check` clean. No full suite, analyzer, build, flutter run,
  device test, CI changes, commit or push.

Changed in Batch 2 only: `lib/app/router/app_router.dart`,
`test/app/router/app_router_test.dart`, this report and the failure inventory.
Earlier Batch-1 edits in the worktree were preserved. The selected cluster has
no remaining observed failures. 86 original baseline failures remain outside
it, including the separate onboarding router case and the known Home/IPA/Settings
clusters; this is inventory accounting, not a new full-suite result.

Exact targeted rerun (the inventory stores the anchored filter for all 19 cases):

```powershell
$inventory = Get-Content -Raw -Encoding UTF8 docs/superpowers/plans/2026-10-05-test-failure-inventory.json | ConvertFrom-Json
$verification = $inventory.batch2Verification
fvm flutter test --no-pub $verification.file --name $verification.namePattern
```

Batch 2 stops here. Do not fold Home UI, IPA, Settings layout or onboarding
state-flow repairs into this completed navigation cluster.

## Final Stabilization: Home And Shared Cards

The later full-stabilization request supersedes the batch stop above.

- Before: 70 Home failures and one shared-card expectation failure.
- B/E: old mascot, backdrop, three-stat layout, inline retry and quick-grid
  expectations contradicted the approved daily-plan Home redesign. Replaced
  obsolete visual cases with daily-plan geometry, real data, routing, refresh,
  account identity, transient banner retry and EN/VI responsive coverage.
  Matrix coverage now includes text scale 2.0, not only 1.6. Shared interactive
  card elevation is intentionally 1 under the current design system.
- A: narrow daily-plan status/action overflow fixed by stacking based on width.
  Shared section headers now stack for narrow large-text layouts, preventing a
  Vietnamese trailing action from consuming the entire title width. Suggestion
  cards now explicitly expose button semantics without losing their tap action.
- Files: HomePage, AppSectionHeader, home_page_test.dart,
  nexlingo_surfaces_test.dart. Existing harness notification and shell patterns
  are reused. Assertions on readable text, hit targets, repository interactions
  and exceptions remain active.
- Verification: `fvm flutter test --no-pub test/features/home test/shared/widgets
  --reporter expanded`: **183 passed, 0 failed**, log
  `.dart_tool/stabilization-home-shared.log`.
- Original unresolved inventory: 15. This is targeted evidence, not a full-suite
  or device verification. Rendered screenshot review remains pending.

## Final Stabilization: IPA

- Before: six failures. B/D: compact screens intentionally removed subtitles,
  common-error metadata became a tooltip, and mastered status appears in both
  summary and phoneme rows. Tests now check those actual UI outcomes explicitly.
- The horizontal filter introduced a second Scrollable. Added a shared keyed,
  vertical content finder instead of allowing scrollUntilVisible to select any
  axis. Loading, empty, retry, route IDs, counts and overflow checks are retained.
- Files: ipa_library_screen_test.dart, pronunciation_rules_screen_test.dart,
  ipa_mastery_screen_test.dart, pronunciation_learning_widget_test_app.dart.
- `fvm flutter test --no-pub test/features/pronunciation --reporter expanded`:
  **216 passed, 0 failed**; `.dart_tool/stabilization-ipa.log`.
- No pronunciation production changes required. Nine original failures remain.

## Final Stabilization: Settings Constraints

- Before: four router viewport failures. A: vertical SegmentedButton used
  expandedInsets inside an unbounded-height ListView, forcing infinite height.
  Keep expansion for horizontal controls only; vertical controls size naturally.
- Files: settings_page.dart and settings_page_test.dart. Added four 320/390px,
  EN/VI, 2.0-scale tests for finite geometry, theme/language selection and reaching
  the password action. Existing router layout exceptions are still asserted.
- Targeted settings file plus router `SettingsPage|rendered five tabs` filter:
  **20 passed, 0 failed**, `.dart_tool/stabilization-settings.log`.
- Five original failures remain. No business or persistence rules changed.

## Final Stabilization: Remaining Contracts And Timing

- Before: three onboarding/router contracts, one SRS timeout, one Practice hit
  target failure. No additional production changes required in these clusters.
- B: forward-only onboarding no longer exposes settingsReviewRoadmap or repeats
  roadmapContinue after Back. Updated settings and router tests to assert the
  absence of obsolete controls, preserved goal selection and exact save/status/
  completion call counts. No guessed Home or repeated POSTs were introduced.
- B/C: SRS rating is intentionally available before revealing. The old test
  awaited a deliberately unresolved request before completing its Completer.
  Test now asserts pre-reveal submission, all-rating duplicate guards, request
  identity and selected rating, then explicitly completes and verifies success.
- C: Practice's final ensureVisible offset had not been painted before a center
  hit test. pumpAndSettle applies that pending layout without arbitrary delays;
  the same center hit-target assertion now passes at 320px / scale 2.0.
- Files: onboarding_settings_view_test.dart, app_router_test.dart,
  session_cubits_test.dart, practice_page_test.dart.
- Targeted onboarding, goal_survey, practice directories, session_cubits file and
  entire router file: **175 passed, 0 failed**;
  `.dart_tool/stabilization-remaining.log`. Batch-1/2 regressions remain covered.
- All 99 baseline failures now have targeted evidence. Full-suite result pending.

## Rendered Review

- Three targeted cases passed with real Roboto and Material icon fonts: Home
  320px/2.0/VI, Home 390px/1.0/VI and five-tab navigation 320px/1.6/VI.
- Inspected Home top/bottom and Settings PNGs in
  `.dart_tool/stabilization-rendered/`. Standard Home cards/actions render;
  large text wraps and remains scrollable; Settings vertical segments have
  finite height and readable labels. No device build was used.
- Capture command: same Home/router files, name filter
  `rendered Home (320.0/2.0/vi|390.0/1.0/vi) scroll and text fit|rendered five tabs 320.0/1.6/vi`,
  with `HOME_CAPTURE=true`, `NAVIGATION_CAPTURE=true`, and both capture directory
  defines set to `.dart_tool/stabilization-rendered`. Log:
  `.dart_tool/stabilization-rendered.log`. Images/logs remain ignored local output.

## Changed Files Across Stabilization

Production:
- `lib/app/router/app_router.dart`
- `lib/features/home/presentation/home_page.dart`
- `lib/features/settings/presentation/settings_page.dart`
- `lib/shared/widgets/app_section_header.dart`

Tests and helpers:
- `test/app/router/app_router_test.dart`
- `test/features/goal_survey/presentation/goal_survey_view_test.dart`
- `test/features/home/presentation/home_page_test.dart`
- `test/features/onboarding/presentation/onboarding_settings_view_test.dart`
- `test/features/practice/presentation/practice_page_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_learning_widget_test_app.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart`
- `test/features/settings/presentation/settings_page_test.dart`
- `test/features/vocabulary/presentation/session_cubits_test.dart`
- `test/shared/widgets/nexlingo_surfaces_test.dart`
- `test/helpers/notification_test_support.dart`

Documentation: this report and
`docs/superpowers/plans/2026-10-05-test-failure-inventory.json`.

## Final Full-Suite Verification: Green

- 2026-10-05, Windows, Flutter 3.44.2: **1,716 passed, 0 failed, 0 skipped**, exit 0,
  approximately 4m23s including test-runner setup. One full run after all targeted clusters passed; no new
  failures, so no second full run was needed. All 99 original failures resolved.
- Exact command:
  `fvm flutter test --no-pub --reporter expanded --file-reporter json:.dart_tool/ci-stabilization-final.jsonl`
- Expanded log: `.dart_tool/ci-stabilization-final.log`; machine results:
  `.dart_tool/ci-stabilization-final.jsonl`. No new skips, arbitrary timing waits,
  swallowed exceptions, overflow suppression or CI weakening were introduced.
- Formatted the 20 touched Dart files using explicit paths. `git diff --check`
  passed. No analyze, build, flutter run, Gradle, pods or device commands ran.
- Same branch `feat/speaking-conversation-ux`; no commit or push. CI, dependencies
  and native project files are unchanged. No remaining known stabilization blocker.
- CI tests are expected to pass with equivalent SDK/dependencies. This is local
  Windows evidence, not a claim that Linux CI has already run or passed.
