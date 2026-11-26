import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

enum FinalAssessmentPhase {
  loading,
  notEligible,
  readyToStart,
  inProgress,
  reportPending,
  reportReady,
  roadmapGenerating,
  nextRoadmapReady,
  error,
}

final class FinalAssessmentState {
  const FinalAssessmentState({
    this.phase = FinalAssessmentPhase.loading,
    this.eligibility,
    this.report,
    this.completion,
    this.failure,
    this.busy = false,
    this.retryAfterMs,
    this.dismissedVersion,
  });
  final FinalAssessmentPhase phase;
  final FinalEligibility? eligibility;
  final FinalReport? report;
  final FinalAssessmentCompletion? completion;
  final AppFailure? failure;
  final bool busy;
  final int? retryAfterMs, dismissedVersion;
  FinalAssessmentState copyWith({
    FinalAssessmentPhase? phase,
    FinalEligibility? eligibility,
    FinalReport? report,
    FinalAssessmentCompletion? completion,
    AppFailure? failure,
    bool? busy,
    int? retryAfterMs,
    int? dismissedVersion,
  }) => FinalAssessmentState(
    phase: phase ?? this.phase,
    eligibility: eligibility ?? this.eligibility,
    report: report ?? this.report,
    completion: completion ?? this.completion,
    failure: failure,
    busy: busy ?? this.busy,
    retryAfterMs: retryAfterMs ?? this.retryAfterMs,
    dismissedVersion: dismissedVersion ?? this.dismissedVersion,
  );
}

final class FinalAssessmentCubit extends Cubit<FinalAssessmentState> {
  FinalAssessmentCubit(this.repository, this.onboarding)
    : super(const FinalAssessmentState());
  final FinalAssessmentRepository repository;
  final OnboardingRepository onboarding;
  DateTime? _loadedAt;
  Future<void>? _loading;
  final Set<int> _completionAttempted = {};
  final Set<int> _generationAttempted = {};
  bool _mutation = false;
  static const _inconsistent = AppFailure(
    code: AppErrorCode.parsing,
    message: 'Assessment state could not be confirmed',
    cause: FinalAssessmentFailure.invalidContract,
  );

