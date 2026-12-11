import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/speaking_event.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_cleanup.dart';
import 'speaking_performance.dart';

enum SpeakingPhase {
  initial,
  starting,
  waiting,
  ready,
  uploading,
  retrying,
  recovering,
  failure,
  ending,
  report,
}

final class SpeakingPendingMessage {
  const SpeakingPendingMessage({
    required this.key,
    this.text,
    this.duration,
    this.turnId,
  });
  final String key;
  final String? text;
  final Duration? duration;
  final int? turnId;
  SpeakingPendingMessage accepted(int id, String transcript) =>
      SpeakingPendingMessage(
        key: key,
        text: transcript.trim().isEmpty ? text : transcript,
        duration: duration,
        turnId: id,
      );
}

final class SpeakingSessionState {
  const SpeakingSessionState({
    this.phase = SpeakingPhase.initial,
    this.session,
    this.failure,
    this.hasRecovery = false,
    this.pendingInput = false,
    this.finalTextIds = const {},
    this.audioReadyIds = const {},
    this.endRequested = false,
    this.hints = const [],
    this.hintsLoading = false,
    this.hintsLoaded = false,
    this.hintsFailure,
    this.activeSessions = const [],
    this.activeLoading = false,
    this.activeFailure,
    this.localMessage,
    this.activeLoaded = false,
    this.switching = false,
    this.requiresRecovery = false,
    this.reportRefreshing = false,
    this.pendingEnd = false,
    this.reportPollingPaused = false,
    this.endingWithoutStudentTurns = false,
    this.restoring = false,
    this.turnLimitReached = false,
    this.processingPaused = false,
  });
  final SpeakingPhase phase;
  final SpeakingSession? session;
  final AppFailure? failure;
  final bool hasRecovery, pendingInput;
  final Set<int> finalTextIds, audioReadyIds;
  final bool endRequested, hintsLoading, hintsLoaded, activeLoading;
  final List<String> hints;
  final AppFailure? hintsFailure, activeFailure;
  final List<SpeakingSession> activeSessions;
  final SpeakingPendingMessage? localMessage;
  final bool activeLoaded, switching, requiresRecovery;
  final bool reportRefreshing;
  final bool pendingEnd;
  final bool reportPollingPaused;
  final bool endingWithoutStudentTurns;
  final bool restoring, turnLimitReached;
  final bool processingPaused;
  bool get awaitingStudentTranscript =>
      (localMessage != null && (localMessage!.text?.trim().isEmpty ?? true)) ||
      (session?.turns.any(
            (turn) =>
                turn.speaker == SpeakingRole.student &&
                turn.status == SpeakingTurnStatus.pending &&
                !session!.hasCompletedStudentReply(turn) &&
                turn.transcriptText.trim().isEmpty,
          ) ??
          false);

  bool get showsReport =>
      session != null &&
      !endingWithoutStudentTurns &&
      (phase == SpeakingPhase.report ||
          phase == SpeakingPhase.ending ||
          endRequested ||
          pendingEnd ||
          session!.hasReport);
  SpeakingResumeCandidate? get resumeCandidate {
    final ongoing = activeSessions.where(
      (s) => s.status == SpeakingSessionStatus.ongoing,
    );
    return ongoing.isEmpty ? null : SpeakingResumeCandidate(ongoing.first);
  }

  bool get canRecord =>
      phase == SpeakingPhase.ready &&
      !turnLimitReached &&
      session?.canSubmit == true &&
      !pendingInput &&
      !endRequested &&
      !pendingEnd &&
      !hintsLoading;
}

final class SpeakingSessionCubit extends Cubit<SpeakingSessionState> {
  SpeakingSessionCubit({
    required SpeakingRepository repository,
    required SpeakingJournal journal,
    String Function()? newKey,
    AppLogger logger = const ConsoleAppLogger(),
    this.reconnectDelay = const Duration(seconds: 1),
    this.streamWaitTimeout = const Duration(seconds: 30),
    this.processingTimeout = const Duration(seconds: 130),
    this.reportPollInterval = const Duration(seconds: 2),
    this.maxReportPolls = 1,
    this.recoveryReadTimeout = const Duration(seconds: 15),
  }) : _repository = repository.scoped(),
       _journal = journal,
       _newKey = newKey ?? const Uuid().v4,
       _logger = logger,
       super(const SpeakingSessionState());
  final SpeakingRepository _repository;
  final SpeakingJournal _journal;
  final String Function() _newKey;
  final AppLogger _logger;
  final Duration reconnectDelay;
  final Duration streamWaitTimeout, processingTimeout;
  final Duration reportPollInterval;
  final int maxReportPolls;
  final Duration recoveryReadTimeout;
  bool _restoring = false;
  Timer? _restoreTimer;
  int? _turnLimitSessionId;
  int _reportPolls = 0;
  int? _pollSessionId;
  SpeakingJournalEntry? _entry;
  // Detached and cancelled through a local reference in _disconnect.
  // ignore: cancel_subscriptions
  StreamSubscription<Result<SpeakingEvent>>? _stream;
  Timer? _timer;
  Timer? _processingTimer;
  Timer? _reportTimer;
  int? _pendingScenarioId;
  List<SpeakingReportReference> _reports = const [];
  Future<void> _reportWrites = Future.value();
  bool _processingExpired = false;
  bool _processingPaused = false;
  AppFailure? _streamFailure;
  int? _processingTargetId;
  final Set<int> _exhaustedSessions = {};
  bool get _retryExhausted =>
      _exhaustedSessions.contains(state.session?.id) ||
      state.session?.turns.any(
            (t) => t.errorCode == 'SPEAKING_RETRY_LIMIT_REACHED',
          ) ==
          true;
  int? _resumeSessionId;
  int? _startedHereSessionId;
  int? _emptyEndSessionId;
  int _generation = 0, _retries = 0;
  bool _busy = false,
      _suspended = false,
      _closing = false,
      _reconciling = false;
  bool _initialized = false;
  bool _resumePending = false;
  bool _switching = false;
  SpeakingPendingMessage? _localMessage;
  SpeakingPendingMessage? _inputPreview;
  final Map<int, String> _inputMessageKeys = {};

  String messageKey(int turnId) => _inputMessageKeys[turnId] ?? 'turn-$turnId';

  bool hasUnconfirmedStartFor(int scenarioId) =>
      _entry?.scenarioId == scenarioId && _entry?.sessionId == null;
  Future<void>? _closeFuture;
  Future<void>? _activeRequest;
  SpeakingPerformance? _inputPerformance;
  bool get _alive => !_closing && !isClosed;
  bool _current(int gen) => _alive && !_suspended && gen == _generation;

  void _logIdentity(String action, int? requestedId) {
    if (!kDebugMode) return;
    _logger.debug(
      'Speaking $action: requested=$requestedId '
      'active=${state.resumeCandidate?.sessionId} local=${_entry?.sessionId} '
      'conversation=${state.session?.id}',
    );
  }

  void logConflict(int sessionId) => _logIdentity('popup', sessionId);

  void _finishOperation() {
    _busy = false;
    _drainResume();
  }

  void _drainResume() {
    if (!_resumePending || !_alive || _suspended || _busy || _reconciling) {
      return;
    }
    _resumePending = false;
    scheduleMicrotask(() {
      if (_alive && !_suspended) unawaited(_resumeForeground());
    });
  }

  SpeakingTurn _withKnownTranscript(SpeakingTurn turn) {
    if (turn.speaker != SpeakingRole.student ||
        turn.transcriptText.trim().isNotEmpty ||
        turn.hasNoSpeech ||
        turn.skipped ||
        turn.status == SpeakingTurnStatus.failed) {
      return turn;
    }
    final local = _localMessage;
    if (local?.turnId == turn.id && local?.text?.trim().isNotEmpty == true) {
      return turn.withTranscript(local!.text!);
    }
    final previous = state.session?.turns
        .where((t) => t.id == turn.id && t.speaker == turn.speaker)
        .firstOrNull;
    return previous?.transcriptText.trim().isNotEmpty == true
        ? turn.withTranscript(previous!.transcriptText)
        : turn;
  }

  SpeakingSession _withKnownSessionTranscripts(SpeakingSession session) {
    if (session.id != state.session?.id) return session;
    final turns = session.turns
        .map(_withKnownTranscript)
        .toList(growable: false);
    return listEquals(turns, session.turns)
        ? session
        : session.replace(turns: turns);
  }

