# Nonblocking Mini-game Feedback

## Approved Scope

User approved replacing interrupting in-game reactions with compact feedback,
short correct/incorrect sounds and a remembered mute control. Apply to the live
server-owned WordRoundPage (all four question formats), not the unrouted legacy
local games or Placement Test. Existing backend grading/progression is unchanged.
No applicable installed Superpowers or UI specialist skill is available.

## Journey And Screen Contract

- Enter/resume a round: retain question loading and error recovery. No blocking
  greeting; the optional greeting uses the same reserved compact header area.
- Answer pending: no sound or guessed correctness. Server-confirmed answers
  trigger one short cue per round/question. Unknown correctness stays silent.
- Three correct answers: localized streak message beside progress for 1.1s;
  two wrong answers: gentle encouragement in the same area. No overlay, blur,
  focus interception, extra route, content shift or delayed Next action.
- Completed: preserve the existing result mascot, report and exits. Viewing
  past results never replays answer effects.
- Sound toggle: accessible icon button; device-local preference, enabled on
  first use. It controls effects only, never instructional listening audio.
- Pause/covered/exit/question change: cancel pending effects and stop playback.
  Instructional audio takes precedence. Resume never replays stale feedback.
- Audio/storage failures must not fail grading or navigation. Preference write
  failures revert the toggle and use the existing error banner.
- Compact/large text: flexible title, normal touch target; reserved feedback
  line grows with text scale. Reduced motion uses static feedback.

## Architecture And Verification

Feature domain interface for sound/preferences; data implementation uses the
existing just_audio and SharedPreferences dependencies with bundled original
short WAV cues. Route-owned presentation Cubit owns deduplication, timers and
lifecycle cancellation; no audio/storage access from widgets. No API changes.
Tests cover confirmed/duplicate/unknown results, pause, mute persistence, failure,
question transitions and nonblocking compact/large-text rendering. Run formatter,
generation, analyzer and affected tests; inspect rendered captures. Native audio
audition remains a device check, not something widget tests can certify.
