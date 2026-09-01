# Pronunciation Learning IPA Migration Design

## Status

Approved design summary frozen on 2026-09-01. This document records the
architectural design for migrating Nexlingo's production Pronunciation Learning
runtime to the verified IPA backend contract.

Backend facts in this spec are verified against:

`https://english-app-backend-production.onrender.com/v3/api-docs`

Verification date: 2026-09-01.

## Context / Problem

The current app contains an older Pronunciation feature under
`lib/features/pronunciation` with local sentence exercises, global attempt
history, dialogue practice, and old backend calls under
`/api/v1/pronunciation/*`.

The production backend now exposes a new IPA-focused pronunciation contract
under `/api/v1/ipa/phonemes/*`. The app must migrate the existing production
Pronunciation runtime in place instead of building a second parallel feature.
The migration must preserve reusable audio infrastructure used by Placement
Test while removing production reachability of old Pronunciation backend flows.

## Goals

- Make `/practice/pronunciation` render the new IPA-backed Pronunciation Home.
- Build a truthful Pronunciation Learning flow around verified IPA backend
  capabilities.
- Support IPA Library, IPA Detail, Listen/TTS fallback, Practice recording,
  server-authoritative scoring result, per-phoneme History, Rules, Minimal
  Pairs, Mastery, and Bookmarks.
- Remove production reachability of old Dialogue, global history, old attempt
  detail, and old local sentence-exercise runtime.
- Keep reusable recorder, playback, microphone permission, generic audio file,
  error/loading, and shared UI infrastructure when still useful.
- Keep the existing authenticated Dio/token/session stack.
- Record backend/product blockers clearly instead of inventing unsupported
  behavior.

## Non-Goals

- Do not create a second Pronunciation feature beside the existing one.
- Do not keep the old Dialogue backend reachable from production.
- Do not implement Dialogue Pronunciation against unverified IPA endpoints.
- Do not keep global pronunciation history in production.
- Do not add a second Dio, auth interceptor, token manager, or session stack.
- Do not change Authentication, Placement Test, App Onboarding, Goal Survey,
  token refresh, or account setup behavior except for compile/import adjustments
  required by the Pronunciation migration.
- Do not invent pass/fail, CEFR movement, mastery transitions, correction
  guidance, XP, streaks, or learning metrics not returned by the backend.
- Do not automatically retry pronunciation scoring POST requests.
- Do not add a feature-flag framework solely to keep the old runtime alive.

## Recommended Approach

Use an in-place IPA migration:

```text
Home / Practice
  -> Pronunciation Home
  -> presentation state owners
  -> PronunciationLearningRepository
  -> PronunciationLearningRepositoryImpl
  -> PronunciationLearningRemoteDataSource
  -> PronunciationLearningApi
  -> existing authenticated Dio

Shared Recorder / Playback / Permission
  -> backend-independent
  -> still usable by Placement Test
```

The domain exposes one `PronunciationLearningRepository` interface. Data
implementation owns Retrofit DTO mapping and backend envelope handling.
Media preparation stays below presentation, but it does not have to live inside
`PronunciationLearningRemoteDataSource`; use the most appropriate existing
repository/media abstraction.

Presentation triggers semantic actions such as play male sample, play female
sample, play example word, play TTS fallback, start recording, submit recording,
bookmark, refresh, and retry. Presentation must not own Dio, raw response bytes,
auth headers, MIME conversion, or temporary-file creation/cleanup.

## Dialogue Blocker

Dialogue Pronunciation Practice is temporarily unavailable in the migrated
Pronunciation Learning module because the current IPA OpenAPI exposes no
verified dialogue contract.

Old dialogue source may remain only if reference analysis proves it is still
needed for tests, shared infrastructure, or a future migration. It must be
isolated from production:

- no Home, Practice, or Pronunciation CTA navigates to the old Dialogue flow;
- no production route instantiates old Dialogue screens;
- no production DI path injects old Dialogue repositories into the migrated IPA
  feature;
- no fallback silently calls old Dialogue endpoints.

## Verified IPA Backend Contract

