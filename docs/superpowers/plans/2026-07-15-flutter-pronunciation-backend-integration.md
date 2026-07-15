# Flutter Pronunciation Backend Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Complete the existing Flutter pronunciation-assessment feature and integrate it with the locally running Backend API without adding duplicate app infrastructure.

**Architecture:** Repair the current feature-first Clean Architecture implementation. Mobile calls only the Backend through the existing Dio/Retrofit stack; data-layer DTOs map to domain entities; BLoCs own presentation state and never see Dio, plugin objects, widgets, or `BuildContext`.

**Tech Stack:** Flutter 3.44.2 through FVM, Dart 3.12.2, `flutter_bloc`, `bloc_concurrency`, Dio 5.9.2, Retrofit 4.9.2, `get_it`, `injectable`, `json_serializable`, `record`, `just_audio`, `permission_handler`, `flutter_secure_storage`, `go_router`, Flutter gen-l10n.

## Global Constraints

- Use the approved spec at `docs/superpowers/specs/2026-07-15-flutter-pronunciation-backend-integration-design.md`.
- Do not modify Backend or AI Service source code.
- Do not read, create, update, or depend on `.kiro/`, `.kiro/specs/`, Kiro `requirements.md`, Kiro `design.md`, or Kiro `tasks.md`.
- Do not create a second Dio client, Retrofit stack, service locator, router, localization system, theme system, error hierarchy, `Result<T>`, or pronunciation feature.
- Mobile calls Backend only; do not add AI Service or PostgreSQL URLs to Flutter.
- Keep exactly one configurable Backend base URL.
- Development Android Emulator Backend URL is `http://10.0.2.2:8000`.
- Support `--dart-define=NEXLINGO_BACKEND_BASE_URL=...` for Windows/Desktop, physical devices, and other development environments.
- Release builds must not silently use `http://10.0.2.2:8000`.
- Use multipart fields exactly: `audio`, `target_text`, optional `exercise_id`.
- Send headers exactly: `Idempotency-Key`, `X-Client-ID`, `X-Request-ID`.
- Keep `Idempotency-Key`, `X-Client-ID`, and `X-Request-ID` separate.
- Preserve recordings after recoverable failures including `MODEL_NOT_READY`, timeouts, service unavailable, and `REQUEST_IN_PROGRESS`.
- Do not generate fake scores, fake classifications, word-level feedback, or phoneme-level feedback.
- Use TDD for every production-code task.
- Use FVM for Flutter commands.
- Do not commit downloaded OpenAPI files, audio recordings, local LAN IPs, or credentials.
- Preserve unrelated dirty worktree changes.

---

## Verified Backend Contract Notes For Implementers

Source of truth: `curl.exe http://localhost:8000/openapi.json`.

Additional runtime probes performed against the local Backend during planning:

- `GET /health` returns `{"status":"ok","service":"pronunciation-backend"}`.
- `GET /api/v1/pronunciation/attempts?page=1&pageSize=1` returns a valid page.
- Default page size is observed as `20`.
- Page size range accepted by runtime probes is `1..100`; `0`, `101`, and `1000` return `INVALID_PAGINATION`.
- `sortBy=createdAt` and `sortBy=completedAt` with `sortDirection=asc|desc` are accepted.
- `sortBy=score`, `sortBy=status`, unknown `sortBy`, and unknown `sortDirection` return `INVALID_PAGINATION`.
- `status=COMPLETED` and `status=FAILED` are accepted; unknown status returns `INVALID_PAGINATION`.
- `classification=WRONG|NEARLY_CORRECT|CORRECT` is accepted; unknown classification returns `INVALID_PAGINATION`.
- ISO `dateFrom`/`dateTo` values are accepted; invalid date strings return `INVALID_PAGINATION`.
- No-body assessment returns `422` with `{"code":"VALIDATION_ERROR","message":"Invalid request.","retryable":null,"attempt_id":null,"request_id":null}`.
- Uploading `text/plain` returns `415` with `{"code":"UNSUPPORTED_AUDIO","message":"Unsupported audio format."}`.
- Uploading empty `audio/wav` returns `400` with `{"code":"EMPTY_AUDIO","message":"Audio file is empty."}`.
- Uploading tiny invalid `audio/wav` and `audio/mpeg` currently reaches service availability handling and can return `ASSESSMENT_UNAVAILABLE` with camelCase `attemptId` and `requestId`.
- OpenAPI does not publish a maximum upload size, full MIME allow-list, full audio extension list, full attempt status enum, or full stable error-code enum.
- Mobile records and uploads app-generated WAV only: `audio/wav`, 16 kHz, mono. Treat this as client UX policy, not as a complete API truth.

## File Structure

### Core and App Infrastructure

- Modify `lib/core/config/build_config.dart`: one Backend base URL with `NEXLINGO_BACKEND_BASE_URL` override.
- Modify `lib/core/network/network_config.dart`: keep timeout config and add upload timeout values only if needed by tests.
- Modify `lib/core/network/dio_factory.dart`: create one Dio instance and leave response handling JSON-based.
- Modify `lib/core/network/interceptors/request_id_interceptor.dart`: use `X-Request-ID` and injectable request ID factory.
- Modify `lib/core/constants/storage_keys.dart`: add `pronunciationClientId`.
- Create `lib/core/storage/client_id_store.dart`: persisted stable client ID.
- Modify `lib/app/di/modules/network_module.dart`: register `NetworkConfig`, Dio, and request ID interceptor.
- Modify `lib/app/di/modules/storage_module.dart`: expose `ClientIdStore`.
- Modify `lib/app/di/injection.config.dart`: generated by build_runner.
- Modify `lib/bootstrap.dart`: register `AppConfig` before generated dependencies.

### Pronunciation Data and Domain

- Modify `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`: exact Retrofit endpoints, headers, progress, cancellation.
- Modify generated `lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart` through build_runner.
- Modify `lib/features/pronunciation/data/dto/assessment_model_dto.dart`.
- Modify `lib/features/pronunciation/data/dto/assessment_response_dto.dart`.
- Create `lib/features/pronunciation/data/dto/probabilities_response_dto.dart`.
- Create `lib/features/pronunciation/data/dto/attempt_list_response_dto.dart`.
- Create `lib/features/pronunciation/data/dto/attempt_list_item_dto.dart`.
- Create `lib/features/pronunciation/data/dto/attempt_detail_response_dto.dart`.
- Create `lib/features/pronunciation/data/dto/pronunciation_error_response_dto.dart`.
- Create generated DTO files through build_runner.
- Modify `lib/features/pronunciation/domain/entities/assessment_model.dart`.
- Modify `lib/features/pronunciation/domain/entities/assessment_result.dart`.
- Create `lib/features/pronunciation/domain/entities/assessment_probabilities.dart`.
- Create `lib/features/pronunciation/domain/entities/pronunciation_attempt_status.dart`.
- Create `lib/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart`.
- Create `lib/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart`.
- Create `lib/features/pronunciation/domain/entities/pronunciation_failure_details.dart`.
- Create `lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart`.
- Modify `lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart`.
- Create `lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart`.
- Modify `lib/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart`.
- Create `lib/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart`.
- Modify `lib/features/pronunciation/data/repositories/audio_recording_repository_impl.dart`.
- Modify `lib/features/pronunciation/data/repositories/audio_playback_repository_impl.dart`.

### Pronunciation Presentation

- Modify `lib/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart`.
- Modify `lib/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart`.
- Modify `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_history_event.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_history_state.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart`.
- Create `lib/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart`.
- Modify `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`.
- Modify `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`.
- Create `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart`.
- Create `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart`.
- Modify `lib/features/pronunciation/presentation/widgets/assessment_result_card.dart`.
- Modify `lib/features/pronunciation/presentation/widgets/recording_controls.dart`.
- Create `lib/features/pronunciation/presentation/widgets/recoverable_error_panel.dart`.
- Create `lib/features/pronunciation/presentation/widgets/upload_progress_panel.dart`.
- Create `lib/features/pronunciation/presentation/widgets/attempt_summary_tile.dart`.
- Create `lib/features/pronunciation/presentation/widgets/attempt_detail_card.dart`.
- Modify `lib/app/router/app_router.dart`.
- Modify `lib/l10n/arb/app_en.arb`.
- Modify `lib/l10n/arb/app_vi.arb`.
- Regenerate `lib/l10n/generated/app_localizations*.dart`.

### Android

- Create `android/app/src/development/AndroidManifest.xml`.
- Create `android/app/src/development/res/xml/development_network_security_config.xml`.
- Leave `android/app/src/main/AndroidManifest.xml` microphone permission in place.

### Tests

- Modify `test/widget_test.dart`.
- Create `test/core/config/build_config_test.dart`.
- Create `test/core/network/request_id_interceptor_test.dart`.
- Create `test/core/storage/client_id_store_test.dart`.
- Create `test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart`.
- Modify `test/features/pronunciation/data/dto/assessment_response_dto_test.dart`.
- Create `test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart`.
- Create `test/features/pronunciation/data/dto/attempt_dto_test.dart`.
- Modify `test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart`.
- Create `test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart`.
- Modify `test/features/pronunciation/data/repositories/audio_recording_repository_impl_test.dart`.
- Modify `test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart`.
- Create `test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart`.
- Create `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart`.
- Create `test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart`.
- Create `test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart`.
- Create `test/features/pronunciation/presentation/widgets/pronunciation_practice_screen_test.dart`.
- Create `test/features/pronunciation/presentation/widgets/pronunciation_history_screen_test.dart`.
- Create `test/features/pronunciation/presentation/widgets/pronunciation_attempt_detail_screen_test.dart`.
- Create `test/android/development_networking_test.dart`.

## Shared Interfaces To Implement

```dart
// lib/core/storage/client_id_store.dart
typedef ClientIdFactory = String Function();

abstract interface class ClientIdStore {
  Future<String> readOrCreateClientId();
  Future<void> clearClientId();
}

final class SecureClientIdStore implements ClientIdStore {
  SecureClientIdStore(this._storage, {ClientIdFactory? idFactory});
}
```

```dart
// lib/features/pronunciation/domain/entities/assessment_probabilities.dart
final class AssessmentProbabilities {
  const AssessmentProbabilities({
    required this.wrong,
    required this.nearlyCorrect,
    required this.correct,
  });

  final double wrong;
  final double nearlyCorrect;
  final double correct;
}
```

```dart
// lib/features/pronunciation/domain/entities/assessment_model.dart
final class AssessmentModel {
  const AssessmentModel({
    required this.name,
    required this.version,
    required this.dataFreezeVersion,
    required this.scoreMappingVersion,
  });

  final String name;
  final String version;
  final String dataFreezeVersion;
  final String scoreMappingVersion;
}
```

```dart
// lib/features/pronunciation/domain/entities/assessment_result.dart
final class AssessmentResult {
  const AssessmentResult({
    required this.attemptId,
    required this.targetText,
    required this.score,
    required this.classification,
    required this.confidence,
    required this.probabilities,
    required this.model,
    required this.createdAt,
  });

  final String attemptId;
  final String targetText;
  final int score;
  final PronunciationClassification classification;
  final double confidence;
  final AssessmentProbabilities probabilities;
  final AssessmentModel model;
  final DateTime createdAt;
}
```

