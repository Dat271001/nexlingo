# Speaking Conversation UX

Approved scope: explicit user attachment e63e43aa, October 1. Work on
`feat/speaking-conversation-ux`; preserve existing dirty work; no commits/push.
No applicable installed Superpowers or UI specialist skill is available.

## Journey And Contracts

Speaking entry -> backend active-session check + scenario catalog -> resume by
report or explicit new Start -> voice conversation -> leave to picker, or
explicit End -> existing result. Refresh active sessions after leaving.

| Surface/state | Behavior |
| --- | --- |
| Picker loading/error | Keep scenarios usable with visible checking/retry feedback; never start until active status is known. |
| No ongoing session | No empty resume-card slot. Scenario tap starts through the existing Cubit. |
| Ongoing session | One Continue card, first ONGOING in backend order. Log duplicate ongoing count in debug. |
| Evaluating/failed evaluation | Separate result action, never a normal Continue card. |
| Local journal mismatch | Backend controls cards. Preserve uncertain start/input/end metadata as explicit recovery, never create a new logical action while unresolved. |
| Different scenario | Immediate shared bottom sheet with current context, Continue, End and start new, Cancel. No mutation on Cancel. |
| Switching | Lock/dismiss guard; inspect current report, use existing End, confirm no ONGOING remains through active API, then create one new UUID and Start. Failure stays local; do not end other duplicate sessions silently. |
| Conversation | Lazy, stable turn-ID list, left AI/right student avatars and bounded bubbles; compact task sheet; centered voice-only composer. |
| Recording | Actual recorder amplitudes, isolated lightweight bar animation, fixed centered control and no hints. |
| Submitted voice | Immediate local student bubble, backend transcript replaces pending text, accepted turn ID merges it into server history. |
| AI pending | Isolated animated dots; finalized text appears independently of audio. |
| Translation | Explicit per-turn action, English retained, cached by session/turn/text, local loading/error/retry/collapse. |
| Leave | Immediate picker transition with detached cleanup; never calls End. |

Use existing theme/tokens/shared sheets/buttons, EN/VI localization, >=48dp
actions, natural message heights and reduced-motion support. Test narrow/large
text/dark layouts. Scenario catalog has no recommendation flag; do not invent
recommendations. Active DTO has no verified last-activity metadata beyond turns;
only display available data. Reuse signed-in user identity/avatar once at entry.

## Technical Decisions

Keep repository, transport, parser, journal ownership and scoped cancellation.
Use existing uuid dependency for new logical start/input keys; preserve keys on
retries. Do not expose text composer, but retain internal text API and recovery.
Use backend STT fallback; simultaneous local recognition is not introduced.
Current backend has End/evaluation but no Abandon endpoint. Switching may trigger
evaluation; a future owner-only idempotent Abandon endpoint would avoid that cost.

Translation adapter: user approved ML Kit and raising the iOS minimum from 13
to 15.5. Download models only after an explicit translation tap; translate on
device. Keep downloads and translator cleanup outside the navigation critical
path. No simultaneous local STT is claimed or required: show a recognition
placeholder immediately, then use the authoritative backend transcript.

## Implementation And Verification Plan

1. Active source of truth, safe start/switch/recovery, UUIDs and regression tests.
2. Picker/conflict sheet, participant identity, chat bubbles/task sheet, voice
   composer/waveform, optimistic transcript and dots; retain SSE semantics.
3. On-demand translation service and per-message state, focused tests.
4. Format, analyzer, focused Speaking tests, diff check and rendered captures.
5. Android profile launched on RMX1973. User subsequently requested no further
   device tests and will perform device QA personally.

## Verification

- Focused Speaking tests: 110 passed (DTOs, repository, journal, SSE, lifecycle,
  active-session rules, conflict actions, duplicate prevention, voice controls,
  translation state and mocked ML Kit platform calls).
- Final cancellation/idempotency guard check: all 11 active-session tests passed,
  including two added cases for a cancelled active check and a pending End owned
  by another legacy session. Formatter and git diff --check passed.
- Rendered widget checks: 15 passed in light mode and 15 in dark mode. Widths
  320, 360, 390, 430 and 1024; text scale 1.6 at 320. Inspected captures of
  conversation, recording, streaming and conflict sheet. Corrected the Material
  ancestor for feedback expansion and the sheet Cancel label.
- Android development profile built and launched successfully with ML Kit on
  RMX1973 (Android 11). Startup reported 76 skipped frames; this is not a
  Speaking-specific measurement. VM timeline was readable, but DevTools UI was
  unavailable and the connection subsequently ended. No validated Speaking
  UI/raster percentile or sustained-jank claim is made.
- No more device testing per the user's latest instruction. Native EN/VI model
  download/translation, microphone permissions and live network recovery remain
  manual device checks. iOS requires macOS/Xcode verification at target 15.5.
- No backend changes, commits, pushes or merges. Existing unrelated dirty work
  was preserved.

## Manual QA Handoff

1. Open Speaking with an existing ONGOING session; resume without a new Start.
2. Tap a different scenario: Cancel makes no mutation; Continue opens the old
   conversation; End and start new waits for successful resolution. Check an
   End network error and retry. End still invokes evaluation (no Abandon API).
3. Record, stop, observe recognition placeholder then backend transcript. Check
   no duplicate bubble and final AI text before audio. Back alone or Leave must
   not call End; only the explicit End action in the Back sheet may do so.
4. Translate a message online for initial model download, collapse/reopen it,
   then verify subsequent translations offline once models are downloaded.