| Capability | Endpoint | Response DTO | Domain Target | Notes |
| --- | --- | --- | --- | --- |
| Phoneme list | `GET /api/v1/ipa/phonemes` | `ApiResponseListIpaPhonemeResponse` | `IpaPhoneme` list | Optional query `type`, `isCommonError`. |
| Phoneme detail | `GET /api/v1/ipa/phonemes/{id}` | `ApiResponseIpaPhonemeDetailResponse` | `IpaPhonemeDetail` | Includes optional media, tip, examples. |
| Bookmark mutate | `POST /api/v1/ipa/phonemes/{id}/bookmark` | `ApiResponseMapStringBoolean` | `IpaBookmarkState` | Confirm exact semantic key with live evidence. |
| Per-phoneme history | `GET /api/v1/ipa/phonemes/{id}/history` | `ApiResponseListIpaPracticeHistoryResponse` | `IpaPracticeHistoryItem` list | Replaces old global history. |
| Bookmarks | `GET /api/v1/ipa/phonemes/bookmarks` | `ApiResponseListIpaPhonemeBookmarkResponse` | `IpaBookmark` list | Empty is valid. |
| Mastery | `GET /api/v1/ipa/phonemes/mastery` | `ApiResponseIpaMasterySummaryResponse` | `IpaMasterySummary` | Backend counts and statuses only. |
| Minimal pairs | `GET /api/v1/ipa/phonemes/minimal-pairs` | `ApiResponseListIpaMinimalPairResponse` | `IpaMinimalPair` list | Empty is valid. |
| Practice | `POST /api/v1/ipa/phonemes/practice` | `ApiResponsePronunciationResultResponse` | `IpaPracticeResult` | Query `exampleWordId`, multipart part `audio`. |
| Rules list | `GET /api/v1/ipa/phonemes/rules` | `ApiResponseListPronunciationRuleResponse` | `PronunciationRule` list | Optional query `category`. |
| Rule detail | `GET /api/v1/ipa/phonemes/rules/{id}` | `ApiResponsePronunciationRuleDetailResponse` | `PronunciationRuleDetail` | Includes markdown/content and examples. |
| TTS stream | `GET /api/v1/ipa/phonemes/tts/stream` | `audio/mpeg` bytes | `PlayableAudioSource` | Required query `text`; optional `type`, `voice`. |

OpenAPI declares a global bearer security scheme. IPA calls should use the
existing authenticated Dio stack. Pronunciation repositories must not implement
custom 401, refresh, logout, or session-expiration behavior.

## DTO / Domain Mapping Policy

Mapping must be defensive because the OpenAPI schemas do not declare all fields
as required.

Execution-critical failures:

- missing or invalid backend ID required for routing;
- missing symbol or verified phoneme type when the current operation cannot
  safely group or identify a phoneme;
- missing valid `exampleWordId` for practice submission;
- missing or invalid recorded audio file for practice submission;
- malformed envelope success/data when the operation needs backend data.

Non-fatal optional content:

- missing optional educational text;
- missing optional localized display text when the IPA symbol or another
  verified fallback can still render the entity safely;
- missing audio, video, mouth image, pronunciation tip, or example metadata not
  needed for the current action;
- missing optional result metrics.

For the verified practice contract, execution-critical fields are a valid
`exampleWordId` and a valid recorded audio file. The example word text itself is
presentation and target-validation data unless a future verified backend
contract requires it. If `exampleWordId` is valid and target identity can be
established safely, do not fail submission merely because optional display text
is absent.

Before submission, validate that the selected `exampleWordId` belongs to the
loaded phoneme/detail context when current data can prove that relationship.
If direct deep-link navigation cannot validate the target from route args alone,
load the minimum required detail/target data first. A mismatch is a recoverable
practice target error and no upload is sent.

## Enum Policy

Use typed enums with an `unknown(rawValue)` representation where practical.
Preserve raw backend values for diagnostics and user-support evidence.

Apply this to:

- phoneme type;
- rule category;
- CEFR intro level;
- mastery status.

Unknown values must not be guessed into existing known values. If an unknown
value blocks safe execution, surface a recoverable contract state for the
affected entity/screen. If it only affects grouping or labeling, render a
generic/Other group or omit optional grouping without failing the entire module.

