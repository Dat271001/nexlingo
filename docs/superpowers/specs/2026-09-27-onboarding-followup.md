# Onboarding Follow-Up

Approved direction: user's follow-up fixes, September 27. Current branch and
unrelated dirty work remain untouched. No installed applicable specialist skill;
use repository UX rules and existing Premium Blue components.

## Contracts And Plan

- Audio belongs to one placement question. Stop on question change/result/exit,
  and invalidate late load completions. A compact labelled play/stop control
  remains actionable while playback's Future is pending. Preserve recorder and
  submission/UUID logic; do not change the shared player repository.
- Remove result mascot. Real CEFR and available skill scores become responsive
  metric cards; do not invent percentages or normalize undocumented scores.
- Public /v3/api-docs verified today: RoadmapResponse contains cefrLevel,
  totalWeeks, milestones[]. Each milestone has weekNumber/title/description and
  modules[] with type/title/topicId/itemCount/cefrLevel. Map those optional fields
  through the existing DTO/repository. Show actual milestones/modules only.
- Remove roadmap title icon; keep a flat title band and compact summary, followed
  by natural-height milestone rows with expandable module details. No fake data.
- Ready uses compact completion identity and real saved summary cards.
- Back in goals steps backwards through questions/welcome. Back from daily goal
  returns to preview. Back from roadmap returns to read-only placement result,
  never to submitted questions. Back from Ready reviews saved daily goal and
  roadmap. User explicitly confirmed that saved steps are read-only; do not
  resubmit preferences or reopen completed questions.
  Forward from review returns to the authoritative destination without mutations.
  Unknown backend state retains its recovery UI; normal Back no longer opens it.
- Preserve live forms under review, pause hidden roadmap polling, and keep
  centralized resolver/SessionBloc authoritative. No backend rollback/restart.

## Applicable States

Audio loading/playing/stop/error/late completion; result loading/failure/retry for
read-only Back review; roadmap missing optional fields/empty/modules/error/retry;
saved preferences read-only; pending writes block duplicate actions and Back.
EN/VI, dark/light, 320/large text, keyboard and reduced motion remain supported.

## Verification

Focused player lifecycle, DTO/mapping, result/settings/ready and Back journey
tests; formatter, analyze, diff check and representative widget captures.
No full suite, APK, profile, device, backend edits or commit/push/merge.

Completed: 278 scoped Placement/Onboarding/Goal Survey/Account Setup tests,
2 roadmap router journey tests, formatter, analyzer (no issues), diff check.
Rendered widget captures reviewed for compact playing audio, result summary and
scores, roadmap milestones, Ready, Vietnamese large text at 320 and dark mode.
Captures use local test fixtures, reduced motion and the existing Roboto capture
font helper; they are not physical-device audio or production-data validation.
