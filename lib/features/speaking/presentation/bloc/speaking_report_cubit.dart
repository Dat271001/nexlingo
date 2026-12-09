import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_repository.dart';

enum SpeakingReportPhase { checking, evaluating, ready, failed, unavailable }

final class SpeakingReportState {
  const SpeakingReportState({
    this.phase = SpeakingReportPhase.checking,
    this.session,
    this.refreshing = false,
    this.failure,
    this.pollingPaused = false,
  });
  final SpeakingReportPhase phase;
  final SpeakingSession? session;
  final bool refreshing, pollingPaused;
  final AppFailure? failure;
}

/// Read-only report ownership is independent from the live conversation journal.
final class SpeakingReportCubit extends Cubit<SpeakingReportState> {
  SpeakingReportCubit(
    SpeakingRepository repository,
    this.sessionId, {
    this.pollDelays = const [Duration(seconds: 2)],
    this.requestTimeout = const Duration(seconds: 10),
  }) : _repository = repository.scoped(),
       super(const SpeakingReportState());
  final SpeakingRepository _repository;
  final int sessionId;
  final List<Duration> pollDelays;
  final Duration requestTimeout;
  Timer? _timer;
  int _generation = 0, _polls = 0;
  bool _visible = true, _busy = false, _closing = false;

  Future<void> refresh() async {
    if (!_visible || _busy || _closing || isClosed) return;
    _polls = 0;
    await _read();
  }

  Future<void> _read() async {
    if (!_visible || _busy || _closing || isClosed) return;
    _timer?.cancel();
    _busy = true;
    final generation = _generation;
    emit(
      SpeakingReportState(
        phase: state.phase,
        session: state.session,
        refreshing: true,
      ),
    );
    final result = await _bounded(() => _repository.report(sessionId));
    if (_closing || isClosed || generation != _generation) return;
    _busy = false;
    final session = result.dataOrNull;
    if (result.isFailure || session?.id != sessionId) {
      emit(
        SpeakingReportState(
          phase: state.phase,
          session: state.session,
          pollingPaused: true,
          failure:
              result.failureOrNull ??
              const AppFailure(
                code: AppErrorCode.parsing,
                message: 'Report identity mismatch.',
              ),
        ),
      );
      return;
    }
    final phase = session!.endedWithoutStudentTurns
        ? SpeakingReportPhase.unavailable
        : session.hasGeneratedReport
        ? SpeakingReportPhase.ready
        : session.status == SpeakingSessionStatus.evaluating
        ? SpeakingReportPhase.evaluating
        : session.status == SpeakingSessionStatus.evaluationFailed
        ? SpeakingReportPhase.failed
        : SpeakingReportPhase.unavailable;
    emit(
      SpeakingReportState(
        phase: phase,
        session: session,
        pollingPaused:
            phase == SpeakingReportPhase.evaluating &&
            _polls >= pollDelays.length,
      ),
    );
    if (phase == SpeakingReportPhase.evaluating &&
        _polls < pollDelays.length &&
        _visible) {
      _timer = Timer(pollDelays[_polls++], () => unawaited(_read()));
    }
  }

  Future<void> retryEvaluation() async {
    if (!_visible ||
        _busy ||
        _closing ||
        isClosed ||
        state.session?.status != SpeakingSessionStatus.evaluationFailed) {
      return;
    }
    _busy = true;
    final generation = _generation;
    emit(
      SpeakingReportState(
        phase: state.phase,
        session: state.session,
        refreshing: true,
      ),
    );
    final result = await _bounded(() => _repository.retrySession(sessionId));
    if (_closing || isClosed || generation != _generation) return;
    _busy = false;
    if (result.isFailure) {
      emit(
        SpeakingReportState(
          phase: state.phase,
          session: state.session,
          failure: result.failureOrNull,
        ),
      );
      return;
    }
    await refresh();
  }

  Future<Result<T>> _bounded<T>(Future<Result<T>> Function() request) async {
    final generation = _generation;
    try {
      return await request().timeout(requestTimeout);
    } on TimeoutException {
      if (!_closing && generation == _generation) {
        _repository.cancelPendingRequests();
      }
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.timeout,
          message: 'Speaking report request timed out.',
        ),
      );
    } on Object catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  void pause() {
    _visible = false;
    _generation++;
    _busy = false;
    _timer?.cancel();
    _repository.cancelPendingRequests();
  }

  void resume() {
    if (_visible || _closing || isClosed) return;
    _visible = true;
    unawaited(refresh());
  }

  @override
  Future<void> close() {
    _closing = true;
    pause();
    return super.close();
  }
}
