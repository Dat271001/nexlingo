# Learning Progress Implementation

1. [x] Add typed progress models, API mapping/repository, authenticated DI.
2. [x] Add independent section Cubit, range single-flight and retained refresh.
3. [x] Replace overview with fixed header, chart, skills, changes and milestones;
   preserve existing detail navigation and localized recovery.
4. [x] Add fixtures/contract/state/widget/navigation regression coverage.
5. [x] Generate, format, analyze, run focused tests and inspect Flutter captures.

## Verification Record

- Final scoped analyzer: no issues. Formatter: 20 files, no changes required.
- Progress and bootstrap: 27 tests passed.
- Focused shell/router regressions: 22 tests passed, including pending responses
  after session expiration and refresh when returning to Progress.
- Reviewed rendered Flutter captures at 390dp Vietnamese, 320dp English with
  2x text, 430dp Vietnamese dark mode with 1.6x text, and 720dp English.
- Contract fixtures cover the supplied backend responses; no authenticated
  live-backend/device integration test or remote CI run was performed.
- Existing unrelated worktree changes are retained. No commit or push.

## Overview Drill-Down Follow-Up

1. [x] Reduce tab to summary and three category entries; keep backend semantics.
2. [x] Add protected Activity/Skills/Milestones routes with native Back and
   deep-link fallback. Pass account-bound summary snapshots, load details lazily.
3. [x] Cover overview request counts, category navigation, retained scroll,
   direct entry, error recovery and responsive rendering.
4. [x] Final scoped analyzer, test rerun and updated render review.

Follow-up verification: 26 Progress tests and 22 scoped router tests passed;
the final 14 widget tests were rerun after visual polish. Analyzer reports no
issues; formatter reports 9 files unchanged. Reviewed the overview and category
captures (390dp Vietnamese, 320dp/2x English, 430dp/1.6x dark Vietnamese, 720dp).
Evidence is in `build/progress-layered-review/`. Remote CI and live backend/device
testing remain outside this local verification; no commit or push performed.

## Reference-Led Preview Refinement (October 20)

1. [x] Generate and bundle the pale-blue card background; render real data above it.
2. [x] Build compact activity, three-skill and milestone previews with honest units.
3. [x] Load profile/history for previews and reuse account-bound snapshots in details.
4. [x] Update focused regression tests, inspect captures, format and analyze.

Verified: 28 Progress tests and 22 scoped router tests passed. After large-text
polish, all 16 widget tests passed again with capture fonts and the default CI
test font. Scoped analyzer: no issues; formatter: 10 files unchanged. Reviewed
light Vietnamese, 320dp/2x English, dark Vietnamese and tablet captures in
`build/progress-preview-review/`. The generated bitmap is bundled at
`assets/images/progress_card_background.png`; text, bars and trends are live data.
No remote CI, live backend/device test, commit or push was performed.
# October 20 Loading And Detail Refinement

- [x] Inspect existing account-scoped SWR cache, shared filters and skeletons.
- [x] Retain cached snapshots while revalidating; remove refresh loading bars.
- [x] Add layout-specific cold-load skeletons and refine skills/activity views.
- [x] Add cache isolation, single-flight, cold-load and refresh regression tests.
- [x] Run generation, formatting, scoped analyzer/tests and rendered review.

Verified locally: 43 Progress/cache tests, 22 scoped router tests, and the 20
Progress widget tests again with default CI fonts. Scoped analyzer is clean;
formatter reports 20 unchanged files. Reviewed cold-load and loaded captures at
390px, 320px/2x text, 430px/1.6x dark, and 720px. No remote CI run or commit.