## Localization Policy

App-owned labels, buttons, helper text, validation, empty states, retry labels,
and errors must use the existing localization system.

Backend-owned educational content must not be locally machine-translated or
invented. Centralize locale-selection and fallback instead of scattering locale
conditionals through widgets. The mapping/presentation-domain policy should
support behavior equivalent to:

```text
requested locale
  -> verified backend field for that locale
missing requested locale
  -> verified backend fallback content if product permits it
no usable content
  -> omit optional section
```

If the current backend only provides Vietnamese educational fields such as
`nameVi`, `pronunciationTipVi`, `titleVi`, or `summaryVi`, render those as
backend-owned content and avoid fabricating English equivalents.

## Audio / TTS Architecture

Presentation chooses semantic playback actions. A repository/media abstraction
prepares playable sources through the existing authenticated transport and
playback infrastructure.

Preferred boundary:

```text
presentation
  -> semantic playback action
  -> repository/media abstraction
  -> authenticated transport / protected-media preparation / temp-file handling
  -> existing AudioPlaybackRepository
```

Do not assume backend-provided audio URLs are public. Verify whether
`just_audio.setUrl()` works directly or whether protected media requires
authenticated preparation.

TTS fallback order for an example word is deterministic:

1. verified real audio source exists and is playable;
2. otherwise, if the backend contract supports TTS for the requested target,
   prepare TTS through the authenticated media/data layer;
3. otherwise, audio action is unavailable gracefully.

Do not call TTS merely because playback is loading. Do not repeatedly bounce
between real audio and TTS after transient failures unless a future design
explicitly approves that behavior.

There must be one active playback owner per visible pronunciation scope. Do not
create one independent audio player per IPA card. Starting sample B stops
sample A. The playback owner must not own `BuildContext`, Dio implementation, or
raw response bytes.

## Recording Lifecycle

Shared recording infrastructure remains backend-independent and must continue
to support Placement Test.

Recorded learner audio lifecycle:

- owned by the practice route lifecycle;
- retained across recoverable submit failures when the local file is still
  valid;
- deleted when replaced, discarded, or practice route completes safely;
- never deleted while a multipart upload may still be reading it.

TTS temp media lifecycle:

- owned by the media preparation layer;
- reusable within the intended scope;
- cleaned when no longer required.

Use the existing `RecordedAudio` and `AudioFormat` behavior only if production
practice accepts that file format. Physical-device E2E must verify the real
format/MIME accepted by `/api/v1/ipa/phonemes/practice`. If the backend rejects
the current recorder output with 415/422, record the contract mismatch instead
of spoofing multipart metadata or silently transcoding.

## Practice Contract And Idempotency

Practice submission uses only:

```text
POST /api/v1/ipa/phonemes/practice?exampleWordId=<id>
multipart part: audio
```

Do not send old fields such as `target_text`, `exercise_id`, `dialogueId`,
`turnId`, or `attemptId`.

Client behavior:

- one explicit learner Submit creates at most one active scoring POST;
- rapid taps do not create duplicate requests;
- in-flight submit disables conflicting actions;
- no automatic scoring POST retry from the feature repository/interceptor;
- auth token refresh may occur through the existing session pipeline only;
- if the request fails before a confirmed response, preserve the recording when
  valid and allow explicit retry.

Once a POST has been sent, local cancellation does not prove server rollback.
While submission is actively in flight, prevent accidental back navigation and
show contextual submitting state.

## Practice Result

Practice Result remains a state inside the Practice route. Do not create a
deep-linkable result route because the verified backend provides no stable
result ID or fetch endpoint.

Lifecycle:

```text
/practice/pronunciation/ipa/:phonemeId/examples/:exampleWordId/practice
  -> ready
  -> recording
  -> recorded
  -> submitting
  -> result
```

The same `IpaPracticeBloc` remains state owner. A lightweight visual transition
such as `AnimatedSwitcher` is acceptable.

The result is server-authoritative. Render only returned fields:

- overall score;
- fluency score;
- completeness score;
- stress correctness;
- phoneme scores/colors when provided.

Do not derive pass/fail, mastery, CEFR change, correctness classifications, or
correction guidance from numeric score or color unless backend/product semantics
define them.

