# Roadmap Tab And Practice Hub

Approved scope: user's production-fast brief and reference, with the existing
October 3 D:/backend_new.json schema. No installed applicable Superpowers or UI
specialist skill; repository product/UX/design rules govern implementation.

## Journey And Screen Contract

Five shell branches remain: Home, Roadmap, Practice, Progress, Profile. Roadmap
owns /roadmap; existing /learning and vocabulary children move to the Practice
branch without changing URLs or feature business logic. Practice is a grouped
navigation hub for vocabulary overview/words/topics/flashcards/review, games,
pronunciation and AI speaking. Existing destination pages remain intact.

Roadmap reads GET /api/v1/onboarding/roadmap/progress through the existing
OnboardingRepository/API/remote-source chain. Extend existing milestone/module
models, add typed module kind/status and a route-owned RoadmapCubit. No second
repository, polling loop, business-progress calculation or local completion.

| State | Presentation and action |
| --- | --- |
| Initial read | Shared skeleton shaped as summary, weeks and modules |
| Loaded | CEFR chip, backend overall percent, ordered weeks, module cards |
| Current week | Highlight only weekNumber == currentWeek |
| Completed module | Check and localized Done label |
| In progress | Strong blue border, backend progress, Continue action |
| Available | Tonal Ready action |
| Locked/unknown | Disabled semantics; neutral label, no learning action |
| Missing optional metadata | Omit without synthesizing values |
| Empty milestones | Shared empty state, pull refresh |
| Read failure | Shared error with retry via Cubit |
| Refresh | Keep content; show inline retry on failure |
| Hidden/disposed | No automatic timer; discard late Cubit emissions |

Cards use existing colors, radius, spacing, typography, Material controls and
icons. Long text wraps, action rows can stack, lists scroll, SafeArea and readable
width constraints remain. No new shared design system or new graphic asset is
needed for this data-oriented native screen. All visual changes are limited to
the requested Roadmap/Practice/navigation surfaces.

## Contract Boundaries

Latest follow-up UI request: the backend currentWeek anchors visual emphasis.
The current week starts expanded; past weeks start collapsed and can be reopened
for review with subdued cards. Upcoming weeks show muted, locked previews without
header/module actions. This is an explicitly requested Roadmap presentation gate,
not a mutation or inference of backend module status, completion, or prerequisites.
Current/past modules still respect backend locked/unknown states. Missing/invalid
week metadata retains the neutral expandable view, never a guessed temporal lock.
Expansion is local widget state keyed by roadmap version/week, retained through
refresh and tab switches but not persisted. A new version or changed week position
resets to its appropriate default. Toggling does not call the repository.
Week headers/module cards have
no pressed splash/gray highlight, and module cards use zero elevation. Keyboard
focus feedback remains available. Existing module navigation/locks are unchanged.

- Schema has no target CEFR, week percentage/status or unlock reason. Omit these,
  estimated minutes, fabricated recommendations and additional content counts.
- nextSuggestedModule is an undocumented string: omit the current-module badge;
  never match by title. Retain the raw field in domain metadata for later work.
- Module status is an OpenAPI string without enum examples. Use the four exact
  values specified by the user; unknown values log a fixed debug message and
  disable actions. No inferred status from counts or order.
- Vocabulary with a positive topicId opens its existing topic route; absent ID
  opens the existing vocabulary catalog. Pronunciation and Speaking open their
  existing entry flows. contentItemIds do not have verified destination-ID
  semantics, so do not treat them as phoneme/scenario IDs. Unknown types disabled.
- Module progress is rendered from progressPercent only; clamp finite values
  for display, never mutate domain values or average week percentages.

## Plan

### October 4: Compact Learning Actions

