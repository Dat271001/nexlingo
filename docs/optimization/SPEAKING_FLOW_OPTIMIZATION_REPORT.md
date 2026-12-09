# Speaking Flow Optimization

## Follow-Up: Missing Transcript / End / Improvements

The user's real snapshot confirms a backend inconsistency: a STUDENT turn has
empty `transcriptText` and `PENDING` status, despite completed evaluation and a
following completed AI response. Mobile must not infer the full utterance from
feedback fragments or treat HTTP 200 on an ongoing report as session completion.

Implemented in this follow-up:

- Preserve an acknowledged student transcript across empty same-ID snapshots;
  later real transcripts can fill finalized empty student turns without status
  regression. No cross-session reuse, no fabricated text from suggestions.
- A student with completed evaluation and its immediately following completed
  AI turn no longer blocks the mic because of its stale pending status. Genuine
  pending/failed/unknown responses and unacknowledged uploads remain guarded.
- Complete AI text can unlock recording while the existing stream remains alive
  for late TTS events. Do not disconnect early and lose audio delivery.
- End opens the existing report/loading destination, without queued text above
  chat. Truly pending AI processing retains bounded reconciliation and the
  existing deferred End contract; the supplied stale-student case calls End.
  End preflight and mutation now also have bounded waits.
- Only completed, actionable corrections show a compact Improve action. The
  sheet shows backend original/suggestion/explanation with scrolling, SafeArea
  and localized labels; no unsupported student/correction audio control.

Backend follow-up: persist and return the real recognized transcript in the
input response/transcript SSE/report snapshots, and update the student turn's
processing status after recognition. Publish transcript as soon as recognition
finishes rather than waiting for evaluation/TTS. Without actual transcript data,
the client can unblock the flow but cannot restore the missing utterance.