Practice success invalidates:

- affected phoneme history;
- mastery;
- detail practice summary if present.

`Done` returns to IPA Detail. IPA Detail may immediately refresh visible
history. Navigation must not wait for a mastery network request. Mastery
refreshes when its owning surface next loads/resumes or according to the
approved invalidation mechanism.

`Practice again` stays on the same practice route, clears previous recording
and result, and returns to ready state for the same verified target.

## Bookmark Semantics

Bookmark mutation uses:

`POST /api/v1/ipa/phonemes/{id}/bookmark`

The OpenAPI response type is a boolean map. Before locking the mapper, inspect
live response evidence and any backend examples. If the backend consistently
returns a semantic key such as `bookmarked`, `isBookmarked`, or `saved`, map that
verified key explicitly.

Only use a single-boolean-entry fallback if OpenAPI provides no stable key and
real backend evidence supports that representation. Multiple boolean entries or
an ambiguous response is a contract failure:

- preserve previous UI state;
- show an action-scoped error;
- do not guess toggle state.

Pending bookmark state is keyed by phoneme ID. Rapid taps on the same phoneme
create only one mutation in flight. Other phoneme cards remain interactive.

## Cache / Invalidation Policy

Caching is non-persistent and minimal. Do not persist backend pronunciation
truth as authoritative local state.

Practice success invalidates or updates only data whose backend truth could have
changed:

- affected phoneme history;
- mastery;
- detail-level practice summary if the detail response contains one.

Bookmark success updates or invalidates:

- affected phoneme/detail bookmark state;
- bookmarks list;
- phoneme-list bookmark indicator if the list contains one.

Do not globally reload phoneme list, rules, minimal pairs, mastery, history, and
detail after every mutation.

## Error And Session Behavior

Pronunciation does not own session expiration.

401/token expiry continues through the existing Dio refresh/session
architecture. Pronunciation maps only the final failure after that pipeline
finishes. Do not create another refresh mechanism, logout directly from
Pronunciation repository, or show raw 401 errors before the auth pipeline
completes.

Use blocking inline state when the user cannot perform the primary purpose of
the current screen:

- IPA Library initial request failed;
- IPA Detail identity load failed;
- Practice target cannot be loaded;
- Rules initial load failed;
- Mastery initial load failed;
- Bookmarks initial load failed.

Use `AppNotification` for action failures while meaningful content remains:

- bookmark mutation failed;
- sample playback failed;
- TTS preparation failed;
- refresh failed while stale content remains;
- history refresh failed while previous history remains.

For practice upload failure, preserve recorded state when safe and show
contextual inline action error near the submit area. Avoid duplicate error
presentation where one failure causes both a large inline error and an identical
banner.

Optional media failures do not block a valid IPA Detail page. Male audio,
female audio, example audio, TTS, video, or mouth image failure affects only the
relevant action/section when core content remains usable.

## Route Hierarchy

Production route hierarchy:

| Route | Screen |
| --- | --- |
| `/practice/pronunciation` | Pronunciation Home |
| `/practice/pronunciation/ipa` | IPA Library |
| `/practice/pronunciation/ipa/:phonemeId` | IPA Detail |
| `/practice/pronunciation/ipa/:phonemeId/history` | Per-phoneme History |
| `/practice/pronunciation/ipa/:phonemeId/examples/:exampleWordId/practice` | IPA Practice |
| `/practice/pronunciation/rules` | Rules List |
| `/practice/pronunciation/rules/:ruleId` | Rule Detail |
| `/practice/pronunciation/minimal-pairs` | Minimal Pairs |
| `/practice/pronunciation/mastery` | Mastery |
| `/practice/pronunciation/bookmarks` | Bookmarks |

Route IDs are identity only. Parse `phonemeId`, `exampleWordId`, and `ruleId` as
numeric backend IDs. Invalid or missing IDs render a safe unsupported/not-found
state and must not trigger repository calls with fabricated IDs such as `0` or
`-1`.

The practice route must not trust route args as educational truth. It uses IDs
to load or validate the target; displayed word/audio/IPA comes from verified
loaded domain data.