```dart
// lib/features/pronunciation/domain/entities/pronunciation_attempt_status.dart
enum PronunciationAttemptStatus {
  completed,
  failed,
  processing,
  unknown;

  static PronunciationAttemptStatus fromApiString(String value);

  String get labelKey;
}
```

```dart
// lib/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart
final class PronunciationAttemptSummary {
  const PronunciationAttemptSummary({
    required this.attemptId,
    required this.targetText,
    required this.status,
    required this.createdAt,
    this.exerciseId,
    this.score,
    this.classification,
    this.confidence,
    this.modelVersion,
    this.failureCode,
    this.completedAt,
  });

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final PronunciationAttemptStatus status;
  final int? score;
  final PronunciationClassification? classification;
  final double? confidence;
  final String? modelVersion;
  final String? failureCode;
  final DateTime createdAt;
  final DateTime? completedAt;
}
```

```dart
// lib/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart
final class PronunciationAttemptDetail {
  const PronunciationAttemptDetail({
    required this.attemptId,
    required this.targetText,
    required this.status,
    required this.createdAt,
    this.exerciseId,
    this.score,
    this.classification,
    this.confidence,
    this.probabilities,
    this.model,
    this.failureCode,
    this.failureMessage,
    this.failureRetryable,
    this.completedAt,
  });

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final PronunciationAttemptStatus status;
  final int? score;
  final PronunciationClassification? classification;
  final double? confidence;
  final AssessmentProbabilities? probabilities;
  final AssessmentModel? model;
  final String? failureCode;
  final String? failureMessage;
  final bool? failureRetryable;
  final DateTime createdAt;
  final DateTime? completedAt;
}
```

```dart
// lib/features/pronunciation/domain/entities/pronunciation_failure_details.dart
final class PronunciationFailureDetails {
  const PronunciationFailureDetails({
    required this.code,
    required this.message,
    this.retryable,
    this.attemptId,
    this.requestId,
  });

  final String code;
  final String message;
  final bool? retryable;
  final String? attemptId;
  final String? requestId;

  bool get preservesRecording;
  bool get isModelNotReady;
  bool get isRequestInProgress;
}
```

```dart
// lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart
enum SubmissionFailureDisposition {
  none,
  ambiguousRetrySameKey,
  terminalRetryNewKey,
  requestInProgress,
}

final class PronunciationSubmissionSession {
  const PronunciationSubmissionSession({
    required this.recordedAudio,
    required this.idempotencyKey,
    this.attemptId,
    this.failureDisposition = SubmissionFailureDisposition.none,
  });

  final RecordedAudio recordedAudio;
  final String idempotencyKey;
  final String? attemptId;
  final SubmissionFailureDisposition failureDisposition;

  PronunciationSubmissionSession withAttemptId(String attemptId);
  PronunciationSubmissionSession withFailureDisposition(
    SubmissionFailureDisposition disposition,
  );
}
```

```dart
// lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart
final class AssessmentSubmissionCommand {
  const AssessmentSubmissionCommand({
    required this.targetText,
    required this.audio,
    required this.idempotencyKey,
    required this.clientId,
    required this.requestId,
    this.exerciseId,
    this.cancelToken,
    this.onProgress,
  });

  final String targetText;
  final RecordedAudio audio;
  final String idempotencyKey;
  final String clientId;
  final String requestId;
  final String? exerciseId;
  final CancelToken? cancelToken;
  final void Function(double progress)? onProgress;
}

abstract interface class PronunciationAssessmentRepository {
  Future<Result<AssessmentResult>> assessPronunciation(
    AssessmentSubmissionCommand command,
  );
}
```

```dart
// lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart
enum AttemptSortBy { createdAt, completedAt }
enum SortDirection { asc, desc }

final class PronunciationAttemptQuery {
  const PronunciationAttemptQuery({
    this.page = 1,
    this.pageSize = 20,
    this.status,
    this.classification,
    this.exerciseId,
    this.dateFrom,
    this.dateTo,
    this.sortBy = AttemptSortBy.createdAt,
    this.sortDirection = SortDirection.desc,
  });

  final int page;
  final int pageSize;
  final PronunciationAttemptStatus? status;
  final PronunciationClassification? classification;
  final String? exerciseId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final AttemptSortBy sortBy;
  final SortDirection sortDirection;
}

final class PronunciationAttemptPage {
  const PronunciationAttemptPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  final List<PronunciationAttemptSummary> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;
}

abstract interface class PronunciationAttemptRepository {
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  );

  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId);
}
```

## Task 1: Baseline Compile Repair

**Files:**
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`
- Test: existing analyzer and focused tests

**Interfaces:**
- Consumes: existing `Result<T>.fold({required onSuccess, required onFailure})`.
- Produces: codebase compiles far enough for subsequent TDD tasks.

- [ ] **Step 1: Run focused baseline commands and capture current failures**

Run:

```powershell
fvm flutter analyze
```

Expected: FAIL before this task is implemented with errors including `PronunciationPracticeBLoC`, missing `title` arguments for shared state widgets, and incorrect `Result.fold` usage.

- [ ] **Step 2: Fix BLoC type name references**

In `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`, replace every `PronunciationPracticeBLoC` reference with:

```dart
PronunciationPracticeBloc
```

Keep the provider creation as:

```dart
BlocProvider(
  create: (context) =>
      getIt<PronunciationPracticeBloc>()..add(LoadExercise(exerciseId)),
  child: const _PracticeScreenContent(),
)
```

- [ ] **Step 3: Fix `Result.fold` named callbacks**

In `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`, change the exercise load fold to:

```dart
result.fold(
  onSuccess: (exercises) {
    setState(() {
      _exercises = exercises;
      _isLoading = false;
    });
  },
  onFailure: (failure) {
    setState(() {
      _error = failure.message;
      _isLoading = false;
    });
  },
);
```

- [ ] **Step 4: Fix shared error and empty widget calls**

Use the existing l10n keys for titles. The exact pattern in pronunciation screens is:

```dart
return AppErrorState(
  title: l10n.errorUnexpected,
  message: _error!,
  onRetry: _loadExercises,
);
```

For empty state:

```dart
return AppEmptyState(
  title: l10n.noExercisesAvailable,
  message: l10n.selectExercise,
);
```

For practice screen generic errors:

```dart
return AppErrorState(
  title: l10n.errorUnexpected,
  message: state.failure?.message ?? l10n.errorUnexpected,
  onRetry: () {
    final exercise = state.exercise;
    if (exercise != null) {
      context.read<PronunciationPracticeBloc>().add(LoadExercise(exercise.id));
    }
  },
);
```

- [ ] **Step 5: Run focused analyzer**

Run:

```powershell
fvm flutter analyze
```

Expected: baseline pronunciation compile errors from this task are gone. Other failures caused by later missing pronunciation contracts may remain until subsequent tasks.

- [ ] **Step 6: Commit**

```powershell
git add lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart
git commit -m "fix: repair pronunciation compile baseline"
```

## Task 2: Backend Configuration, Dio, and DI

**Files:**
- Modify: `lib/core/config/build_config.dart`
- Modify: `lib/core/network/interceptors/request_id_interceptor.dart`
- Modify: `lib/app/di/modules/network_module.dart`
- Modify: `lib/bootstrap.dart`
- Modify generated: `lib/app/di/injection.config.dart`
- Test: `test/core/config/build_config_test.dart`
- Test: `test/core/network/request_id_interceptor_test.dart`
- Test: `test/widget_test.dart`

**Interfaces:**
- Consumes: `AppConfig`, `BuildConfig`, `NetworkConfig`, `DioFactory`.
- Produces:
  - `BuildConfig.forEnvironment(Environment environment)`
  - `RequestIdInterceptor({RequestIdFactory? requestIdFactory})`
  - registered `AppConfig`, `NetworkConfig`, and one `Dio`.

- [ ] **Step 1: Write failing config tests**

Create `test/core/config/build_config_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

void main() {
  group('BuildConfig', () {
    test('development defaults to Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.development);

      expect(config.baseUrl, 'http://10.0.2.2:8000');
      expect(config.environment, Environment.development);
    });

    test('staging does not use Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.staging);

      expect(config.baseUrl, isNot('http://10.0.2.2:8000'));
      expect(config.baseUrl, startsWith('https://'));
    });

    test('production does not use Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.production);

      expect(config.baseUrl, isNot('http://10.0.2.2:8000'));
      expect(config.baseUrl, startsWith('https://'));
    });
  });
}
```

Update `test/widget_test.dart` to expect the local development Backend:

```dart
expect(config.baseUrl, 'http://10.0.2.2:8000');
```

- [ ] **Step 2: Write failing request ID interceptor test**

Create `test/core/network/request_id_interceptor_test.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';

void main() {
  test('adds X-Request-ID when absent', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..interceptors.add(
        RequestIdInterceptor(requestIdFactory: () => 'request-1'),
      );
    final adapter = _CapturingAdapter();
    dio.httpClientAdapter = adapter;

    await dio.get<void>('/ping');

    expect(adapter.lastHeaders['X-Request-ID'], 'request-1');
  });

  test('preserves existing X-Request-ID', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..interceptors.add(
        RequestIdInterceptor(requestIdFactory: () => 'generated'),
      );
    final adapter = _CapturingAdapter();
    dio.httpClientAdapter = adapter;

    await dio.get<void>(
      '/ping',
      options: Options(headers: <String, Object?>{'X-Request-ID': 'existing'}),
    );

    expect(adapter.lastHeaders['X-Request-ID'], 'existing');
  });
}

final class _CapturingAdapter extends HttpClientAdapter {
  Map<String, dynamic> lastHeaders = const <String, dynamic>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastHeaders = Map<String, dynamic>.from(options.headers);
    return ResponseBody.fromString('{}', 200);
  }

  @override
  void close({bool force = false}) {}
}
```

- [ ] **Step 3: Run failing tests**

Run:

```powershell
fvm flutter test test/core/config/build_config_test.dart test/core/network/request_id_interceptor_test.dart test/widget_test.dart
```

Expected: FAIL because development still uses the old sample API URL and `RequestIdInterceptor` still uses `x-request-id` with no injectable factory.

- [ ] **Step 4: Implement BuildConfig override and safe defaults**

Modify `lib/core/config/build_config.dart`:

```dart
import 'package:nexlingo/core/config/environment.dart';

final class BuildConfig {
  const BuildConfig({required this.environment, required this.baseUrl});

  static const String backendBaseUrlDefine = 'NEXLINGO_BACKEND_BASE_URL';
  static const String _backendBaseUrlOverride =
      String.fromEnvironment(backendBaseUrlDefine);

  factory BuildConfig.forEnvironment(Environment environment) {
    final override = _backendBaseUrlOverride.trim();
    if (override.isNotEmpty) {
      return BuildConfig(environment: environment, baseUrl: override);
    }
    final baseUrl = switch (environment) {
      Environment.development => 'http://10.0.2.2:8000',
      Environment.staging => 'https://api.staging.nexlingo.example',
      Environment.production => 'https://api.nexlingo.example',
    };
    return BuildConfig(environment: environment, baseUrl: baseUrl);
  }

  final Environment environment;
  final String baseUrl;
}
```

- [ ] **Step 5: Implement request ID factory**

Modify `lib/core/network/interceptors/request_id_interceptor.dart`:

```dart
import 'package:dio/dio.dart';

