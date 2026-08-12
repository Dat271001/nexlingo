# Flutter Pronunciation Backend Integration Design

Date: 2026-07-15

## 1. Current-State Findings

The local Pronunciation Assessment Backend is reachable from this workspace at `http://localhost:8000`. `GET /health` returned `{"status":"ok","service":"pronunciation-backend"}`. The authoritative machine-readable contract used for this design is `http://localhost:8000/openapi.json`; the OpenAPI document was inspected from a temporary file and must not be committed.

The Flutter project already has the right feature-first Clean Architecture shape:

- `lib/features/pronunciation/domain` owns entities and repository interfaces.
- `lib/features/pronunciation/data` owns DTOs, Retrofit API code, data sources, and repository implementations.
- `lib/features/pronunciation/presentation` owns screens, widgets, and BLoC state.
- Shared app infrastructure already exists for `Result<T>`, `AppFailure`, Dio, Retrofit, `get_it`, `injectable`, `go_router`, localization, theme, responsive helpers, and shared loading/error/empty widgets.

The existing pronunciation implementation is partial. The local exercise repository, recording repository, playback repository, permission repository, base entities, exercise list entry point, practice route, and several widgets are reusable after correction. The assessment API and DTOs are incomplete against the real Backend contract. History and detail are missing. Upload progress and cancellation are declared but not wired. Several compile issues are already visible and must be fixed explicitly during implementation:

- `PronunciationPracticeBLoC` versus `PronunciationPracticeBloc`.
- Incorrect positional `Result.fold` usage where named callbacks are required.
- Shared `AppErrorState` calls missing required `title`.
- Shared `AppEmptyState` calls missing required `title`.
- Missing Dio registration.
- Missing Backend base-URL registration.
- Missing assessment API fields and headers.
- Missing history and detail API methods.
- Missing upload progress and cancellation wiring.

The repository has uncommitted user-owned work. Implementation must preserve unrelated changes and modify existing pronunciation files in place where appropriate.

## 2. Component Classification

Complete and reusable:

- `Result<T>` in `lib/core/error/result.dart`.
- `AppFailure` base type in `lib/core/error/app_failure.dart`.
- Feature-first directory layout.
- `go_router` shell and existing pronunciation route placement.
- Localization mechanism and generated l10n workflow.
- Theme, design tokens, and shared loading/error/empty widgets.
- Android microphone permission declaration: `android.permission.RECORD_AUDIO`.

Partially implemented:

- `BuildConfig` and `NetworkConfig`: the shape is usable, but development Backend base URL and runtime override behavior must be corrected.
- `DioFactory`: reusable, but a single Dio instance must be registered and configured with existing interceptors.
- `RequestIdInterceptor`: reusable after aligning the header name with `X-Request-ID` and keeping one request ID per HTTP request.
- `PronunciationExerciseRepository` and local exercise data source: reusable for local/demo exercise selection; exercise asset content should be preserved unless a separate product/content task approves edits.
- `PronunciationPracticeBloc`: useful starting point, but needs state-flow, naming, duplicate prevention, cancellation, retry/idempotency, playback completion, and recoverable-error fixes.
- Recording and playback repositories: useful abstractions, but need stronger lifecycle guards and cleanup behavior.
- Practice/result widgets: useful foundations, but must display only real Backend fields and support recoverable failures, upload cancellation, and all relevant result data.

Incorrect against the real Backend contract:

- `PronunciationAssessmentApi` omits optional `exercise_id`, `Idempotency-Key`, `X-Client-ID`, `X-Request-ID`, upload progress, cancel token, attempt history, and attempt detail.
- `AssessmentResponseDto` omits `probabilities`.
- `AssessmentModelDto` omits `dataFreezeVersion` and `scoreMappingVersion`.
- Current assessment repository creates a `CancelToken` but does not pass it to Dio/Retrofit.
- Current error mapping assumes a small set of errors and does not preserve stable Backend metadata such as retryability, attempt ID, and request ID.
- Current model-not-ready detection checks message text instead of a stable Backend code.
- Current UI hides recoverable upload failures behind a generic error screen, which breaks the preserved-recording workflow.

Missing:

- Stable client ID provider.
- Idempotency-key lifecycle tied to the current recorded-submission session.
- Backend attempt history domain entities, DTOs, repository methods, BLoC, route, and screen.
- Backend attempt detail domain entity, DTO, repository method, BLoC, route, and screen.
- Development-only Android cleartext HTTP configuration.
- Contract-focused tests for OpenAPI field mapping, errors, headers, progress, cancellation, idempotency, history, and detail.

Obsolete or duplicated:

- No second Dio, DI container, router, localization system, theme system, `Result<T>`, `AppFailure`, or pronunciation feature should be introduced.
- The current direct `String` base URL injection into generated DI is not acceptable because it can conflict with other string dependencies. Implementation should avoid unnamed raw `String` registrations.

## 3. Recommended Approach

Use Approach 1: repair and complete the existing pronunciation feature.

This preserves the current architecture and minimizes churn. The existing feature already has useful boundaries for exercises, recording, playback, permissions, assessment submission, routing, and widgets. Replacing the feature would duplicate working abstractions and risk unrelated regressions. An adapter-based migration is only needed where an existing boundary is currently too weak, such as upload cancellation/progress and idempotency-session handling.

The design intentionally does not add a second network client, second service locator, second router, second localization layer, second theme layer, second error hierarchy, second result monad, or second pronunciation feature.

## 4. Runtime Architecture and Boundaries

The required runtime architecture is:

```text
Flutter Mobile
  -> Backend Service
  -> AI Service
  -> Wav2Vec2 model
  -> PostgreSQL
```

Flutter Mobile calls the Backend only. Flutter must never:

- Call the AI Service directly.
- Know the AI Service URL.
- Connect to PostgreSQL.
- Perform model inference.
- Generate fake scores.
- Generate fake pronunciation classifications.

The feature remains layered as:

```text
Presentation -> Domain <- Data
```

Presentation owns BLoCs, screens, and widgets. Domain owns entities, repository interfaces, and use-case-level commands where useful. Data owns Retrofit APIs, DTOs, network request construction, storage-backed technical providers, and error mapping. DTOs do not leave the data layer. `DioException` does not reach BLoCs.

## 5. Backend Base URL and Environment Handling

There is exactly one configurable Backend base URL.

Development defaults:

- Android Emulator: `http://10.0.2.2:8000`
- Windows/Desktop and host-side tooling: override to `http://localhost:8000`
- Physical Android device: override to `http://<windows-host-lan-ip>:8000` without committing the LAN IP

Implementation must keep production transport configuration separate from development HTTP configuration. Release builds must not silently use `http://10.0.2.2:8000`. Production and staging should use non-local HTTPS URLs or fail fast through explicit build configuration if a production Backend URL has not been supplied.

The existing `BuildConfig`/`NetworkConfig` flow remains the single source of truth. The smallest acceptable implementation is:

- Keep the Backend URL in `BuildConfig` as the app-level Backend URL.
- Add a `--dart-define` override such as `NEXLINGO_BACKEND_BASE_URL`.
- Use development default `http://10.0.2.2:8000`.
- Register `NetworkConfig` and one Dio instance through existing `get_it`/`injectable` conventions.
- Configure Retrofit APIs to rely on the Dio base URL instead of injecting an unnamed raw `String`.

No Flutter code may introduce an AI Service URL or PostgreSQL URL.

## 6. Dependency Injection and Network Setup

The app should use one Dio instance created by the existing `DioFactory`.

The generated dependency setup must be corrected so pronunciation APIs and repositories can resolve their dependencies through `get_it`. The design preference is:

- Register runtime app configuration before generated dependency initialization, or provide it through a small, clearly scoped configuration abstraction consistent with existing app conventions.
- Register `NetworkConfig` from `BuildConfig`.
- Register a single Dio instance from `DioFactory.create(NetworkConfig)`.
- Attach existing interceptors where applicable, including request ID and safe logging.
- Keep authentication headers only where applicable. The current pronunciation Backend contract does not require authentication headers.
- Remove or avoid `gh<String>()` base URL resolution for Retrofit API construction.

If a named value is used instead of a config object, it must be explicitly named, for example `backendBaseUrl`. An unnamed raw `String` registration is not allowed.

## 7. Real OpenAPI Contract Mapping

### POST `/api/v1/pronunciation/assess`

Method: `POST`