Legacy route policy:

- remove legacy routes when no compatibility requirement exists;
- the stable entry route `/practice/pronunciation` maps to new Pronunciation
  Home;
- obsolete deep links such as dialogue, old attempt detail, global history, and
  old local sentence exercise use safe unsupported/not-found behavior when kept.

No legacy route may instantiate old API-backed screens.

## State Ownership

Use lean state owners. Prefer Cubit for a simple one-request screen with retry
and immutable output. Use Bloc when meaningful events or a lifecycle state
machine exist.

Likely owners:

- `PronunciationHomeBloc` or Cubit;
- `IpaLibraryBloc`;
- `IpaDetailBloc`;
- `IpaPracticeBloc`;
- `PronunciationRulesBloc`;
- `PronunciationRuleDetailBloc`;
- `MinimalPairsBloc`;
- `IpaMasteryBloc`;
- `IpaBookmarksBloc`;
- a small playback coordinator/controller at the visible pronunciation scope.

Avoid boilerplate-heavy event systems where they add no behavioral value.
Presentation state owners depend on `PronunciationLearningRepository`, audio
repositories, and permission repositories as domain contracts.

## Screen UX

### Pronunciation Home

Pronunciation Home answers: what can I practice now?

It renders core local navigation shortcuts even when mastery loading fails:

- IPA Library;
- Rules;
- Minimal Pairs;
- Mastery;
- Bookmarks.

It may show Continue Practice only when backend-derived mastery/detail data
provides enough stable identity to navigate to a real phoneme or practice
target. `NEEDS_PRACTICE` alone is not enough if there is no usable
`phonemeId`/`exampleWordId` path. A safe fallback is opening IPA Detail so the
learner chooses a verified example word.

If there is no truthful target, omit Continue Practice.

### IPA Library

Library supports backend-aware filters and local grouping:

- `VOWEL_MONO`;
- `VOWEL_DIPH`;
- `CONSONANT`;
- `SPECIAL`;
- common Vietnamese error via `isCommonError`;
- unknown/future type in generic Other grouping when safe.

If a complete list is already loaded and a tab is purely visual, prefer local
filtering. Fetch with backend query parameters only when the selected filter
materially changes the requested data set or current architecture needs server
filtering.

### IPA Detail

Detail has core and secondary sections.

Core:

- phoneme identity/content;
- verified examples/practice targets.

Secondary:

- recent per-phoneme history;
- optional media;
- playback.

History failure does not block Detail. Optional media failure does not block
Detail. Practice remains reachable when the target can be validated.

### IPA Practice

Practice lifecycle:

```text
loading target
  -> permission needed
  -> ready
  -> recording
  -> recorded
  -> playing back
  -> submitting
  -> result
```

While recording, use `PopScope` or current project-equivalent lifecycle pattern.
If leaving would discard a meaningful recording, ask for confirmation or safely
cancel according to existing UX conventions. On confirmed leave, stop recorder,
release resources, clean local recording, then navigate.

While submitting, keep UI visible, prevent duplicate submits and accidental back,
and do not auto-resubmit after reopen.

### Per-Phoneme History

History is available only from:

`GET /api/v1/ipa/phonemes/{id}/history`

History renders backend-provided word, IPA, scores, score color when safely
mapped, stress correctness, and practiced date. Empty state links back to IPA
Detail or Practice. There is no production global history surface.

### Rules

Rules list uses backend categories and ordering. Rule detail renders backend
markdown/content and examples as provided. Unknown categories preserve raw value
and render generically when safe.

### Minimal Pairs

Minimal Pairs renders backend pair cards with both phonemes, words, IPA,
description, and audio controls where available. Empty state is truthful.

### Mastery

Mastery renders backend counts, percent, and per-phoneme statuses only. Unknown
status renders generically when safe. Do not infer pass/fail, CEFR movement, or
client-created mastery semantics from scores.

### Bookmarks

Bookmarks renders backend bookmark list. Empty state routes to IPA Library.
Unbookmark/bookmark mutation is entity-scoped and reconciles only affected
projections.

## Home / Practice Entry Adjustments