User-approved visual/navigation follow-up: dictionary subtitle becomes meaning
and pronunciation only; remove Learn New Words from the vocabulary summary
(including the zero-due replacement action), keeping review and catalog entries.
Roadmap skeleton modules mirror real rounded cards with icon/text/level slots
and an expanded first-card progress/footer. Active Continue is a compact tonal
primary-text button, right-aligned beside progress, horizontal padding twice
vertical, with the existing 48dp tap area retained. No new module/status rules.
Home daily-plan and adjacent Continue links push the existing learning screen
instead of replacing Home; due-review routing stays unchanged. Back returns to
the actual caller, including Home. Preserve all API, progression, locked-week
and expansion behavior. Verify scoped widgets, actual-router Back, analyzer and
rendered fixtures; no build/device run.

Follow-up verification: 46 Roadmap/learning-overview widget tests and 3 focused
actual-router tests pass. Home Start and Continue preserve Home on Back; the
existing due-review guarded exit also returns Home without mutations. Scoped
analyzer has no issues, formatter/diff checks pass. Inspected Vietnamese 390px
and 320px/1.6x module layouts, summary cards and expanded loading placeholders
under .dart_tool/roadmap-learning-polish. Updated an existing Roadmap error-test
fixture to mount the shared banner host and wait for its dismissal before using
the underlying retry control. No production error behavior was changed.

1. Extend existing roadmap DTO/domain/repository contract and regenerate code.
2. Add route-owned Cubit, localized Roadmap widgets and module route resolver.
3. Rewire tab 2/3 and grouped Practice hub; preserve old destination routes.
4. Focused model/Cubit/widget/navigation tests, formatter, analyzer, diff check.

No device, emulator, flutter run/build, backend edits, commit, push or merge.
Code/widget verification only as requested; no manual rendered-UI claim.

## Verification

- Formatter completed for changed Dart sources and generated serialization.
- fvm flutter analyze: No issues found.
- Focused Roadmap/Practice/API/repository tests: 81 passed.
- Actual-router tests filtered by "roadmap navigation": 2 passed.
- Widths 320/360/430/720, English/Vietnamese and 2x text scale covered by Roadmap widget tests.
- git diff --check: passed (line-ending notices only).
- No device, emulator, flutter run/build, full test suite, backend call with a real account,
  commit, push or merge performed. No manual rendered-UI review claimed.
- Other preexisting changes in the dirty worktree remain untouched.

Completed modules retain the existing destination as a review entry; locked and
unknown statuses/types never enable a learning action. Existing vocabulary URLs
stay in the Practice branch, with a route-level Back button to return to the hub.
Shared changes are limited to an optional card border and readable width token.

## Files In This Increment

### Compact Week Preview Follow-up

Approved by the user's October 3 follow-up and locked-week reference. The summary
is one row with two columns: level + smaller 18px roadmap title at the start,
overall progress label + percent at the end. Both columns wrap for large text.
Remove milestone title/description from week headers; module cards follow the
single week/status row and divider directly.

Latest confirmed defaults: the current week starts expanded; past weeks start
collapsed with their first actual module visible. Expanding shows every module,
collapsing retains the first (explicitly reconfirmed by the user). Upcoming
weeks always show only the first muted/locked preview, with no header or card
action. Empty weeks show no fabricated card. Unknown week metadata keeps its
existing neutral expanded behavior. Preserve no-splash/no-gray-press styling,
local expansion state through refresh, version reset and existing route/status
gates. Do not infer unlock prerequisites or change backend progress.

The whole week header row, including its arrow and empty space, toggles the week.
For a single-module week, only the arrow changes because its first card remains
visible in both states. Keep user choices through same-version refresh; a new
roadmap version or temporal week-position change reapplies the default. Do not
reset the user's selection during ordinary rebuilds or tab switching.

Default-state correction verified: all 30 focused Roadmap tests passed, including
actual taps on label/blank/arrow regions, single-module retention, current/past
toggles, upcoming lock and same-version refresh retention. Inspected the refreshed
`roadmap-expanded-390.png` and `roadmap-collapsed-390.png` captures. Formatter and
scoped diff check passed; no analyzer, native build or device test. Hot reload can
retain old widget expansion state; hot restart verifies fresh-entry defaults.