Content type: `multipart/form-data`

Headers, sent by Mobile:

- `Idempotency-Key`
- `X-Client-ID`
- `X-Request-ID`

The OpenAPI document marks these headers optional, but the mobile implementation sends all three because the Backend supports idempotency, client correlation, and request correlation.

Multipart fields:

- `audio`: required. OpenAPI schema uses `contentMediaType: application/octet-stream`.
- `target_text`: required string.
- `exercise_id`: optional string or null.

Successful response, `200`, schema `AssessmentResponse`:

- `attemptId`: string UUID.
- `targetText`: string.
- `score`: integer.
- `classification`: enum string, one of `WRONG`, `NEARLY_CORRECT`, `CORRECT`.
- `confidence`: number.
- `probabilities`: `ProbabilitiesResponse`.
- `model`: `ModelResponse`.
- `createdAt`: date-time string.

`ProbabilitiesResponse` fields are strict and case-sensitive:

- `WRONG`: number.
- `NEARLY_CORRECT`: number.
- `CORRECT`: number.

`ModelResponse` fields:

- `name`: string.
- `version`: string.
- `dataFreezeVersion`: string.
- `scoreMappingVersion`: string.

Documented error responses:

- `400`: `ErrorResponse`.
- `413`: `ErrorResponse`.
- `415`: `ErrorResponse`.
- `503`: `ErrorResponse`.
- `504`: `ErrorResponse`.
- `422`: OpenAPI says `HTTPValidationError`.

Observed runtime note: a no-body `POST /assess` returned a stable object with `code: VALIDATION_ERROR`, `message`, `retryable`, `attempt_id`, and `request_id`. Implementation should parse OpenAPI camelCase fields and defensively accept the observed snake_case variants for error metadata.

### GET `/api/v1/pronunciation/attempts`

Method: `GET`

Query parameters, all optional according to OpenAPI:

- `page`
- `pageSize`
- `status`
- `classification`
- `exerciseId`
- `dateFrom`
- `dateTo`
- `sortBy`
- `sortDirection`

OpenAPI types these parameters as nullable strings. The mobile UI should produce valid values only. It should not generate unsupported pagination values. Invalid pagination responses must map to stable failure UI.

Successful response, `200`, schema `AttemptListResponse`:

- `items`: array of `AttemptListItemResponse`.
- `page`: integer.
- `pageSize`: integer.
- `totalItems`: integer.
- `totalPages`: integer.

`AttemptListItemResponse` fields:

- `attemptId`: string UUID.
- `exerciseId`: string or null.
- `targetText`: string.
- `status`: string.
- `score`: integer or null.
- `classification`: `WRONG`, `NEARLY_CORRECT`, `CORRECT`, or null.
- `confidence`: number or null.
- `modelVersion`: string or null.
- `failureCode`: string or null.
- `createdAt`: date-time string.
- `completedAt`: date-time string or null.

Observed current statuses include `COMPLETED` and `FAILED`. The UI must safely handle unknown future statuses.

Documented errors:

- `400`: `ErrorResponse`.
- `422`: `HTTPValidationError`.

Observed runtime code:

- `INVALID_PAGINATION`.

### GET `/api/v1/pronunciation/attempts/{attemptId}`

Method: `GET`

Path parameter:

- `attemptId`: required string.

Successful response, `200`, schema `AttemptDetailResponse`:

- `attemptId`: string UUID.
- `exerciseId`: string or null.
- `targetText`: string.
- `status`: string.
- `score`: integer or null.
- `classification`: `WRONG`, `NEARLY_CORRECT`, `CORRECT`, or null.
- `confidence`: number or null.
- `probabilities`: `ProbabilitiesResponse` or null.
- `model`: `ModelResponse` or null.
- `failureCode`: string or null.
- `failureMessage`: string or null.
- `failureRetryable`: boolean or null.
- `createdAt`: date-time string.
- `completedAt`: date-time string or null.

Documented errors:

- `404`: `ErrorResponse`.
- `422`: `HTTPValidationError`.

Observed runtime code:

- `ATTEMPT_NOT_FOUND`.

## 8. DTO and Domain Model Design

DTOs remain data-layer-only and map to domain entities.

Assessment DTOs must match the real success response:

- Keep `AssessmentResponseDto`.
- Add `ProbabilitiesResponseDto`.
- Complete `AssessmentModelDto` with `dataFreezeVersion` and `scoreMappingVersion`.
- Map DTOs into `AssessmentResult`, `AssessmentProbabilities`, and `AssessmentModel`.

History/detail DTOs must be added:

- `AttemptListResponseDto`.
- `AttemptListItemDto`.
- `AttemptDetailResponseDto`.

Domain entities should represent real Backend concepts:

- `AssessmentResult` for successful assessment.
- `AssessmentProbabilities` with `wrong`, `nearlyCorrect`, and `correct`.
- `AssessmentModel` with `name`, `version`, `dataFreezeVersion`, and `scoreMappingVersion`.
- `PronunciationAttemptSummary` for list rows.
- `PronunciationAttemptDetail` for detail view.
- `PronunciationAttemptStatus` for known statuses with an unknown-safe fallback.
- `PronunciationBackendError` or equivalent data-layer error metadata object before mapping to `AppFailure`.

No field absent from the actual API should be added as a displayed result. Word-level, phoneme-level, semantic scoring, and fake offline assessment are excluded.

## 9. Error Handling Design

OpenAPI is the primary contract, but it does not enumerate every stable Backend error code. Implementation must parse documented error shapes and support verified runtime codes:

- `MODEL_NOT_READY`.
- `AI_SERVICE_CONNECT_TIMEOUT`.
- `ATTEMPT_NOT_FOUND`.
- `INVALID_PAGINATION`.
- `VALIDATION_ERROR`.

The implementation must also defensively parse future stable Backend error codes. Unknown valid server errors map to a safe generic `AppFailure` while preserving safe message, retryable value when present, attempt ID when present, and request ID when present. Dio exceptions and raw Backend internals must not reach presentation.

Existing `AppFailure` may need a focused extension or metadata wrapper so pronunciation screens can distinguish recoverable backend states without creating a second error hierarchy. This extension must preserve the existing `AppFailure` system rather than replacing it.

Important behavior:

- `MODEL_NOT_READY`: preserve recording, show service preparing state, no fake score, no fake `WRONG`, allow retake, allow controlled retry according to idempotency policy.
- Timeout or unavailable state: preserve recording, explain that no result was confirmed, do not automatically resubmit, avoid duplicate inference.
- `REQUEST_IN_PROGRESS`: do not submit another AI request. Show stable processing state. If an attempt ID is present, allow controlled refresh via attempt detail. If no attempt ID is present, keep the recording and allow a controlled later retry without blind automatic resubmission.
- `ATTEMPT_NOT_FOUND`: show not-found detail state.
- `INVALID_PAGINATION`: show history error and keep pagination controls on supported values.
- Malformed Backend response: map to parsing failure and do not display partial or fake result.

## 10. Stable Client ID

Mobile sends one stable `X-Client-ID`.

Requirements:

- Generate once per app data lifetime.
- Persist with the existing safe local-storage mechanism.
- Do not generate per request.
- Do not use it for authentication.
- Do not display it to users.
- Do not include device-sensitive information.
- Allow reset when application data is cleared.

The client ID can be a random app-generated identifier stored in local storage. It should not contain device model, account, network, or hardware identifiers.

## 11. Request ID

Mobile sends a separate `X-Request-ID` for each HTTP request unless a future Backend contract explicitly requires preserving an incoming value.

The request ID is used only for correlation. It must not be used for:

- Idempotency.
- Authentication.
- User ownership.
- Local result lookup.

The existing `RequestIdInterceptor` should be reused and aligned with the verified header name `X-Request-ID`. Header comparison remains case-insensitive at the protocol level, but the implementation should use the contract spelling for clarity.

## 12. Idempotency Lifecycle

The `Idempotency-Key` belongs to the current recorded-submission session. It is not a global permanent key and is separate from `X-Request-ID` and `X-Client-ID`.

Policy:

- New recording: generate a new idempotency key.
- Explicit retake: discard the prior recording session and generate a new idempotency key for the new recording.
- Same preserved recording after an ambiguous timeout or unavailable result: reuse the original idempotency key so the Backend can replay or safely report the existing attempt instead of creating duplicate inference.
- Persisted failed attempt replayed by Backend for the same key: a genuine new assessment must use a new idempotency key.
- `REQUEST_IN_PROGRESS`: do not submit another AI request. If the Backend returns an attempt ID, use detail refresh. If it does not, keep a controlled retry path and never blind-loop.

