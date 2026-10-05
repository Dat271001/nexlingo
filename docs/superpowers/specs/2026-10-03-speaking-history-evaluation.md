# Speaking History And Evaluation

Approved scope: attachment 4661b426, current Speaking branch, no commit/push.
No applicable installed Superpowers/UI specialist; follow repo components and UX.

## Verified Contract

Read the live official https://api.englishapp.id.vn/v3/api-docs on October 3.
The supplied local D:/api-docs (2).json predates /reports. GET /reports uses
page/size (Pageable) and PageResponseSpeakingReportSummaryResponse: currentPage,
pageSize, totalPages, totalElements, content. Summary fields: sessionId, scenarioId,
scenarioTitleVi/En, cefrLevel, startedAt/endedAt, hintUsedCount, taskCompletionScore,
fluencyScore, intonationScore, xpEarned. Scores/dates/titles may be null.
Only generated reports belong in history. End/report return SessionEvaluationResponse;
retry uses POST /{id}/retry. Active returns ongoing/evaluating/evaluation-failed.

The schema leaves status as an unconstrained string and provides no explicit
reportApplicable flag. Asked user for a zero-turn End response. Do not invent a
new enum or treat an unknown status/HTTP 200 alone as a finished evaluation.

User confirmed that no verified zero-turn End example is available. Keep the
existing COMPLETED status interpretation only: an explicit turns array containing
no STUDENT/unknown roles, with no evaluation/score fields, is eligible for empty
completion cleanup. Missing turns, unknown status, or conflicting evaluated data
are not proof of an empty completion. A legitimate evaluated score of zero remains
a score, never the discriminator for an empty session. This is a conservative
fallback, not a claim that the backend's actual zero-turn payload was observed.

## Screen Contract

### October 4: Explicit End Before Any Learner Message

User-approved override: an ongoing session with no submitted/pending learner
message uses POST End directly, without a pre-End report GET. The known snapshot
must include turns (all AI or empty), or belong to a Start accepted in this Cubit;
any journal input, accepted learner turn, unknown role or in-flight input excludes
the shortcut. An acknowledged End with matching identity and no returned learner
turn returns to the scenario picker, clears its journal/reference/active card,
and never mounts or polls a report. Do not invent COMPLETED or evaluation scores
from HTTP success. Server-returned learner turns retain the normal report flow.

The conversation stays visible with existing Ending feedback during the POST,
input/duplicate-End disabled. Failed End retains recovery; an ambiguous empty
End is not automatically reconciled through report or automatically replayed.
Only explicit retry resends End. Restart recovery and conversations containing
learner messages retain existing behavior. New Start keeps its backend active
guard, allowing the same or another scenario. No backend or new persistence API.

Plan: isolate this Cubit branch, keep page selection reset in its listener,
add focused zero/pending/completed greeting and failure/duplicate/widget tests,
then format, scoped analyze, focused tests and diff check. No build/device run.

October 4 verification: 95 focused lifecycle, active-session, secondary-Cubit,
recovery and page tests pass. Coverage includes absent/pending/completed/failed
greetings, duplicate End, same/other scenario restart, late SSE, timeout retry,
background/foreground races, mismatched identity and accepted learner input.
Widget assertions verify the picker returns without mounting report UI. Scoped
analyze reports no issues; formatter and diff check pass. No build, device run
or new visual capture; layout is unchanged.

| Entry/state | UI, ownership and exit |
| --- | --- |
| Speaking picker | Top-right History; only ongoing is Continue; separate evaluation card |
| History first read | 3 skeleton cards; page 0, size 20 |
| History data | Lazy cards with localized scenario, level/date and nullable real scores |
| More/refresh | Single flight, dedupe by ID, keep loaded cards on error; retry footer |
| Empty/error | Localized recovery and return to scenarios; no raw backend text |
| History item | Independent read-only report route; Back returns to History |
| End no learner turns | October 4 override: known untouched session uses direct End; matching acknowledgement clears session and returns to picker without report |
| End evaluating | Compact pending UI, immediate exit; existing report view replaced in place when ready |
| Evaluation failure | Explicit retry endpoint or leave; never Continue, no infinite mutation retry |
| Ready report | Existing report UI; never infer readiness from score == 0 |

History and report Cubits use scoped existing repository/API; no widget networking
or journal-derived history. Keep Start/input/SSE recovery and deferred End rules.
Pending polling is read-only, bounded, single-flight; stops on error, terminal,
dispose, hidden route or app background. Foreground/manual refresh reconciles.
Keep report IDs for recovery without fabricating active cards from journal entries.

## Plan And Verification

1. Add summary/page DTO/domain/API and focused repository tests.
2. Add history Cubit, lazy screen, routes and shared report-read owner.
3. Reuse report details with compact pending/recovery UI; bound polling.
4. Update End cleanup/confirmation and active selection; preserve idempotency.
5. Generate serializers/l10n, format, analyze and focused Speaking tests.
6. Inspect rendered fixtures and attempt profile run; record actual limits.