  void _emit(
    SpeakingPhase phase, {
    SpeakingSession? session,
    AppFailure? failure,
    bool? pendingInput,
    Set<int>? finals,
    Set<int>? audio,
    List<String>? hints,
    bool? hintsLoading,
    bool? hintsLoaded,
    AppFailure? hintsFailure,
    List<SpeakingSession>? activeSessions,
    bool? activeLoading,
    bool? activeLoaded,
    AppFailure? activeFailure,
    bool clearHintsFailure = false,
    bool reportRefreshing = false,
  }) {
    if (!_alive ||
        isSpeakingCancellation(failure) ||
        isSpeakingCancellation(hintsFailure) ||
        isSpeakingCancellation(activeFailure)) {
      return;
    }
    if (session != null) {
      session = _withKnownSessionTranscripts(session);
    }
    if (phase == SpeakingPhase.ready ||
        phase == SpeakingPhase.failure ||
        phase == SpeakingPhase.report ||
        phase == SpeakingPhase.ending) {
      _processingTimer?.cancel();
      _processingTimer = null;
    }
    if (_inputPerformance != null &&
        (phase == SpeakingPhase.ready || phase == SpeakingPhase.report)) {
      _inputPerformance!.mark('response_ready');
      _inputPerformance = null;
    }
    var sessions = activeSessions ?? state.activeSessions;
    final visibleSession = session ?? state.session;
    // End/report responses are authoritative even before /active refreshes.
    if (visibleSession != null &&
        (visibleSession.hasReport ||
            visibleSession.status == SpeakingSessionStatus.cancelled) &&
        sessions.any(
          (s) => s.id == visibleSession.id && s.status != visibleSession.status,
        )) {
      sessions = [
        for (final candidate in sessions)
          if (candidate.id == visibleSession.id)
            candidate.replace(status: visibleSession.status)
          else
            candidate,
      ];
    }
    if (failure?.cause case SpeakingError(code: 8119)) {
      if (visibleSession != null) _exhaustedSessions.add(visibleSession.id);
    }
    final recoveryHasReport =
        _entry?.sessionId != null &&
        ((visibleSession?.id == _entry!.sessionId &&
                visibleSession!.hasReport) ||
            sessions.any((s) => s.id == _entry!.sessionId && s.hasReport));
    emit(
      SpeakingSessionState(
        phase: phase,
        session: session == null
            ? state.session
            : session.replace(
                scenarioId:
                    session.scenarioId ??
                    (_entry?.sessionId == session.id
                        ? _entry?.scenarioId
                        : null),
                greetingTurnId:
                    session.greetingTurnId ??
                    (_entry?.sessionId == session.id
                        ? _entry?.greetingTurnId
                        : null),
              ),
        failure: failure,
        hasRecovery: _entry != null,
        pendingInput: pendingInput ?? state.pendingInput,
        finalTextIds: finals ?? state.finalTextIds,
        audioReadyIds: audio ?? state.audioReadyIds,
        endRequested: _entry?.endRequested ?? false,
        pendingEnd: _entry?.pendingEnd ?? false,
        hints: hints ?? state.hints,
        hintsLoading: hintsLoading ?? state.hintsLoading,
        hintsLoaded: hintsLoaded ?? state.hintsLoaded,
        hintsFailure: clearHintsFailure
            ? null
            : hintsFailure ?? state.hintsFailure,
        activeSessions: sessions,
        activeLoading: activeLoading ?? state.activeLoading,
        activeLoaded: activeLoaded ?? state.activeLoaded,
        switching: _switching,
        requiresRecovery:
            _entry != null &&
            !recoveryHasReport &&
            (_entry!.sessionId == null ||
                _entry!.unresolvedInput ||
                _entry!.endRequested),
        reportRefreshing: reportRefreshing,
        reportPollingPaused: _reportPolls >= maxReportPolls,
        endingWithoutStudentTurns:
            _emptyEndSessionId != null &&
            _emptyEndSessionId == visibleSession?.id,
        activeFailure: activeFailure,
        localMessage: _localMessage,
        restoring: _restoring,
        processingPaused: _processingPaused,
        turnLimitReached:
            visibleSession != null &&
            (_turnLimitSessionId == visibleSession.id ||
                visibleSession.remainingStudentTurns == 0),
      ),
    );
    _scheduleReportPoll();
  }

  void _scheduleReportPoll() {
    if (_pollSessionId != state.session?.id) {
      _pollSessionId = state.session?.id;
      _reportPolls = 0;
    }
    if (!_alive ||
        _suspended ||
        state.session?.status != SpeakingSessionStatus.evaluating ||
        state.failure != null) {
      _reportTimer?.cancel();
      _reportTimer = null;
      return;
    }
    if (_reportTimer != null ||
        state.reportRefreshing ||
        _reportPolls >= maxReportPolls) {
      return;
    }
    final id = state.session!.id;
    _reportTimer = Timer(reportPollInterval, () {
      _reportTimer = null;
      if (!_alive || _suspended || state.session?.id != id) return;
      if (_busy || _reconciling) {
        _scheduleReportPoll();
      } else {
        _reportPolls++;
        unawaited(_reconcile(background: true));
      }
    });
  }

  Future<bool> _rememberReport(SpeakingSession session) async {
    if (session.endedWithoutStudentTurns) {
      return _updateReports(null, removeId: session.id);
    }
    if (!session.hasReport) return true;
    if (_entry?.sessionId == session.id &&
        _entry?.sessionStatus != session.status) {
      final entry = _entry!.acceptedSession(
        session.id,
        session.greetingTurnId ?? _entry!.greetingTurnId,
        status: session.status,
      );
      final saved = await _journal.write(entry);
      if (!_alive) return false;
      if (saved.isFailure) {
        _emit(state.phase, failure: saved.failureOrNull);
        return false;
      }
      _entry = entry;
    }
    final scenario =
        session.scenarioId ??
        (_entry?.sessionId == session.id ? _entry?.scenarioId : null);
    if (scenario == null) return false;
    return _updateReports(
      SpeakingReportReference(session.id, scenario, session.status),
    );
  }

  Future<bool> _updateReports(
    SpeakingReportReference? value, {
    int? removeId,
  }) async {
    var saved = false;
    final next = _reportWrites.then((_) async {
      if (!_alive) return;
      final reports = {for (final report in _reports) report.sessionId: report};
      if (removeId != null) reports.remove(removeId);
      if (value != null) {
        final existing = reports[value.sessionId];
        if (existing?.status == value.status &&
            existing?.scenarioId == value.scenarioId) {
          saved = true;
          return;
        }
        reports[value.sessionId] = value;
      }
      final updated = reports.values.toList(growable: false);
      final result = await _journal.writeReports(updated);
      if (!_alive) return;
      if (result.isSuccess) {
        _reports = updated;
        saved = true;
      } else {
        _emit(state.phase, failure: result.failureOrNull);
      }
    });
    _reportWrites = next;
    await next;
    return saved;
  }