On-device STT is a possible provisional display layer, not a replacement for
backend audio scoring. It needs a shared audio capture design, explicit partial
versus final reconciliation, locale/permission/lifecycle handling, privacy review
and physical-device testing. No second microphone consumer or STT dependency was
added in this fix. Android supports partial callbacks but availability depends
on the recognizer: [official RecognitionListener documentation](https://developer.android.com/reference/android/speech/RecognitionListener#onPartialResults(android.os.Bundle)).
The [public The Coach site](https://www.thecoach.edu.vn/) does not establish its
specific STT implementation; no claim is made that it uses on-device recognition.

Verification: 432 Speaking/router tests passed (`speaking-transcript-verification.log`);
source analyzer `flutter analyze --no-pub lib test tool` reports no issues
(`speaking-transcript-analyze-final.log`). Formatter checked 82 Speaking source/test
files without changes; `git diff --check` passed. Three standalone improvement-sheet
tests also passed with capture enabled, and rendered 320px screens at text scales
1.0 and 1.6 were inspected. No APK/AAB build was run for this follow-up, as requested.
Earlier full-suite/production-build evidence below belongs to the preceding task,
not these follow-up changes. No physical-device or live backend verification.

Date: 2026-11-05

Branch: `chore/nexlingo-safe-app-size-optimization`. No commit, push, branch
switch, dependency addition, generated artwork change or backend contract change.
The prior app-size work remains intact and is documented separately in
`APP_SIZE_SAFE_OPTIMIZATION_REPORT.md`.

## Architecture and Evidence

- `SpeakingEntry` scopes the page/journal to the authenticated account. Discovery,
  scenario editor, recorder, player and session each retain their existing Cubits.
- `SpeakingSessionCubit` owns canonical session IDs, the persisted mutation key,
  pending inputs, SSE turn upserts and bounded report reconciliation. Mutations
  are never automatically replayed by the repository's refresh-token handling.
- `record` captures mono 16kHz WAV. Upload returns an accepted turn and possibly
  a transcript. Backend processing and turn snapshots supply the remaining text,
  evaluation and AI audio. This is not live platform speech recognition.
- Scenario creation/detail do not contain conversation messages. `SpeakingStartDto`
  supports optional turns. Missing opening turns arrive from existing SSE/report
  contracts; there is no unconditional pair of initial messages to synthesize.
- List/search generation checks, active-read coalescing, duplicate mutation locks,
  ID-based reconciliation, report polling and account-scoped repositories were
  already implemented. They are retained, not claimed as new work.

## Root Causes and Changes

### Continue and Repeated Loading

The system preview used `Navigator.pop(true)` before the owning page called Start.
The resume preview similarly popped before invoking its callback. Both exposed
discovery during preparation. They now await the existing owner with an in-button
spinner and duplicate-tap guard. The preview is removed only after the owner has
rendered the accepted session. Network failure stays in the preview for another
explicit attempt. Existing failed backend turns still open their recovery UI;
they are not confused with a failed network read. Android Back is blocked only
during preparation, then restored.

Retry eligibility also checks the journal's actual scenario ID. An unconfirmed
Start from a different scenario is recovered read-only and presented through the
existing conflict flow, never replayed as the newly selected scenario.

Owned-scenario discovery previously opened a detail route whose practice action
opened a second Speaking owner, fetched the same metadata and opened another
preview. Discovery now uses a detail page callback into its existing session owner.
Fresh save results are passed to detail, and confirmed edit results replace the
detail snapshot. Existing standalone/deep-link route fallbacks remain compatible;
they still fetch missing authoritative metadata rather than trusting persisted
route extras. The editor retains its existing manual save and explicit AI-generation
actions, field contents, validation and quota handling.

When Start supplies complete confirmed turns with finalized audio state, the
session becomes ready immediately without another SSE subscription/report GET.
When turns or audio are pending, existing SSE/reconciliation remains necessary.
Messages are never invented, and an accepted upload without transcript is still
shown as pending, not discarded.

### Silent Send / Recorder Finalization

Code inspection found unbounded native stop and silent-file deletion before the
terminal UI state. A thrown native call could leave `stopping` indefinitely.
These are verified code paths and regression cases, not a claim of reproducing
the user's exact device failure.

- Playback preparation/native start/stop have an 8-second deadline; permission
  waiting has a separate 60-second deadline. Failure exits the spinner immediately.
- Silent-file cleanup runs independently and catches exceptions. Late stop
  results are deleted, never uploaded or emitted after cancellation/disposal.
- A timed-out native operation remains reserved until it settles; another tap
  cannot open a competing recorder. Late native Start is followed by cancellation.
- Existing very-short-input rejection remains. Amplitude rejection now requires
  sustained near-digital silence (-100dBFS), rather than treating quiet input below
  -60dBFS as no speech. Missing/non-finite amplitude cannot reject otherwise valid
  audio. Backend STT decides whether noise/quiet audio contains usable speech.
- Local silence copy explains the problem and asks the learner to speak clearly
  or check the microphone. No Retry button is added to a banner.

A permanently hung OS/plugin operation cannot be forcibly completed by a Dart
Future timeout. The UI exits loading and prevents overlapping capture; physical
microphone-release behavior in that failure mode is NOT VERIFIED on device.

## Requests, Freshness and Ownership

| Data/operation | Policy |
| --- | --- |
| System list metadata | Reuse the loaded immutable object for its preview; existing search/refresh stays |
| Fresh custom save/edit response | Reuse only in the same mounted journey; no duplicate detail GET |
| Existing owned detail/deep link | Read detail; explicit refresh updates server content |
| Active session | Fresh backend preflight; existing in-flight coalescing retained |
| Start and input | Original journal/idempotency keys retained; no speculative AI/session work |
| Complete Start turns | Render/use directly; no opening fetch solely to redisplay them |
| Pending messages and AI | Existing canonical session/SSE/report identity and ordering |
| Account change | Existing keyed owner, scoped cancellation and account journal retained |

No arbitrary TTL, global scenario cache, scoring cache, new endpoint or background
AI generation was added. The sequential active preflights around journal mutation
and the final POST remain: eliminating them without backend guarantees could
weaken the existing conflict/recovery contract.

## Instrumentation and Measurements

Debug-only `[SPEAKING][PERF]` spans record fixed stage names and elapsed milliseconds:
selection/detail frame, save/generation return, Continue/loading frame, accepted
conversation, confirmed opening text/frame, microphone ready, native finalization,
upload start/acceptance, returned transcript and response-ready state.
No token, audio, transcript, scenario text or account identifier is logged by these
spans. Release builds do not emit them.

Real-device before/after latency: **NOT VERIFIED**. Fake test stopwatch values are
not network/device performance measurements and are not reported as improvements.
Speech onset to first partial transcript is **NOT SUPPORTED** by the current local
recording/upload contract. Full AI response-to-frame benchmarking and frame-jank
profiling remain **NOT VERIFIED**.

## Verification

| Check | Evidence |
| --- | --- |
| Full test suite | 3,046 passed (`speaking-full-test.log`); subsequent changes were confined to Speaking and checked again below |
| Final Speaking regression run | 301 passed (`speaking-targeted-final.log`), including the final cross-scenario recovery guard and an additional regression test |
| Full repository analyzer | Two pre-existing `unused_field` warnings in `artifacts/ui-review/rive-mascot/profile_fixture.dart`, lines 68 and 85; not suppressed or edited |
| Rendered UI | Inspected 320px/1.6 and 390px/1.0 resume-loading captures; preview retained, footer loading visible, no content overlap; final resume capture tests both pass |
| Source analyzer | `flutter analyze --no-pub lib test tool`: no issues (`speaking-source-analyze-final.log`) |
| Formatting / whitespace | `dart format --output=none --set-exit-if-changed lib test tool`: 857 files, no changes; `git diff --check` passed |
| Production AAB | Clean release build passed for production (`speaking-production-clean-build.log`); 171,779,823 bytes; all three packaged AOT hashes differ from the previous build |
| Physical device, live backend, latency/FPS | NOT VERIFIED; no production installation or billable session was triggered |

Logs are local under `artifacts/app-size-optimization/`. Resume captures are under
`artifacts/ui-review/speaking-2026-09-13/rendered/`. These are ignored verification
artifacts, not additional app assets. Screenshot fixtures are not proof of native
microphone behavior or live network latency.

### Production Archive Verification

The first incremental build succeeded but its packaged AOT hashes still matched
the previous archive. That artifact was not accepted as final verification.
After `flutter clean`, `flutter pub get` and the requested production AAB build,
the archive contains newly compiled application code for arm64-v8a, armeabi-v7a
and x86_64. Final measurements are in `speaking-final.json`.

All 55 retained Flutter asset entries and all 15 non-application native library
entries have unchanged hashes versus the earlier size-optimized archive. No
retained asset was removed. The explicit asset allowlist and native dependencies
from the prior size optimization are preserved.

The clean final AAB is 444,089 bytes larger than that earlier archive. This is a
combined code/build comparison, not a controlled measurement of Speaking alone;
the earlier archive used a different application-code snapshot. Do not describe
the two archives as byte-identical or claim a new size reduction from Speaking.

Focused coverage includes silent/quiet/missing/non-finite input, cleanup exceptions,
permission and native start/stop deadlines, late callbacks, duplicate Send/Continue,
preview retry without discovery flashes, fresh save-result reuse, explicit refresh,
complete Start snapshots, resumed-session errors, lifecycle, idempotency, SSE
ordering, assignment completion and account/session isolation.

## Changed Areas

- Speaking recorder/session/editor Cubits and new local performance-span helper.
- System/owned detail pages, Speaking owner and discovery callbacks.
- English/Vietnamese silence text (localizations regenerated by Flutter tooling).
- Speaking regression tests/fakes and this report/spec/plan.

Production paths (relative to `lib/features/speaking/presentation/`):

- `bloc/custom_scenario_cubit.dart`
- `bloc/speaking_recorder_cubit.dart`
- `bloc/speaking_session_cubit.dart`
- `bloc/speaking_performance.dart` (new)
- `pages/custom_scenario_pages.dart`
- `pages/speaking_page.dart`
- `pages/speaking_scenario_detail_page.dart`
- `widgets/speaking_discovery.dart`

Other task files: `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`, their
tracked generated localization files under `lib/l10n/generated/`,
`test/features/speaking/custom_scenario_fakes.dart`, and the Speaking presentation
tests `custom_scenario_pages_test.dart`, `speaking_audio_recorder_test.dart`,
`speaking_page_test.dart`, `speaking_session_cubit_test.dart`. Design and plan:
`docs/superpowers/specs/2026-11-05-speaking-experience.md` and
`docs/superpowers/plans/2026-11-05-speaking-experience.md`.

## Backend / Device Follow-Up

Progressive recognition while recording requires an authenticated streaming audio
contract with session/utterance identity, partial/final semantics, cancellation and
scoring ownership. It cannot be safely implemented by inventing an endpoint or
adding another microphone consumer. Existing asynchronous backend processing,
server latency and native microphone behavior still require real-device testing.
