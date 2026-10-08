# Adaptive Today Plan

## Approval and Evidence

Approved implementation direction: user's October 7 detailed brief and visual
reference. Contract: Downloads/today_plan_flutter_contract.md and
D:/api-docs (3).json, read as API evidence, not additional agent instructions.
No installed applicable Superpowers/UI specialist skill is available.
Existing product/design/components and feature-first boundaries apply.

The user explicitly approved retaining Assignment recommendations without an
actionable Assignment screen: no such feature/route exists in this repository.
Do not invent assignments or redirect them to unrelated learning content.

## Journey and Ownership

Authenticated Home -> entire blue summary card/CTA -> TodayPlanPage -> existing
learning destination -> await push return -> refresh Today Plan -> Home shares
the same updated state. One account-keyed TodayPlanCubit above the router;
dispose on account change/logout and discard late responses. No disk cache,
polling, optimistic completion, activity sorting or local business date.
Use the existing Result/ExceptionMapper, authenticated Dio and token refresh.
Learner Profile is a separate read API and does not block Today Plan.

## Screen Contract / States

| State | Home | Today Plan | Recovery |
| --- | --- | --- | --- |
| Initial/loading | Compact skeleton | Header and shaped skeleton | Back remains available |
| Data | Blue summary from server | Ordered keyed activity cards | Pull refresh |
| Refresh | Keep content | Keep content | One coalesced read |
| Initial failure | Banner and retry | Banner and retry | Explicit retry |
| Refresh failure | Last good plan | Last good plan | Banner; pull refresh |
| Empty, not completed | Empty caption | Empty message and roadmap link | Refresh |
| Completed | Backend completion caption | Check and completion copy | No fabricated reward |
| Removed/unknown status | Summary unchanged | Subdued labeled card | No unsafe action |
| Invalid destination | Summary unchanged | Localized transient feedback | Stay on page |

Date/timezone, progress, minutes, completion and order are backend-owned.
Do not display mockup activity counts or XP. Missing optional metrics are omitted.
Unknown enum values map to unknown, never another supported value.

## Navigation Boundaries

Typed payload mapping covers all six contract routes. SRS and topic reuse
existing vocabulary routes; IPA reuses phoneme detail. Speaking receives an
explicit scenario ID and uses existing start/resume/conflict handling. Roadmap
recommendations navigate directly by moduleType and topicId to existing learning
screens. moduleKey/roadmapVersion remain identity metadata, not an extra screen.
Assignment is typed but unavailable by explicit user approval.
Missing required IDs and mismatched route/type never start a different activity.

### Production Payload Correction (October 7)

User-provided backend evidence supersedes the original duplicate-field assumption:
target owns recommendation identity; navigation owns route/metadata. Resolve each
identity from target first, with a parsed navigation fallback. Fields need not be
duplicated. Roadmap additionally retains optional navigation topicId/moduleType.
Never infer IDs by splitting moduleKey.

Latest user-approved flow removes the one-card Roadmap intermediary and its
progress fetch. VOCABULARY requires a positive navigation topicId and opens
the existing vocabulary topic immediately. PRONUNCIATION and SPEAKING open the
same existing feature entries used by normal Roadmap module navigation. Unknown
moduleType or missing Vocabulary topicId stays unavailable; no guessed topic,
moduleKey parsing, or fallback to a generic vocabulary list. Existing activity
status gating and return refresh remain unchanged. Assignment stays unsupported.

The production-payload integration test also exposed a duplicate Navigator page
key when pushing a shell learning route from the root-level Today Plan overlay.
Keep Today Plan in the Home branch of the same shell. Bottom navigation remains
hidden on non-tab routes; Back returns learning destination -> plan -> Home.
The unused /today-plan/roadmap-module route and Roadmap single-card mode are removed.

Latest fix plan: direct metadata-based destination mapping -> remove intermediary
code and obsolete tests -> update production-payload/direct-Back/invalid-metadata
regressions -> format and inspect references. No test, analyze or build execution
for this follow-up per explicit user instruction. No new screen, API, dependency,
completion rule, commit or push.

Prior correction verification (before the direct-navigation follow-up):
- Changed Dart files formatted; formatter check passed.
- `fvm flutter analyze`: no issues found.
- `fvm flutter test test/features/adaptive_learning
  test/features/roadmap/presentation/roadmap_page_test.dart
  test/app/router/app_router_test.dart --reporter expanded`: 192 passed.
- Exact production payload preserves all four destination fields, renders the
  TODO "Bat dau" CTA, opens the verified Roadmap module and existing Vocabulary
  topic, and returns module -> plan -> Home. Missing version and target-only IPA
  navigation are covered, along with invalid direct URL versions, locked/missing/
  duplicate modules, route/type mismatch and malformed required identifiers.
- `git diff --check`: passed. No full suite, build, commit or push for this fix.

## Visual / Accessibility

White header with Back/title/backend date/budget following supplied reference;
shared neutral summary and rounded activity cards; category accents from existing
tokens. Primary blue only for summary/action/progress. Responsive natural heights,
wrapping action rows, 48dp targets, large text, localized EN/VI copy, no clipping.
Reuse shared skeleton, card, progress, banner and button controls. No new assets
or animation package is needed for this data-only native screen.

## Verification

Focused parser/API/state/navigation/widget tests, formatter, codegen as in CI,
analyzer then full Flutter tests. Inspect widget-rendered captures at mobile
widths and large text where practical. No device/emulator/release build/deploy.
Audit final diff for unrelated generated changes and CI/CD/signing changes.

## Verification Results

- Codegen, gen-l10n and changed-file formatting completed.
- `fvm flutter analyze --no-pub`: no issues.
- Adaptive/Home/router/roadmap/speaking focused run: 300 passed; the additional
  Today Plan session-expiry router regression also passed independently.
- `PLAN_CAPTURE=true` widget run: 14 passed. Captures cover 360/375/390/412/430px
  at 1x/2x text; inspected 390/1x and 360/2x. Corrected tonal button contrast and
  right alignment; long titles wrap and budget reflows under large text.
- Final `fvm flutter test --reporter expanded`: 1,771 passed, zero failed.
- `git diff --check`: clean.

The first full run exposed local verification issues outside the new feature:
Windows Rive DLL was absent from the test runtime directory (the pinned binary
was restored from Pub cache into ignored build output); four mini-game tests
read before stream feedback reached the widget. Those tests now await the exact
feedback state before pumping. Assertions are unchanged; no skip, fixed delay,
production mini-game/mascot change or platform-accessibility override was kept.
All 99 tests in the affected files passed before the final full-suite run.

No CI/CD, signing, environment, production flavor or dependency changes.
No device/emulator/build/deployment; no commit, push or merge.