Home, Practice, and Pronunciation CTAs must stop linking to old Dialogue,
global History, or old local sentence-exercise screens. They may route to the
new Pronunciation Home or to specific new IPA surfaces that are verified and do
not require async Home data.

Do not leave disabled dead buttons unless product copy explicitly approves a
visible coming-soon surface. Prefer removing obsolete Dialogue shortcuts from
production UI and rebalancing layout.

## Responsive Layout

Phone layouts remain single-column and scrollable.

For tablet or larger width:

- use readable max content widths;
- allow adaptive grids for IPA cards, bookmarks, and minimal pairs when useful;
- keep educational prose constrained;
- do not introduce permanent two-pane navigation unless the existing app design
  already supports it.

Verify at minimum:

- 320x568;
- normal phone;
- `TextScaler` around 1.6;
- 1024x768.

Localized text, IPA symbols, important actions, section titles, errors, and
result metrics must wrap without clipping.

## Accessibility

Interactive controls require clear accessible names and traversal order. IPA
symbols should be paired with accessible context where visible text alone is
insufficient.

Important states must be discoverable:

- loading states through existing Flutter/Material semantics where practical;
- blocking errors with retry actions;
- action failures with localized copy;
- recording and submitting states that prevent confusing duplicate actions.

Do not add duplicate screen-reader announcements when a Material control already
exposes the visible label correctly.

## Performance / Rebuild Boundaries

- Do not refetch TTS/audio on widget rebuild.
- Do not create one audio player per card.
- Keep playback state scoped to visible Pronunciation surfaces.
- Keep section refreshes local when stale content remains usable.
- Avoid N+1 requests where detail/list data already contains enough information.
- Keep mappers and presentation models small and testable.

## Old Code Migration / Deletion Strategy

Reference analysis controls deletion.

First remove production reachability:

- router has no production path instantiating old Pronunciation screens;
- Home / Practice / Pronunciation CTAs do not navigate to old routes;
- production DI/bootstrap does not construct or inject old Pronunciation
  API/repository dependencies into the migrated feature;
- migrated Pronunciation presentation imports only the new IPA domain contract;
- no fallback path calls `/api/v1/pronunciation/assess`,
  `/api/v1/pronunciation/dialogues`, or `/api/v1/pronunciation/attempts`.

Then delete old code only when references prove it is dead and scoped deletion
reduces complexity.

Retain shared recorder/player/permission/audio-file utilities used by Placement
Test or the new IPA practice flow. Before changing any shared audio type,
identify callers and preserve Placement public behavior. Add Placement
regression tests if shared audio code changes.

## Automated Test Strategy

Tests must cover the implementation at runtime boundaries, not only static
search.

API/data tests:

- endpoint path/query/multipart definitions;
- envelope success/data handling;
- nullability policy;
- unknown enum preservation;
- bookmark response key and ambiguity;
- `scoreColor` safe mapping;
- TTS media preparation;
- AppFailure mapping.

Repository/state tests:

- list/detail/history/mastery/rules/minimal-pairs/bookmarks load/retry/empty;
- sectional Home mastery failure with shortcuts still usable;
- Detail history/media failure without blocking core detail;
- entity-scoped bookmark pending and reconciliation;
- practice target consistency;
- practice upload duplicate prevention;
- upload failure preserving recording when valid;
- result state inside practice route;
- no automatic scoring POST retry.

Router/DI tests:

- `/practice/pronunciation` renders new Pronunciation Home;
- new IPA routes parse IDs strictly;
- invalid route IDs do not call APIs with fabricated IDs;
- obsolete old routes do not instantiate old API-backed screens;
- Home/Practice CTAs do not navigate to old Dialogue/global History;
- production DI for migrated Pronunciation uses the new IPA repository/API;
- migrated presentation imports new IPA domain contract only.

Widget/rendered-state tests:

- Pronunciation Home normal and mastery failure;
- IPA Library loaded/empty/error/unknown type;
- IPA Detail with missing optional media/tip/history failure;
- Practice ready/permission/recording/recorded/submitting/failure/result;
- Rules list/detail;
- Minimal Pairs empty/loaded;
- Mastery unknown status;
- Bookmarks empty/loaded;
- 320x568, normal phone, `TextScaler` around 1.6, 1024x768.