typedef RequestIdFactory = String Function();

final class RequestIdInterceptor extends Interceptor {
  RequestIdInterceptor({RequestIdFactory? requestIdFactory})
      : _requestIdFactory = requestIdFactory ?? _defaultRequestId;

  static const String headerName = 'X-Request-ID';

  final RequestIdFactory _requestIdFactory;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent(headerName, _requestIdFactory);
    handler.next(options);
  }

  static String _defaultRequestId() {
    final micros = DateTime.now().microsecondsSinceEpoch;
    return 'req-$micros';
  }
}
```

- [ ] **Step 6: Register app config, NetworkConfig, and one Dio**

Modify `lib/bootstrap.dart` before `configureGeneratedDependencies()`:

```dart
      if (getIt.isRegistered<AppConfig>()) {
        await getIt.unregister<AppConfig>();
      }
      getIt.registerSingleton<AppConfig>(config);
      configureGeneratedDependencies();
```

Modify `lib/app/di/modules/network_module.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/dio_factory.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';

@module
abstract class NetworkModule {
  DioFactory get dioFactory => const DioFactory();

  @lazySingleton
  NetworkConfig networkConfig(AppConfig config) {
    return NetworkConfig(baseUrl: config.buildConfig.baseUrl);
  }

  @lazySingleton
  RequestIdInterceptor get requestIdInterceptor => RequestIdInterceptor();

  @lazySingleton
  AppLogger get appLogger => const NoopAppLogger();

  @lazySingleton
  SafeLoggingInterceptor safeLoggingInterceptor(AppLogger logger) {
    return SafeLoggingInterceptor(logger);
  }

  @lazySingleton
  Dio dio(
    DioFactory factory,
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
  ) {
    return factory.create(config)
      ..interceptors.addAll(<Interceptor>[
        requestIdInterceptor,
        safeLoggingInterceptor,
      ]);
  }
}
```

- [ ] **Step 7: Regenerate DI**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and `lib/app/di/injection.config.dart` includes `AppConfig`, `NetworkConfig`, `Dio`, `RequestIdInterceptor`, `AppLogger`, and `SafeLoggingInterceptor` registrations without `gh<String>()` for pronunciation API base URL.

- [ ] **Step 8: Run tests**

Run:

```powershell
fvm flutter test test/core/config/build_config_test.dart test/core/network/request_id_interceptor_test.dart test/widget_test.dart
```

Expected: PASS.

- [ ] **Step 9: Commit**

```powershell
git add lib/core/config/build_config.dart lib/core/network/interceptors/request_id_interceptor.dart lib/app/di/modules/network_module.dart lib/bootstrap.dart lib/app/di/injection.config.dart test/core/config/build_config_test.dart test/core/network/request_id_interceptor_test.dart test/widget_test.dart
git commit -m "feat: wire backend network configuration"
```

## Task 3: Stable Client ID and Submission Idempotency

**Files:**
- Modify: `lib/core/constants/storage_keys.dart`
- Create: `lib/core/storage/client_id_store.dart`
- Modify: `lib/app/di/modules/storage_module.dart`
- Modify generated: `lib/app/di/injection.config.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart`
- Test: `test/core/storage/client_id_store_test.dart`
- Test: `test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart`

**Interfaces:**
- Consumes: `FlutterSecureStorage`, `StorageKeys`.
- Produces: `ClientIdStore`, `SecureClientIdStore`, `PronunciationSubmissionSession`.

- [ ] **Step 1: Write failing client ID tests**

Create `test/core/storage/client_id_store_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  test('creates and reuses stable client ID', () async {
    const secureStorage = FlutterSecureStorage();
    var count = 0;
    final store = SecureClientIdStore(
      secureStorage,
      idFactory: () => 'client-${++count}',
    );

    final first = await store.readOrCreateClientId();
    final second = await store.readOrCreateClientId();

    expect(first, 'client-1');
    expect(second, 'client-1');
    expect(count, 1);
  });

  test('clears client ID when app data reset path calls clearClientId', () async {
    const secureStorage = FlutterSecureStorage();
    final store = SecureClientIdStore(
      secureStorage,
      idFactory: () => 'client-reset',
    );
    await store.readOrCreateClientId();

    await store.clearClientId();

    expect(await secureStorage.read(key: StorageKeys.pronunciationClientId), isNull);
  });
}
```

- [ ] **Step 2: Write failing idempotency session tests**

Create `test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_submission_session.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

void main() {
  final audio = RecordedAudio(
    filePath: 'recording.wav',
    duration: const Duration(seconds: 2),
    format: AudioFormat.standard(),
  );

  test('keeps idempotency key for same preserved recording', () {
    final session = PronunciationSubmissionSession(
      recordedAudio: audio,
      idempotencyKey: 'key-1',
    );

    final retry = session.withFailureDisposition(
      SubmissionFailureDisposition.ambiguousRetrySameKey,
    );

    expect(retry.idempotencyKey, 'key-1');
    expect(retry.recordedAudio.filePath, 'recording.wav');
  });

  test('stores request in progress attempt ID', () {
    final session = PronunciationSubmissionSession(
      recordedAudio: audio,
      idempotencyKey: 'key-1',
    ).withAttemptId('attempt-1').withFailureDisposition(
      SubmissionFailureDisposition.requestInProgress,
    );

    expect(session.attemptId, 'attempt-1');
    expect(
      session.failureDisposition,
      SubmissionFailureDisposition.requestInProgress,
    );
  });
}
```

- [ ] **Step 3: Run failing tests**

Run:

```powershell
fvm flutter test test/core/storage/client_id_store_test.dart test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart
```

Expected: FAIL because files do not exist.

- [ ] **Step 4: Implement storage key and client ID store**

Modify `lib/core/constants/storage_keys.dart`:

```dart
abstract final class StorageKeys {
  static const String tokenPair = 'auth.token_pair';
  static const String onboardingCompleted = 'onboarding.completed';
  static const String themeMode = 'settings.theme_mode';
  static const String localeCode = 'settings.locale_code';
  static const String pronunciationClientId = 'pronunciation.client_id';
}
```

Create `lib/core/storage/client_id_store.dart`:

```dart
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';

typedef ClientIdFactory = String Function();

abstract interface class ClientIdStore {
  Future<String> readOrCreateClientId();
  Future<void> clearClientId();
}

final class SecureClientIdStore implements ClientIdStore {
  SecureClientIdStore(this._storage, {ClientIdFactory? idFactory})
      : _idFactory = idFactory ?? _generateClientId;

  final FlutterSecureStorage _storage;
  final ClientIdFactory _idFactory;

  @override
  Future<void> clearClientId() {
    return _storage.delete(key: StorageKeys.pronunciationClientId);
  }

  @override
  Future<String> readOrCreateClientId() async {
    final existing = await _storage.read(key: StorageKeys.pronunciationClientId);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing;
    }
    final created = _idFactory();
    await _storage.write(
      key: StorageKeys.pronunciationClientId,
      value: created,
    );
    return created;
  }

  static String _generateClientId() {
    final random = Random.secure().nextInt(1 << 32);
    final micros = DateTime.now().microsecondsSinceEpoch;
    return 'client-$micros-$random';
  }
}
```

- [ ] **Step 5: Register client ID store**

Modify `lib/app/di/modules/storage_module.dart`:

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';

@module
abstract class StorageModule {
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  ClientIdStore clientIdStore(FlutterSecureStorage storage) {
    return SecureClientIdStore(storage);
  }
}
```

- [ ] **Step 6: Implement submission session**

Create `lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart`:

```dart
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

enum SubmissionFailureDisposition {
  none,
  ambiguousRetrySameKey,
  terminalRetryNewKey,
  requestInProgress,
}

final class PronunciationSubmissionSession {
  const PronunciationSubmissionSession({
    required this.recordedAudio,
    required this.idempotencyKey,
    this.attemptId,
    this.failureDisposition = SubmissionFailureDisposition.none,
  });

  final RecordedAudio recordedAudio;
  final String idempotencyKey;
  final String? attemptId;
  final SubmissionFailureDisposition failureDisposition;

  PronunciationSubmissionSession withAttemptId(String attemptId) {
    return PronunciationSubmissionSession(
      recordedAudio: recordedAudio,
      idempotencyKey: idempotencyKey,
      attemptId: attemptId,
      failureDisposition: failureDisposition,
    );
  }

  PronunciationSubmissionSession withFailureDisposition(
    SubmissionFailureDisposition disposition,
  ) {
    return PronunciationSubmissionSession(
      recordedAudio: recordedAudio,
      idempotencyKey: idempotencyKey,
      attemptId: attemptId,
      failureDisposition: disposition,
    );
  }
}
```

- [ ] **Step 7: Regenerate DI**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and generated DI includes `ClientIdStore`.

- [ ] **Step 8: Run tests**

Run:

```powershell
fvm flutter test test/core/storage/client_id_store_test.dart test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart
```

Expected: PASS.

- [ ] **Step 9: Commit**

```powershell
git add lib/core/constants/storage_keys.dart lib/core/storage/client_id_store.dart lib/app/di/modules/storage_module.dart lib/app/di/injection.config.dart lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart test/core/storage/client_id_store_test.dart test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart
git commit -m "feat: add pronunciation client identity"
```

## Task 4: DTOs, Domain Entities, and Error Parsing

**Files:**
- Modify: `lib/features/pronunciation/domain/entities/assessment_model.dart`
- Modify: `lib/features/pronunciation/domain/entities/assessment_result.dart`
- Create: `lib/features/pronunciation/domain/entities/assessment_probabilities.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_attempt_status.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_failure_details.dart`
- Modify: `lib/features/pronunciation/data/dto/assessment_model_dto.dart`
- Modify: `lib/features/pronunciation/data/dto/assessment_response_dto.dart`
- Create: `lib/features/pronunciation/data/dto/probabilities_response_dto.dart`
- Create: `lib/features/pronunciation/data/dto/attempt_list_response_dto.dart`
- Create: `lib/features/pronunciation/data/dto/attempt_list_item_dto.dart`
- Create: `lib/features/pronunciation/data/dto/attempt_detail_response_dto.dart`
- Create: `lib/features/pronunciation/data/dto/pronunciation_error_response_dto.dart`
- Modify generated DTO files through build_runner
- Test: `test/features/pronunciation/data/dto/assessment_response_dto_test.dart`
- Test: `test/features/pronunciation/data/dto/attempt_dto_test.dart`
- Test: `test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart`

**Interfaces:**
- Consumes: exact OpenAPI field names.
- Produces: complete DTO/domain mapping and stable error metadata.

- [ ] **Step 1: Write failing assessment DTO tests**