  Future<void> refresh({bool force = false}) {
    if (isClosed || _mutation) return Future.value();
    if (_loading != null) return _loading!;
    if (!force &&
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) < const Duration(seconds: 20)) {
      return Future.value();
    }
    return _loading = _refresh().whenComplete(() => _loading = null);
  }

  Future<void> _refresh() async {
    final response = await repository.eligibility();
    if (isClosed) return;
    if (response.failureOrNull case final error?) {
      _fail(error);
      return;
    }
    final access = response.dataOrNull!;
    final base = FinalAssessmentState(
      eligibility: access,
      completion: state.completion?.assessmentId == access.latestReportId
          ? state.completion
          : null,
      dismissedVersion: state.dismissedVersion,
    );
    _loadedAt = DateTime.now();
    if (access.activeSessionId != null) {
      emit(base.copyWith(phase: FinalAssessmentPhase.inProgress));
      return;
    }
    if (access.latestReportId case final id?) {
      final response = await repository.report(id);
      if (isClosed) return;
      if (response.failureOrNull case final error?) {
        emit(base.copyWith(phase: FinalAssessmentPhase.error, failure: error));
        return;
      }
      final report = response.dataOrNull!;
      if (access.roadmapVersion != null &&
          report.roadmapVersion == access.roadmapVersion) {
        emit(base.copyWith(report: report, phase: _reportPhase(report)));
        return;
      }
    }
    emit(
      base.copyWith(
        phase: access.eligible && access.roadmapVersion != null
            ? FinalAssessmentPhase.readyToStart
            : FinalAssessmentPhase.notEligible,
      ),
    );
  }

  FinalAssessmentPhase _reportPhase(FinalReport report) {
    if (report.nextRoadmapVersion != null) {
      return FinalAssessmentPhase.roadmapGenerating;
    }
    if (report.pending) return FinalAssessmentPhase.reportPending;
    if (report.ready) return FinalAssessmentPhase.reportReady;
    return FinalAssessmentPhase.error;
  }

  void dismissHome() {
    if (state.eligibility?.roadmapVersion case final version?) {
      emit(state.copyWith(dismissedVersion: version));
    }
  }

  Future<void> loadReport(int id) async {
    await _loading;
    if (isClosed || _mutation) return;
    _mutation = true;
    emit(state.copyWith(busy: true));
    try {
      final result = await repository.report(id);
      if (isClosed) return;
      if (result.failureOrNull case final error?) {
        _fail(error);
        return;
      }
      final report = result.dataOrNull!;
      emit(
        state.copyWith(report: report, phase: _reportPhase(report), busy: true),
      );
      if (report.nextRoadmapVersion != null ||
          _generationAttempted.contains(id)) {
        await _checkGeneration(id);
      } else if (report.ready) {
        await _recoverGeneration(report);
      }
    } finally {
      _mutation = false;
      if (!isClosed && state.busy) emit(state.copyWith(busy: false));
    }
  }

  Future<void> _recoverGeneration(FinalReport report) async {
    final result = await repository.eligibility();
    if (isClosed) return;
    if (result.failureOrNull case final error?) {
      _fail(error);
      return;
    }
    final access = result.dataOrNull!;
    emit(state.copyWith(eligibility: access));
    if (access.activeSessionId != null ||
        access.latestReportId != report.id ||
        access.roadmapVersion == null ||
        access.roadmapVersion != report.roadmapVersion) {
      return;
    }
    final status = await onboarding.getRoadmapStatus();
    if (isClosed) return;
    if (status.failureOrNull case final error?) {
      _fail(error);
      return;
    }
    final generation = status.dataOrNull!;
    // A READY status can describe the old roadmap. Only recover ongoing work
    // here; new-version readiness requires report and progress reconciliation.
    if (generation.kind == RoadmapGenerationKind.pending ||
        generation.kind == RoadmapGenerationKind.processing) {
      _generationAttempted.add(report.id);
      emit(
        state.copyWith(
          phase: FinalAssessmentPhase.roadmapGenerating,
          retryAfterMs: generation.retryAfterMs,
        ),
      );
    }
  }

  Future<int?> complete(int sessionId, {int? expectedVersion}) async {
    await _loading;
    if (isClosed || _mutation) return null;
    _mutation = true;
    emit(state.copyWith(busy: true));
    try {
      // A lost completion response is reconciled by reads, never blind POST replay.
      final accessResult = await repository.eligibility();
      if (isClosed) return null;
      if (accessResult.failureOrNull case final error?) {
        _fail(error);
        return null;
      }
      final access = accessResult.dataOrNull!;
      if (expectedVersion != null && access.roadmapVersion != expectedVersion) {
        _fail(_inconsistent);
        return null;
      }
      if (access.activeSessionId != null &&
          access.activeSessionId != sessionId) {
        _fail(_inconsistent);
        return null;
      }
      final reports = await repository.reports();
      if (isClosed) return null;
      if (reports.failureOrNull case final error?) {
        _fail(error);
        return null;
      }
      for (final report in reports.dataOrNull!) {
        if (access.roadmapVersion != null &&
            report.roadmapVersion == access.roadmapVersion &&
            access.activeSessionId == null) {
          emit(
            state.copyWith(
              eligibility: access,
              report: report,
              phase: _reportPhase(report),
              busy: false,
            ),
          );
          return report.id;
        }
      }
      if (access.activeSessionId != sessionId && expectedVersion == null) {
        _fail(_inconsistent);
        return null;
      }
      if (!_completionAttempted.add(sessionId)) {
        _fail(
          const AppFailure(
            code: AppErrorCode.timeout,
            message: 'Completion is being reconciled',
            cause: FinalAssessmentFailure.completionUncertain,
          ),
        );
        return null;
      }
      final result = await repository.complete(sessionId);
      if (isClosed) return null;
      if (result.failureOrNull case final error?) {
        _fail(error);
        return null;
      }
      emit(state.copyWith(busy: false, completion: result.dataOrNull));
      return result.dataOrNull?.assessmentId;
    } finally {
      _mutation = false;
    }
  }

  Future<void> generateRoadmap({NextRoadmapOptions? options}) async {
    await _loading;
    final report = state.report;
    if (isClosed || _mutation || report == null || !report.ready) return;
    _mutation = true;
    emit(state.copyWith(busy: true));
    try {
      // Re-read before mutation; another device may have already requested it.
      final fresh = await repository.report(report.id);
      if (isClosed) return;
      if (fresh.failureOrNull case final error?) {
        _fail(error);
        return;
      }
      final current = fresh.dataOrNull!;
      final eligibility = await repository.eligibility();
      if (isClosed) return;
      if (eligibility.failureOrNull case final error?) {
        _fail(error);
        return;
      }
      final access = eligibility.dataOrNull!;
      emit(state.copyWith(report: current, eligibility: access, busy: true));
      if (current.nextRoadmapVersion != null ||
          _generationAttempted.contains(current.id)) {
        await _checkGeneration(current.id);
        return;
      }
      if (!current.ready ||
          access.activeSessionId != null ||
          access.roadmapVersion == null ||
          current.roadmapVersion != access.roadmapVersion) {
        _fail(_inconsistent);
        return;
      }
      if (options != null &&
          !options.isValid(achievedCefr: current.cefrAfter)) {
        _fail(
          const AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid roadmap options',
            cause: FinalAssessmentFailure.requestRejected,
          ),
        );
        return;
      }
      _generationAttempted.add(current.id);
      final result = await repository.generateRoadmap(
        current.id,
        options: options,
      );
      if (isClosed) return;
      if (result.failureOrNull case final error?) {
        if (error.cause == FinalAssessmentFailure.requestRejected) {
          _generationAttempted.remove(current.id);
          _fail(error);
          return;
        }
        // 5103 and network ambiguity both require server reconciliation.
        emit(
          state.copyWith(
            phase: FinalAssessmentPhase.roadmapGenerating,
            busy: false,
            failure: error,
          ),
        );
        await _checkGeneration(current.id);
        return;
      }
      emit(
        state.copyWith(
          phase: FinalAssessmentPhase.roadmapGenerating,
          busy: false,
          retryAfterMs: result.dataOrNull?.retryAfterMs,
        ),
      );
      await _checkGeneration(current.id);
    } finally {
      _mutation = false;
    }
  }

  Future<void> checkGeneration() async {
    await _loading;
    final id = state.report?.id;
    if (isClosed || _mutation || id == null) return;
    _mutation = true;
    try {
      await _checkGeneration(id);
    } finally {
      _mutation = false;
    }
  }

  Future<void> _checkGeneration(int id) async {
    final status = await onboarding.getRoadmapStatus();
    if (isClosed) return;
    if (status.failureOrNull case final error?) {
      _fail(error);
      return;
    }
    final generation = status.dataOrNull!;
    if (generation.kind == RoadmapGenerationKind.failed ||
        generation.kind == RoadmapGenerationKind.unknown) {
      _fail(_inconsistent);
      return;
    }
    final result = await repository.report(id);
    if (isClosed) return;
    if (result.failureOrNull case final error?) {
      _fail(error);
      return;
    }
    final report = result.dataOrNull!;
    if (generation.kind == RoadmapGenerationKind.ready &&
        report.nextRoadmapVersion != null) {
      final progress = await onboarding.getRoadmapProgress();
      if (isClosed) return;
      if (progress.failureOrNull case final error?) {
        _fail(error);
        return;
      }
      if (progress.dataOrNull?.roadmapVersion == report.nextRoadmapVersion) {
        // Refresh both read models before presenting navigation to the new roadmap.
        final roadmap = await onboarding.getRoadmap();
        if (isClosed) return;
        if (roadmap.failureOrNull case final error?) {
          _fail(error);
          return;
        }
        emit(
          state.copyWith(
            report: report,
            phase: FinalAssessmentPhase.nextRoadmapReady,
            busy: false,
          ),
        );
        return;
      }
    }
    emit(
      state.copyWith(
        report: report,
        phase: FinalAssessmentPhase.roadmapGenerating,
        busy: false,
        retryAfterMs: generation.retryAfterMs,
      ),
    );
  }

  void _fail(AppFailure error) {
    if (!isClosed) {
      emit(
        state.copyWith(
          phase: FinalAssessmentPhase.error,
          busy: false,
          failure: error,
        ),
      );
    }
  }
}