The practice BLoC may own a private recorded-submission session object containing:

- Recorded audio file path and metadata.
- Idempotency key.
- Last request state.
- Optional attempt ID returned by Backend errors.
- Whether the last result was ambiguous or terminal.

This session must be cleared only after confirmed success, explicit discard, explicit retake, or safe feature cleanup where preserving the recording is no longer useful.

## 13. Recording and Playback Lifecycle

Target workflow:

```text
select exercise
-> view target sentence
-> request microphone permission
-> record
-> stop
-> preview
-> retake or submit
-> multipart upload
-> progress
-> Backend result or stable error
-> result display
-> history/detail
```

Recording behavior:

- Request microphone permission before recording.
- Prevent duplicate recording starts.
- Prevent duplicate stop events.
- Stop playback before recording starts.
- Do not allow playback during recording.
- Record to a file path and upload from that file path.
- Do not read the entire audio file into memory unnecessarily.
- Preserve temporary recordings after recoverable failures.
- Delete temporary recordings only after confirmed success, explicit discard, explicit retake, or safe cleanup.

Playback behavior:

- Play reference audio only when `referenceAudioUrl` is available.
- Stop reference playback before recording.
- Play preview only after a recording exists.
- Prevent recording while preview playback is active.
- Handle playback completion by returning to the recorded/ready state.

## 14. Assessment Submission

The assessment repository must construct the upload using:

- Audio file path via `MultipartFile.fromFile`.
- Correct filename from the local file path.
- MIME type from recorded audio format, currently `audio/wav` for the app-recorded WAV file.
- Multipart field names `audio`, `target_text`, and optional `exercise_id`.
- Headers `Idempotency-Key`, `X-Client-ID`, and `X-Request-ID`.
- Real `onSendProgress` wiring.
- `CancelToken` wiring.
- Timeout handling.
- Malformed-response handling.

The OpenAPI document does not enumerate supported audio formats, MIME types, or upload-size limits beyond `contentMediaType: application/octet-stream` on the `audio` field. The current app records WAV at 16 kHz mono. Backend errors such as unsupported audio, invalid audio, payload too large, or empty audio must be handled from returned stable error responses when they occur.

No automatic retry should occur after ambiguous timeout failures. Any retry must be user-controlled and follow the idempotency policy.

## 15. BLoC Boundaries

Do not create one oversized BLoC for practice, history, and detail. Use focused BLoCs:

- `PronunciationPracticeBloc`.
- `PronunciationHistoryBloc`.
- `PronunciationDetailBloc`.

This matches the project convention of focused presentation BLoCs and fixes the existing naming inconsistency by using `Bloc`, not `BLoC`, in class names and type references.

`PronunciationPracticeBloc` owns:

- Exercise loading.
- Permission check/request/open-settings result.
- Recording start, duration, amplitude, stop, cancel.
- Preview playback, pause/stop/completion.
- Retake/discard.
- Submission, progress, cancellation.
- Result and recoverable errors.
- Idempotency session lifecycle.
- Duplicate-event prevention.
- Stale-response prevention.
- Resource disposal.

`PronunciationHistoryBloc` owns:

- Query parameters.
- Initial load.
- Refresh.
- Pagination.
- Empty/error states.
- Invalid pagination failure handling.

`PronunciationDetailBloc` owns:

- Attempt detail loading.
- Success detail state.
- Not-found state.
- Error and retry.

History/detail BLoCs must not own recorder or player resources.

## 16. Practice State Flow

The complete practice flow should include these states or equivalent project-consistent states:

```text
initial
-> loadingExercise
-> ready
-> requestingPermission
-> permissionDenied
-> permissionPermanentlyDenied
-> recording
-> recorded
-> previewing
-> uploading
-> uploadCancelling
-> assessmentSuccess
-> recoverableError
-> modelNotReady
-> requestInProgress
-> terminalError
```

Events must cover:

- Load exercise.
- Request/check microphone permission.
- Open application settings.
- Start recording.
- Duration update.
- Amplitude update.
- Stop recording.
- Cancel recording.
- Play reference.
- Play preview.
- Pause/stop playback.
- Playback completed.
- Retake.
- Discard recording.
- Submit assessment.
- Upload progress update.
- Cancel upload.
- Retry same preserved recording after ambiguous failure.
- Start new assessment for the same preserved recording after a terminal persisted failure.
- Handle lifecycle interruption.

Prevention rules:

- No duplicate recording starts.
- No duplicate stop events.
- No playback during recording.
- No recording during playback.
- No submit without recording.
- No duplicate submit.
- No concurrent uploads.
- No stale responses updating a newer state.
- No plugin objects, Dio instances, controllers, widgets, or `BuildContext` in immutable state objects.

## 17. UI Design

Reuse existing theme, typography, colors, spacing, shared widgets, app bars, buttons, cards, localization, and responsive helpers.

Exercise list:

- Target sentence.
- Vietnamese translation when present.
- Difficulty when present.
- Loading state.
- Empty state.
- Error and retry.
- Open-practice action.

Practice screen:

- Target sentence.
- Translation.
- Reference audio when present.
- Permission state.
- Recording control.
- Duration.
- Lightweight amplitude visualization.
- Stop and cancel recording.
- Preview.
- Retake.
- Submit.
- Upload progress.
- Upload cancellation.
- Recoverable errors that preserve recording.
- Result display on success.

Result:

- Attempt ID.
- Target text.
- Real score.
- Real classification.
- Friendly explanation derived only from the real classification.
- Confidence as secondary information.
- Three real probabilities.
- Model name and model version.
- Data freeze version and score mapping version as secondary technical metadata if displayed.
- Created time.
- Retry/continue actions.

History:

- Generic label such as "Assessment history" for the local/demo environment.
- Do not describe history as secure user-owned history while Backend authentication and ownership isolation are absent.
- List real Backend attempts.
- Show status, score/classification when present, failure code when failed, created/completed times, and pagination controls.

Detail:

- Show all real detail fields returned by Backend.
- For failed attempts, show failure code/message/retryability and do not invent score/classification/probabilities/model.
- Show not-found state for `ATTEMPT_NOT_FOUND`.

## 18. Android Development Networking

Keep `android.permission.RECORD_AUDIO`.

Configure cleartext HTTP only for development builds when required for `http://10.0.2.2:8000`. Do not weaken release transport security globally.

The Android Emulator development base URL must be `http://10.0.2.2:8000`, not `localhost:8000`.

Production/release must not silently use the emulator development URL.

## 19. Routing

Reuse the existing `go_router` setup.

Existing routes:

- Exercise list: `/practice/pronunciation`.
- Practice: `/practice/pronunciation/:exerciseId`.

Add history and detail routes under the existing practice/pronunciation route hierarchy, for example:

- History: `/practice/pronunciation/history`.
- Detail: `/practice/pronunciation/attempts/:attemptId`.

Route names and exact paths can be adjusted during implementation to avoid route ambiguity with `:exerciseId`, but the final routing must remain inside the existing `AppRoutes` and `go_router` system.

## 20. Testing Strategy

Implementation must use TDD. Automated Flutter tests must not require a real Wav2Vec2 model. The running local Backend is used only for manual or dedicated integration verification.

Minimum coverage:

- OpenAPI JSON field mapping.
- Assessment response fields.
- Three strict probability keys: `WRONG`, `NEARLY_CORRECT`, `CORRECT`.
- Model metadata fields.
- Error DTO parsing.
- Unknown stable server errors.
- Runtime codes `MODEL_NOT_READY`, `AI_SERVICE_CONNECT_TIMEOUT`, `ATTEMPT_NOT_FOUND`, `INVALID_PAGINATION`, and `VALIDATION_ERROR`.
- `REQUEST_IN_PROGRESS`.
- Idempotency-key reuse and replacement policy.
- Stable client ID generation and persistence.
- Request ID generation.
- Multipart fields and headers.
- File-path upload.
- Progress and cancellation.
- Timeout behavior.
- Malformed response behavior.
- Practice BLoC transitions.
- Duplicate-event prevention.
- Stale-response prevention.
- History pagination.
- Detail success and not found.
- Widget rendering for important states.
- Temporary recording cleanup.