Replace `test/features/pronunciation/data/dto/assessment_response_dto_test.dart` with tests that include probabilities and model metadata:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  test('maps complete AssessmentResponse from OpenAPI fields', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab',
      'targetText': 'Hello world',
      'score': 91,
      'classification': 'CORRECT',
      'confidence': 0.86,
      'probabilities': <String, dynamic>{
        'WRONG': 0.01,
        'NEARLY_CORRECT': 0.13,
        'CORRECT': 0.86,
      },
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-15T13:32:09.487152Z',
    });

    final entity = dto.toEntity();

    expect(entity.attemptId, 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab');
    expect(entity.classification, PronunciationClassification.correct);
    expect(entity.probabilities.wrong, 0.01);
    expect(entity.probabilities.nearlyCorrect, 0.13);
    expect(entity.probabilities.correct, 0.86);
    expect(entity.model.dataFreezeVersion, 'data-freeze-v1');
    expect(entity.model.scoreMappingVersion, 'score-mapping-v1');
  });
}
```

- [ ] **Step 2: Write failing attempt DTO tests**

Create `test/features/pronunciation/data/dto/attempt_dto_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  test('maps AttemptListResponse', () {
    final dto = AttemptListResponseDto.fromJson(const <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'attemptId': 'attempt-1',
          'exerciseId': 'ex001',
          'targetText': 'Hello',
          'status': 'COMPLETED',
          'score': 91,
          'classification': 'CORRECT',
          'confidence': 0.86,
          'modelVersion': 'v1',
          'failureCode': null,
          'createdAt': '2026-07-15T13:32:09Z',
          'completedAt': '2026-07-15T13:32:10Z',
        },
      ],
      'page': 1,
      'pageSize': 20,
      'totalItems': 1,
      'totalPages': 1,
    });

    final entity = dto.toEntity();

    expect(entity.items.single.status, PronunciationAttemptStatus.completed);
    expect(entity.items.single.classification, PronunciationClassification.correct);
    expect(entity.pageSize, 20);
  });

  test('maps failed AttemptDetailResponse without fake result fields', () {
    final dto = AttemptDetailResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'attempt-2',
      'exerciseId': 'ex001',
      'targetText': 'Hello',
      'status': 'FAILED',
      'score': null,
      'classification': null,
      'confidence': null,
      'probabilities': null,
      'model': null,
      'failureCode': 'MODEL_NOT_READY',
      'failureMessage': 'Assessment is temporarily unavailable.',
      'failureRetryable': true,
      'createdAt': '2026-07-15T13:30:04Z',
      'completedAt': '2026-07-15T13:30:05Z',
    });

    final entity = dto.toEntity();

    expect(entity.status, PronunciationAttemptStatus.failed);
    expect(entity.score, isNull);
    expect(entity.classification, isNull);
    expect(entity.failureCode, 'MODEL_NOT_READY');
    expect(entity.failureRetryable, isTrue);
  });
}
```

- [ ] **Step 3: Write failing error DTO tests**

Create `test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_error_response_dto.dart';

void main() {
  test('parses camelCase ErrorResponse metadata', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'ASSESSMENT_UNAVAILABLE',
        'message': 'Assessment service is unavailable.',
        'retryable': true,
        'attemptId': 'attempt-1',
        'requestId': 'request-1',
      },
    );

    final details = dto.toDetails();

    expect(details.code, 'ASSESSMENT_UNAVAILABLE');
    expect(details.retryable, isTrue);
    expect(details.attemptId, 'attempt-1');
    expect(details.requestId, 'request-1');
  });

  test('parses snake_case validation metadata', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'VALIDATION_ERROR',
        'message': 'Invalid request.',
        'retryable': null,
        'attempt_id': null,
        'request_id': null,
      },
    );

    expect(dto.toDetails().code, 'VALIDATION_ERROR');
  });

  test('unknown stable error code preserves safe fields', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'NEW_BACKEND_CODE',
        'message': 'Safe message.',
        'retryable': false,
      },
    );

    final details = dto.toDetails();

    expect(details.code, 'NEW_BACKEND_CODE');
    expect(details.message, 'Safe message.');
    expect(details.retryable, isFalse);
  });
}
```

- [ ] **Step 4: Run failing tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/dto/assessment_response_dto_test.dart test/features/pronunciation/data/dto/attempt_dto_test.dart test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart
```

Expected: FAIL because new DTOs and fields do not exist.

- [ ] **Step 5: Implement domain entities and DTOs**

Add the domain classes exactly as listed in the "Shared Interfaces To Implement" section. Implement DTO constructors with `@JsonSerializable()` and `toEntity()` methods.

`ProbabilitiesResponseDto` fields must use JSON names:

```dart
@JsonSerializable()
final class ProbabilitiesResponseDto {
  const ProbabilitiesResponseDto({
    required this.wrong,
    required this.nearlyCorrect,
    required this.correct,
  });

  factory ProbabilitiesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProbabilitiesResponseDtoFromJson(json);

  @JsonKey(name: 'WRONG')
  final double wrong;
  @JsonKey(name: 'NEARLY_CORRECT')
  final double nearlyCorrect;
  @JsonKey(name: 'CORRECT')
  final double correct;

  Map<String, dynamic> toJson() => _$ProbabilitiesResponseDtoToJson(this);

  AssessmentProbabilities toEntity() {
    return AssessmentProbabilities(
      wrong: wrong,
      nearlyCorrect: nearlyCorrect,
      correct: correct,
    );
  }
}
```

`PronunciationErrorResponseDto` must parse both metadata casings:

```dart
final class PronunciationErrorResponseDto {
  const PronunciationErrorResponseDto({
    required this.code,
    required this.message,
    this.retryable,
    this.attemptId,
    this.requestId,
  });

  factory PronunciationErrorResponseDto.fromJson(Map<String, dynamic> json) {
    return PronunciationErrorResponseDto(
      code: json['code'] as String? ?? 'UNKNOWN_BACKEND_ERROR',
      message: json['message'] as String? ?? 'The request could not be completed.',
      retryable: json['retryable'] as bool?,
      attemptId: (json['attemptId'] ?? json['attempt_id']) as String?,
      requestId: (json['requestId'] ?? json['request_id']) as String?,
    );
  }

  final String code;
  final String message;
  final bool? retryable;
  final String? attemptId;
  final String? requestId;

  PronunciationFailureDetails toDetails() {
    return PronunciationFailureDetails(
      code: code,
      message: message,
      retryable: retryable,
      attemptId: attemptId,
      requestId: requestId,
    );
  }
}
```

`PronunciationFailureDetails.preservesRecording` must return true for:

```dart
const <String>{
  'MODEL_NOT_READY',
  'ASSESSMENT_UNAVAILABLE',
  'AI_SERVICE_CONNECT_TIMEOUT',
  'AI_SERVICE_UNAVAILABLE',
  'ASSESSMENT_TIMEOUT',
  'REQUEST_IN_PROGRESS',
}
```

- [ ] **Step 6: Regenerate DTO code**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and generated DTO files are created or updated.

- [ ] **Step 7: Run tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/dto/assessment_response_dto_test.dart test/features/pronunciation/data/dto/attempt_dto_test.dart test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart
```

Expected: PASS.

- [ ] **Step 8: Commit**

```powershell
git add lib/features/pronunciation/domain/entities lib/features/pronunciation/data/dto test/features/pronunciation/data/dto
git commit -m "feat: model pronunciation backend contract"
```

## Task 5: Retrofit API Contract and Repository Upload

**Files:**
- Modify: `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`
- Modify generated: `lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart`
- Modify: `lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart`
- Modify: `lib/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart`
- Test: `test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart`

**Interfaces:**
- Consumes: DTOs from Task 4, `ClientIdStore` from Task 3, `CancelToken`, `ProgressCallback`.
- Produces: exact assessment upload with progress and cancellation.

- [ ] **Step 1: Write failing API contract test**

Create `test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart`:

```dart
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';

void main() {
  test('assessment endpoint sends exact multipart fields and headers', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final adapter = _MultipartCaptureAdapter();
    dio.httpClientAdapter = adapter;
    final api = PronunciationAssessmentApi(dio);
    final file = MultipartFile.fromBytes(
      <int>[1, 2, 3],
      filename: 'recording.wav',
      contentType: DioMediaType('audio', 'wav'),
    );

    await api.assessPronunciation(
      idempotencyKey: 'idem-1',
      clientId: 'client-1',
      requestId: 'request-1',
      targetText: 'Hello world',
      exerciseId: 'ex001',
      audio: file,
      cancelToken: CancelToken(),
      onSendProgress: (sent, total) {},
    );

    expect(adapter.path, '/api/v1/pronunciation/assess');
    expect(adapter.headers['Idempotency-Key'], 'idem-1');
    expect(adapter.headers['X-Client-ID'], 'client-1');
    expect(adapter.headers['X-Request-ID'], 'request-1');
    expect(adapter.formFields['target_text'], 'Hello world');
    expect(adapter.formFields['exercise_id'], 'ex001');
    expect(adapter.fileFieldNames, contains('audio'));
  });
}

final class _MultipartCaptureAdapter extends HttpClientAdapter {
  String? path;
  Map<String, dynamic> headers = const <String, dynamic>{};
  Map<String, String> formFields = const <String, String>{};
  List<String> fileFieldNames = const <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    path = options.path;
    headers = Map<String, dynamic>.from(options.headers);
    final formData = options.data as FormData;
    formFields = Map<String, String>.fromEntries(formData.fields);
    fileFieldNames = formData.files.map((entry) => entry.key).toList();
    return ResponseBody.fromString(
      '{"attemptId":"a","targetText":"Hello world","score":91,"classification":"CORRECT","confidence":0.86,"probabilities":{"WRONG":0.01,"NEARLY_CORRECT":0.13,"CORRECT":0.86},"model":{"name":"wav2vec2-pronunciation","version":"v1","dataFreezeVersion":"df1","scoreMappingVersion":"sm1"},"createdAt":"2026-07-15T13:32:09Z"}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
```

- [ ] **Step 2: Write failing repository tests for progress, cancellation, and errors**

Update `test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart` to use `AssessmentSubmissionCommand` and assert:

```dart
test('passes idempotency, client, request, progress, and cancel token to API', () async {
  final command = AssessmentSubmissionCommand(
    targetText: 'Hello',
    exerciseId: 'ex001',
    audio: audio,
    idempotencyKey: 'idem-1',
    clientId: 'client-1',
    requestId: 'request-1',
    cancelToken: CancelToken(),
    onProgress: (_) {},
  );

  when(
    () => mockApi.assessPronunciation(
      idempotencyKey: any(named: 'idempotencyKey'),
      clientId: any(named: 'clientId'),
      requestId: any(named: 'requestId'),
      targetText: any(named: 'targetText'),
      exerciseId: any(named: 'exerciseId'),
      audio: any(named: 'audio'),
      cancelToken: any(named: 'cancelToken'),
      onSendProgress: any(named: 'onSendProgress'),
    ),
  ).thenAnswer((_) async => responseDto);

  final result = await repository.assessPronunciation(command);

  expect(result.isSuccess, isTrue);
  verify(
    () => mockApi.assessPronunciation(
      idempotencyKey: 'idem-1',
      clientId: 'client-1',
      requestId: 'request-1',
      targetText: 'Hello',
      exerciseId: 'ex001',
      audio: any(named: 'audio'),
      cancelToken: command.cancelToken,
      onSendProgress: any(named: 'onSendProgress'),
    ),
  ).called(1);
});
```

Add these exact repository test cases in the same file:

```dart
test('maps MODEL_NOT_READY to pronunciation failure details', () async {
  final exception = DioException(
    requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
    response: Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
      statusCode: 503,
      data: <String, dynamic>{
        'code': 'MODEL_NOT_READY',
        'message': 'Assessment is temporarily unavailable.',
        'retryable': true,
      },
    ),
  );
  whenAssessmentCallThrows(exception);

  final result = await repository.assessPronunciation(validCommand);

  expect(result.isFailure, isTrue);
  expect(result.failureOrNull?.cause, isA<PronunciationFailureDetails>());
});

test('maps REQUEST_IN_PROGRESS with attempt ID', () async {
  final exception = DioException(
    requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
    response: Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
      statusCode: 400,
      data: <String, dynamic>{
        'code': 'REQUEST_IN_PROGRESS',
        'message': 'Request is already in progress.',
        'retryable': true,
        'attemptId': 'attempt-1',
        'requestId': 'request-1',
      },
    ),
  );
  whenAssessmentCallThrows(exception);

  final result = await repository.assessPronunciation(validCommand);
  final details = result.failureOrNull?.cause as PronunciationFailureDetails;

  expect(details.code, 'REQUEST_IN_PROGRESS');
  expect(details.attemptId, 'attempt-1');
});

