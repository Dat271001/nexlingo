import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import '../../domain/entities/speaking_event.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_cleanup.dart';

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
  SpeakingPendingMessage accepted(int id) => SpeakingPendingMessage(
    key: key,
    text: text,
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
  bool get canRecord =>
      phase == SpeakingPhase.ready &&
      session?.canSubmit == true &&
      !pendingInput &&
      !endRequested &&
      !hintsLoading;
}

final class SpeakingSessionCubit extends Cubit<SpeakingSessionState> {
  SpeakingSessionCubit({
    required SpeakingRepository repository,
    required SpeakingJournal journal,
    String Function()? newKey,
    this.reconnectDelay = const Duration(seconds: 1),
  }) : _repository = repository.scoped(),
       _journal = journal,
       _newKey = newKey ?? _randomKey,
       super(const SpeakingSessionState());
  final SpeakingRepository _repository;
  final SpeakingJournal _journal;
  final String Function() _newKey;
  final Duration reconnectDelay;
  SpeakingJournalEntry? _entry;
  StreamSubscription<Result<SpeakingEvent>>? _stream;
  Timer? _timer;
  int _reportPolls = 0;
  int? _processingTargetId;
  int _generation = 0, _retries = 0;
  bool _busy = false,
      _suspended = false,
      _closing = false,
      _reconciling = false;
  bool _initialized = false;
  bool _resumePending = false;
  SpeakingPendingMessage? _localMessage;
  Future<void>? _closeFuture;
  static String _randomKey() => base64UrlEncode(
    List.generate(24, (_) => Random.secure().nextInt(256)),
  ).replaceAll('=', '');
  bool get _alive => !_closing && !isClosed;
  bool _current(int gen) => _alive && !_suspended && gen == _generation;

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
    AppFailure? activeFailure,
    bool clearHintsFailure = false,
  }) {
    if (!_alive ||
        isSpeakingCancellation(failure) ||
        isSpeakingCancellation(hintsFailure) ||
        isSpeakingCancellation(activeFailure)) {
      return;
    }
    emit(
      SpeakingSessionState(
        phase: phase,
        session: session ?? state.session,
        failure: failure,
        hasRecovery: _entry != null,
        pendingInput: pendingInput ?? state.pendingInput,
        finalTextIds: finals ?? state.finalTextIds,
        audioReadyIds: audio ?? state.audioReadyIds,
        endRequested: _entry?.endRequested ?? false,
        hints: hints ?? state.hints,
        hintsLoading: hintsLoading ?? state.hintsLoading,
        hintsLoaded: hintsLoaded ?? state.hintsLoaded,
        hintsFailure: clearHintsFailure
            ? null
            : hintsFailure ?? state.hintsFailure,
        activeSessions: activeSessions ?? state.activeSessions,
        activeLoading: activeLoading ?? state.activeLoading,
        activeFailure: activeFailure,
        localMessage: _localMessage,
      ),
    );
  }

  Future<void> initialize() async {
    if (_busy || _initialized) return;
    _busy = true;
    final result = await _journal.read();
    _finishOperation();
    if (!_alive) return;
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      return;
    }
    _entry = result.dataOrNull;
    _initialized = true;
    _emit(SpeakingPhase.initial);
    if (_entry == null) await loadActive();
  }

  Future<void> start(int scenarioId) async {
    if (_busy ||
        !_initialized ||
        _entry != null ||
        state.session != null ||
        scenarioId <= 0) {
      return;
    }
    _busy = true;
    _emit(SpeakingPhase.starting);
    final entry = SpeakingJournalEntry(
      scenarioId: scenarioId,
      startKey: _newKey(),
    );
    final stored = await _journal.write(entry);
    if (!_alive) {
      _finishOperation();
      return;
    }
    if (stored.isFailure) {
      _finishOperation();
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
      return;
    }
    _entry = entry;
    await _startRequest();
    _finishOperation();
  }

  Future<void> _startRequest() async {
    if (!_alive || _suspended) return;
    final entry = _entry!;
    final result = await _repository.start(entry.scenarioId, entry.startKey);
    if (!_alive) return;
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      return;
    }
    await _acceptSession(result.dataOrNull!);
  }

  Future<void> _acceptSession(SpeakingSession session) async {
    final entry = _entry!.acceptedSession(session.id, session.greetingTurnId);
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
    _emit(SpeakingPhase.waiting, session: session);
    _retries = 0;
    await _connect();
  }

  Future<void> resume() async {
    if (_busy || _entry == null) return;
    _busy = true;
    _suspended = false;
    final entry = _entry!;
    if (entry.sessionId == null) {
      _emit(SpeakingPhase.recovering);
      final result = await _recoverStart(entry.startKey);
      if (!_alive) {
        _finishOperation();
        return;
      }
      if (result.isSuccess) {
        await _acceptSession(result.dataOrNull!);
      } else {
        _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      }
    } else {
      await _reconcile();
    }
    _finishOperation();
  }

  Future<void> retryMutation() async {
    if (_busy || _reconciling || !_alive || _suspended || _entry == null) {
      return;
    }
    final error = state.failure?.cause;
    if (error is SpeakingError && error.code == 8104) return;
    _busy = true;
    final entry = _entry!;
    if (entry.sessionId == null) {
      // Read first. A retry still uses the original Start key and scenario.
      final recovered = await _recoverStart(entry.startKey);
      if (_alive && !_suspended) {
        if (recovered.isSuccess) {
          await _acceptSession(recovered.dataOrNull!);
        } else {
          final cause = recovered.failureOrNull?.cause;
          if (cause is SpeakingError && cause.httpStatus == 404) {
            await _startRequest();
          } else {
            _emit(SpeakingPhase.failure, failure: recovered.failureOrNull);
          }
        }
      }
    } else if (entry.unresolvedInput &&
        (entry.audioPath != null || entry.textPath != null)) {
      final report = await _repository.report(entry.sessionId!);
      if (_alive && !_suspended) {
        if (report.isSuccess) {
          _emit(SpeakingPhase.uploading, session: report.dataOrNull);
        }
        // Report does not expose input key/hash: never infer identity from text.
        await _sendInputEntry();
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
    return _alive &&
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
    _busy = true;
    final key = _newKey();
    _localMessage = SpeakingPendingMessage(key: key, duration: duration);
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
    _processingTargetId = null;
    _emit(SpeakingPhase.uploading, pendingInput: true);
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
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      return;
    }
    final accepted = entry.acceptedInput(result.dataOrNull!.turnId);
    _localMessage = _localMessage?.accepted(result.dataOrNull!.turnId);
    _emit(SpeakingPhase.waiting, pendingInput: true);
    final stored = await _journal.write(accepted);
    if (stored.isFailure) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
      return;
    }
    await _journal.releaseRecording((entry.textPath ?? entry.audioPath)!);
    if (!_alive) return;
    _entry = accepted;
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
    unawaited(
      speakingCleanup(() async {
        await _stream?.cancel();
      }),
    );
    _stream = null;
  }

  Future<void> _connect() async {
    await _disconnect();
    if (!_alive || _suspended || state.session == null) return;
    final gen = _generation;
    var terminal = false;
    _stream = _repository
        .watch(state.session!.id)
        .listen(
          (result) {
            if (!_current(gen)) return;
            if (result.isFailure) {
              terminal = true;
              unawaited(reconcile());
              return;
            }
            final event = result.dataOrNull!;
            final session = state.session!;
            if (event is SpeakingSessionEvent) {
              if (event.sessionId != session.id) return;
              _emit(
                state.phase,
                session: session.replace(status: event.status),
              );
            } else if (event is SpeakingTurnEvent) {
              if (_localMessage?.turnId == event.turn.id) _localMessage = null;
              final finals = {...state.finalTextIds};
              if (event.textFinal) finals.add(event.turn.id);
              _emit(
                SpeakingPhase.waiting,
                session: session.replace(
                  turns: upsertSpeakingTurns(session.turns, [event.turn]),
                ),
                finals: Set.unmodifiable(finals),
                pendingInput:
                    state.pendingInput &&
                    event.turn.id != _entry?.studentTurnId,
              );
              if (event.turn.status == SpeakingTurnStatus.failed) {
                terminal = true;
                unawaited(_disconnect());
                _emit(SpeakingPhase.failure, failure: _unsupported);
              } else if (targetAi?.id == event.turn.id &&
                  event.turn.status == SpeakingTurnStatus.completed &&
                  event.turn.audioStatus != SpeakingAudioStatus.pending) {
                terminal = true;
                unawaited(reconcile());
              }
            } else if (event is SpeakingAudioEvent) {
              if (targetAi?.id == event.turnId) {
                _emit(
                  state.phase,
                  audio: Set.unmodifiable({
                    ...state.audioReadyIds,
                    event.turnId,
                  }),
                );
              }
            } else if (event is SpeakingDoneEvent) {
              if (event.sessionId != session.id) return;
              terminal = true;
              unawaited(reconcile());
            } else if (event is SpeakingErrorEvent) {
              if (event.sessionId != session.id) return;
              terminal = true;
              unawaited(_disconnect());
              _emit(
                SpeakingPhase.failure,
                failure: AppFailure(
                  code: AppErrorCode.server,
                  message: 'Speaking processing failed.',
                  cause: SpeakingError(symbolicCode: event.errorCode),
                ),
              );
            }
          },
          onDone: () {
            if (_current(gen) && !terminal) unawaited(reconcile());
          },
          onError: (Object _) {
            if (_current(gen)) unawaited(reconcile());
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

  Future<void> _reconcile() async {
    if (_reconciling || !_alive || _suspended || _entry?.sessionId == null) {
      return;
    }
    _reconciling = true;
    await _disconnect();
    if (!_alive || _suspended) {
      _reconciling = false;
      return;
    }
    final gen = _generation;
    final reportVisible = state.phase == SpeakingPhase.report;
    _emit(reportVisible ? SpeakingPhase.report : SpeakingPhase.recovering);
    final report = await _repository.report(_entry!.sessionId!);
    _reconciling = false;
    _drainResume();
    if (!_current(gen)) return;
    if (report.isFailure) {
      _emit(SpeakingPhase.failure, failure: report.failureOrNull);
      return;
    }
    final session = report.dataOrNull!;
    if (session.turns.any((turn) => turn.id == _localMessage?.turnId)) {
      _localMessage = null;
    }
    _emit(
      reportVisible ? SpeakingPhase.report : SpeakingPhase.waiting,
      session: session,
      pendingInput: _entry!.unresolvedInput,
    );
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
        _scheduleReportPoll();
      }
      return;
    }
    if (session.turns.any((t) => t.status == SpeakingTurnStatus.failed) ||
        session.status == SpeakingSessionStatus.unknown ||
        session.turns.any(
          (t) =>
              t.status == SpeakingTurnStatus.unknown ||
              t.speaker == SpeakingRole.unknown,
        )) {
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    final target = targetAi;
    if (target?.status == SpeakingTurnStatus.completed && session.canSubmit) {
      _emit(
        SpeakingPhase.ready,
        pendingInput: false,
        audio: target!.audioStatus == SpeakingAudioStatus.ready
            ? Set.unmodifiable({...state.audioReadyIds, target.id})
            : null,
      );
      return;
    }
    if (session.status != SpeakingSessionStatus.ongoing) {
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    if (++_retries > 5) {
      _emit(SpeakingPhase.failure, failure: _unconfirmed);
      return;
    }
    final delay = Duration(
      milliseconds: min(
        15000,
        reconnectDelay.inMilliseconds * (1 << (_retries - 1)),
      ),
    );
    _timer = Timer(delay, () {
      if (_current(gen)) unawaited(_connect());
    });
  }

  Future<void> suspend() async {
    _suspended = true;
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
    _localMessage = SpeakingPendingMessage(key: key, text: text);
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
      !_busy &&
      !_reconciling &&
      _alive &&
      !_suspended &&
      _entry?.sessionId == state.session?.id &&
      _entry?.unresolvedInput == false &&
      state.session?.status != SpeakingSessionStatus.completed &&
      state.session?.status != SpeakingSessionStatus.unknown &&
      state.session?.turns.any(
            (t) =>
                t.id == turnId &&
                (t.status == SpeakingTurnStatus.failed ||
                    t.audioStatus == SpeakingAudioStatus.failed ||
                    t.evaluationStatus == SpeakingEvaluationStatus.failed),
          ) ==
          true;

  bool get canRetrySession =>
      !_busy &&
      !_reconciling &&
      _alive &&
      !_suspended &&
      _entry?.sessionId != null &&
      _entry?.unresolvedInput == false &&
      (state.session?.status == SpeakingSessionStatus.evaluationFailed ||
          state.session?.turns.any((t) => canRetryTurn(t.id)) == true);

  Future<void> retryProcessing({int? turnId}) async {
    if (turnId == null ? !canRetrySession : !canRetryTurn(turnId)) return;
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
        _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      } else {
        _processingTargetId = turnId;
        _retries = 0;
        _reportPolls = 0;
        await _reconcile();
      }
    } finally {
      _finishOperation();
    }
  }

  bool get canEnd =>
      _entry != null &&
      !_busy &&
      !_reconciling &&
      _alive &&
      !_suspended &&
      !_entry!.unresolvedInput &&
      !_entry!.endRequested &&
      state.session?.status == SpeakingSessionStatus.ongoing &&
      state.session!.turns.any((t) => t.speaker == SpeakingRole.student);

  Future<void> endSession() async {
    if (_entry == null || !canEnd) return;
    _busy = true;
    _emit(SpeakingPhase.ending);
    try {
      await _disconnect();
      final entry = _entry!.actions(
        hintKey: _entry!.hintKey,
        endRequested: true,
      );
      final stored = await _journal.write(entry);
      if (!_alive) return;
      if (stored.isFailure) {
        _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
        return;
      }
      _entry = entry;
      await _endRequest();
    } finally {
      _finishOperation();
    }
  }

  Future<void> _endRequest() async {
    _emit(SpeakingPhase.ending);
    final report = await _repository.report(_entry!.sessionId!);
    if (!_alive || _suspended) return;
    if (report.isFailure) {
      _emit(SpeakingPhase.failure, failure: report.failureOrNull);
      return;
    }
    if (report.dataOrNull!.status == SpeakingSessionStatus.unknown) {
      _emit(SpeakingPhase.failure, failure: _unsupported);
      return;
    }
    final result = report.dataOrNull!.status == SpeakingSessionStatus.ongoing
        ? await _repository.end(_entry!.sessionId!)
        : report;
    if (!_alive) return;
    if (result.isFailure) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
      return;
    }
    _emit(
      SpeakingPhase.report,
      session: result.dataOrNull,
      pendingInput: false,
    );
    _reportPolls = 0;
    _scheduleReportPoll();
  }

  void _scheduleReportPoll() {
    _timer?.cancel();
    if (!_alive ||
        _suspended ||
        state.session?.status != SpeakingSessionStatus.evaluating ||
        _reportPolls >= 20) {
      return;
    }
    final gen = _generation;
    _reportPolls++;
    _timer = Timer(const Duration(seconds: 3), () {
      if (_current(gen)) unawaited(reconcile());
    });
  }

  Future<void> loadActive() async {
    if (!_alive || state.activeLoading || _entry != null) return;
    _emit(state.phase, activeLoading: true);
    final result = await _repository.active();
    if (!_alive || _entry != null) return;
    if (isSpeakingCancellation(result.failureOrNull)) {
      _emit(state.phase, activeLoading: false);
      return;
    }
    _emit(
      state.phase,
      activeLoading: false,
      activeSessions: result.dataOrNull,
      activeFailure: result.failureOrNull,
    );
  }

  Future<void> selectActive(SpeakingSession candidate) async {
    if (_busy || !_alive || _entry != null || candidate.scenarioId == null) {
      return;
    }
    if (!state.activeSessions.any((s) => s.id == candidate.id)) return;
    _busy = true;
    _emit(SpeakingPhase.recovering);
    // The known ID is authoritative; this local placeholder is never used by recover/Start.
    final entry = SpeakingJournalEntry(
      scenarioId: candidate.scenarioId!,
      startKey: 'selected_session_${candidate.id}',
      sessionId: candidate.id,
      greetingTurnId: candidate.greetingTurnId,
    );
    final stored = await _journal.write(entry);
    if (_alive && stored.isSuccess) {
      _entry = entry;
      await _reconcile();
    } else if (_alive) {
      _emit(SpeakingPhase.failure, failure: stored.failureOrNull);
    }
    _finishOperation();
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
        _entry?.unresolvedInput == true ||
        (state.session?.status != SpeakingSessionStatus.completed &&
            !canLeaveSelection)) {
      return;
    }
    _busy = true;
    await _disconnect();
    final result = await _journal.clear();
    if (_alive && result.isSuccess) {
      _entry = null;
      _localMessage = null;
      _processingTargetId = null;
      emit(const SpeakingSessionState());
      await loadActive();
    } else if (_alive) {
      _emit(SpeakingPhase.failure, failure: result.failureOrNull);
    }
    _finishOperation();
  }

  Future<void> foreground() async {
    if (!_alive) return;
    _suspended = false;
    _retries = 0;
    _reportPolls = 0;
    if (_busy || _reconciling) {
      _resumePending = true;
    } else {
      await _resumeForeground();
    }
  }

  Future<void> _resumeForeground() async {
    if (_entry == null) {
      await loadActive();
    } else if (_entry!.sessionId == null) {
      await resume();
    } else {
      await reconcile();
    }
  }

  @override
  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    _closing = true;
    unawaited(_disconnect());
    _repository.cancelPendingRequests();
    return _closeFuture = super.close();
  }

  static const _unconfirmed = AppFailure(
    code: AppErrorCode.timeout,
    message: 'Speaking response not confirmed.',
  );
  static const _unsupported = AppFailure(
    code: AppErrorCode.validation,
    message: 'Speaking action unavailable.',
  );
}
