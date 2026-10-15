# Speaking integration and continuity verification

Branch: `feature/speaking-smooth-ux`

Base: latest fetched main-dev at
`61e06f4c91f551666ae482587d89cf31d1802a5f`.

Contract: user-confirmed `D:/api-docs (3).json`, supplemented by the supplied
runtime examples with session-only terminal SSE events.

## Changes

- `speaking_event.dart`, `speaking_sse_parser.dart`: optional terminal metadata;
  present identifiers remain validated. Full snapshots still replace by turn ID.
- `speaking_dtos.dart` and generated DTO: keep the server's Start hint count;
  absent counts remain null. Hints responses only specify phrases, so no invented
  local usage count is added.
- `speaking_session_cubit.dart`: one bounded budget for report-read failures and
  reconnects; keep pending student identity through acknowledgement/empty STT
  snapshots. Read late TTS readiness without re-subscribing to a completed target.
  No new automatic mutation retries. Existing Start/Input keys, zero-student End,
  evaluation and report rules remain intact.
- `speaking_audio_cubit.dart`, `speaking_recorder_cubit.dart` and the shared
  pronunciation audio repository/interface: optional early native preparation;
  silent WAV is loaded but never played; pause during recording/manual stop keeps
  the decoder available. Current authenticated playback file can be replayed
  without another download; exit/background/turn switch releases it. No durable
  audio cache and no new package/provider.
- ML Kit service/interface and translation Cubit: prepare cached model resources,
  reuse translator/cache, clear session-local translations, discard late results
  after session clear or disposal. Downloads still require a translation request.
- Speaking page/message/composer: text before audio, fixed audio action space,
  keyed student list element, dots only without text, no technical chat retry
  controls, one transient native MaterialBanner and one distinct local system
  notice for terminal interruptions. Manual scrolling wins over automatic follow.
  The latest-message arrow floats inside the timeline instead of consuming a row
  on short/large-text screens. Recording indicators respect reduced motion.
- English/Vietnamese ARBs and generated localization: system/connection messages.
- Focused parser, DTO, lifecycle, recovery, audio, ML Kit, translation and widget
  tests, plus shared-player preparation/replay/cancellation coverage.

## Verification status

- `fvm flutter analyze`: passed, no issues (57.8 seconds).
- Focused implementation loop: old expectations about hidden pending bubbles and
  manual retry were replaced with explicit identity, no-replay and system-notice
  assertions. No skipped tests or weakened layout assertions.
- `fvm flutter test --reporter expanded`: **1,886 passed, 0 failed**, 6m12s.
  Log: `build/speaking-smooth-full-test.log`.
- `fvm flutter test --no-pub test/features/speaking
  test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart
  --dart-define=SPEAKING_CAPTURE=true
  --dart-define=SPEAKING_CAPTURE_FOLDER=smooth-2026-10-09 --reporter expanded`:
  **230 passed, 0 failed**, 55s. Log: `build/speaking-smooth-verified.log`.
- `fvm dart format` on changed Dart files and `git diff --check`: passed.
- Generated DTO/localizations refreshed with build_runner and gen-l10n. Other
  generated files have no content changes; generation-only line-ending churn
  was normalized to the existing Windows checkout.

## Render review

Inspected captures from the Speaking widget tests: 390px standard text messenger,
320px/1.6 messenger and system interruption, and the audio-failure banner. Text,
avatars, translation, mic and normal exit are accessible without layout overflow;
long conversation content remains scrollable. The banner capture uses the test
runner's Ahem fallback, so its native typography is not visually verified by that
image. Its localized text, single-banner behavior and recovery dismissal are
widget-tested. Tests also cover 360px, 430px and 1024px.
Captures live in the ignored local directory
`artifacts/ui-review/speaking-2026-09-13/smooth-2026-10-09/`.

## Limits and release safety

No real backend/provider calls or emulator/release builds were performed. Audible
latency, first-frame timing and native model startup were not measured on-device;
fake-test timings are not performance measurements. Tests verify reduced work:
one native preparation, one download for unchanged active-turn replay, and no
extra Start/Input/job POST after read failures.

Server TTS remains asynchronous. Silent WAV warmup cannot eliminate MP3 loading,
server generation or OS audio-focus delay. ML Kit has no separate native warm-load
API here; checking installed models and preparing the Dart translator does not
guarantee zero first-translation latency. Missing models download on user demand.
No local TTS provider was introduced. Worker retry endpoints are not automatically
called because the contract does not establish safe quota-free retry policy.