test('maps EMPTY_AUDIO and UNSUPPORTED_AUDIO as validation failures', () async {
  for (final code in <String>['EMPTY_AUDIO', 'UNSUPPORTED_AUDIO']) {
    whenAssessmentCallThrows(
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
          statusCode: code == 'EMPTY_AUDIO' ? 400 : 415,
          data: <String, dynamic>{
            'code': code,
            'message': 'Audio request failed.',
          },
        ),
      ),
    );

    final result = await repository.assessPronunciation(validCommand);

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull?.message, 'Audio request failed.');
  }
});

test('maps ASSESSMENT_UNAVAILABLE as retryable preserved-recording failure', () async {
  whenAssessmentCallThrows(
    DioException(
      requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
      response: Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
        statusCode: 503,
        data: <String, dynamic>{
          'code': 'ASSESSMENT_UNAVAILABLE',
          'message': 'Assessment service is unavailable.',
          'retryable': true,
          'attemptId': 'attempt-1',
          'requestId': 'request-1',
        },
      ),
    ),
  );

  final result = await repository.assessPronunciation(validCommand);
  final details = result.failureOrNull?.cause as PronunciationFailureDetails;

  expect(details.preservesRecording, isTrue);
  expect(details.retryable, isTrue);
});

test('maps cancel token cancellation without fake Backend result', () async {
  whenAssessmentCallThrows(
    DioException(
      requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
      type: DioExceptionType.cancel,
    ),
  );

  final result = await repository.assessPronunciation(validCommand);

  expect(result.isFailure, isTrue);
  expect(result.dataOrNull, isNull);
});

test('maps malformed JSON as parsing failure', () async {
  whenAssessmentCallThrows(const FormatException('bad response'));

  final result = await repository.assessPronunciation(validCommand);

  expect(result.isFailure, isTrue);
  expect(result.failureOrNull?.code, AppErrorCode.parsing);
});
```

- [ ] **Step 3: Run failing tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart
```

Expected: FAIL because the API and repository signatures are still old.

- [ ] **Step 4: Implement Retrofit API signatures**

Modify `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'pronunciation_assessment_api.g.dart';

@lazySingleton
@RestApi()
abstract class PronunciationAssessmentApi {
  @factoryMethod
  factory PronunciationAssessmentApi(Dio dio) = _PronunciationAssessmentApi;

  @POST('/api/v1/pronunciation/assess')
  @MultiPart()
  Future<AssessmentResponseDto> assessPronunciation({
    @Header('Idempotency-Key') required String idempotencyKey,
    @Header('X-Client-ID') required String clientId,
    @Header('X-Request-ID') required String requestId,
    @Part(name: 'audio') required MultipartFile audio,
    @Part(name: 'target_text') required String targetText,
    @Part(name: 'exercise_id') String? exerciseId,
    @CancelRequest() CancelToken? cancelToken,
    @SendProgress() ProgressCallback? onSendProgress,
  });

  @GET('/api/v1/pronunciation/attempts')
  Future<AttemptListResponseDto> listAttempts({
    @Query('page') int? page,
    @Query('pageSize') int? pageSize,
    @Query('status') String? status,
    @Query('classification') String? classification,
    @Query('exerciseId') String? exerciseId,
    @Query('dateFrom') String? dateFrom,
    @Query('dateTo') String? dateTo,
    @Query('sortBy') String? sortBy,
    @Query('sortDirection') String? sortDirection,
  });

  @GET('/api/v1/pronunciation/attempts/{attemptId}')
  Future<AttemptDetailResponseDto> getAttempt(
    @Path('attemptId') String attemptId,
  );
}
```

Retrofit 4.9.2 has `@CancelRequest()` and `@SendProgress()`, so a second Dio-backed adapter is not needed.

- [ ] **Step 5: Implement repository signature and mapping**

Modify `lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart` with the `AssessmentSubmissionCommand` interface from this plan.

Modify `lib/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart`:

```dart
@override
Future<Result<AssessmentResult>> assessPronunciation(
  AssessmentSubmissionCommand command,
) async {
  try {
    final audioFile = File(command.audio.filePath);
    final multipartFile = await MultipartFile.fromFile(
      command.audio.filePath,
      filename: audioFile.uri.pathSegments.last,
      contentType: http_parser.MediaType.parse(command.audio.format.mimeType),
    );
    final response = await _api.assessPronunciation(
      idempotencyKey: command.idempotencyKey,
      clientId: command.clientId,
      requestId: command.requestId,
      targetText: command.targetText,
      exerciseId: command.exerciseId,
      audio: multipartFile,
      cancelToken: command.cancelToken,
      onSendProgress: (sent, total) {
        if (total > 0) {
          command.onProgress?.call(sent / total);
        }
      },
    );
    return Result.success(response.toEntity());
  } on DioException catch (error) {
    return Result.failure(_mapPronunciationDioException(error));
  } catch (error) {
    return Result.failure(ExceptionMapper.toFailure(error));
  }
}
```

`_mapPronunciationDioException` must parse `PronunciationErrorResponseDto` when `response.data is Map<String, dynamic>` and set `AppFailure.cause` to `PronunciationFailureDetails`.

- [ ] **Step 6: Regenerate Retrofit**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and generated API code includes FormData fields `target_text`, `exercise_id`, `audio`, headers, `cancelToken`, and `onSendProgress`.

- [ ] **Step 7: Run tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart
```

Expected: PASS.

- [ ] **Step 8: Commit**

```powershell
git add lib/features/pronunciation/data/api lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart lib/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart
git commit -m "feat: integrate pronunciation assessment endpoint"
```

## Task 6: Attempt History and Detail Data Layer

**Files:**
- Create: `lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart`
- Create: `lib/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart`
- Modify: `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`
- Modify generated: `lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart`

**Interfaces:**
- Consumes: `PronunciationAssessmentApi.listAttempts` and `getAttempt`.
- Produces: `PronunciationAttemptRepository`.

- [ ] **Step 1: Write failing repository tests**

Create `test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart` with mock API assertions:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_item_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';

class MockPronunciationAssessmentApi extends Mock
    implements PronunciationAssessmentApi {}

void main() {
  late MockPronunciationAssessmentApi api;
  late PronunciationAttemptRepositoryImpl repository;

  setUp(() {
    api = MockPronunciationAssessmentApi();
    repository = PronunciationAttemptRepositoryImpl(api);
  });

  test('maps query to verified Backend parameters', () async {
    when(
      () => api.listAttempts(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        status: any(named: 'status'),
        classification: any(named: 'classification'),
        exerciseId: any(named: 'exerciseId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        sortBy: any(named: 'sortBy'),
        sortDirection: any(named: 'sortDirection'),
      ),
    ).thenAnswer(
      (_) async => const AttemptListResponseDto(
        items: <AttemptListItemDto>[],
        page: 1,
        pageSize: 20,
        totalItems: 0,
        totalPages: 0,
      ),
    );

    await repository.listAttempts(
      PronunciationAttemptQuery(
        page: 1,
        pageSize: 20,
        classification: PronunciationClassification.correct,
        sortBy: AttemptSortBy.createdAt,
        sortDirection: SortDirection.desc,
      ),
    );

    verify(
      () => api.listAttempts(
        page: 1,
        pageSize: 20,
        status: null,
        classification: 'CORRECT',
        exerciseId: null,
        dateFrom: null,
        dateTo: null,
        sortBy: 'createdAt',
        sortDirection: 'desc',
      ),
    ).called(1);
  });

  test('rejects unsupported page size before network call', () async {
    final result = await repository.listAttempts(
      const PronunciationAttemptQuery(page: 1, pageSize: 101),
    );

    expect(result.isFailure, isTrue);
    verifyNever(
      () => api.listAttempts(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        status: any(named: 'status'),
        classification: any(named: 'classification'),
        exerciseId: any(named: 'exerciseId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        sortBy: any(named: 'sortBy'),
        sortDirection: any(named: 'sortDirection'),
      ),
    );
  });
}
```

- [ ] **Step 2: Run failing tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart
```

Expected: FAIL because repository does not exist.

- [ ] **Step 3: Implement repository**

Create `lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart` using the exact interface in the shared interfaces section.

Create `lib/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart`:

```dart
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';