## Implementation And Verification

- Added report-summary/page domain types, checked DTOs and existing Retrofit API
  integration. Regenerated only Speaking serializers/API and localization.
- History is scoped to the signed-in account, starts at page 0/size 20, uses
  single-flight reads and session ID deduplication. Empty/error/loading and
  pagination recovery use existing shared components.
- History -> report owns an independent scoped repository/Cubit, never adopts or
  rewrites the conversation journal. Normal Back returns to History.
- A secondary backend-active evaluation card opens the read-only report route;
  ongoing alone is eligible for Continue. Local report references are recovery
  metadata, not synthetic active/history entries.
- Existing End/SSE/deferred End flows are retained. Empty confirmed completion
  clears the matching journal/reference; unknown acknowledgements remain
  recoverable. No automatic replay of End or evaluation retry was introduced.
- Report reads use 2/3/5-second bounded delays; the existing live session owner
  keeps its 3-second interval capped at five additional reads. Both stop on
  failure, terminal state, disposal/background; manual/foreground refresh resets
  the budget. Leaving does not await cleanup. Ready replaces pending in place.
- 179 focused Speaking tests pass, including history pagination/error/dedup,
  DTO mapping, zero/unknown completion, lifecycle, SSE, idempotency and responsive
  widget flows. Updated old expectations to the new pending/empty contract.
- Additional router smoke run exposed an unrelated Home progress semantics
  assertion (`0 / 4 mastered` is not a numeric progress value). Six selected
  router tests fail while mounting/returning to Home. No Home code was changed.
- Rendered history (VI/EN, 390px and 320px at text scale 1.6), empty and pending
  fixtures were inspected. Content wraps and actions remain scroll-accessible.
  Standard AppBar ellipsis remains at large system text sizes.
- Profile APK built and launched on RMX1973 (Android 11). Existing session and
  refresh token were rejected with HTTP 401 by the configured Azure backend.
  Consequently authenticated Speaking runtime, zero-turn End payload and frame
  timings could not be verified. The profile process/app were stopped afterward.
- `git diff --check` passes. No commit, push, merge or branch change.
- Final `fvm flutter analyze`: no issues found. Changed Dart files formatted.

Rendered evidence: `artifacts/ui-review/speaking-history-2026-10-03/rendered/`.

## Changed Files For This Task

All paths below are relative to `lib/features/speaking/` unless noted otherwise.

- Domain: `entities/speaking_report_summary.dart`, `entities/speaking_models.dart`,
  `repositories/speaking_repository.dart`.
- Data: `api/speaking_api.dart` and `.g.dart`, `dto/speaking_dtos.dart` and `.g.dart`,
  `repositories/speaking_repository_impl.dart`.
- State: `presentation/bloc/speaking_history_cubit.dart`,
  `speaking_report_cubit.dart`, `speaking_session_cubit.dart`.
- Pages: `presentation/pages/speaking_history_page.dart`,
  `speaking_report_page.dart`, `speaking_report_view.dart`, `speaking_page.dart`.
- Components: `presentation/widgets/speaking_history_card.dart`,
  `speaking_evaluation_pending.dart`, `speaking_session_cards.dart`.
- Composition: `presentation/speaking_entry.dart`, `lib/app/router/app_router.dart`.
- Localization: `lib/l10n/arb/app_en.arb`, `app_vi.arb` and generated localizations.
- Tests: Speaking repository/DTO/fakes, active-session/lifecycle/secondary-cubit/
  page tests, new history-cubit/report-cubit/history-page tests, plus the Speaking
  history action in `test/app/router/app_router_test.dart`.

Other preexisting uncommitted changes were retained, not reverted or committed.

## Follow-Up: Quieter Report Presentation

User requested removal of the standalone previous-conversation check and report
footer navigation, full content skeleton on initial report load, and a static
come-back-later message once the backend says the result is not ready.

- Picker no longer displays the extra Check Previous Conversation button.
  Mandatory recovery remains available through the existing scenario-entry retry
  dialog; no journal, mutation or business guard is removed.
- Initial report fetch / End acknowledgement uses the shared skeleton region
  with report-shaped placeholders. No new animation dependency.
- Evaluating response uses a static localized message, not an indefinite spinner;
  background polling remains bounded and does not flash the initial skeleton.
- AppBar/system Back is the exit in pending and completed report states. Remove
  footer Back/Done. Pull refresh and explicit evaluation-failure retry remain.
- Verification: focused report/history/page widget tests, analyzer, formatter,
  diff check and rendered loading/pending fixtures. No device build needed.
- Follow-up result: 26 widget tests passed; analyzer reported no issues; formatter
  and diff check passed. Inspected shimmer and static pending captures under
  `artifacts/ui-review/speaking-report-polish-2026-10-03/rendered/`. No build run.
