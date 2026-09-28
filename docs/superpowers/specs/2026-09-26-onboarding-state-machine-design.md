# Official Onboarding State Machine

Approved scope: user's COMPLETE MOBILE ONBOARDING STATE MACHINE brief, Sep 26.
Supersedes previous boolean/deferred onboarding policy and bounded-stop polling.
No suitable specialist/Superpowers skill is installed; use repository UX rules.

## Contract And Journey

SessionBloc remains the router-facing owner. AccountSetupResolver maps status.
Parse exact trimmed enum names, never substring aliases. onboardingCompleted or
COMPLETED grants Home; otherwise only the official nextStep chooses the surface.
Booleans support saved-result copy only. No local acknowledgement grants Home.

| Backend state | Surface and action | Recovery / exit |
| --- | --- | --- |
| GOAL_SURVEY | Existing survey -> submit -> GET status | Retain choices; safe setup hub |
| PLACEMENT_TEST | Active positive session ID -> existing start-based resume; absent -> intro | Existing exit/recording guards |
| ROADMAP_GENERATING | Stable waiting; one conservative status loop | Long copy at 30s, keep polling; manual GET; hub |
| ROADMAP_FAILED | Neutral failure, explicit retry POST -> GET status | No automatic POST; inline failure; hub |
| SETTINGS | GET roadmap summary + existing XP choices, optional supported reminder | Local loading/error/retry; retain form; hub |
| COMPLETE | Explicit final CTA -> POST complete -> GET status | Single flight; failures stay recoverable; hub |
| COMPLETED | Home | No replay/confirmation screen |
| Unknown/null | Friendly sync -> one GET then manual | No guessed route; hub/logout |

Existing read-only setup hub is retained. Goal/settings form subtrees are parked,
not discarded, when Back opens it. No completed form is reopened from a transient
state. Auth restoration remains splash; authenticated status fetch has safe Back.
Status errors preserve valid visible content with a quiet notice. An accepted
mutation followed by failed status GET retries only the GET, not the POST.

## Verified API

Public OpenAPI GET /v3/api-docs inspected Sep 26, current configured Azure host:
- POST /api/v1/onboarding/roadmap/retry: no request body, ApiResponseRoadmapGenerationStatusResponse.
- GET /api/v1/onboarding/roadmap: RoadmapResponse with cefrLevel, totalWeeks,
  milestones (weekNumber/title/description/modules). UI uses summary fields only.
- POST /api/v1/onboarding/settings: dailyGoalXp (10/20/30/50), optional
  reminderTime HH:mm:ss. No invented preference fields.
- POST /api/v1/onboarding/complete: ApiResponseVoid; follow with status GET.
- Status includes optional activePlacementSessionId (int64).
No material API unknown remains for this scope. No live authenticated calls.

## Implementation / Verification

Reuse the current blue tokens, notices, primary buttons, dialog, AppBar and
scrollable constrained content. No heavy effects/new dependency/global UI edits.
Feature-local roadmap load/save state is not another onboarding routing owner.
Lifecycle: background cancels timer, resume queues one fresh GET behind existing
read; dispose cancels; repeated rebuilds do not reset schedule. Polling remains
conservative beyond long-wait threshold. Focused mapping/data/session/router/
placement/goal/settings tests, a few rendered views, analyzer/formatter/diff.
No full suite, APK, profile, device, commit/push/merge or backend edits.