@LazySingleton(as: PronunciationAttemptRepository)
final class PronunciationAttemptRepositoryImpl
    implements PronunciationAttemptRepository {
  const PronunciationAttemptRepositoryImpl(this._api);

  final PronunciationAssessmentApi _api;

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) async {
    if (query.page < 1 || query.pageSize < 1 || query.pageSize > 100) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Pagination parameters are invalid.',
        ),
      );
    }
    try {
      final response = await _api.listAttempts(
        page: query.page,
        pageSize: query.pageSize,
        status: _statusToApi(query.status),
        classification: query.classification?.toApiString(),
        exerciseId: query.exerciseId,
        dateFrom: query.dateFrom?.toUtc().toIso8601String(),
        dateTo: query.dateTo?.toUtc().toIso8601String(),
        sortBy: _sortByToApi(query.sortBy),
        sortDirection: _sortDirectionToApi(query.sortDirection),
      );
      return Result.success(response.toEntity());
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) async {
    try {
      final response = await _api.getAttempt(attemptId);
      return Result.success(response.toEntity());
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  String? _statusToApi(PronunciationAttemptStatus? status) {
    return switch (status) {
      null => null,
      PronunciationAttemptStatus.completed => 'COMPLETED',
      PronunciationAttemptStatus.failed => 'FAILED',
      PronunciationAttemptStatus.processing => 'PROCESSING',
      PronunciationAttemptStatus.unknown => null,
    };
  }

  String _sortByToApi(AttemptSortBy sortBy) {
    return switch (sortBy) {
      AttemptSortBy.createdAt => 'createdAt',
      AttemptSortBy.completedAt => 'completedAt',
    };
  }

  String _sortDirectionToApi(SortDirection direction) {
    return switch (direction) {
      SortDirection.asc => 'asc',
      SortDirection.desc => 'desc',
    };
  }
}
```

- [ ] **Step 4: Regenerate DI and Retrofit**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and generated DI includes `PronunciationAttemptRepository`.

- [ ] **Step 5: Run tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart
```

Expected: PASS.

- [ ] **Step 6: Commit**

```powershell
git add lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart lib/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart lib/features/pronunciation/data/api lib/app/di/injection.config.dart test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart
git commit -m "feat: add pronunciation attempt data access"
```

## Task 7: Recording and Playback Lifecycle Cleanup

**Files:**
- Modify: `lib/features/pronunciation/domain/repositories/audio_recording_repository.dart`
- Modify: `lib/features/pronunciation/domain/repositories/audio_playback_repository.dart`
- Modify: `lib/features/pronunciation/data/repositories/audio_recording_repository_impl.dart`
- Modify: `lib/features/pronunciation/data/repositories/audio_playback_repository_impl.dart`
- Test: `test/features/pronunciation/data/repositories/audio_recording_repository_impl_test.dart`
- Test: `test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart`

**Interfaces:**
- Consumes: `record` and `just_audio`.
- Produces: duplicate-safe recording/playback operations and cleanup behavior.

- [ ] **Step 1: Add failing recording lifecycle tests**

Extend `audio_recording_repository_impl_test.dart` with:

```dart
test('second start while recording returns failure and does not call recorder again', () async {
  when(() => mockRecorder.hasPermission()).thenAnswer((_) async => true);
  when(() => mockRecorder.start(any(), path: any(named: 'path')))
      .thenAnswer((_) async {});
  when(() => mockRecorder.onAmplitudeChanged(any()))
      .thenAnswer((_) => const Stream.empty());

  final first = await repository.startRecording();
  final second = await repository.startRecording();

  expect(first.isSuccess, isTrue);
  expect(second.isFailure, isTrue);
  verify(() => mockRecorder.start(any(), path: any(named: 'path'))).called(1);
});

test('stop without active recording returns failure', () async {
  final result = await repository.stopRecording();

  expect(result.isFailure, isTrue);
});
```

- [ ] **Step 2: Add failing playback lifecycle tests**

Extend `audio_playback_repository_impl_test.dart` with:

```dart
test('pause emits paused state after player pause succeeds', () async {
  when(() => mockPlayer.pause()).thenAnswer((_) async {});

  final result = await repository.pause();

  expect(result.isSuccess, isTrue);
  verify(() => mockPlayer.pause()).called(1);
});
```

- [ ] **Step 3: Run failing tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/repositories/audio_recording_repository_impl_test.dart test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart
```

Expected: FAIL for duplicate/stop guards.

- [ ] **Step 4: Implement recording guards**

In `AudioRecordingRepositoryImpl`, add:

```dart
bool _isRecording = false;
```

In `startRecording`, before permission:

```dart
if (_isRecording) {
  return Result.failure(
    AppFailureExtensions.recordingFailed('Recording is already in progress'),
  );
}
```

Set `_isRecording = true` after `_recorder.start(...)`. Set `_isRecording = false` in `stopRecording`, `cancelRecording`, and catch blocks after stopping timers/subscriptions.

In `stopRecording`, before `_recorder.stop()`:

```dart
if (!_isRecording || _recordingStartTime == null) {
  return Result.failure(
    AppFailureExtensions.recordingFailed('No active recording'),
  );
}
```

- [ ] **Step 5: Run tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/data/repositories/audio_recording_repository_impl_test.dart test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart
```

Expected: PASS.

- [ ] **Step 6: Commit**

```powershell
git add lib/features/pronunciation/domain/repositories/audio_recording_repository.dart lib/features/pronunciation/domain/repositories/audio_playback_repository.dart lib/features/pronunciation/data/repositories/audio_recording_repository_impl.dart lib/features/pronunciation/data/repositories/audio_playback_repository_impl.dart test/features/pronunciation/data/repositories/audio_recording_repository_impl_test.dart test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart
git commit -m "fix: harden pronunciation audio lifecycle"
```

## Task 8: Practice BLoC State Machine

**Files:**
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart`

**Interfaces:**
- Consumes: exercise, permission, recording, playback, assessment repositories, `ClientIdStore`, request ID factory.
- Produces: complete practice flow and idempotency lifecycle.

- [ ] **Step 1: Write failing BLoC tests**

Create `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart` using `bloc_test` and fake repositories. Include tests named:

```dart
blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
  'records, stores session with new idempotency key, uploads, deletes recording on success',
  build: buildBloc,
  act: (bloc) async {
    bloc.add(const LoadExercise('ex001'));
    bloc.add(const StartRecording());
    bloc.add(const StopRecording());
    bloc.add(const SubmitAssessment());
  },
  expect: () => <Matcher>[
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.loadingExercise),
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.ready),
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.recording),
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.recorded),
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.uploading),
    isA<PronunciationPracticeState>()
        .having((state) => state.status, 'status', PronunciationPracticeStatus.assessmentSuccess),
  ],
);
```

Also add tests for:

- permission denied.
- permanently denied.
- duplicate start ignored.
- duplicate submit ignored.
- upload progress updates.
- upload cancellation returns to recorded state.
- `MODEL_NOT_READY` preserves recording.
- timeout preserves idempotency key for retry.
- terminal persisted failure uses a new key for a new assessment.
- stale upload response does not replace a newer state.

- [ ] **Step 2: Run failing BLoC tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart
```

Expected: FAIL because events/states/dependencies are incomplete.

- [ ] **Step 3: Implement event names**

Replace `pronunciation_practice_event.dart` with these public events:

```dart
sealed class PronunciationPracticeEvent {
  const PronunciationPracticeEvent();
}

final class LoadExercise extends PronunciationPracticeEvent {
  const LoadExercise(this.exerciseId);
  final String exerciseId;
}

final class RequestMicrophonePermission extends PronunciationPracticeEvent {
  const RequestMicrophonePermission();
}

final class OpenAppSettings extends PronunciationPracticeEvent {
  const OpenAppSettings();
}

final class StartRecording extends PronunciationPracticeEvent {
  const StartRecording();
}

final class StopRecording extends PronunciationPracticeEvent {
  const StopRecording();
}

final class CancelRecording extends PronunciationPracticeEvent {
  const CancelRecording();
}

final class PlayReferenceAudio extends PronunciationPracticeEvent {
  const PlayReferenceAudio();
}

final class PlayRecording extends PronunciationPracticeEvent {
  const PlayRecording();
}

final class PausePlayback extends PronunciationPracticeEvent {
  const PausePlayback();
}

final class StopAudio extends PronunciationPracticeEvent {
  const StopAudio();
}

final class PlaybackCompleted extends PronunciationPracticeEvent {
  const PlaybackCompleted();
}

final class DiscardRecording extends PronunciationPracticeEvent {
  const DiscardRecording();
}

final class RetakeRecording extends PronunciationPracticeEvent {
  const RetakeRecording();
}

final class SubmitAssessment extends PronunciationPracticeEvent {
  const SubmitAssessment();
}

final class CancelUpload extends PronunciationPracticeEvent {
  const CancelUpload();
}

final class RetryUpload extends PronunciationPracticeEvent {
  const RetryUpload();
}

final class StartNewAssessmentAfterFailure extends PronunciationPracticeEvent {
  const StartNewAssessmentAfterFailure();
}
```

Keep internal `_UpdateRecordingDuration`, `_UpdateAmplitude`, and `_UpdateUploadProgress` events.

- [ ] **Step 4: Implement state fields**

Update `pronunciation_practice_state.dart`:

```dart
enum PronunciationPracticeStatus {
  initial,
  loadingExercise,
  ready,
  requestingPermission,
  permissionDenied,
  permissionPermanentlyDenied,
  recording,
  recorded,
  playingReference,
  playingRecording,
  uploading,
  uploadCancelling,
  assessmentSuccess,
  recoverableError,
  modelNotReady,
  requestInProgress,
  terminalError,
}
```

Add fields:

```dart
final PronunciationSubmissionSession? submissionSession;
final PronunciationFailureDetails? failureDetails;
final bool uploadCanBeCancelled;
final int operationVersion;
```

State must not contain `CancelToken`, Dio, plugin objects, controllers, widgets, or `BuildContext`.

- [ ] **Step 5: Implement BLoC dependencies and private operation fields**

Constructor signature:

```dart
PronunciationPracticeBloc({
  required PronunciationExerciseRepository exerciseRepository,
  required AudioRecordingRepository recordingRepository,
  required AudioPlaybackRepository playbackRepository,
  required PronunciationAssessmentRepository assessmentRepository,
  required PermissionRepository permissionRepository,
  required ClientIdStore clientIdStore,
  String Function()? idempotencyKeyFactory,
  String Function()? requestIdFactory,
})
```

Private fields:

```dart
CancelToken? _activeUploadCancelToken;
int _operationVersion = 0;
final String Function() _idempotencyKeyFactory;
final String Function() _requestIdFactory;
```

Default key factories:

```dart
String _defaultIdempotencyKey() {
  return 'idem-${DateTime.now().microsecondsSinceEpoch}';
}

String _defaultRequestId() {
  return 'req-${DateTime.now().microsecondsSinceEpoch}';
}
```

- [ ] **Step 6: Implement submit and retry policy**

On first submit after `recorded`, create:

```dart
final session = state.submissionSession ??
    PronunciationSubmissionSession(
      recordedAudio: recordedAudio,
      idempotencyKey: _idempotencyKeyFactory(),
    );
```

On retry after `ambiguousRetrySameKey`, reuse `session.idempotencyKey`.

On `StartNewAssessmentAfterFailure`, create a new session with the same `recordedAudio` and a new key.

Submit command:

```dart
final command = AssessmentSubmissionCommand(
  targetText: exercise.targetText,
  exerciseId: exercise.id,
  audio: session.recordedAudio,
  idempotencyKey: session.idempotencyKey,
  clientId: await _clientIdStore.readOrCreateClientId(),
  requestId: _requestIdFactory(),
  cancelToken: cancelToken,
  onProgress: (progress) => add(_UpdateUploadProgress(progress)),
);
```

- [ ] **Step 7: Implement cancellation and stale response checks**

On `CancelUpload`:

```dart
_activeUploadCancelToken?.cancel('Upload cancelled by user');
_operationVersion++;
emit(
  state.copyWith(
    status: PronunciationPracticeStatus.recorded,
    uploadProgress: 0,
    uploadCanBeCancelled: false,
  ),
);
```

Before applying upload result:

```dart
if (operationVersion != _operationVersion || isClosed) {
  return;
}
```

- [ ] **Step 8: Run BLoC tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart
```

Expected: PASS.

- [ ] **Step 9: Commit**

```powershell
git add lib/features/pronunciation/presentation/bloc test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart
git commit -m "feat: complete pronunciation practice bloc"
```

## Task 9: History and Detail BLoCs

**Files:**
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_history_event.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_history_state.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart`
- Modify generated: `lib/app/di/injection.config.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart`

**Interfaces:**
- Consumes: `PronunciationAttemptRepository`.
- Produces: focused history/detail BLoCs that do not own recorder or player resources.

- [ ] **Step 1: Write failing history tests**

Create `test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart` with tests for:

```dart
blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
  'loads first page and emits loaded state',
  build: () => PronunciationHistoryBloc(repository: repository),
  act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
  expect: () => <Matcher>[
    isA<PronunciationHistoryLoading>(),
    isA<PronunciationHistoryLoaded>()
        .having((state) => state.page.page, 'page', 1),
  ],
);
```

Add these exact history tests in the same file:

