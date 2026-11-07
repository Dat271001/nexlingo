# Speaking Release 1.0

Date: 2026-11-06. Branch: `chore/nexlingo-safe-app-size-optimization`.
No commit, push, merge, backend contract change or dependency addition.
Previous size optimization and Speaking changes remain in the working tree.

This report supersedes the earlier Speaking flow report's amplitude rejection
and banner-action policies. Release 1.0 has no amplitude-only rejection, and
Speaking errors can offer a contextual recovery action.

## Root Causes

- A learner-facing text sheet still exposed keyboard input in a voice-practice
  journey. Its removal does not remove the compatible backend endpoint.
- Missing learner transcript could hide the pending AI indicator; historical
  pending AI turns could also display inappropriate loading. Pending learner
  audio now has a static recording symbol, with one target AI typing indicator.
- Restoring a session could cover already-confirmed history. Recovery now keeps
  known messages scrollable and disables only unsafe conversation actions.
- Amplitude samples were being used to reject near-silent input. This was not
  reliable voice activity detection and could reject otherwise valid recordings.
- Reports returned HTTP 200 while still `EVALUATING`, without evaluation data.
  Transport success is not report completion. The existing polling budget was
  not clearly exposed in the UI, and standalone report reads lacked a deadline.
- Global error presentation did not provide the requested contextual Speaking
  actions. MaterialBanner Hero transitions also caused a small-screen overflow
  when the same messenger spanned scenario-detail and conversation Scaffolds.
- A report error publisher inside lazy ListView content could be disposed when
  the banner reduced viewport height, then recreated after banner dismissal.
  This caused a repeat-show animation loop at 320px/large text. Error ownership
  now wraps the list instead of being a lazy child; the refresh test retains its
  settle assertion rather than hiding the problem with an arbitrary delay.

These are source/test findings. The supplied backend payload additionally shows
an empty student transcript with completed feedback and a subsequent AI answer;
the app cannot reconstruct that missing transcript from correction fragments.

## Navigation and Voice-Only Surface

**VERIFIED_NO_CHANGE:** discovery -> detail -> Continue -> confirmed conversation;
button-level progress, duplicate-tap guard, original idempotency key, confirmed
session reuse, custom save-result reuse and no speculative AI suggestion call.
The conversation does not create a second session.

Removed `speaking_text_sheet.dart` and its obsolete widget tests. No Speaking
page/widget calls `submitText`; a source-boundary regression test enforces this.
Repository/API and Cubit compatibility remain for existing persisted operations
and non-UI callers. There is no keyboard, editable transcript or text fallback.

## Loading, SSE and Reconciliation

- One small AI three-dot bubble belongs to the pending target response. A missing
  learner transcript no longer hides it. Static learner audio presentation does
  not add a second loading animation.
- Real AI text renders independently of TTS readiness. Audio updates the existing
  keyed turn. Unavailable audio does not erase text or block turn-taking.
- **VERIFIED_NO_CHANGE:** full-snapshot upsert by session/turn identity, stable
  chronological keys, duplicate/out-of-order handling, stale-generation guards,
  per-response SSE ownership and report reconciliation after interruptions.
- **VERIFIED_NO_CHANGE:** the dot animation owns one controller and repaint
  boundary, stops on disposal and respects reduced-motion settings. It does not
  rebuild the conversation list on every frame.
- **VERIFIED_NO_CHANGE:** retained known transcripts survive incomplete report
  snapshots; corrections are not treated as a fabricated full transcript.
- Completed, actionable backend corrections retain the compact improvement
  action and bottom sheet. There is no placeholder improvement badge.

## Microphone and Submission

Capture remains behind the existing recorder abstraction. Permission, native
startup/finalization deadlines, single-operation ownership, late-result cleanup
and duplicate Send protection are retained. The compact footer keeps recording
duration, level feedback, stop/cancel and contextual recovery.

Recordings shorter than 500ms are rejected before upload. File existence,
readability and PCM-sized payload checks remain at the retained-audio boundary.
Amplitude only drives visualization: quiet, zero-meter, missing-meter and
non-finite-meter cases do not by themselves reject a finalized valid recording.
Real silence in a valid audio file is decided by backend STT; this release does
not claim to implement local VAD.

Invalid input exits loading, clears capture and offers Retry. Permission errors
offer Retry or Settings according to the actual permission state. Backend STT
failure preserves confirmed messages and uses the existing guarded recovery.
Audio is retained until its outcome is known; ambiguous uploads reconcile before
retrying with the original `Idempotency-Key`. No placeholder/text upload is added.

## Errors and Report Recovery

`SpeakingBannerController` and `SpeakingErrorFeedback` use Flutter MaterialBanner:
one active banner, concise localized copy, dismiss, and at most one contextual
action. Identical active errors are deduplicated. Resolved/disposed owners clear
their banner and timer. The conversation owns a nested ScaffoldMessenger so a
banner does not participate in an unrelated detail-route Hero transition.
Other features' global notification policy is unchanged.

History, session cards, scenario creation, chat and report errors use this
feature-local presentation. Routine loading does not emit error banners.
Dismissal does not remove the conversation's persistent guarded retry control.

