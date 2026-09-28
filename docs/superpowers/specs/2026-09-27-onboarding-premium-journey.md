# Premium New-User Journey

## Approved Scope

The user's September 27 detailed onboarding redesign brief approves this visual
direction and journey. Current branch and dirty work are preserved. No applicable
installed Superpowers/UI specialist skill exists; use repository UX/architecture,
current Premium Blue components and the following bounded implementation plan.

## Evidence And Boundaries

AccountSetupPage/SessionBloc/resolver retain backend destination ownership.
GOAL_SURVEY -> PLACEMENT_TEST -> ROADMAP_GENERATING/FAILED -> SETTINGS -> COMPLETE
-> COMPLETED/Home remains authoritative; no local presentation step grants Home.
The welcome and survey question pages are presentation within GOAL_SURVEY. Roadmap
review and daily target are presentation within SETTINGS, sharing its existing
single GET and save state. Restart/resume follows existing routing, not new storage.

Use only existing goal option codes, optional study minutes and XP 10/20/30/50.
Skip stays labelled Skip: beginner assignment is not verified. Existing roadmap
model exposes only CEFR and totalWeeks, so preview shows those values only, not
fabricated modules, milestones or percentages. No DTO/API/backend changes.

Placement correctness comes only from previousAnswerCorrect in accepted POST
responses. Local streaks are presentation counters, never scores/XP/CEFR. Missing
correctness has neutral feedback. Failed/repeated submissions do not add streaks.
Preserve attempt UUIDs, recording/audio ownership, resume, explicit retry and
accepted-mutation/status-only reconciliation. No deprecated next-question calls.

## Screen Contracts / State Matrix

| Surface | Purpose / primary action | State and exit behavior |
| --- | --- | --- |
| Welcome | Explain plan, Get started | No network; existing account exit |
| Goals | One existing choice group at a time, Continue/Save | Local validation, multi-select max 5, optional minutes, Back retains choices; failed save retains payload; accepted save only refreshes status |
| Placement intro | Explain assessment, Start or supported Skip | Start loading stays inline; existing shared error notification and logout |
| Questions | Read/listen/record and Submit | Fixed reachable footer with scrollable body; existing exit confirmation; failure keeps input/recording; explicit retry; keyboard and large text |
| Answer coach | Acknowledge server evaluation | One lifecycle-owned mascot; success, 3+ correct celebration, supportive wrong streak; no local grading or delay |
| Result | Real CEFR/available skills/strengths and Continue | Embedded result retained; celebration on arrival, no added blocking page |
| Roadmap waiting/failed | Understand generation or retry | Existing polling/retryAfter/lifecycle preserved; skeleton/no fabricated progress; safe Back/logout |
| Roadmap review | Inspect existing CEFR/weeks, Continue | Existing GET, local skeleton/empty/error/retry; no fake timeline data; may continue to supported settings if optional preview unavailable |
| Daily goal | Choose supported XP and optional reminder, Save | Retain selection on errors, single flight, accepted POST retries status only |
| Ready | Backend-confirmed summary, Start learning | Explicit existing completion POST/status; never jump to Home before authoritative completion |

All screens: EN/VI, light/dark, 320/360/390/430/600+, 1.6 text scale, SafeArea,
keyboard and readable natural-height content. Use semantic text/icons for status.
Stable bottom actions when constrained; embeddable natural-height fallback.

## Components And Motion

Reuse NexLingoLayeredContent, primary button, notice, skeleton, dialog and mascot.
Add only a shared setup viewport/progress/hero and selection option with proven
reuse across goals, answers and daily XP. No nested cards, shadows, blur or shader.
Question fade is bounded and respects reduced motion; a mascot stays outside
the transitioning body, avoiding overlapping Rive instances. Success is visible
while real status advances; no artificial navigation delay or additional tap.

## Plan

- [x] Inspect product, routes, state owners, repositories, UI, tests and tokens.
- [x] Shared primitives and localized copy.
- [x] Welcome/conversational goals and accepted-save feedback.
- [x] Placement intro/questions/coach/result, preserving submission contracts.
- [x] Roadmap generating/recovery/review, daily target and final ready screen.
- [x] Focused regression tests and bounded rendered widget captures.
- [x] Formatter, analyzer, diff check and honest manual QA handoff.

No full suite, APK, profile, physical device, backend, payment, speaking or
vocabulary work. No commit/push/merge.

## Verification

272 scoped onboarding/goal/placement/account-setup tests passed. The 63-test
Placement view file was rerun after playback URL ownership was tightened; passed.
One router journey passed through failed roadmap retry, preview, settings,
explicit completion and backend-confirmed Home, retaining parked form choices.
Analyzer: no issues. Formatter and diff check passed.

127 widget cases passed with capture enabled, producing 140 PNGs. Inspected
representative welcome, question, keyboard, result, roadmap, daily goal and ready
renders, including 320/large text and dark mode. Reduced-motion captures use the
real bundled PNG fallback; a separate actual-Rive test verifies one controller
survives selection/POST question changes and becomes inactive on disposal.
This is not physical-device, live audio, backend or performance certification.

Manual QA remains for native microphone/player/permissions, real offline/timeout
and lifecycle/kill-resume across question types, screen readers, one-shot mascot
feedback and roadmap generating/failed/ready responses. No roadmap module/week
timeline was invented: the current domain preview exposes CEFR and totalWeeks.