```dart
blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
  'emits empty state for empty first page',
  build: () {
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => const Result.success(
        PronunciationAttemptPage(
          items: <PronunciationAttemptSummary>[],
          page: 1,
          pageSize: 20,
          totalItems: 0,
          totalPages: 0,
        ),
      ),
    );
    return PronunciationHistoryBloc(repository: repository);
  },
  act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
  expect: () => <Matcher>[
    isA<PronunciationHistoryLoading>(),
    isA<PronunciationHistoryEmpty>(),
  ],
);

blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
  'requests next page after loaded page',
  build: () {
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => Result.success(pageWithOneItem(page: 1, totalPages: 2)),
    );
    return PronunciationHistoryBloc(repository: repository);
  },
  act: (bloc) async {
    bloc.add(const PronunciationHistoryRequested());
    await Future<void>.delayed(Duration.zero);
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => Result.success(pageWithOneItem(page: 2, totalPages: 2)),
    );
    bloc.add(const PronunciationHistoryNextPageRequested());
  },
  verify: (_) {
    verify(
      () => repository.listAttempts(
        any(
          that: isA<PronunciationAttemptQuery>()
              .having((query) => query.page, 'page', 2),
        ),
      ),
    ).called(1);
  },
);

blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
  'refresh loads first page again',
  build: () {
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => Result.success(pageWithOneItem(page: 1, totalPages: 1)),
    );
    return PronunciationHistoryBloc(repository: repository);
  },
  act: (bloc) => bloc.add(const PronunciationHistoryRefreshed()),
  expect: () => <Matcher>[
    isA<PronunciationHistoryLoading>(),
    isA<PronunciationHistoryLoaded>(),
  ],
);

blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
  'emits failure for invalid pagination response',
  build: () {
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Pagination parameters are invalid.',
        ),
      ),
    );
    return PronunciationHistoryBloc(repository: repository);
  },
  act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
  expect: () => <Matcher>[
    isA<PronunciationHistoryLoading>(),
    isA<PronunciationHistoryFailure>(),
  ],
);
```

- [ ] **Step 2: Write failing detail tests**

Create `test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart` with tests for:

```dart
blocTest<PronunciationDetailBloc, PronunciationDetailState>(
  'loads attempt detail',
  build: () => PronunciationDetailBloc(repository: repository),
  act: (bloc) => bloc.add(const PronunciationDetailRequested('attempt-1')),
  expect: () => <Matcher>[
    isA<PronunciationDetailLoading>(),
    isA<PronunciationDetailLoaded>()
        .having((state) => state.detail.attemptId, 'attemptId', 'attempt-1'),
  ],
);
```

Add this exact not-found test in the same file:

```dart
blocTest<PronunciationDetailBloc, PronunciationDetailState>(
  'maps ATTEMPT_NOT_FOUND to not found state',
  build: () {
    when(() => repository.getAttempt('missing')).thenAnswer(
      (_) async => Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Assessment attempt was not found.',
          cause: const PronunciationFailureDetails(
            code: 'ATTEMPT_NOT_FOUND',
            message: 'Assessment attempt was not found.',
          ),
        ),
      ),
    );
    return PronunciationDetailBloc(repository: repository);
  },
  act: (bloc) => bloc.add(const PronunciationDetailRequested('missing')),
  expect: () => <Matcher>[
    isA<PronunciationDetailLoading>(),
    isA<PronunciationDetailNotFound>(),
  ],
);
```

Add this exact generic failure test:

```dart
blocTest<PronunciationDetailBloc, PronunciationDetailState>(
  'emits failure for non not-found errors',
  build: () {
    when(() => repository.getAttempt('attempt-1')).thenAnswer(
      (_) async => const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'The server could not complete the request',
        ),
      ),
    );
    return PronunciationDetailBloc(repository: repository);
  },
  act: (bloc) => bloc.add(const PronunciationDetailRequested('attempt-1')),
  expect: () => <Matcher>[
    isA<PronunciationDetailLoading>(),
    isA<PronunciationDetailFailure>(),
  ],
);
```

- [ ] **Step 3: Run failing tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart
```

Expected: FAIL because BLoCs do not exist.

- [ ] **Step 4: Implement history BLoC**

History events:

```dart
sealed class PronunciationHistoryEvent {
  const PronunciationHistoryEvent();
}

final class PronunciationHistoryRequested extends PronunciationHistoryEvent {
  const PronunciationHistoryRequested();
}

final class PronunciationHistoryRefreshed extends PronunciationHistoryEvent {
  const PronunciationHistoryRefreshed();
}

final class PronunciationHistoryNextPageRequested
    extends PronunciationHistoryEvent {
  const PronunciationHistoryNextPageRequested();
}
```

History states:

```dart
sealed class PronunciationHistoryState {
  const PronunciationHistoryState();
}

final class PronunciationHistoryInitial extends PronunciationHistoryState {
  const PronunciationHistoryInitial();
}

final class PronunciationHistoryLoading extends PronunciationHistoryState {
  const PronunciationHistoryLoading();
}

final class PronunciationHistoryLoaded extends PronunciationHistoryState {
  const PronunciationHistoryLoaded({required this.page});
  final PronunciationAttemptPage page;
}

final class PronunciationHistoryEmpty extends PronunciationHistoryState {
  const PronunciationHistoryEmpty();
}

final class PronunciationHistoryFailure extends PronunciationHistoryState {
  const PronunciationHistoryFailure(this.failure);
  final AppFailure failure;
}
```

BLoC constructor:

```dart
@injectable
final class PronunciationHistoryBloc
    extends Bloc<PronunciationHistoryEvent, PronunciationHistoryState> {
  PronunciationHistoryBloc({required PronunciationAttemptRepository repository});
}
```

- [ ] **Step 5: Implement detail BLoC**

Detail events:

```dart
sealed class PronunciationDetailEvent {
  const PronunciationDetailEvent();
}

final class PronunciationDetailRequested extends PronunciationDetailEvent {
  const PronunciationDetailRequested(this.attemptId);
  final String attemptId;
}
```

Detail states:

```dart
sealed class PronunciationDetailState {
  const PronunciationDetailState();
}

final class PronunciationDetailInitial extends PronunciationDetailState {
  const PronunciationDetailInitial();
}

final class PronunciationDetailLoading extends PronunciationDetailState {
  const PronunciationDetailLoading();
}

final class PronunciationDetailLoaded extends PronunciationDetailState {
  const PronunciationDetailLoaded(this.detail);
  final PronunciationAttemptDetail detail;
}

final class PronunciationDetailNotFound extends PronunciationDetailState {
  const PronunciationDetailNotFound();
}

final class PronunciationDetailFailure extends PronunciationDetailState {
  const PronunciationDetailFailure(this.failure);
  final AppFailure failure;
}
```

BLoC constructor:

```dart
@injectable
final class PronunciationDetailBloc
    extends Bloc<PronunciationDetailEvent, PronunciationDetailState> {
  PronunciationDetailBloc({required PronunciationAttemptRepository repository});
}
```

- [ ] **Step 6: Regenerate DI**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS and generated DI registers both BLoCs as factories.

- [ ] **Step 7: Run tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart
```

Expected: PASS.

- [ ] **Step 8: Commit**

```powershell
git add lib/features/pronunciation/presentation/bloc lib/app/di/injection.config.dart test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart
git commit -m "feat: add pronunciation history and detail blocs"
```

## Task 10: Routes, UI, and Localization

**Files:**
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`
- Create: `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart`
- Create: `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/assessment_result_card.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/recording_controls.dart`
- Create: `lib/features/pronunciation/presentation/widgets/recoverable_error_panel.dart`
- Create: `lib/features/pronunciation/presentation/widgets/upload_progress_panel.dart`
- Create: `lib/features/pronunciation/presentation/widgets/attempt_summary_tile.dart`
- Create: `lib/features/pronunciation/presentation/widgets/attempt_detail_card.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify generated: `lib/l10n/generated/app_localizations*.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_practice_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_history_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_attempt_detail_screen_test.dart`

**Interfaces:**
- Consumes: practice/history/detail BLoCs.
- Produces: complete localized UI for exercise, practice, result, history, and detail.

- [ ] **Step 1: Add localization keys**

Add these exact keys to `lib/l10n/arb/app_en.arb` with English values:

```json
"assessmentHistory": "Assessment history",
"viewHistory": "View history",
"attemptDetail": "Attempt detail",
"attemptId": "Attempt ID",
"modelVersion": "Model version",
"modelName": "Model name",
"dataFreezeVersion": "Data freeze",
"scoreMappingVersion": "Score mapping",
"probabilityWrong": "Wrong probability",
"probabilityNearlyCorrect": "Nearly correct probability",
"probabilityCorrect": "Correct probability",
"cancelUpload": "Cancel upload",
"uploadCancelled": "Upload cancelled",
"servicePreparing": "Service preparing",
"requestInProgress": "Assessment in progress",
"recoverableAssessmentError": "Your recording was kept.",
"retrySameRecording": "Retry same recording",
"startNewAssessment": "Start new assessment",
"assessmentUnavailable": "Assessment service unavailable",
"attemptNotFound": "Assessment attempt was not found.",
"historyEmptyTitle": "No assessment history",
"historyEmptyMessage": "Completed assessments from this local environment will appear here.",
"statusCompleted": "Completed",
"statusFailed": "Failed",
"statusProcessing": "Processing",
"statusUnknown": "Unknown status",
"failureCode": "Failure code",
"failureMessage": "Failure message",
"retryable": "Retryable",
"completedAt": "Completed at",
"createdAt": "Created at"
```

Add these exact values to `lib/l10n/arb/app_vi.arb`:

```json
"assessmentHistory": "Lịch sử đánh giá",
"viewHistory": "Xem lịch sử",
"attemptDetail": "Chi tiết lượt đánh giá",
"attemptId": "Mã lượt đánh giá",
"modelVersion": "Phiên bản mô hình",
"modelName": "Tên mô hình",
"dataFreezeVersion": "Phiên bản dữ liệu",
"scoreMappingVersion": "Phiên bản quy đổi điểm",
"probabilityWrong": "Xác suất sai",
"probabilityNearlyCorrect": "Xác suất gần đúng",
"probabilityCorrect": "Xác suất đúng",
"cancelUpload": "Hủy tải lên",
"uploadCancelled": "Đã hủy tải lên",
"servicePreparing": "Dịch vụ đang chuẩn bị",
"requestInProgress": "Đánh giá đang xử lý",
"recoverableAssessmentError": "Bản ghi của bạn đã được giữ lại.",
"retrySameRecording": "Thử lại bản ghi này",
"startNewAssessment": "Bắt đầu đánh giá mới",
"assessmentUnavailable": "Dịch vụ đánh giá không khả dụng",
"attemptNotFound": "Không tìm thấy lượt đánh giá.",
"historyEmptyTitle": "Chưa có lịch sử đánh giá",
"historyEmptyMessage": "Các lượt đánh giá hoàn tất trong môi trường cục bộ này sẽ xuất hiện tại đây.",
"statusCompleted": "Hoàn tất",
"statusFailed": "Thất bại",
"statusProcessing": "Đang xử lý",
"statusUnknown": "Trạng thái không xác định",
"failureCode": "Mã lỗi",
"failureMessage": "Thông báo lỗi",
"retryable": "Có thể thử lại",
"completedAt": "Hoàn tất lúc",
"createdAt": "Tạo lúc"
```

