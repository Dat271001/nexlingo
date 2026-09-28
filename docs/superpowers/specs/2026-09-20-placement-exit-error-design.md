# Placement Exit, Error And Logout Delta

Approved scope: the September 20 user brief. Existing card polish is preserved.
No backend changes, new recovery contract, question limit or scoring rules.

| Surface/state | Action and destination | Authority/safety |
| --- | --- | --- |
| Login/bootstrap resolving | Wait for status; completed placement goes Home | Fresh backend status, never cached completion |
| Incomplete placement | Existing verified intro/unsupported handling | No invented resume for ambiguous status |
| Active question | Close/system Back share confirmation; cancel keeps answer | Disable exit during submit/recorder transition |
| Confirmed exit | Local intro; stop playback and cancel/delete owned recording | No Skip/Complete POST; no automatic restart; Skip no longer offered after a started test |
| Submit failure | One localized dialog over same question/audio | Continue only dismisses; explicit submit retries |
| Result | Existing authoritative result and setup continuation | Next login/bootstrap goes directly Home |
| Intro/Profile/Settings/legacy logout | One shared confirmation then existing session event | Existing auth/cache cleanup remains sole owner |

Question count comes from response questionIndex/totalQuestions; completion comes
from the existing backend completion/result mapping, not a client-side limit.
In-flow setup revalidation remains distinct from post-login destination resolution.

Verification: focused resolver/session/router/login/onboarding/placement/logout
tests, formatter, analyzer and diff check. No full suite, build or device work.
Manual review covers dialogs, system Back, small/large-text layout and real errors.

## September 21 Screenshot Corrections

User requested aligned logout actions and MaterialBanner feedback for the intro
error visible in their screenshots. Override only dialog button minimum widths
so normal labels share a row; centered overflow supports large text. Keep the
global page-button theme unchanged. Start/Skip failures use a dismissible native
MaterialBanner above the intro card, with localized safe text. It is owned by
the placement view and disappears on the next explicit request or disposal,
without creating a global banner queue. Submit failures retain their dialog.
Verify EN/VI phone and large-text renders plus focused regressions/analyzer;
no full suite, APK, backend mutation or device automation.

## September 21 Follow-Up Visual Delta

The user's four annotated screenshots approve this presentation-only delta:

| Surface | Presentation | Preserved behavior |
| --- | --- | --- |
| Shared logout confirmation | Two equal-width actions across the content width; labels wrap at large text | Cancel dismisses; confirm delegates once to SessionBloc |
| Active Placement pronunciation | Unframed centered word/IPA, compact recording status, circular microphone/stop/retake controls; retake has tooltip only | Existing recorder events, duration, discard, upload gate and retained error recording |
| Placement result | Continue label and forward icon; smaller title | Backend result and setup-status refresh callback |
| Placement/Goal Survey/setup headers | Existing titleLarge token with normal bold weight; question prompt uses titleMedium | Text scaling and scrolling remain enabled; no score or question-count changes |

Idle/recording/ready/transition/submission/failure, EN/VI, narrow phones and
large text are covered. Icon controls retain at least 48dp touch targets and
localized tooltips. No audio preview, waveform, new request or recording behavior
is added. Scope is the setup flow shown, not Speaking/IPA redesign or legacy
placement migration. Verify focused tests/analyzer and inspect rendered states.

## September 22 User-Approved Resume Delta

Explicit user instruction supersedes the earlier ambiguous PLACEMENT_TEST block:
when incomplete placement status returns nextStep PLACEMENT_TEST, call the
existing start API to continue. Map this status to placementResume. The placement
view dispatches Start once from initState, never build; initial GOAL_SURVEY entry
still requires explicit Start. No new endpoint, local question journal or score.

| State | Behavior |
| --- | --- |
| Auth restoration / fresh status | Resolve resume only for consistent incomplete PLACEMENT_TEST; retain auth guards |
| Resume mount | Existing loading presentation, one start request, no Skip |
| Start response | Render returned session/question identity, questionIndex and totalQuestions unchanged; existing completed-result path remains |
| Error | Existing localized banner and explicit Resume retry; no automatic request loop |
| Rebuild / confirmed exit | No repeated start; existing exit confirmation/audio cleanup returns to intro |
| New process | Fresh status and new resume owner call start; backend response supplies current progress, not local drafts |

This implements the user-authorized client policy, not independently verified
backend idempotency or a physical kill/restart certification. Unsubmitted answer
drafts/audio are not restored. Unknown/inconsistent status handling is unchanged.
Verify resolver/session/router/placement tests and analyzer; no live placement
POST, APK, full suite, commit, push or branch switch.

## September 22 Completed Start Without Identity

User supplied a successful start response with COMPLETED, an embedded result,
and null sessionId/questionId/submittedQuestionId. Accept this terminal shape
without inventing IDs. Keep active-question IDs required and positive in both
current and compatibility repository mappings. A terminal response without an
embedded result still needs its real session for the existing Complete path.

Preserve the established dedicated GET result authority and its explicit retry;
completed result responses must not issue another Start, answer or Complete POST.
The existing result page and Continue/status refresh remain unchanged. Nullable
identity is restricted to terminal state; mutations are guarded at the BLoC.
Verify raw JSON parsing/mapping, rejection of invalid active IDs, result/retry
transitions, existing placement/onboarding tests, analyzer and diff. No live POST.

## September 26 Shared Intro Notification

The user's explicit screenshot correction supersedes the September 21 inline
MaterialBanner choice. Start/resume and Skip failures on the placement intro
use AppNotification.showError through the existing app overlay host. Keep the
localized safe message; never display raw server text. Do not insert an error
widget or shift the intro layout. Dismissal does not retry; an explicit retry
clears this view's notification, and another failure may show it again. Rebuilds
must not repeat feedback or requests. Release only this view's notification on
disposal, without dismissing a newer notification from another owner.

Question submit dialogs, loading gates, first-time explicit Start, once-per-mount
resume, completion and logout remain unchanged. No repository/API/state changes.
Verify focused placement/notification tests, EN/VI narrow/large-text rendered
feedback, formatter, analyzer and diff check. No full suite, APK or live API call.