  Future<void> initialize() async {
    if (_busy || _initialized) return;
    _busy = true;
    final result = await _journal.read();
    if (!_alive) return;
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      _finishOperation();
      return;
    }
    _entry = result.dataOrNull;
    final reports = await _journal.readReports();
    if (!_alive) return;
    if (reports.isFailure) {
      _emit(SpeakingPhase.failure, failure: reports.failureOrNull);
      _finishOperation();
      return;
    }
    _reports = reports.dataOrNull!;
    _initialized = true;
    _emit(SpeakingPhase.initial);
    try {
      if (_entry != null && _entry!.sessionId == null && !_suspended) {
        final recovered = await _recoverStart(_entry!.startKey);
        if (!_alive || _suspended) return;
        if (recovered.isSuccess) {
          await _resolveRecoveredStart(recovered.dataOrNull!);
          return;
        }
        _emit(SpeakingPhase.failure, failure: recovered.failureOrNull);
      }
      await loadActive();
    } finally {
      _finishOperation();
    }
  }

  Future<void> start(int scenarioId) async {
    if (!_alive ||
        _suspended ||
        _busy ||
        _reconciling ||
        !_initialized ||
        state.session != null ||
        _switching ||
        scenarioId <= 0) {
      return;
    }
    _busy = true;
    _emit(SpeakingPhase.starting);
    try {
      await loadActive();
      if (!_alive || _suspended) return;
      if (!state.activeLoaded ||
          state.activeFailure != null ||
          state.resumeCandidate != null) {
        _emit(SpeakingPhase.initial, activeFailure: state.activeFailure);
        return;
      }
      if (state.requiresRecovery) {
        _emit(SpeakingPhase.failure, failure: _unconfirmed);
        return;
      }
      await _beginStart(scenarioId, activeChecked: true);
    } finally {
      _finishOperation();
    }
  }

  Future<void> _beginStart(int scenarioId, {bool activeChecked = false}) async {
    _resumeSessionId = null;
    _emit(SpeakingPhase.starting);
    final retainedPath = _entry?.audioPath ?? _entry?.textPath;
    final entry = SpeakingJournalEntry(
      scenarioId: scenarioId,
      startKey: _newKey(),
    );
    final stored = await _journal.write(entry);
    if (!_alive) {
      return;
    }
    if (stored.isFailure) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
      return;
    }
    _entry = entry;
    if (retainedPath != null) {
      unawaited(speakingCleanup(() => _journal.releaseRecording(retainedPath)));
    }
    await _startRequest(refreshActive: !activeChecked);
  }

  Future<void> _startRequest({bool refreshActive = true}) async {
    if (!_alive || _suspended) return;
    // A fresh Start already checked active in this operation; retries must
    // recheck. The POST remains authoritative for cross-device conflicts.
    if (refreshActive) await loadActive();
    if (!_alive || _suspended) return;
    if (!state.activeLoaded ||
        state.activeFailure != null ||
        state.activeSessions.any(
          (s) =>
              s.status == SpeakingSessionStatus.ongoing ||
              s.status == SpeakingSessionStatus.unknown,
        )) {
      _emit(SpeakingPhase.initial, activeFailure: state.activeFailure);
      return;
    }
    final entry = _entry!;
    final result = await _repository.start(entry.scenarioId, entry.startKey);
    if (!_alive) return;
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      if (_uncertain(result.failureOrNull)) {
        final recovered = await _recoverStart(entry.startKey);
        if (!_alive || _suspended) return;
        if (recovered.isSuccess) {
          await _resolveRecoveredStart(recovered.dataOrNull!);
          if (state.resumeCandidate?.sessionId == recovered.dataOrNull!.id ||
              recovered.dataOrNull!.hasReport) {
            final restored = recovered.dataOrNull!.replace(
              scenarioId: entry.scenarioId,
            );
            if (_entry?.sessionId == restored.id ||
                await _adoptBackendSession(restored)) {
              await _acceptSession(restored);
            }
          }
        } else {
          await loadActive();
          _emit(SpeakingPhase.failure, failure: recovered.failureOrNull);
        }
      } else if (_httpStatus(result.failureOrNull) == 409) {
        await loadActive();
        _emit(SpeakingPhase.initial, failure: result.failureOrNull);
      }
      return;
    }
    _startedHereSessionId = result.dataOrNull!.id;
    await _acceptSession(result.dataOrNull!);
  }

  Future<void> _acceptSession(SpeakingSession session) async {
    _resetProcessingWait();
    final entry = _entry!.acceptedSession(
      session.id,
      session.greetingTurnId,
      status: session.status,
    );
    final stored = await _journal.write(entry);
    if (!_alive) return;
    _entry = entry;
    if (stored.isFailure) {
      _emit(
        SpeakingPhase.failure,
        session: session,
        failure: stored.failureOrNull,
      );
      return;
    }
    if (session.hasReport) {
      await _rememberReport(session);
      _emit(SpeakingPhase.report, session: session);
      return;
    }
    if (session.responseComplete) {
      _emit(
        SpeakingPhase.ready,
        session: session,
        pendingInput: false,
        finals: Set.unmodifiable(session.turns.map((turn) => turn.id)),
        audio: Set.unmodifiable(
          session.turns
              .where((turn) => turn.audioStatus == SpeakingAudioStatus.ready)
              .map((turn) => turn.id),
        ),
      );
      if (session.turns.any(
        (turn) =>
            turn.speaker == SpeakingRole.ai &&
            turn.audioStatus == SpeakingAudioStatus.pending,
      )) {
        await _connect();
      }
      return;
    }
    _emit(SpeakingPhase.waiting, session: session);
    _retries = 0;
    await _connect();
  }

  Future<void> recoverPrevious() async {
    if (_busy || _reconciling || !_alive || _entry == null) return;
    _busy = true;
    _suspended = false;
    try {
      final entry = _entry!;
      if (entry.sessionId == null) {
        _emit(SpeakingPhase.recovering);
        final result = await _recoverStart(entry.startKey);
        if (!_alive || _suspended) return;
        if (result.isSuccess) {
          await _resolveRecoveredStart(result.dataOrNull!);
        } else {
          _emit(SpeakingPhase.failure, failure: result.failureOrNull);
        }
      } else {
        // Known local IDs cannot select a conversation independently of active.
        await loadActive();
      }
    } finally {
      _finishOperation();
    }
  }

  Future<void> _resolveRecoveredStart(SpeakingSession recovered) async {
    _logIdentity('recovered', recovered.id);
    final entry = _entry!.acceptedSession(
      recovered.id,
      recovered.greetingTurnId,
      status: recovered.status,
    );
    final stored = await _journal.write(entry);
    if (!_alive || _suspended) return;
    if (stored.isFailure) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
      return;
    }
    _entry = entry;
    if (recovered.hasReport && !await _rememberReport(recovered)) return;
    await loadActive();
    if (!_alive || _suspended) return;
    if (state.resumeCandidate?.sessionId != recovered.id) {
      _logIdentity('recovery/active disagreement', recovered.id);
    }
    // Recovery resolves identity only. Continue always uses the backend card.
    _emit(SpeakingPhase.initial, activeFailure: state.activeFailure);
  }

  Future<void> retryMutation() async {
    if (_busy || _reconciling || !_alive || _suspended || _entry == null) {
      return;
    }
    if (state.session == null && _entry!.sessionId != null) {
      await retrySelection();
      return;
    }
    final error = state.failure?.cause;
    if (error is SpeakingError && error.code == 8104) return;
    _resetProcessingWait();
    _busy = true;
    final entry = _entry!;
    if (entry.sessionId == null) {
      // Read first. A retry still uses the original Start key and scenario.
      final recovered = await _recoverStart(entry.startKey);
      if (_alive && !_suspended) {
        if (recovered.isSuccess) {
          await _resolveRecoveredStart(recovered.dataOrNull!);
        } else {
          final cause = recovered.failureOrNull?.cause;
          if (cause is SpeakingError && cause.httpStatus == 404) {
            await loadActive();
            if (_alive &&
                !_suspended &&
                state.activeLoaded &&
                state.resumeCandidate == null) {
              await _startRequest();
            } else if (_alive) {
              _emit(SpeakingPhase.initial, activeFailure: state.activeFailure);
            }
          } else {
            _emit(SpeakingPhase.failure, failure: recovered.failureOrNull);
          }
        }
      }
    } else if (entry.unresolvedInput &&
        (entry.audioPath != null || entry.textPath != null)) {
      final report = await _repository.report(entry.sessionId!);
      if (_alive && !_suspended) {
        if (_httpStatus(report.failureOrNull) == 404) {
          await _forgetMissingSession(entry.sessionId!);
        } else if (report.dataOrNull?.hasReport == true) {
          _localMessage = null;
          await _rememberReport(report.dataOrNull!);
          _emit(
            SpeakingPhase.report,
            session: report.dataOrNull,
            pendingInput: false,
          );
        } else {
          if (report.isSuccess) {
            _emit(SpeakingPhase.uploading, session: report.dataOrNull);
          }
          // Report does not expose input key/hash: never infer identity from text.
          await _sendInputEntry();
        }
      }
    } else if (entry.endRequested) {
      await _endRequest();
    } else {
      await _reconcile();
    }
    _finishOperation();
  }

  Future<Result<SpeakingSession>> _recoverStart(String key) async {
    final gen = _generation;
    var result = await _repository.recover(key);
    for (var attempt = 0; attempt < 2 && _current(gen); attempt++) {
      final cause = result.failureOrNull?.cause;
      if (cause is! SpeakingError || cause.httpStatus != 404) break;
      await Future<void>.delayed(reconnectDelay * (attempt + 1));
      if (!_current(gen)) break;
      result = await _repository.recover(key);
    }
    return result;
  }

  bool get canRetryGreeting {
    final session = state.session;
    final greeting = targetAi;
    return !_retryExhausted &&
        _alive &&
        !_busy &&
        !_reconciling &&
        !_suspended &&
        state.phase == SpeakingPhase.failure &&
        !state.pendingInput &&
        _entry?.unresolvedInput == false &&
        _entry?.studentTurnId == null &&
        _entry?.greetingTurnId != null &&
        session?.id == _entry?.sessionId &&
        session?.status == SpeakingSessionStatus.ongoing &&
        session!.turns.every((turn) => turn.speaker == SpeakingRole.ai) &&
        greeting?.id == _entry?.greetingTurnId &&
        greeting?.status == SpeakingTurnStatus.failed;
  }

  Future<void> retryGreetingProcessing() async {
    if (!canRetryGreeting) return;
    _resetProcessingWait();
    final sessionId = state.session!.id;
    final turnId = _entry!.greetingTurnId!;
    _busy = true;
    _emit(
      SpeakingPhase.retrying,
      audio: Set.unmodifiable({...state.audioReadyIds}..remove(turnId)),
    );
    try {
      await _disconnect();
      if (!_alive || _suspended) return;
      final result = await _repository.retryTurn(sessionId, turnId);
      if (!_alive) return;
      if (result.isFailure) {
        if (_httpStatus(result.failureOrNull) == 404) {
          // A missing turn is not necessarily a missing session.
          await _reconcile();
          return;
        }
        _emit(SpeakingPhase.failure, failure: result.failureOrNull);
        return;
      }
      // Acceptance schedules work; only report/SSE can complete the greeting.
      _retries = 0;
      await _reconcile();
    } finally {
      _finishOperation();
    }
  }

  Future<void> submitRecording(
    String originalPath, {
    Duration? duration,
  }) async {
    if (_busy ||
        _reconciling ||
        !_alive ||
        _suspended ||
        !state.canRecord ||
        _entry == null) {
      return;
    }
    if (duration != null && duration <= Duration.zero) {
      _emit(
        SpeakingPhase.ready,
        failure: const AppFailure(
          code: AppErrorCode.validation,
          message: 'No speech detected.',
          cause: SpeakingError(symbolicCode: 'SPEAKING_AUDIO_NO_SPEECH'),
        ),
      );
      return;
    }
    _busy = true;
    final key = _newKey();
    _inputPerformance = SpeakingPerformance('audio_send');
    _inputPreview = SpeakingPendingMessage(key: key, duration: duration);
    _localMessage = _inputPreview;
    _emit(SpeakingPhase.uploading, pendingInput: true);
    await _disconnect();
    if (!_alive) return;
    final retained = await _journal.retainRecording(originalPath, key);
    if (!_alive) {
      if (retained.isSuccess) {
        await _journal.releaseRecording(retained.dataOrNull!);
      }
      _finishOperation();
      return;
    }
    if (retained.isFailure) {
      _localMessage = null;
      _finishOperation();
      _emit(
        SpeakingPhase.failure,
        failure: retained.failureOrNull,
        pendingInput: false,
      );
      return;
    }
    final baseline = state.session!.turns.fold<int>(
      -1,
      (v, t) => max(v, t.turnIndex),
    );
    final entry = _entry!.input(key, retained.dataOrNull!, baseline);
    final stored = await _journal.write(entry);
    if (stored.isFailure) {
      await _journal.releaseRecording(retained.dataOrNull!);
      _localMessage = null;
      _finishOperation();
      _emit(
        SpeakingPhase.failure,
        failure: stored.failureOrNull,
        pendingInput: false,
      );
      return;
    }
    if (!_alive) {
      _finishOperation();
      return; // The persisted journal now owns this file, even without a POST.
    }
    _entry = entry;
    await _uploadEntry();
    _finishOperation();
  }

  Future<void> _uploadEntry() async {
    await _sendInputEntry();
  }

  Future<void> _sendInputEntry() async {
    if (!_alive || _suspended) return;
    final entry = _entry!;
    _resetProcessingWait();
    _processingTargetId = null;
    _emit(SpeakingPhase.uploading, pendingInput: true);
    _inputPerformance?.mark('request_start');
    final Result<SpeakingInputAccepted> result;
    if (entry.textPath != null) {
      final text = await _journal.readText(entry.textPath!);
      if (!_alive || _suspended) return;
      if (text.isFailure) {
        _emit(SpeakingPhase.failure, failure: text.failureOrNull);
        return;
      }
      result = await _repository.submitText(
        entry.sessionId!,
        entry.inputKey!,
        text.dataOrNull!,
      );
    } else {
      result = await _repository.upload(
        entry.sessionId!,
        entry.inputKey!,
        entry.audioPath!,
      );
    }
    if (!_alive) return;
    _inputPerformance?.mark(
      result.isSuccess ? 'input_accepted' : 'input_failed',
    );
    if (result.isFailure) {
      if (result.failureOrNull?.cause case SpeakingError(
        code: final code,
      ) when const {8116, 5010, 5011, 5012, 4009}.contains(code)) {
        if (code == 8116) _turnLimitSessionId = entry.sessionId;
        final cleared = SpeakingJournalEntry(
          scenarioId: entry.scenarioId,
          startKey: entry.startKey,
          sessionId: entry.sessionId,
          greetingTurnId: entry.greetingTurnId,
          hintKey: entry.hintKey,
          sessionStatus: entry.sessionStatus,
        );
        final saved = await _journal.write(cleared);
        if (!_alive) return;
        if (saved.isSuccess) {
          _entry = cleared;
          _localMessage = null;
          _inputPreview = null;
          final path = entry.textPath ?? entry.audioPath;
          if (path != null) {
            unawaited(speakingCleanup(() => _journal.releaseRecording(path)));
          }
        }
        _emit(
          SpeakingPhase.ready,
          failure: saved.failureOrNull ?? result.failureOrNull,
          pendingInput: !saved.isSuccess,
        );
        return;
      }
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      if (_httpStatus(result.failureOrNull) == 404) {
        await _forgetMissingSession(entry.sessionId!);
      } else if (_httpStatus(result.failureOrNull) == 409 ||
          _uncertain(result.failureOrNull)) {
        await _reconcile();
      }
      return;
    }
    final accepted = entry.acceptedInput(result.dataOrNull!.turnId);
    _inputMessageKeys[result.dataOrNull!.turnId] = entry.inputKey!;
    _localMessage =
        (_inputPreview ?? SpeakingPendingMessage(key: entry.inputKey!))
            .accepted(result.dataOrNull!.turnId, result.dataOrNull!.transcript);
    _inputPreview = null;
    if (result.dataOrNull!.transcript.trim().isNotEmpty) {
      _inputPerformance?.mark('transcript_available');
    }
    _emit(SpeakingPhase.waiting, pendingInput: true);
    final stored = await _journal.write(accepted);
    if (stored.isFailure) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
      return;
    }
    if (!_alive) return;
    _entry = accepted;
    unawaited(
      speakingCleanup(
        () => _journal.releaseRecording((entry.textPath ?? entry.audioPath)!),
      ),
    );
    _emit(SpeakingPhase.waiting, pendingInput: true);
    _retries = 0;
    await _connect();
  }

  SpeakingTurn? get targetAi {
    final turns = state.session?.turns ?? const <SpeakingTurn>[];
    if (_processingTargetId != null) {
      final matches = turns.where((t) => t.id == _processingTargetId);
      if (matches.isNotEmpty && matches.first.speaker == SpeakingRole.ai) {
        return matches.first;
      }
      if (matches.isNotEmpty) {
        final reply = turns.where(
          (t) =>
              t.speaker == SpeakingRole.ai &&
              t.turnIndex == matches.first.turnIndex + 1,
        );
        return reply.isEmpty ? null : reply.first;
      }
    }
    final studentId = _entry?.studentTurnId;
    if (studentId != null) {
      final students = turns.where(
        (t) => t.id == studentId && t.speaker == SpeakingRole.student,
      );
      if (students.isEmpty) return null;
      final target = turns.where(
        (t) =>
            t.speaker == SpeakingRole.ai &&
            t.turnIndex == students.first.turnIndex + 1,
      );
      return target.isEmpty ? null : target.first;
    }
    final historyStudents = turns.where(
      (t) => t.speaker == SpeakingRole.student,
    );
    if (historyStudents.isNotEmpty) {
      final last = historyStudents.reduce(
        (a, b) => a.turnIndex > b.turnIndex ? a : b,
      );
      final reply = turns.where(
        (t) =>
            t.speaker == SpeakingRole.ai && t.turnIndex == last.turnIndex + 1,
      );
      return reply.isEmpty ? null : reply.first;
    }
    final greeting = _entry?.greetingTurnId;
    if (greeting != null) {
      final target = turns.where(
        (t) => t.id == greeting && t.speaker == SpeakingRole.ai,
      );
      return target.isEmpty ? null : target.first;
    }
    final ai = turns.where((t) => t.speaker == SpeakingRole.ai);
    return ai.isEmpty ? null : ai.last;
  }

  Future<void> _disconnect() async {
    _generation++;
    _timer?.cancel();
    _timer = null;
    final stream = _stream;
    _stream = null;
    unawaited(
      speakingCleanup(() async {
        await stream?.cancel();
      }),
    );
  }

  void _resetProcessingWait() {
    _processingTimer?.cancel();
    _processingTimer = null;
    _processingExpired = false;
    _processingPaused = false;
    _streamFailure = null;
    _retries = 0;
  }

  AppFailure _failedTurn(SpeakingTurn turn) => AppFailure(
    code: AppErrorCode.server,
    message: 'Speaking turn processing failed.',
    cause: SpeakingError(
      symbolicCode: turn.hasNoSpeech
          ? 'SPEAKING_AUDIO_NO_SPEECH'
          : turn.errorCode,
    ),
  );

  AppFailure? _skippedAudioFailure(SpeakingTurn? turn) =>
      turn != null &&
          turn.skipped &&
          const {
            'AUDIO_EMPTY_OR_CORRUPT',
            'UNSUPPORTED_AUDIO_FORMAT',
          }.contains(turn.errorCode)
      ? _failedTurn(turn)
      : null;

  Future<void> _connect() async {
    await _disconnect();
    if (!_alive || _suspended || state.session == null) return;
    final gen = _generation;
    // Heartbeats or repeated snapshots must not extend the total waiting budget.
    _processingTimer ??= Timer(processingTimeout, () {
      if (!_alive || _suspended) return;
      _processingExpired = true;
      unawaited(reconcile());
    });
    void markActivity() {
      _timer?.cancel();
      _timer = Timer(streamWaitTimeout, () {
        if (_current(gen)) unawaited(reconcile());
      });
    }

    markActivity();
    var terminal = false;
    _stream = _repository
        .watch(state.session!.id)
        .listen(
          (result) {
            if (!_current(gen) || terminal) return;
            if (result.isFailure) {
              terminal = true;
              _streamFailure = _uncertain(result.failureOrNull)
                  ? null
                  : result.failureOrNull;
              _emit(SpeakingPhase.recovering);
              unawaited(reconcile());
              return;
            }
            final event = result.dataOrNull!;
            markActivity();
            if (event is SpeakingHeartbeatEvent) return;
            final session = state.session!;
            if (event is SpeakingSessionEvent) {
              if (event.sessionId != session.id) return;
              if (event.status == session.status &&
                  (!event.turnLimitIncluded ||
                      event.studentTurnLimit == session.studentTurnLimit)) {
                return;
              }
              _emit(
                state.phase,
                session: session.replace(
                  status: event.status,
                  studentTurnLimit: event.studentTurnLimit,
                  replaceTurnLimit: event.turnLimitIncluded,
                ),
              );
              if (state.session!.endedWithoutStudentTurns) {
                terminal = true;
                unawaited(_forgetMissingSession(session.id));
              } else if (state.session!.hasReport) {
                terminal = true;
                unawaited(_disconnect());
                _emit(SpeakingPhase.report, pendingInput: false);
                unawaited(reconcile());
              }
            } else if (event is SpeakingTurnEvent) {
              final receivedTurn = _withKnownTranscript(event.turn);
              final turns = upsertSpeakingTurns(
                session.turns,
                [receivedTurn],
                fromStream: true,
                finalizedIds: event.textFinal ? const {} : state.finalTextIds,
              );
              final isFinal =
                  event.textFinal ||
                  event.turn.status == SpeakingTurnStatus.completed ||
                  event.turn.skipped;
              if (identical(turns, session.turns) &&
                  (!isFinal || state.finalTextIds.contains(event.turn.id)) &&
                  _localMessage?.turnId != event.turn.id &&
                  !(state.pendingInput &&
                      event.turn.id == _entry?.studentTurnId)) {
                return;
              }
              if (_localMessage?.turnId == event.turn.id &&
                  (receivedTurn.transcriptText.isNotEmpty ||
                      event.turn.terminal)) {
                _localMessage = null;
              }
              final finals = {...state.finalTextIds};
              if (isFinal) {
                finals.add(event.turn.id);
              }
              _emit(
                state.phase == SpeakingPhase.ready &&
                        session.replace(turns: turns).responseComplete
                    ? SpeakingPhase.ready
                    : SpeakingPhase.waiting,
                session: session.replace(turns: turns),
                finals: Set.unmodifiable(finals),
                pendingInput:
                    state.pendingInput &&
                    event.turn.id != _entry?.studentTurnId,
              );
              if (event.turn.skipped &&
                  state.session!.responseComplete &&
                  _entry?.pendingEnd != true) {
                terminal = true;
                _streamFailure = null;
                unawaited(_disconnect());
                _emit(
                  SpeakingPhase.ready,
                  pendingInput: false,
                  failure: _skippedAudioFailure(event.turn),
                );
              } else if (event.turn.status == SpeakingTurnStatus.failed) {
                terminal = true;
                unawaited(_disconnect());
                _streamFailure = _failedTurn(event.turn);
                if (_entry?.pendingEnd == true) {
                  unawaited(reconcile());
                } else {
                  _emit(SpeakingPhase.failure, failure: _streamFailure);
                }
              } else if (targetAi?.id == event.turn.id &&
                  event.turn.status == SpeakingTurnStatus.completed &&
                  state.session!.responseComplete &&
                  !_entry!.pendingEnd &&
                  state.session!.turns.any(
                    (turn) =>
                        turn.speaker == SpeakingRole.student &&
                        turn.turnIndex + 1 == event.turn.turnIndex &&
                        turn.transcriptText.trim().isEmpty &&
                        !turn.hasNoSpeech &&
                        !turn.skipped,
                  )) {
                // AI text can arrive before the learner transcript. Keep the
                // stream until done/timeout, without locking the next recording.
                _localMessage = null;
                _emit(SpeakingPhase.ready, pendingInput: false);
              } else if (targetAi?.id == event.turn.id &&
                  event.turn.status == SpeakingTurnStatus.completed &&
                  state.session!.responseComplete &&
                  !_entry!.pendingEnd) {
                // Keep this stream alive for TTS; text readiness need not wait
                // for audio, and a report read here would drop late audio events.
                _localMessage = null;
                _emit(
                  SpeakingPhase.ready,
                  pendingInput: false,
                  audio: event.turn.audioStatus == SpeakingAudioStatus.ready
                      ? Set.unmodifiable({
                          ...state.audioReadyIds,
                          event.turn.id,
                        })
                      : null,
                );
                if (event.turn.audioStatus != SpeakingAudioStatus.pending &&
                    event.turn.audioStatus != SpeakingAudioStatus.unknown) {
                  terminal = true;
                  unawaited(_disconnect());
                }
              } else if (state.session!.responseComplete &&
                  _entry?.pendingEnd == true) {
                terminal = true;
                unawaited(reconcile());
              }
            } else if (event is SpeakingAudioEvent) {
              final matches = session.turns.where(
                (t) => t.id == event.turnId && t.speaker == SpeakingRole.ai,
              );
              if (state.audioReadyIds.contains(event.turnId) &&
                  (matches.isEmpty ||
                      (matches.first.audioStatus == SpeakingAudioStatus.ready &&
                          matches.first.audioUrl == event.audioUrl))) {
                return;
              }
              _emit(
                state.phase,
                session: matches.isEmpty
                    ? session
                    : session.replace(
                        turns: upsertSpeakingTurns(session.turns, [
                          matches.first.withAudio(event.audioUrl),
                        ]),
                      ),
                audio: Set.unmodifiable({...state.audioReadyIds, event.turnId}),
              );
            } else if (event is SpeakingDoneEvent) {
              if (event.sessionId != session.id) return;
              terminal = true;
              unawaited(reconcile());
            } else if (event is SpeakingErrorEvent) {
              if (event.sessionId != session.id) return;
              terminal = true;
              unawaited(_disconnect());
              _streamFailure = AppFailure(
                code: AppErrorCode.server,
                message: 'Speaking processing failed.',
                cause: SpeakingError(symbolicCode: event.errorCode),
              );
              _emit(SpeakingPhase.recovering, failure: _streamFailure);
              unawaited(reconcile());
            }
          },
          onDone: () {
            if (_current(gen) && !terminal) unawaited(reconcile());
          },
          onError: (Object _) {
            if (_current(gen) && !terminal) {
              terminal = true;
              _streamFailure = null;
              _emit(SpeakingPhase.recovering);
              unawaited(reconcile());
            }
          },
        );
  }

  Future<void> reconcile() async {
    if (_busy) {
      _resumePending = true;
      await _disconnect();
      return;
    }
    await _reconcile();
  }

  Future<void> _reconcile({
    bool continuing = false,
    bool background = false,
  }) async {
    if (_reconciling || !_alive || _suspended || _entry?.sessionId == null) {
      return;
    }
    _reconciling = true;
    try {
      await _readReport(continuing: continuing, background: background);
    } finally {
      _reconciling = false;
      _drainResume();
    }
  }

  Future<void> _readReport({
    required bool continuing,
    required bool background,
  }) async {
    _reportTimer?.cancel();
    _reportTimer = null;
    await _disconnect();
    if (!_alive || _suspended) {
      return;
    }
    final gen = _generation;
    final reportVisible = state.showsReport;
    _emit(
      reportVisible ? SpeakingPhase.report : SpeakingPhase.recovering,
      failure: _streamFailure,
      reportRefreshing: reportVisible && !background,
    );
    final requestedId = _entry!.sessionId!;
    final report = await _repository
        .report(requestedId)
        .timeout(
          reportVisible ? const Duration(seconds: 10) : recoveryReadTimeout,
          onTimeout: () {
            if (_current(gen)) _repository.cancelPendingRequests();
            return const Result.failure(_unconfirmed);
          },
        );
    if (!_current(gen)) return;
    if (report.isFailure) {
      if (_httpStatus(report.failureOrNull) == 404) {
        await _forgetMissingSession(requestedId);
        return;
      }
      if (!reportVisible &&
          !continuing &&
          state.session != null &&
          _uncertain(report.failureOrNull) &&
          _streamFailure == null &&
          !_processingExpired &&
          _retries < 5) {
        _emit(SpeakingPhase.recovering);
        _scheduleRecovery(gen, reconcile);
        return;
      }
      _emit(
        reportVisible ? SpeakingPhase.report : SpeakingPhase.failure,
        failure: report.failureOrNull,
      );
      return;
    }
    var session = report.dataOrNull!;
    if (session.id != requestedId) {
      _logIdentity('report ID mismatch', session.id);
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    session = _withKnownSessionTranscripts(session);
    if (continuing &&
        session.status == SpeakingSessionStatus.ongoing &&
        _entry!.endRequested) {
      final entry = _entry!.actions(
        hintKey: _entry!.hintKey,
        endRequested: false,
      );
      final saved = await _journal.write(entry);
      if (!_current(gen)) return;
      if (saved.isFailure) {
        _emit(SpeakingPhase.failure, failure: saved.failureOrNull);
        return;
      }
      _entry = entry;
    }
    _logIdentity('restore report', requestedId);
    if (session.endedWithoutStudentTurns) {
      await _forgetMissingSession(session.id);
      return;
    }
    if (session.turns.any(
      (turn) =>
          turn.id == _localMessage?.turnId &&
          (turn.transcriptText.isNotEmpty ||
              turn.terminal ||
              session.hasCompletedStudentReply(turn)),
    )) {
      _localMessage = null;
    }
    _emit(
      reportVisible ? SpeakingPhase.report : SpeakingPhase.waiting,
      session: session,
      pendingInput: _entry!.unresolvedInput,
    );
    // A terminal session takes priority over stale turn/upload state.
    if (session.hasReport) {
      _localMessage = null;
      _streamFailure = null;
      if (!await _rememberReport(session) || !_current(gen)) return;
      _emit(SpeakingPhase.report, pendingInput: false);
      if (_pendingScenarioId != null) await _completeDeferredSwitch();
      return;
    }
    if (_entry!.unresolvedInput) {
      _emit(SpeakingPhase.failure, failure: _unconfirmed, pendingInput: true);
      return;
    }
    if (_entry!.endRequested ||
        session.status != SpeakingSessionStatus.ongoing) {
      if (session.status == SpeakingSessionStatus.unknown) {
        _emit(SpeakingPhase.failure, failure: _unsupported);
      } else if (_entry!.endRequested &&
          session.status == SpeakingSessionStatus.ongoing) {
        _emit(SpeakingPhase.failure, failure: _unconfirmed);
      } else {
        _emit(SpeakingPhase.report, pendingInput: false);
      }
      return;
    }
    if (_entry!.pendingEnd && !_responsePending(session)) {
      final wasBusy = _busy;
      _busy = true;
      try {
        await _endRequest();
      } finally {
        if (!wasBusy) _finishOperation();
      }
      return;
    }
    final failedTurns = session.turns.where(
      (t) => t.status == SpeakingTurnStatus.failed,
    );
    if (failedTurns.isNotEmpty) {
      _emit(SpeakingPhase.failure, failure: _failedTurn(failedTurns.last));
      return;
    }
    if (session.status == SpeakingSessionStatus.unknown ||
        session.turns.any(
          (t) =>
              t.status == SpeakingTurnStatus.unknown ||
              t.speaker == SpeakingRole.unknown,
        )) {
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    final target = targetAi;
    if (session.responseComplete &&
        session.turns.lastOrNull?.skipped == true &&
        !_entry!.pendingEnd) {
      _streamFailure = null;
      _emit(
        SpeakingPhase.ready,
        pendingInput: false,
        failure: _skippedAudioFailure(session.turns.lastOrNull),
      );
      return;
    }
    if ((target?.status == SpeakingTurnStatus.completed ||
            session.turns.lastOrNull?.skipped == true) &&
        session.responseComplete) {
      _streamFailure = null;
      _emit(
        SpeakingPhase.ready,
        pendingInput: false,
        audio: target?.audioStatus == SpeakingAudioStatus.ready
            ? Set.unmodifiable({...state.audioReadyIds, target!.id})
            : null,
      );
      return;
    }
    if (_streamFailure != null) {
      _emit(SpeakingPhase.failure, failure: _streamFailure);
      return;
    }
    if (session.status != SpeakingSessionStatus.ongoing) {
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    if (_processingExpired || _retries >= 5) {
      // An authoritative PENDING snapshot is not a processing failure.
      _processingTimer?.cancel();
      _processingTimer = null;
      _processingPaused = true;
      _emit(SpeakingPhase.waiting);
      return;
    }
    if (continuing) {
      await _connect();
    } else {
      _scheduleRecovery(gen, _connect);
    }
  }

  void _scheduleRecovery(int gen, Future<void> Function() recover) {
    _retries++;
    final delay = Duration(
      milliseconds: min(
        15000,
        reconnectDelay.inMilliseconds * (1 << (_retries - 1)),
      ),
    );
    _timer = Timer(delay, () {
      if (_current(gen)) unawaited(recover());
    });
  }

  Future<void> suspend() async {
    _suspended = true;
    _reportTimer?.cancel();
    _reportTimer = null;
    _processingTimer?.cancel();
    _processingTimer = null;
    await _disconnect();
    _repository.cancelPendingRequests();
  }

  Future<void> submitText(String text) async {
    if (_busy || _reconciling || !state.canRecord || !_alive || _suspended) {
      return;
    }
    if (text.trim().isEmpty || text.length > 4000) return;
    _busy = true;
    final key = _newKey();
    _inputPreview = SpeakingPendingMessage(key: key, text: text);
    _localMessage = _inputPreview;
    _emit(SpeakingPhase.uploading, pendingInput: true);
    await _disconnect();
    if (!_alive) return;
    final retained = await _journal.retainText(text, key);
    if (!_alive) {
      if (retained.isSuccess) {
        await _journal.releaseRecording(retained.dataOrNull!);
      }
      _finishOperation();
      return;
    }
    if (retained.isFailure) {
      _localMessage = null;
      _emit(
        SpeakingPhase.failure,
        failure: retained.failureOrNull,
        pendingInput: false,
      );
      _finishOperation();
      return;
    }
    final baseline = state.session!.turns.fold<int>(
      -1,
      (v, t) => max(v, t.turnIndex),
    );
    final entry = _entry!.textInput(key, retained.dataOrNull!, baseline);
    final stored = await _journal.write(entry);
    if (stored.isFailure) {
      await _journal.releaseRecording(retained.dataOrNull!);
      _localMessage = null;
      _emit(
        SpeakingPhase.failure,
        failure: stored.failureOrNull,
        pendingInput: false,
      );
    } else if (_alive) {
      _entry = entry;
      await _sendInputEntry();
    }
    _finishOperation();
  }

  Future<void> requestHints() async {
    if (_busy ||
        _reconciling ||
        !_alive ||
        _suspended ||
        _entry?.sessionId == null ||
        state.hintsLoaded ||
        state.hintsLoading) {
      return;
    }
    if (_entry!.hintKey == null &&
        (state.session?.status != SpeakingSessionStatus.ongoing ||
            _entry!.endRequested)) {
      return;
    }
    _busy = true;
    _emit(
      state.phase,
      hintsLoading: true,
      clearHintsFailure: true,
      failure: state.failure,
    );
    try {
      final entry = _entry!.actions(hintKey: _entry!.hintKey ?? _newKey());
      final stored = await _journal.write(entry);
      if (!_alive) return;
      if (stored.isFailure) {
        _emit(
          state.phase,
          hintsLoading: false,
          hintsFailure: stored.failureOrNull,
          failure: state.failure,
        );
        return;
      }
      _entry = entry;
      if (_suspended) {
        _emit(state.phase, hintsLoading: false);
        return;
      }
      final result = await _repository.hints(entry.sessionId!, entry.hintKey!);
      if (!_alive) return;
      if (isSpeakingCancellation(result.failureOrNull)) {
        _emit(state.phase, hintsLoading: false, clearHintsFailure: true);
      } else if (result.isFailure) {
        if (_httpStatus(result.failureOrNull) == 404) {
          _emit(state.phase, hintsLoading: false);
          await _forgetMissingSession(entry.sessionId!);
          return;
        }
        _emit(
          state.phase,
          hintsLoading: false,
          hintsFailure: result.failureOrNull,
          failure: state.failure,
        );
      } else {
        final acknowledged = _entry!.actions(hintKey: null);
        final saved = await _journal.write(acknowledged);
        if (!_alive) return;
        if (saved.isSuccess) _entry = acknowledged;
        _emit(
          state.phase,
          hints: result.dataOrNull!,
          hintsLoading: false,
          hintsLoaded: true,
          hintsFailure: saved.failureOrNull,
          failure: state.failure,
        );
      }
    } finally {
      _finishOperation();
    }
  }

  bool canRetryTurn(int turnId) =>
      !_retryExhausted &&
      !_busy &&
      !_reconciling &&
      _alive &&
      !_suspended &&
      _entry?.sessionId == state.session?.id &&
      _entry?.unresolvedInput == false &&
      state.session?.status == SpeakingSessionStatus.ongoing &&
      state.session?.turns.any(
            (t) =>
                t.id == turnId &&
                !t.skipped &&
                (t.status == SpeakingTurnStatus.failed ||
                    t.audioStatus == SpeakingAudioStatus.failed ||
                    t.evaluationStatus == SpeakingEvaluationStatus.failed),
          ) ==
          true;

  bool get canRetrySession =>
      !_retryExhausted &&
      !_busy &&
      !_reconciling &&
      _alive &&
      !_suspended &&
      _entry?.sessionId != null &&
      state.session?.status == SpeakingSessionStatus.evaluationFailed;

  Future<void> retryProcessing({int? turnId}) async {
    if (turnId == null ? !canRetrySession : !canRetryTurn(turnId)) return;
    _reportPolls = 0;
    _resetProcessingWait();
    _busy = true;
    _emit(SpeakingPhase.retrying);
    await _disconnect();
    try {
      if (!_alive || _suspended) return;
      final result = turnId == null
          ? await _repository.retrySession(_entry!.sessionId!)
          : await _repository.retryTurn(_entry!.sessionId!, turnId);
      if (!_alive) return;
      if (result.isFailure) {
        if (_httpStatus(result.failureOrNull) == 404) {
          if (turnId == null) {
            await _forgetMissingSession(_entry!.sessionId!);
          } else {
            await _reconcile();
          }
        } else {
          _emit(SpeakingPhase.failure, failure: result.failureOrNull);
        }
      } else {
        _processingTargetId = turnId;
        _retries = 0;
        await _reconcile();
      }
    } finally {
      _finishOperation();
    }
  }

  bool get _canRequestEnd =>
      _entry != null &&
      _entry!.sessionId == state.session?.id &&
      !_busy &&
      _alive &&
      !_suspended &&
      !_entry!.unresolvedInput &&
      !_entry!.endRequested &&
      !_entry!.pendingEnd &&
      state.session?.canEvaluateAndEndSession == true;

  bool get canEnd => _canRequestEnd && !_reconciling;

  bool get canDiscardUntouchedSession =>
      _canRequestEnd && _canEndWithoutStudentTurns;

  Future<void> endSession({bool discardUntouched = false}) async {
    if (!(discardUntouched ? canDiscardUntouchedSession : canEnd)) return;
    _busy = true;
    try {
      await _disconnect();
      // A read-only report refresh must not keep a greeting-only exit stuck.
      // _disconnect invalidates its generation before transport cancellation.
      if (discardUntouched) _repository.cancelPendingRequests();
      if (!_alive || _entry?.sessionId == null) return;
      await _endRequest();
    } finally {
      _finishOperation();
    }
  }

  Future<void> _endRequest() async {
    final withoutStudentTurns = _canEndWithoutStudentTurns;
    _emptyEndSessionId = withoutStudentTurns ? _entry!.sessionId : null;
    _emit(
      SpeakingPhase.ending,
      failure: withoutStudentTurns ? state.failure : null,
    );
    final result = await _evaluateAndEndSession(
      _entry!.sessionId!,
      withoutStudentTurns: withoutStudentTurns,
    );
    if (!_alive || _entry == null) return;
    if (result.isFailure) {
      if (_httpStatus(result.failureOrNull) == 404) {
        await _forgetMissingSession(_entry!.sessionId!);
      } else if (_httpStatus(result.failureOrNull) == 409) {
        final entry = _entry!.actions(
          hintKey: _entry!.hintKey,
          endRequested: false,
          pendingEnd: false,
        );
        final saved = await _journal.write(entry);
        if (!_alive) return;
        if (saved.isSuccess) _entry = entry;
        _pendingScenarioId = null;
        _emit(
          saved.isSuccess && state.session?.canSubmit == true
              ? SpeakingPhase.ready
              : SpeakingPhase.failure,
          failure: saved.failureOrNull ?? result.failureOrNull,
        );
      } else {
        _emit(SpeakingPhase.failure, failure: result.failureOrNull);
        if (!withoutStudentTurns && _uncertain(result.failureOrNull)) {
          if (_reconciling) {
            _resumePending = true;
          } else {
            await _reconcile();
          }
        }
      }
      return;
    }
    if (withoutStudentTurns &&
        result.dataOrNull!.turns.every((t) => t.speaker == SpeakingRole.ai)) {
      await _forgetMissingSession(result.dataOrNull!.id, refreshActive: false);
      return;
    }
    _emptyEndSessionId = null;
    if (result.dataOrNull!.endedWithoutStudentTurns) {
      await _forgetMissingSession(result.dataOrNull!.id);
      return;
    }
    if (!result.dataOrNull!.hasReport) {
      if (_entry!.pendingEnd) {
        _emit(SpeakingPhase.waiting, session: result.dataOrNull);
        _resetProcessingWait();
        await _connect();
        return;
      }
      _emit(
        SpeakingPhase.failure,
        session: result.dataOrNull,
        failure: result.dataOrNull!.status == SpeakingSessionStatus.unknown
            ? _unsupported
            : _unconfirmed,
      );
      return;
    }
    _localMessage = null;
    if (!await _rememberReport(result.dataOrNull!) || !_alive) return;
    _emit(
      SpeakingPhase.report,
      session: result.dataOrNull,
      pendingInput: false,
    );
    if (_pendingScenarioId != null) await _completeDeferredSwitch();
  }

  bool get _canEndWithoutStudentTurns {
    final session = state.session;
    return session != null &&
        session.id == _entry?.sessionId &&
        session.status == SpeakingSessionStatus.ongoing &&
        (session.turnsIncluded || _startedHereSessionId == session.id) &&
        session.turns.every((turn) => turn.speaker == SpeakingRole.ai) &&
        _entry?.inputKey == null &&
        _entry?.studentTurnId == null &&
        !state.pendingInput &&
        _localMessage == null;
  }

  // An untouched conversation needs only End, not a report capability read.
  Future<Result<SpeakingSession>> _evaluateAndEndSession(
    int sessionId, {
    bool withoutStudentTurns = false,
  }) async {
    final generation = _generation;
    Result<SpeakingSession> timedOut() {
      if (_current(generation)) _repository.cancelPendingRequests();
      return const Result.failure(_unconfirmed);
    }

    final report = withoutStudentTurns
        ? Result.success(state.session!)
        : await _repository
              .report(sessionId)
              .timeout(recoveryReadTimeout, onTimeout: timedOut);
    if (report.isFailure) return report;
    if (!_alive || _suspended) return const Result.failure(_unconfirmed);
    final current = report.dataOrNull!;
    if (current.id != sessionId ||
        current.status == SpeakingSessionStatus.unknown) {
      return const Result.failure(_unsupported);
    }
    if (current.hasReport || current.endedWithoutStudentTurns) return report;
    if (!current.canEvaluateAndEndSession ||
        _entry?.sessionId != sessionId ||
        _entry!.unresolvedInput) {
      return const Result.failure(_unsupported);
    }
    if (_responsePending(current)) {
      final entry = _entry!.actions(
        hintKey: _entry!.hintKey,
        endRequested: false,
        pendingEnd: true,
      );
      final saved = await _journal.write(entry);
      if (saved.isFailure) return Result.failure(saved.failureOrNull!);
      _entry = entry;
      return report;
    }
    final entry = _entry!.actions(
      hintKey: _entry!.hintKey,
      endRequested: true,
      pendingEnd: false,
    );
    final saved = await _journal.write(entry);
    if (saved.isFailure) return Result.failure(saved.failureOrNull!);
    _entry = entry;
    if (!_alive || _suspended) return const Result.failure(_unconfirmed);
    if (state.session?.id == current.id) {
      _emit(
        SpeakingPhase.ending,
        session: current,
        failure: withoutStudentTurns ? state.failure : null,
      );
    }
    final ended = await _repository
        .end(sessionId)
        .timeout(recoveryReadTimeout, onTimeout: timedOut);
    if (ended.isSuccess && ended.dataOrNull!.id != sessionId) {
      return const Result.failure(_unsupported);
    }
    return ended;
  }

  bool _responsePending(SpeakingSession session) {
    final acceptedId = _entry?.studentTurnId;
    if (acceptedId != null && !session.turns.any((t) => t.id == acceptedId)) {
      return true;
    }
    final students = session.turns.where(
      (t) => t.speaker == SpeakingRole.student,
    );
    if (students.isEmpty) return _entry?.studentTurnId != null;
    final last = students.reduce((a, b) => a.turnIndex > b.turnIndex ? a : b);
    if (last.status == SpeakingTurnStatus.failed || last.skipped) return false;
    final replies = session.turns.where(
      (t) => t.speaker == SpeakingRole.ai && t.turnIndex > last.turnIndex,
    );
    return (last.status == SpeakingTurnStatus.pending &&
            !session.hasCompletedStudentReply(last)) ||
        replies.isEmpty ||
        replies.any((t) => t.status == SpeakingTurnStatus.pending);
  }

  Future<void> _forgetMissingSession(
    int id, {
    bool refreshActive = true,
  }) async {
    if (!await _updateReports(null, removeId: id) || !_alive) return;
    if (_entry?.sessionId == id) {
      final path = _entry?.audioPath ?? _entry?.textPath;
      final cleared = await _journal.clear();
      if (!_alive) return;
      if (cleared.isFailure) {
        _emit(SpeakingPhase.failure, failure: cleared.failureOrNull);
        return;
      }
      _entry = null;
      if (path != null) {
        unawaited(speakingCleanup(() => _journal.releaseRecording(path)));
      }
    }
    _localMessage = null;
    _inputPreview = null;
    _processingTargetId = null;
    _resumeSessionId = null;
    _pendingScenarioId = null;
    _reportTimer?.cancel();
    _reportTimer = null;
    _emptyEndSessionId = null;
    _startedHereSessionId = null;
    if (!refreshActive) _resumePending = false;
    emit(
      SpeakingSessionState(
        activeSessions: refreshActive
            ? const []
            : state.activeSessions
                  .where((session) => session.id != id)
                  .toList(),
        activeLoaded: !refreshActive && state.activeLoaded,
      ),
    );
    if (refreshActive) await loadActive();
  }

  Future<void> refreshReport() async {
    if (_busy || _reconciling || !_alive || _suspended) return;
    _reportPolls = 0;
    _resetProcessingWait();
    await reconcile();
  }

  Future<void> loadActive() => _activeRequest ??= _loadActive().whenComplete(
    () => _activeRequest = null,
  );

  Future<void> _loadActive() async {
    if (!_alive) return;
    _emit(state.phase, activeLoading: true, activeLoaded: false);
    final result = await _repository.active().timeout(
      recoveryReadTimeout,
      onTimeout: () => const Result.failure(_unconfirmed),
    );
    if (!_alive) return;
    if (isSpeakingCancellation(result.failureOrNull)) {
      _emit(state.phase, activeLoading: false);
      return;
    }
    final candidates = result.dataOrNull;
    if (candidates != null) {
      final ongoingCount = candidates
          .where((s) => s.status == SpeakingSessionStatus.ongoing)
          .length;
      if (ongoingCount > 1) {
        _logger.debug(
          'Speaking active: $ongoingCount ongoing sessions available.',
        );
      }
      final entry = _entry;
      for (final session in candidates.where((s) => s.hasReport)) {
        if (!await _rememberReport(session)) {
          _emit(
            state.phase,
            activeLoading: false,
            activeLoaded: false,
            activeFailure: state.failure ?? _unconfirmed,
          );
          return;
        }
      }
      if (state.session == null &&
          entry?.sessionId != null &&
          !candidates.any(
            (s) =>
                s.id == entry!.sessionId &&
                s.status != SpeakingSessionStatus.completed,
          )) {
        // /active is capped at 20. Absence alone cannot discard an accepted
        // input or forget a just-completed report after process death.
        final checked = await _repository
            .report(entry!.sessionId!)
            .timeout(
              recoveryReadTimeout,
              onTimeout: () => const Result.failure(_unconfirmed),
            );
        if (!_alive || _suspended) return;
        final restored = checked.dataOrNull?.replace(
          scenarioId: entry.scenarioId,
        );
        if (checked.isFailure && _httpStatus(checked.failureOrNull) != 404) {
          _emit(
            state.phase,
            activeLoading: false,
            activeLoaded: false,
            activeFailure: checked.failureOrNull,
          );
          return;
        }
        if (restored != null && restored.id != entry.sessionId) {
          _emit(
            state.phase,
            activeLoading: false,
            activeLoaded: false,
            activeFailure: _unsupported,
          );
          return;
        }
        if (restored == null || restored.hasReport) {
          final saved = restored != null
              ? await _rememberReport(restored)
              : await _updateReports(null, removeId: entry.sessionId);
          if (!saved) {
            _emit(
              state.phase,
              activeLoading: false,
              activeLoaded: false,
              activeFailure: state.failure ?? _unconfirmed,
            );
            return;
          }
          final cleared = await _journal.clear();
          if (!_alive) return;
          if (cleared.isFailure) {
            _emit(
              state.phase,
              activeLoading: false,
              activeLoaded: false,
              activeFailure: cleared.failureOrNull,
            );
            return;
          }
          _entry = null;
          final path = entry.audioPath ?? entry.textPath;
          if (path != null) {
            unawaited(speakingCleanup(() => _journal.releaseRecording(path)));
          }
        }
      }
    }
    _emit(
      state.phase,
      activeLoading: false,
      activeLoaded: result.isSuccess,
      activeSessions: candidates == null
          ? null
          : _activeWithReports(candidates),
      activeFailure: result.failureOrNull,
    );
    _logIdentity('active refreshed', state.resumeCandidate?.sessionId);
  }

  List<SpeakingSession> _activeWithReports(List<SpeakingSession> active) {
    // Journal references support recovery only, never fabricate Home/history rows.
    final byId = <int, SpeakingSession>{};
    for (final session in active) {
      byId[session.id] = session;
    }
    // OpenAPI orders active newest first; retain it when dates are absent.
    final order = {for (var i = 0; i < active.length; i++) active[i].id: i};
    return byId.values.toList()..sort((a, b) {
      final aDate = DateTime.tryParse(a.startedAt ?? '');
      final bDate = DateTime.tryParse(b.startedAt ?? '');
      if (aDate != null && bDate != null) {
        final date = bDate.compareTo(aDate);
        if (date != 0) return date;
      }
      return (order[a.id] ?? active.length).compareTo(
        order[b.id] ?? active.length,
      );
    });
  }

  Future<void> resumeSpeakingSession(int sessionId) async {
    if (_busy ||
        _reconciling ||
        !_alive ||
        _suspended ||
        _switching ||
        state.activeLoading ||
        state.session != null) {
      return;
    }
    _resumeSessionId = sessionId;
    _resetProcessingWait();
    _restoring = true;
    _restoreTimer?.cancel();
    _restoreTimer = Timer(const Duration(seconds: 8), () {
      if (!_alive || !_restoring) return;
      _restoring = false;
      _emit(state.phase, failure: _unconfirmed);
    });
    _logIdentity('resume requested', sessionId);
    _busy = true;
    _emit(SpeakingPhase.recovering);
    try {
      if (_entry != null && _entry!.sessionId == null) {
        final recovered = await _recoverStart(_entry!.startKey);
        if (!_alive || _suspended) return;
        if (recovered.isSuccess) {
          await _resolveRecoveredStart(recovered.dataOrNull!);
        } else {
          await loadActive();
        }
      } else {
        // The picker may have remained open while another device changed it.
        await loadActive();
      }
      if (!_alive || _suspended) return;
      final matches = state.activeSessions.where((s) => s.id == sessionId);
      if (!state.activeLoaded || matches.isEmpty) {
        _logIdentity('resume rejected; active changed', sessionId);
        _emit(
          SpeakingPhase.failure,
          failure: _unconfirmed,
          activeFailure: state.activeFailure,
        );
        return;
      }
      final candidate = matches.first;
      if (candidate.status == SpeakingSessionStatus.unknown) {
        _emit(SpeakingPhase.failure, failure: _unsupported);
        return;
      }
      if (_entry?.sessionId != candidate.id &&
          (_entry?.unresolvedInput == true ||
              _entry?.pendingEnd == true ||
              _entry?.endRequested == true)) {
        // Opening an older report must not discard a pending upload/End owned
        // by the current conversation. Resolve that conversation first.
        _emit(SpeakingPhase.failure, failure: _unconfirmed);
        return;
      }
      if (!await _adoptBackendSession(candidate)) return;
      _emit(
        candidate.hasReport ? SpeakingPhase.report : SpeakingPhase.recovering,
        session: candidate,
      );
      _resetProcessingWait();
      await _reconcile(continuing: true);
    } finally {
      _restoreTimer?.cancel();
      _restoring = false;
      _emit(
        state.phase,
        failure: state.failure,
        activeFailure: state.activeFailure,
      );
      _finishOperation();
    }
  }

  Future<void> retrySelection() async {
    if (_busy || _switching || _reconciling || !_alive || _suspended) return;
    if (!_initialized) {
      await initialize();
    } else if (_resumeSessionId case final sessionId?) {
      await resumeSpeakingSession(sessionId);
    } else if (_entry != null && _entry!.sessionId == null) {
      // Explicit retry of an uncertain Start retains the original key.
      await retryMutation();
    } else {
      await loadActive();
    }
  }

  Future<bool> _adoptBackendSession(SpeakingSession candidate) async {
    final previous = _entry;
    final sameSession = previous?.sessionId == candidate.id;
    if (candidate.scenarioId == null && !sameSession) {
      _emit(state.phase, failure: _unsupported);
      return false;
    }
    final entry = sameSession
        ? previous!.acceptedSession(
            candidate.id,
            candidate.greetingTurnId ?? previous.greetingTurnId,
            scenarioId: candidate.scenarioId,
            status: candidate.status,
          )
        : SpeakingJournalEntry(
            scenarioId: candidate.scenarioId!,
            startKey: 'selected_session_${candidate.id}',
            sessionId: candidate.id,
            greetingTurnId: candidate.greetingTurnId,
            sessionStatus: candidate.status,
          );
    final stored = await _journal.write(entry);
    if (_alive && stored.isSuccess) {
      _entry = entry;
      if (!sameSession) {
        _localMessage = null;
        _inputPreview = null;
        _processingTargetId = null;
        final path = previous?.audioPath ?? previous?.textPath;
        if (path != null) {
          unawaited(speakingCleanup(() => _journal.releaseRecording(path)));
        }
      }
      return true;
    } else if (_alive) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
    }
    return false;
  }

  Future<bool> endAndStartNew(int scenarioId, int currentSessionId) async {
    if (_busy ||
        !_alive ||
        _switching ||
        _reconciling ||
        state.activeLoading ||
        scenarioId <= 0) {
      return false;
    }
    final candidate = state.resumeCandidate;
    if (candidate?.sessionId != currentSessionId ||
        candidate?.scenarioId == null ||
        candidate?.canEvaluateAndEndSession != true ||
        (_entry?.sessionId == currentSessionId &&
            _entry?.unresolvedInput == true)) {
      _emit(state.phase, failure: _unconfirmed);
      return false;
    }
    _busy = true;
    _switching = true;
    _emit(state.phase);
    try {
      if (_entry != null && _entry?.sessionId != currentSessionId) {
        _logIdentity('switch/local disagreement', currentSessionId);
        await loadActive();
        if (!_alive || _suspended) return false;
        if (!state.activeLoaded ||
            state.resumeCandidate?.sessionId != currentSessionId) {
          _emit(state.phase, failure: state.activeFailure ?? _unconfirmed);
          return false;
        }
      }
      if (!await _adoptBackendSession(candidate!.session)) return false;
      final report = await _evaluateAndEndSession(currentSessionId);
      if (!_alive || _suspended) return false;
      if (_httpStatus(report.failureOrNull) == 404) {
        await _forgetMissingSession(currentSessionId);
        return false;
      }
      if (report.isSuccess &&
          _entry?.pendingEnd == true &&
          report.dataOrNull?.status == SpeakingSessionStatus.ongoing) {
        _pendingScenarioId = scenarioId;
        _emit(
          SpeakingPhase.waiting,
          session: report.dataOrNull,
          finals: const {},
          audio: const {},
        );
        _resetProcessingWait();
        await _connect();
        return true;
      }
      if (report.dataOrNull?.hasReport != true &&
          report.dataOrNull?.endedWithoutStudentTurns != true) {
        if (_httpStatus(report.failureOrNull) == 409) {
          final entry = _entry!.actions(
            hintKey: _entry!.hintKey,
            endRequested: false,
            pendingEnd: false,
          );
          final saved = await _journal.write(entry);
          if (saved.isSuccess) _entry = entry;
        }
        await loadActive();
        _emit(state.phase, failure: report.failureOrNull ?? _unconfirmed);
        return false;
      }
      if (!await _rememberReport(report.dataOrNull!)) return false;
      final cleared = await _journal.clear();
      if (!_alive) return false;
      if (cleared.isFailure) {
        _emit(state.phase, failure: cleared.failureOrNull);
        return false;
      }
      _entry = null;
      await loadActive();
      if (!_alive || _suspended) return false;
      if (!state.activeLoaded ||
          state.activeFailure != null ||
          state.resumeCandidate != null) {
        _emit(
          state.phase,
          failure: state.activeFailure ?? _unconfirmed,
          activeFailure: state.activeFailure,
        );
        return false;
      }
      await _beginStart(scenarioId);
      // A persisted new Start is recovered with its original key, even on timeout.
      return _entry != null;
    } finally {
      _switching = false;
      _emit(
        state.phase,
        failure: state.failure,
        activeFailure: state.activeFailure,
      );
      _finishOperation();
    }
  }

  Future<void> _completeDeferredSwitch() async {
    final scenario = _pendingScenarioId;
    if (scenario == null ||
        state.session?.hasReport != true ||
        !_alive ||
        _suspended) {
      return;
    }
    final wasBusy = _busy;
    final wasSwitching = _switching;
    _busy = true;
    _switching = true;
    try {
      if (!await _rememberReport(state.session!)) return;
      final cleared = await _journal.clear();
      if (!_alive || _suspended) return;
      if (cleared.isFailure) {
        _emit(SpeakingPhase.report, failure: cleared.failureOrNull);
        return;
      }
      _pendingScenarioId = null;
      _entry = null;
      _localMessage = null;
      _inputPreview = null;
      _processingTargetId = null;
      _resumeSessionId = null;
      _reportTimer?.cancel();
      _reportTimer = null;
      emit(const SpeakingSessionState(switching: true));
      await loadActive();
      if (!_alive ||
          _suspended ||
          !state.activeLoaded ||
          state.activeFailure != null ||
          state.resumeCandidate != null) {
        return;
      }
      await _beginStart(scenario);
    } finally {
      _switching = wasSwitching;
      _emit(
        state.phase,
        failure: state.failure,
        activeFailure: state.activeFailure,
      );
      if (!wasBusy) _finishOperation();
    }
  }

  bool get canLeaveSelection =>
      !_busy &&
      !_reconciling &&
      _entry != null &&
      !_entry!.unresolvedInput &&
      !_entry!.endRequested &&
      state.session?.turns.any((t) => t.status == SpeakingTurnStatus.failed) ==
          true;

  Future<void> finishSelection() async {
    if (_busy ||
        !_alive ||
        (_entry?.unresolvedInput == true &&
            state.session?.status != SpeakingSessionStatus.completed) ||
        (state.session?.status != SpeakingSessionStatus.completed &&
            !canLeaveSelection)) {
      return;
    }
    _busy = true;
    await _disconnect();
    if (state.session?.status == SpeakingSessionStatus.completed &&
        !await _updateReports(null, removeId: state.session!.id)) {
      _finishOperation();
      return;
    }
    _reportTimer?.cancel();
    _reportTimer = null;
    final retainedPath = _entry?.audioPath ?? _entry?.textPath;
    final result = await _journal.clear();
    if (_alive && result.isSuccess) {
      if (retainedPath != null) {
        unawaited(
          speakingCleanup(() => _journal.releaseRecording(retainedPath)),
        );
      }
      _entry = null;
      _localMessage = null;
      _processingTargetId = null;
      _resumeSessionId = null;
      _pendingScenarioId = null;
      emit(const SpeakingSessionState());
      await loadActive();
    } else if (_alive) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
    }
    _finishOperation();
  }

  Future<void> foreground() async {
    if (!_alive) return;
    _reportPolls = 0;
    _suspended = false;
    _resetProcessingWait();
    if (_busy || _reconciling) {
      _resumePending = true;
    } else {
      await _resumeForeground();
    }
  }

  Future<void> _resumeForeground() async {
    if (_emptyEndSessionId != null && state.failure != null) return;
    if (state.session == null) {
      if (_entry != null &&
          _entry!.sessionId == null &&
          (state.phase == SpeakingPhase.starting ||
              state.phase == SpeakingPhase.recovering)) {
        await recoverPrevious();
      } else {
        // An interrupted selection must not reopen an unrelated journal ID.
        await loadActive();
        if (_alive &&
            !_suspended &&
            (state.phase == SpeakingPhase.starting ||
                state.phase == SpeakingPhase.recovering)) {
          _emit(SpeakingPhase.initial, activeFailure: state.activeFailure);
        }
      }
    } else if (_entry == null) {
      await loadActive();
    } else if (_entry!.sessionId == null) {
      await recoverPrevious();
    } else {
      await reconcile();
    }
  }

  @override
  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    _closing = true;
    _restoreTimer?.cancel();
    _reportTimer?.cancel();
    _processingTimer?.cancel();
    unawaited(_disconnect());
    _repository.cancelPendingRequests();
    return _closeFuture = super.close();
  }

  static const _unconfirmed = AppFailure(
    code: AppErrorCode.timeout,
    message: 'Speaking response not confirmed.',
  );
  int? _httpStatus(AppFailure? failure) {
    final error = failure?.cause;
    return error is SpeakingError ? error.httpStatus : null;
  }

  bool _uncertain(AppFailure? failure) =>
      failure?.code == AppErrorCode.timeout ||
      failure?.code == AppErrorCode.networkUnavailable ||
      (_httpStatus(failure) ?? 0) >= 500;
  static const _unsupported = AppFailure(
    code: AppErrorCode.validation,
    message: 'Speaking action unavailable.',
  );
}