Standalone report reads and retry requests have a 15-second deadline. A timeout
unlocks the UI and ignores late results. A stale pre-background timeout cannot
cancel a new foreground request. Existing finite polling budgets are retained;
when exhausted, a static delayed state and **Check Again** replace endless wait.
This action performs a GET, not an End or evaluation-retry mutation. Back remains
available. Evaluation retry remains limited to the server's failed-evaluation
state, and a generated report requires authoritative evaluation data.

## Requests and Rendering

No new endpoint, native library, STT engine, WebSocket or background AI task was
added. Existing start/upload locks, scoped request cancellation, recovery journal
and request coalescing are retained. No extra greeting request is made solely to
redisplay confirmed Start data. Bounded report reads replace unbounded waiting,
not server-authoritative completion rules.

Scoped selectors, stable message keys, lightweight dots and near-bottom-only
auto-scroll are preserved. Known history remains visible during recovery. These
are verified structural improvements, not measured FPS/latency claims. Existing
debug performance spans remain release-disabled and contain no transcript/audio.

## Changed Files

Release-specific production files under `lib/features/speaking/presentation/`:

- `bloc/speaking_recorder_cubit.dart`, `bloc/speaking_report_cubit.dart`
- `pages/speaking_page.dart`, `pages/speaking_report_page.dart`
- `pages/speaking_report_view.dart`, `pages/speaking_history_page.dart`
- `pages/speaking_text_sheet.dart` (removed)
- `widgets/speaking_error_feedback.dart` (new)
- `widgets/speaking_message.dart`, `widgets/speaking_voice_composer.dart`
- `widgets/speaking_evaluation_pending.dart`, `widgets/speaking_session_cards.dart`
- `widgets/custom_scenario_widgets.dart`

Localization: `lib/l10n/arb/app_en.arb`, `app_vi.arb` and regenerated files.
Tests: release, recorder, page, scenario-page and session-Cubit regression tests;
obsolete text-sheet tests removed. Earlier dirty Speaking/domain/size changes are
preserved, not attributed solely to this release step.

Design: [approved spec](../superpowers/specs/2026-11-05-speaking-release-1-0.md).
Tracking: [implementation plan](../superpowers/plans/2026-11-05-speaking-release-1-0.md).

## Verification

| Check | Result / local evidence |
| --- | --- |
| Formatter | 860 files, zero changes; `git diff --check` clean |
| Source analyzer | `flutter analyze --no-pub lib test tool`: no issues; final Speaking/localization delta also clean |
| Full local analyzer | Two existing unused fields in ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart`, not suppressed or changed |
| Focused validation | 70 tests passed across Speaking pages, release regressions and native Rive fixture after runtime preparation |
| Final Speaking suite | 316 passed, `speaking-release-speaking-final.log`; includes backend snapshots, recorder lifecycle, direct navigation, banners and render captures |
| Full test suite | 3,062 passed, exit 0; `flutter test --no-pub --concurrency=2 --reporter expanded`, `speaking-release-full-test-final.log` |
| Render review | Inspected 390px/default and 320px/1.6 greeting, recording, no-speech banner, report delayed and report offline captures; no overlap; large-text content remains scrollable |
| Production AAB | Clean build succeeded; 171,829,681 bytes (163.9 MiB), `speaking-release-production-build.log`; archive measurements in `speaking-release-final.json` |

Logs live locally in `artifacts/app-size-optimization/`; rendered fixtures in
`artifacts/ui-review/speaking-2026-09-13/rendered/` are ignored assets, not shipped
application content. The first full run was not accepted: its Windows Rive test
runtime was missing after a prior clean, a test listener lost its local socket,
and the report banner/scroll lifecycle regression above was detected. Native
runtime was restored from the existing pinned package; no tests were skipped,
dependencies upgraded or CI rules weakened.

Production command (Flutter 3.44.2, the repository's pinned SDK), after
`flutter clean` and `flutter pub get`:

```sh
flutter build appbundle --release --flavor production -t lib/main_production.dart --dart-define-from-file=.env.production
```

Artifact: `build/app/outputs/bundle/productionRelease/app-production-release.aab`.
All three packaged `libapp.so` hashes match the fresh stripped build outputs and
differ from the previous `speaking-final.json` archive: arm64-v8a, armeabi-v7a and
x86_64. All 55 Flutter asset entries and all 15 non-application native library
entries retain their previous hashes; no assets were added or removed. The AAB
is 49,858 bytes larger than that previous clean build. This is a combined archive
comparison, not a Play download estimate or a device-performance measurement.
No signing identity, dependency lockfile, CI gate or publication setting changed.

## Remaining Risks and Upgrade Points

- The supplied backend must persist recognized transcript and terminal turn
  status consistently. Missing transcript is not repaired with invented text.
- HTTP 200 plus `EVALUATING` and null evaluation needs backend worker diagnosis.
  The app now stops automatic polling and permits leaving/manual checking.
- Physical Android/iOS permissions, audio-session interruptions, microphone
  release after a hung plugin call and real-device latency remain unverified.
- No live production session, AI generation, installation or store upload was
  triggered by this validation. Widget fixtures are not device performance data.
- Future streaming requires an agreed authenticated audio/utterance contract,
  partial/final recognition semantics, cancellation and scoring ownership.
  Capture, repository transport, session state and UI remain separate extension
  points. No competing microphone consumer or speculative endpoint is included.
