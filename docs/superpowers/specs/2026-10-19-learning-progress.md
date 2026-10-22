# Learning Progress: Evidence And Change

Approved scope: the user's request to implement the reviewed Progress proposal,
backed by backend_new.json, the three production-like responses, and
mobile_integration_guide.md (2026-10-15). Home answers what to study today;
Roadmap what comes next; Practice what to practise; Progress what has changed.

## Screen Contract

Entry: existing Progress shell tab. Keep its branch and detail routes. The
approved follow-up splits the screen into overview -> category -> evidence/report.
The fixed-header overview shows CEFR/mastery and three compact previews: study
rhythm (streak and seven server dates), three skills, and next milestone. A generated
pale-blue bitmap backs the ability card; its miniature trend uses actual history
on a fixed 0..100 scale, not an invented rising illustration. No interactive chart,
six-tile grid, full changes or achievement list on the overview. Activity owns 7/30/90-day charts;
Skills owns six tiles, changes/focus and existing skill reports;
Milestones owns upcoming/achieved lists. Detail pages use the shared AppBar and
native Back, with direct-link fallback. Skill tiles retain evidence sheets.
Primary interaction: inspect history/skills. Secondary: existing vocabulary,
IPA and speaking reports or existing practice destinations. No new learning
rules, computed CEFR, local mastery, AI summaries or timeline aggregation.

Read profile through the existing adaptive repository; summary/history and
milestones through a feature-local typed repository on authenticated Dio.
The approved loading refinement reuses the account-scoped SwrCache for in-memory
Progress snapshots (existing metrics usable lifetime), without adding disk/offline
storage or another cache service. Display snapshots immediately, then always
revalidate on entry/return/resume or pull. Shared cache single-flights concurrent
reads and rejects replies from an old account generation. Single-flight
requests per section/range; a late response must not replace a newer range.
The October 20 reference-led preview refinement loads summary, profile and 7d
history on the overview. Details reuse account-bound snapshots of these reads;
milestones are still lazy. Explicit refresh revalidates applicable endpoints.
The rhythm preview omits the studied-days sentence; never treat activityCount
as sessions. Day labels use server dates, not a fixed Mon-Sun
order. Missing Speaking stays unassessed. Skill deltas retain their server baseline
date and point units. Milestone preview uses current/target/server percentage,
never treats a mastery threshold as word count or activityCount as finished lessons.
Refresh on visible return/resume and pull; no polling. No additional study-time,
gamification or Today Plan requests from this page.

## States And Semantics

- First load: layout-matched ability, rhythm, skills, milestone and chart
  skeletons fill the content area; stable header; independent success/failure.
- Refresh: keep last data, no indeterminate loading bar or replacement skeleton;
  shared transient error banner plus section retry action on failure.
- Skills detail: centered illustrated ability summary; right-aligned comparison
  dates; tinted change rows, focus actions and framed report destinations.
- Activity detail: shared date filters; selectable chart with numeric Y-axis,
  server-date endpoints and exact selected values; no report links below it.
- Missing skill: no data, not zero. Six fixed display slots, unknown enums safe.
- Placement: label source; no invented practice progress. Scores are /100,
  confidence is 0..1; low evidence is not a diagnosis.
- History: server order/dates/timezone; null values are gaps, never zero mastery.
  Plot minutes or overall mastery; select a day for actual numeric details.
- Changes: server delta in points, server comparison date; no week-average claim.
- Focus: preserve server order and open only known existing skill routes.
- Milestones: server percentage; achieved items remain achieved. Unknown types
  have generic copy, never parse notification text or infer completion.
- 409/5017: placement required recovery through existing account setup route.
- Logout/disposal: discard late responses; no cross-account cached progress.
- Small widths/large text: stacked tiles, wrapped labels, accessible controls,
  no fixed text height. Light/dark colors use existing semantic tokens.

No suitable installed Superpowers/UI specialist skill is available; repo UX,
design tokens and the user's approved proposal guide this implementation.
Unknown overallMastery formula does not block display; do not explain its cause.
Nonessential unfamiliar milestone payloads receive generic localized labels.

## Verification

### October 20 Milestone Layout Refinement

User-approved reference: summary, upcoming targets and one compact achieved
group. Count unique returned milestones only, not a lifetime award catalog;
no invented stage names or badge-unlock rules. Detail entries override duplicate
summary targets; achieved takes precedence. Per-target bars retain server
percentages, missing values stay absent. Unknown milestone types remain generic.
The persistent SafeArea footer opens the existing Today Plan route; targeted
Learn Now actions use verified skill practice routes. Loading mirrors the
new list, cached refresh retains content, and existing banner/pull retry applies.
Empty and loading views retain the footer. Large text wraps; dark mode uses
semantic colors. No API/cache/business-rule changes.

Implementation: replace milestone presentation, pin footer, localize new labels,
update skeleton and focused widget tests. Per explicit user instruction, do not
run build, analyzer or tests for this refinement; format and generate l10n only.
Rendered UI has not been verified for this refinement.

### Skill Detail Polish

Keep the Changes/Focus title and baseline on one row; use uniform light surfaces,
green/red change values and icons, subtle status borders, and a separated focus
action group. Skill sheets use a bounded scrollable body, structured score/CEFR
and evidence, explicit Close, and a persistent report action where supported.
Missing assessment stays missing; source, low-evidence guidance and routes stay
unchanged. Use the existing AI Speaking title for its report entry. Vocabulary
progress labels are explicit, and Learn Now has a compact visual surface while
retaining its padded touch target. Update focused widget regressions and l10n;
the requested no-build/test/analyzer constraint remains in effect.

### Study Rhythm Reference Refinement

The approved layout keeps 7/30/90-day selection and Minutes/Mastery controls,
followed by a chart card and a selected-day detail card. Omit weekly total,
streak and average tiles. Peak is the maximum non-null returned value within
the selected range; no fabricated goal, prior-week change or study duration.
Preserve server dates, null gaps, mastery scale and clamped selection. Show
actual activities, not a claim that all activities were completed lessons.
Day arrows are disabled at boundaries; chart selection remains accessible.
The Study Today action opens the existing Today Plan route; encouragement
is generic, with no invented streak-saving rules. Loading mirrors these cards,
cached refresh and existing error behavior stay unchanged. Add small-screen,
large-text, selection and navigation regressions; do not run builds/tests/analyzer
under the user's standing instruction. No rendered verification is claimed.

Parser/repository contract tests; Cubit single-flight, range race, retained
failure and disposal tests; page missing/zero/placement/failure tests; small,
large-text and dark rendered captures; existing shell/detail navigation tests.
Run formatter, generation, analyzer and focused tests. No commit or push.