Degraded contract tests:

- phoneme with no audio;
- phoneme with no video;
- phoneme with no pronunciation tip;
- example word without direct audio but with TTS fallback;
- example word without any playable audio;
- empty history;
- empty bookmarks;
- empty minimal pairs;
- unknown future phoneme type;
- unknown mastery status;
- missing optional result metrics;
- bookmark response ambiguity;
- malformed required identity field.

Placement regression tests are required if shared audio behavior changes.

## Physical-Device E2E

Run physical-device verification against the production backend with a safe
QA/test account. Normal practice, history, and bookmark mutations are acceptable
as ordinary supported user behavior. Do not manually modify backend database
records.

Record evidence for:

- authenticated user opens Pronunciation Home;
- IPA Library loads and filters;
- IPA Detail loads with examples and optional media;
- sample playback and TTS fallback behavior;
- record, playback, submit, and result for one real example;
- practice evidence: `exampleWordId`, recording format/MIME, HTTP status,
  `X-Request-ID`, backend file acceptance, and returned result fields;
- upload failure behavior if safely reproducible;
- bookmark real response shape;
- bookmark persistence after refresh;
- per-phoneme history update after practice;
- Rules list/detail;
- Minimal Pairs;
- Mastery;
- Bookmarks empty/non-empty;
- old Dialogue/global History routes absent from production UI.

Do not log auth tokens or raw private audio contents.

## Documentation Updates

After implementation, update product source-of-truth docs in the approved scope:

- `docs/product/PRODUCT.md`: record IPA-backed Pronunciation as verified,
  remove old global history/dialogue claims from production capability wording,
  and record Dialogue as blocked.
- `docs/product/USER_FLOWS.md`: replace old pronunciation exercise/dialogue
  flows with the verified IPA Library -> Detail -> Practice -> Result ->
  per-phoneme History flow, using evidence tiers.
- `docs/product/COMPONENTS.md`: update meaningful Pronunciation component
  families only if migration changes reusable families.

Do not broadly rewrite unrelated Auth, Placement, Goal Survey, Learning,
Profile, Settings, or App Onboarding docs.

## Runtime / Backend Unknowns

These unknowns must be verified during implementation and E2E, then handled
without inventing unsupported behavior:

- whether backend-provided audio URLs are public or bearer-protected;
- whether `/tts/stream` requires authenticated fetch and temp-file playback;
- real bookmark response key/shape;
- whether current WAV recorder output is accepted by production practice;
- real `scoreColor` value shape and whether it is semantic or arbitrary;
- exact live degraded media patterns for phonemes/examples;
- future Dialogue Pronunciation contract availability.

## Acceptance Criteria

- `/practice/pronunciation` opens the new IPA Pronunciation Home.
- Production Pronunciation uses only verified `/api/v1/ipa/phonemes/*`
  contracts.
- No production runtime path calls old `/api/v1/pronunciation/assess`,
  `/api/v1/pronunciation/dialogues`, or `/api/v1/pronunciation/attempts`.
- Dialogue Pronunciation has no production reachability and is documented as
  backend/product blocked.
- Old global pronunciation history is removed from production.
- Practice result is rendered as state inside the practice route, not a result
  route.
- Practice submission sends only `exampleWordId` and multipart `audio`.
- One explicit submit creates at most one active scoring POST.
- Recoverable upload failure preserves valid learner recording.
- Result rendering uses backend-returned fields only and invents no scoring,
  pass/fail, mastery, or CEFR semantics.
- Audio playback has one active owner per visible scope.
- Real audio -> verified TTS fallback -> unavailable gracefully is followed.
- Learner recording temp lifecycle and TTS temp lifecycle are separate.
- Optional media failures are non-fatal when core content is usable.
- Cache invalidation is scoped to affected history/mastery/detail/bookmark
  projections.
- Existing authenticated Dio/token/session behavior remains unchanged.
- Shared Placement recording/playback behavior remains unchanged.
- Automated tests cover happy, empty, degraded, error, route, DI, and migration
  boundaries.
- Physical-device E2E records real IPA contract evidence without logging tokens
  or raw audio.