Repository-appropriate verification commands for implementation:

```powershell
fvm flutter pub get
fvm dart run build_runner build
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze
fvm flutter test
```

Also run localization generation, custom lint, widget tests, integration tests, or Android smoke tests when configured and relevant.

## 21. Resource Cleanup

Cleanup rules:

- Cancel duration and amplitude subscriptions when recording stops, is cancelled, or BLoC closes.
- Cancel playback subscriptions when BLoC/repository closes.
- Cancel upload through Dio `CancelToken` when the user cancels.
- Preserve recording after recoverable failures.
- Delete recording after confirmed success, explicit discard, explicit retake, or safe feature cleanup.
- Never delete the recording immediately after timeout, unavailable, model-not-ready, or request-in-progress errors.
- Dispose plugin resources according to ownership. A singleton repository that owns a plugin object must not be disposed by a short-lived BLoC unless ownership is changed.

## 22. Scope Exclusions

Do not implement:

- AI inference in Flutter.
- Direct AI Service access.
- PostgreSQL access.
- Authentication.
- Secure multi-user history.
- Word-level scoring.
- Phoneme-level scoring.
- Fake offline assessment.
- Fake score/classification generation.
- Unrelated application refactoring.
- Kiro files or workflows.

Do not read, create, update, or depend on `.kiro/`, `.kiro/specs/`, Kiro `requirements.md`, Kiro `design.md`, or Kiro `tasks.md`.

## 23. File Impact

Expected implementation areas:

- `lib/core/config/build_config.dart`
- `lib/core/network/network_config.dart`
- `lib/core/network/dio_factory.dart`
- `lib/core/network/interceptors/request_id_interceptor.dart`
- `lib/core/storage/` or an existing storage-adjacent location for stable client ID
- `lib/app/di/modules/network_module.dart`
- `lib/app/di/injection.config.dart` generated by build_runner
- `lib/bootstrap.dart`
- `lib/app/router/app_router.dart`
- `android/app/src/development/` or equivalent development-only Android network security configuration
- `android/app/src/main/AndroidManifest.xml` only if needed for safe manifest references
- `lib/features/pronunciation/data/api/`
- `lib/features/pronunciation/data/dto/`
- `lib/features/pronunciation/data/repositories/`
- `lib/features/pronunciation/domain/entities/`
- `lib/features/pronunciation/domain/repositories/`
- `lib/features/pronunciation/presentation/bloc/`
- `lib/features/pronunciation/presentation/screens/`
- `lib/features/pronunciation/presentation/widgets/`
- `lib/l10n/arb/app_en.arb`
- `lib/l10n/arb/app_vi.arb`
- Generated localization files
- `test/features/pronunciation/`
- Existing relevant core/network/config tests

The later implementation plan must include exact file paths and exact tasks. It must call out the compile fixes listed in this spec as explicit tasks, not as vague cleanup.

## 24. Contract Gaps and Remaining Uncertainties

The OpenAPI contract is authoritative for field names and response schemas, but it currently does not enumerate:

- All stable Backend error codes.
- Supported audio formats.
- MIME type allow-list.
- Upload-size limits.
- Complete status enum for attempts.
- Exact sort values for history.

The implementation must not invent these values. It should use verified values where observed, parse unknown stable codes safely, and present generic safe UI for unknown statuses or errors. If Backend later exposes these values in OpenAPI, Flutter should update DTO validation and UI filters to match the new contract.

## 25. Approval Summary

Approved approach: repair and complete the existing pronunciation feature.

Key decisions:

- Preserve existing app infrastructure.
- Use one Backend base URL.
- Default development Android Emulator URL is `http://10.0.2.2:8000`.
- Avoid unnamed raw `String` base URL injection.
- Mobile calls Backend only.
- Use exact multipart fields `audio`, `target_text`, and optional `exercise_id`.
- Send `Idempotency-Key`, `X-Client-ID`, and `X-Request-ID`.
- Store stable client ID locally and separately from auth.
- Scope idempotency keys to recorded-submission sessions.
- Split practice, history, and detail into focused BLoCs.
- Preserve recordings after recoverable failures.
- Implement history/detail from Backend contracts without claiming secure personal history.
- Configure development cleartext HTTP without weakening release transport security.
- Use TDD for implementation.