CI/CD workflows, signing, Firebase, production environment, dependencies, Flutter,
Gradle/JDK and application IDs are unchanged. Nothing committed, pushed or merged.

## Compact chat follow-up (2026-10-10)

Scope: message widgets/primitives, voice composer, leave sheet, localized copy,
the session state's transcript presentation gate, and page/session tests.

- Audio is an inline leading control, reserving its space before TTS arrives.
  Bubbles cap at 72% of the timeline's inner width; later lines use full width.
- Leave sheet has only adjacent Leave/End actions; dismissal stays in chat.
  End's enabled state and the zero-student policy are preserved.
- Hints are explicitly on demand, per user confirmation. Cached phrases open
  immediately in a primary-outline bubble; first-load progress stays in the
  existing hint button. No automatic hint usage, heading/icon or loading bubble.
- AI typing waits for student transcript text. Local audio and restored pending
  STT snapshots are covered without duplicating student messages.
- Delayed and cached translations reveal themselves after layout. User scroll
  protection remains tested, including real drag gestures on variable-height
  history rather than a large unmeasured programmatic jump.
- Active microphone is 96x56 with duration and accessible Stop semantics;
  the separate recording instruction is removed.

Focused tests: page, session_cubit, translation_cubit, audio_recorder, recovery,
and lifecycle under `test/features/speaking/presentation/`.
- Capture mode: 100 passed; `build/speaking-compact-focused.log`.
- Default CI-style mode, final test revision: 100 passed, 22s;
  `build/speaking-compact-ci-mode.log`.
- Focused `flutter analyze --no-pub` on Speaking presentation, generated
  localization and the two changed test files: no issues, 6.3s. Format check
  on the 10 affected Dart files and `git diff --check` passed.
- Inspected updated 390px messenger/recording and 320px/1.6 messenger/hints/exit
  renders in `artifacts/ui-review/speaking-2026-09-13/compact-2026-10-10/`.
  Fixed a theme foreground/background clash found during that review.

No full-suite rerun, build, device/backend latency measurement, commit or push
for this follow-up. Server STT under one second is not promised; these changes
improve ordering, continuity and interaction feedback, not backend recognition.

## Playback/viewport continuity follow-up (2026-10-10)

Scope: Speaking message/session-card widgets, page, audio/session cubits,
localized conflict/resume copy and four related test files.

- Translation reveal includes 24px lower clearance and a final layout recheck
  after scrolling. Cached and delayed translations are covered with animations
  both enabled and disabled; translation text stays clear of the composer.
- Leading audio control has no border/background; active playback uses a speaker
  glyph, retains Stop semantics and the existing accessible touch target.
- Ongoing-session card uses a compact row and tonal Continue action. Conflict
  sheet has only Cancel and End/start; resume still works through the card.
- Zero-student End retains its system notice until success, then returns to
  selection without report reads. Spoken terminal failures switch directly to
  report loading while preflight/End runs, without flashing the conversation.
- Authenticated audio download overlaps native preparation/stop. Loading taps
  deduplicate; cancellation releases late resources. Replay during full stop
  refetches instead of reusing media scheduled for deletion. Durable autoplay
  claims still precede playback; no persistent audio cache or URL bypass.
- Ready audio no longer waits for a separate completed/done event. Audio events
  arriving before their turn snapshot are retained without inventing turns.
- Accepted input still waits for its durable journal write, but opens SSE without
  waiting for best-effort recording cleanup. A deferred-cleanup regression proves
  the transcript can arrive while deletion is still pending.

Verification:
- 87 passed in `speaking_page_test.dart`, `speaking_audio_recorder_test.dart`,
  `speaking_session_cubit_test.dart` and `speaking_lifecycle_test.dart` under
  `test/features/speaking/presentation/`; `build/speaking-continuity-tests.log`.
- 32 page tests passed with `SPEAKING_CAPTURE=true` and
  `SPEAKING_CAPTURE_FOLDER=continuity-2026-10-10`;
  `build/speaking-continuity-render.log`.
- Focused `flutter analyze --no-pub` over Speaking presentation, generated
  localization and those four test files: no issues (8.1s).
- Format check of the 12 affected Dart files: no changes; diff check passed.
- Inspected 390px messenger and compact session card, 320px/1.6 messenger and
  conflict sheet in the ignored local directory
  `artifacts/ui-review/speaking-2026-09-13/continuity-2026-10-10/`.
  Translated text clears the composer; large text wraps without layout overflow.

Only related tests were rerun. No build, full-suite rerun, backend/device latency
measurement, commit or push. These changes remove client-side waiting; they do
not establish a sub-second STT/TTS guarantee or claim that remote CI has run.