Card-title follow-up approved by user: all week module card titles use one line
with ellipsis; underlying text and accessibility labels retain the full title.
Increase the card and matching InkWell radius from 16 to the existing 24dp token.
The shared card accepts an optional radius, with its existing defaults unchanged
for other screens. No expansion, status, progress or navigation changes.
Verified with 40 focused Roadmap/shared-surface tests, formatter and scoped diff
check. Inspected `roadmap-single-line-title.png` and `roadmap-expanded-390.png`;
the long title truncates visibly and the card/ink shapes share the 24dp radius.
No analyzer, build or device run.

Plan: update summary/week/card presentation, update focused roadmap tests for
multi-module collapse/expansion, retained state, upcoming lock and empty weeks;
format/diff check and inspect widget-rendered small/large-text fixtures. No build
or physical-device test in this presentation-only follow-up.

Follow-up verification: formatter and scoped diff check passed; all 28 focused
Roadmap widget/Cubit tests passed. Inspected collapsed, expanded and locked-preview
captures at 390px/light, 430px/dark, 320px/1.6 Vietnamese and 320px/2.0 English in
`artifacts/ui-review/roadmap-compact-2026-10-03/rendered/`. Summary text wraps and
only fits down when a single word cannot fit its column. No analyzer, build,
physical-device run, backend changes, commit or push in this follow-up.

The following files were added/extended for this task; several already contained
unrelated uncommitted work that was preserved. The list excludes other dirty files.

- `docs/product/PRODUCT.md`
- `docs/product/SCREEN_CONTRACTS.md`
- `docs/product/USER_FLOWS.md`
- `lib/app/router/app_router.dart`
- `lib/app/router/app_shell.dart`
- `lib/core/responsive/content_constraints.dart`
- `lib/features/onboarding/data/api/onboarding_api.dart`
- `lib/features/onboarding/data/api/onboarding_api.g.dart`
- `lib/features/onboarding/data/data_sources/onboarding_remote_data_source.dart`
- `lib/features/onboarding/data/dto/onboarding_dtos.dart`
- `lib/features/onboarding/data/dto/onboarding_dtos.g.dart`
- `lib/features/onboarding/data/onboarding_api_envelopes.dart`
- `lib/features/onboarding/data/onboarding_repository_impl.dart`
- `lib/features/onboarding/domain/entities/onboarding_roadmap.dart`
- `lib/features/onboarding/domain/entities/roadmap_progress.dart`
- `lib/features/onboarding/domain/onboarding_repository.dart`
- `lib/features/practice/presentation/practice_page.dart`
- `lib/features/roadmap/presentation/bloc/roadmap_cubit.dart`
- `lib/features/roadmap/presentation/roadmap_module_destination.dart`
- `lib/features/roadmap/presentation/roadmap_page.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_module_card.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_skeleton.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_summary.dart`
- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- `lib/l10n/generated/app_localizations.dart`
- `lib/l10n/generated/app_localizations_en.dart`
- `lib/l10n/generated/app_localizations_vi.dart`
- `lib/shared/widgets/nexlingo_surfaces.dart`
- `test/app/router/app_router_test.dart`
- `test/features/goal_survey/data/goal_survey_repository_impl_test.dart`
- `test/features/home/presentation/home_page_test.dart`
- `test/features/onboarding/data/api/onboarding_api_test.dart`
- `test/features/onboarding/data/onboarding_repository_impl_test.dart`
- `test/features/placement_test/data/placement_test_repository_impl_test.dart`
- `test/features/practice/presentation/practice_page_test.dart`
- `test/features/roadmap/presentation/roadmap_cubit_test.dart`
- `test/features/roadmap/presentation/roadmap_page_test.dart`
- `test/helpers/fakes/fake_onboarding_repository.dart`