5. Verify Bluetooth/audio interruptions, denied permissions, large text,
   background/foreground, and flaky-network upload retry with the same key.

Backend recommendation: enforce at most one ONGOING session per student and
provide an owner-only idempotent Abandon operation if switching should avoid
evaluation cost. Mobile does not silently resolve multiple legacy sessions.

## Files In This Task

### Unified Back Actions (User Requested)

Remove the conversation overflow menu. Both app-bar and system Back open the
existing shared sheet with Keep practicing, Leave, and End conversation.
Keep/dismiss only closes the sheet. Leave returns immediately to the picker
without End. End is explicitly confirmed by its sheet action (no second modal)
with localized copy explaining the irreversible end and unsent recording loss.
Retain the existing Cubit eligibility and disable End while recording/preparing/
stopping or otherwise ineligible. The picker still goes back to its caller.

Plan: relocate the End control, retain session/lifecycle code, update EN/VI
copy and focused navigation tests; format/analyze and inspect sheet captures.
Do not run device tests/builds or change APIs and session persistence.

Verification: 17 focused Speaking page tests passed, including app-bar/system
Back, Keep/Leave without End, disabled End during ineligible states, and repeated
End taps issuing a single request. Scoped analyzer and diff check passed.
Inspected the 320/1.6 Back sheet capture: all three actions are readable and
reachable. No device tests or builds were run.

### Messenger Follow-up (User Requested)

The user approved the visual direction directly: translation actions outside
the bubbles, playback at the beginning of AI messages only, automatic AI audio,
and hints toggled as a new conversation message. Keep the app's light/dark theme,
existing avatars, corrections, translation cache, audio ownership and backend.
No new speech generation or persisted chat turns are introduced.

| State | Conversation behavior |
| --- | --- |
| AI text/audio ready | Leading replay/stop icon; existing once-per-turn autoplay. |
| Learner message | Right-aligned bubble, external translation, no audio action. |
| Translation | External action; translated content/loading/error stays in bubble. |
| Hint tap | Show a local UI hint on the learner's right side, scroll into view; tap again hides it. No submitted turn is created. |
| Hint pending/empty/error | Dots, localized empty text, or existing retry inside message. |
| Recording/new turn/exit | Hide hint message; preserve recorder and session semantics. |

User clarification: hints are suggested learner replies, not AI messages. Use
the learner avatar and bubble colors with the existing Hint label. Starting
recording clears the hint button's active state; cancelling recording does not
restore it. Keep hints outside session turns and never submit their text/audio.
Clarification verification: both focused Messenger tests passed in light and
dark mode (390 and 320/1.6), including unchanged session turns, no text/upload
submission, learner-side shell and inactive hint button after recording cancel.
Reviewed the updated learner-hint captures; scoped analyzer and diff check pass.

Plan: adapt bubble/action slots, separate translation controls from content,
lift hint visibility to the page, retain existing audio lifecycle, then format,
analyze and run focused widget/audio tests with light/dark captures. No device
tests, profile run, builds or commits for this follow-up.

Follow-up verification:

- Formatted the five changed Dart files. `fvm flutter analyze`: no issues.
- 26 focused page/audio/translation tests passed; 17 page tests passed again
  with dark-mode captures. New assertions cover leading AI-only audio, delayed
  audio autoplay exactly once, external translation geometry, hints inside the
  timeline, stable composer height and hide-during-load without duplicate calls.
- Inspected light/dark captures at 390 and 320 with 1.6 text scale. Existing
  responsive coverage also passed at 360, 430 and 1024.
- `git diff --check` passed (only existing LF/CRLF normalization warnings).
- Captures are local review artifacts under `speaking-2026-09-13/` in folders
  `2026-10-01-messenger` and `2026-10-01-messenger-dark`.
- No device testing or build. Real audio routing and ML Kit remain manual QA.

Existing files (unrelated edits in shared files were retained):

- `lib/features/speaking/domain/entities/speaking_models.dart`
- `lib/features/speaking/presentation/bloc/speaking_session_cubit.dart`
- `lib/features/speaking/presentation/pages/speaking_page.dart`
- `lib/features/speaking/presentation/speaking_entry.dart`
- `lib/design_system/foundations/app_metrics.dart`
- `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`
- `lib/l10n/generated/app_localizations.dart`,
  `app_localizations_en.dart`, `app_localizations_vi.dart`
- `pubspec.yaml`, `pubspec.lock`, `ios/Runner.xcodeproj/project.pbxproj`
- `test/features/speaking/speaking_fakes.dart`
- `test/features/speaking/presentation/speaking_page_test.dart`
- `test/features/speaking/presentation/speaking_secondary_cubit_test.dart`

New files:

- `ios/Podfile`
- `lib/features/speaking/domain/repositories/translation_service.dart`
- `lib/features/speaking/data/services/mlkit_translation_service.dart`
- `lib/features/speaking/presentation/bloc/speaking_translation_cubit.dart`
- `lib/features/speaking/presentation/widgets/speaking_chat_primitives.dart`
- `lib/features/speaking/presentation/widgets/speaking_message.dart`
- `lib/features/speaking/presentation/widgets/speaking_session_cards.dart`
- `lib/features/speaking/presentation/widgets/speaking_voice_composer.dart`
- `test/features/speaking/data/mlkit_translation_service_test.dart`
- `test/features/speaking/presentation/speaking_active_session_test.dart`
- `test/features/speaking/presentation/speaking_translation_cubit_test.dart`
- This specification and verification record.
