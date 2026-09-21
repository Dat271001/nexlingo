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