- [ ] **Step 2: Write failing widget tests**

Create practice/history/detail widget tests that pump screens with fake BLoCs and assert:

```dart
expect(find.text('Assessment Result'), findsOneWidget);
expect(find.text('Assessment history'), findsOneWidget);
expect(find.text('Attempt detail'), findsOneWidget);
expect(find.text('Your recording was kept.'), findsOneWidget);
expect(find.text('Cancel upload'), findsOneWidget);
```

- [ ] **Step 3: Run failing widget tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/widgets/pronunciation_practice_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_history_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_attempt_detail_screen_test.dart
```

Expected: FAIL because screens/widgets/localization keys are incomplete.

- [ ] **Step 4: Implement routes**

Modify `AppRoutes`:

```dart
static const String pronunciationHistory = '/practice/pronunciation/history';
static String pronunciationAttemptDetail(String attemptId) =>
    '/practice/pronunciation/attempts/$attemptId';
```

Order nested routes so static routes come before `:exerciseId`:

```dart
GoRoute(
  path: 'pronunciation',
  builder: (context, state) => const PronunciationExerciseListScreen(),
  routes: <RouteBase>[
    GoRoute(
      path: 'history',
      builder: (context, state) => const PronunciationHistoryScreen(),
    ),
    GoRoute(
      path: 'attempts/:attemptId',
      builder: (context, state) {
        final attemptId = state.pathParameters['attemptId'] ?? '';
        return PronunciationAttemptDetailScreen(attemptId: attemptId);
      },
    ),
    GoRoute(
      path: ':exerciseId',
      builder: (context, state) {
        final exerciseId = state.pathParameters['exerciseId'] ?? '';
        return PronunciationPracticeScreen(exerciseId: exerciseId);
      },
    ),
  ],
)
```

- [ ] **Step 5: Implement UI states**

Use shared widgets with required titles:

```dart
AppErrorState(
  title: l10n.errorUnexpected,
  message: failure.message,
  onRetry: onRetry,
)
```

`UploadProgressPanel` constructor:

```dart
final class UploadProgressPanel extends StatelessWidget {
  const UploadProgressPanel({
    required this.progress,
    required this.onCancel,
    super.key,
  });

  final double progress;
  final VoidCallback onCancel;
}
```

`RecoverableErrorPanel` constructor:

```dart
final class RecoverableErrorPanel extends StatelessWidget {
  const RecoverableErrorPanel({
    required this.title,
    required this.message,
    required this.onRetrySameRecording,
    required this.onRetake,
    this.onStartNewAssessment,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback onRetrySameRecording;
  final VoidCallback onRetake;
  final VoidCallback? onStartNewAssessment;
}
```

- [ ] **Step 6: Regenerate localization**

Run:

```powershell
fvm flutter gen-l10n
```

Expected: PASS and generated localization files include the new getters.

- [ ] **Step 7: Run widget tests**

Run:

```powershell
fvm flutter test test/features/pronunciation/presentation/widgets/pronunciation_practice_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_history_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_attempt_detail_screen_test.dart
```

Expected: PASS.

- [ ] **Step 8: Commit**

```powershell
git add lib/app/router/app_router.dart lib/features/pronunciation/presentation/screens lib/features/pronunciation/presentation/widgets lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated test/features/pronunciation/presentation/widgets
git commit -m "feat: add pronunciation assessment screens"
```

## Task 11: Android Development Networking

**Files:**
- Create: `android/app/src/development/AndroidManifest.xml`
- Create: `android/app/src/development/res/xml/development_network_security_config.xml`
- Test: `test/android/development_networking_test.dart`

**Interfaces:**
- Consumes: Android product flavor `development`.
- Produces: development-only cleartext configuration for emulator/local Backend.

- [ ] **Step 1: Write failing Android config test**

Create `test/android/development_networking_test.dart`:

```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('development manifest uses development network security config', () {
    final manifest = File('android/app/src/development/AndroidManifest.xml');

    expect(manifest.existsSync(), isTrue);
    final content = manifest.readAsStringSync();
    expect(content, contains('android:networkSecurityConfig'));
    expect(content, contains('@xml/development_network_security_config'));
  });

  test('development network config permits cleartext only in development source set', () {
    final config = File(
      'android/app/src/development/res/xml/development_network_security_config.xml',
    );

    expect(config.existsSync(), isTrue);
    final content = config.readAsStringSync();
    expect(content, contains('cleartextTrafficPermitted="true"'));
  });

  test('main manifest keeps microphone permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    final content = manifest.readAsStringSync();

    expect(content, contains('android.permission.RECORD_AUDIO'));
  });
}
```

- [ ] **Step 2: Run failing test**

Run:

```powershell
fvm flutter test test/android/development_networking_test.dart
```

Expected: FAIL because the development manifest and XML do not exist.

- [ ] **Step 3: Add development manifest**

Create `android/app/src/development/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:networkSecurityConfig="@xml/development_network_security_config"
        android:usesCleartextTraffic="true" />
</manifest>
```

Create `android/app/src/development/res/xml/development_network_security_config.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="true">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
</network-security-config>
```

This source set applies only to the `development` flavor. Do not add this configuration to `main`, `staging`, or `production`.

- [ ] **Step 4: Run test**

Run:

```powershell
fvm flutter test test/android/development_networking_test.dart
```

Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add android/app/src/development test/android/development_networking_test.dart
git commit -m "chore: allow development backend cleartext on android"
```

## Task 12: Full Generated Code, Formatting, Analyze, and Automated Tests

**Files:**
- Generated: `lib/app/di/injection.config.dart`
- Generated: `lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart`
- Generated: `lib/features/pronunciation/data/dto/*.g.dart`
- Generated: `lib/l10n/generated/app_localizations*.dart`
- Potential generated plugin files from Flutter commands, only commit if changed by dependency/plugin registration and relevant.

**Interfaces:**
- Consumes: all previous tasks.
- Produces: repository-wide verification.

- [ ] **Step 1: Fetch dependencies**

Run:

```powershell
fvm flutter pub get
```

Expected: PASS. No new package should be added for this feature.

- [ ] **Step 2: Regenerate code**

Run:

```powershell
fvm dart run build_runner build
```

Expected: PASS. Do not use destructive build flags unless generated conflicts are proven stale and reviewed.

- [ ] **Step 3: Regenerate localization**

Run:

```powershell
fvm flutter gen-l10n
```

Expected: PASS.

- [ ] **Step 4: Format check**

Run:

```powershell
fvm dart format --output=none --set-exit-if-changed .
```

Expected: PASS. If it fails, run `fvm dart format .`, inspect the diff, then rerun the check.

- [ ] **Step 5: Analyze**

Run:

```powershell
fvm flutter analyze
```

Expected: PASS.

- [ ] **Step 6: Test**

Run:

```powershell
fvm flutter test
```

Expected: PASS.

- [ ] **Step 7: Commit verification fixes**

If only generated or formatting files changed:

```powershell
git add lib/app/di/injection.config.dart lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart lib/features/pronunciation/data/dto/*.g.dart lib/l10n/generated
git commit -m "chore: refresh generated pronunciation code"
```

If no files changed, do not create an empty commit.

## Task 13: Manual Local Backend Integration Verification

**Files:**
- No source files required.
- Evidence to record in final implementation report.

**Interfaces:**
- Consumes: running Backend at `http://localhost:8000` for host checks and `http://10.0.2.2:8000` for Android Emulator.
- Produces: final completion evidence only.

- [ ] **Step 1: Verify host Backend health and OpenAPI**

Run:

```powershell
curl.exe http://localhost:8000/health
curl.exe http://localhost:8000/openapi.json
```

Expected: health returns `{"status":"ok","service":"pronunciation-backend"}` and OpenAPI contains `/api/v1/pronunciation/assess`.

- [ ] **Step 2: Run app on Android Emulator with development flavor**

Run:

```powershell
fvm flutter run --flavor development -t lib/main_development.dart
```

Expected: app launches and uses `http://10.0.2.2:8000` unless overridden by `NEXLINGO_BACKEND_BASE_URL`.

- [ ] **Step 3: Verify happy path**

In the Android Emulator:

```text
Practice tab
-> Pronunciation Practice
-> select exercise
-> grant microphone permission
-> record
-> stop
-> preview
-> submit
-> real Backend result
-> open assessment history
-> open attempt detail
```

Expected: result displays real `attemptId`, target text, score, classification, confidence, probabilities, model metadata, and created time. History and detail show the same Backend attempt without claiming authenticated user ownership.

- [ ] **Step 4: Verify recoverable service state**

Use a Backend state or existing test condition that returns `MODEL_NOT_READY` or `ASSESSMENT_UNAVAILABLE`.

Expected:

```text
recording preserved
no score zero
no fake WRONG classification
retry/retake controls visible
same-recording retry reuses the same Idempotency-Key
new assessment after terminal failed replay uses a new Idempotency-Key
```

- [ ] **Step 5: Verify cancellation**

Start an upload and tap cancel before completion.

Expected: request is cancelled, UI returns to recorded preview state, and the recording remains available for retry or retake.

- [ ] **Step 6: Record final evidence**

Collect these items for the final implementation report:

```text
Backend health result
OpenAPI URL used
Endpoints integrated
Multipart fields
Headers
Base URL configuration
Android Emulator URL
Success mapping
Error mapping
Idempotency behavior
Timeout and retry behavior
Recording cleanup behavior
BLoC events and states
Screens and widgets
History/detail integration
DI and routing changes
Generated code result
Format result
Analyze result
Test result
Android smoke-test result
iOS verification status
Remaining limitations
Git status
```

## Final Self-Review Checklist For Implementer

- [ ] Every production-code task started with failing tests.
- [ ] No fake score or classification exists in production code.
- [ ] No AI Service or PostgreSQL URL exists in Flutter.
- [ ] There is one Dio instance and one Backend base URL.
- [ ] No unnamed raw `String` Backend URL registration exists.
- [ ] Retrofit assessment method sends `audio`, `target_text`, `exercise_id`, `Idempotency-Key`, `X-Client-ID`, and `X-Request-ID`.
- [ ] Upload progress and cancellation are wired to Dio/Retrofit.
- [ ] Stable `X-Client-ID` persists across requests.
- [ ] `X-Request-ID` changes per request.
- [ ] Idempotency key persists only for the current recorded-submission session.
- [ ] Same preserved recording after ambiguous timeout reuses the key.
- [ ] Explicit retake and terminal persisted failure create a new key.
- [ ] `MODEL_NOT_READY`, `ASSESSMENT_UNAVAILABLE`, timeout, and `REQUEST_IN_PROGRESS` preserve recording.
- [ ] Success, discard, retake, and safe cleanup delete temporary recordings.
- [ ] Practice, history, and detail use separate BLoCs.
- [ ] History uses page size `1..100`, sort fields `createdAt|completedAt`, sort directions `asc|desc`.
- [ ] Android cleartext config exists only under the `development` source set.
- [ ] `fvm dart format --output=none --set-exit-if-changed .` passes.
- [ ] `fvm flutter analyze` passes.
- [ ] `fvm flutter test` passes.
