import 'dart:convert';
import 'dart:io';

import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_journal.dart';
import 'speaking_recovery_storage.dart';

final class SpeakingJournalImpl implements SpeakingJournal {
  SpeakingJournalImpl({
    required String accountId,
    required TokenManager tokenManager,
    SpeakingRecoveryStorage? storage,
    Future<SharedPreferences> Function()? preferences,
    Future<Directory> Function()? supportDirectory,
  }) : _account = SpeakingRecoveryStorage.accountKey(accountId),
       _accountId = accountId,
       _tokens = tokenManager,
       _revision = tokenManager.sessionRevision,
       _storage =
           storage ??
           SpeakingRecoveryStorage(
             preferences: preferences,
             supportDirectory: supportDirectory,
           );
  final String _account;
  final String _accountId;
  final TokenManager _tokens;
  final int _revision;
  final SpeakingRecoveryStorage _storage;
  Future<SharedPreferences> _preferences() => _storage.preferences();
  String get _key => 'speaking.journal.v1.$_account';
  Future<Directory> _root() => _storage.root(_account);

  bool get _active =>
      _tokens.sessionRevision == _revision &&
      _tokens.currentTokenPair?.snapshot?.userId == _accountId;

  void _requireActive() {
    if (!_active) {
      throw const AppFailure(
        code: AppErrorCode.unauthorized,
        message: 'The originating session is no longer active.',
      );
    }
  }

  Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      _requireActive();
      return await _storage.run(_account, () async {
        _requireActive();
        final value = await action();
        _requireActive();
        return Result.success(value);
      });
    } on AppFailure catch (failure) {
      return Result.failure(failure);
    } on Object {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Speaking recovery storage unavailable.',
        ),
      );
    }
  }

  @override
  Future<Result<SpeakingJournalEntry?>> read() => _run(() async {
    final prefs = await _preferences();
    await prefs.reload();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final scenario = json['scenarioId'] as int;
    final startKey = json['startKey'] as String;
    if (scenario <= 0 ||
        !RegExp(r'^[A-Za-z0-9_-]{8,100}$').hasMatch(startKey)) {
      throw const FormatException();
    }
    final entry = SpeakingJournalEntry(
      scenarioId: scenario,
      startKey: startKey,
      sessionId: json['sessionId'] as int?,
      greetingTurnId: json['greetingTurnId'] as int?,
      inputKey: json['inputKey'] as String?,
      audioPath: json['audioPath'] as String?,
      baselineIndex: json['baselineIndex'] as int?,
      studentTurnId: json['studentTurnId'] as int?,
      textPath: json['textPath'] as String?,
      hintKey: json['hintKey'] as String?,
      endRequested: json['endRequested'] == true,
      pendingEnd: json['pendingEnd'] == true,
      sessionStatus: _status(json['sessionStatus']),
    );
    if (entry.audioPath != null && !await _owns(entry.audioPath!)) {
      throw const FormatException();
    }
    if (entry.textPath != null && !await _owns(entry.textPath!)) {
      throw const FormatException();
    }
    return entry;
  });

  @override
  Future<Result<void>> write(SpeakingJournalEntry entry) => _run(() async {
    final stored = await (await _preferences()).setString(
      _key,
      jsonEncode({
        'scenarioId': entry.scenarioId,
        'startKey': entry.startKey,
        'sessionId': entry.sessionId,
        'greetingTurnId': entry.greetingTurnId,
        'inputKey': entry.inputKey,
        'audioPath': entry.audioPath,
        'baselineIndex': entry.baselineIndex,
        'studentTurnId': entry.studentTurnId,
        'textPath': entry.textPath,
        'hintKey': entry.hintKey,
        'endRequested': entry.endRequested,
        'pendingEnd': entry.pendingEnd,
        'sessionStatus': entry.sessionStatus?.name,
      }),
    );
    if (!stored) throw const FileSystemException('Journal write failed.');
  });

  SpeakingSessionStatus? _status(Object? value) {
    for (final status in SpeakingSessionStatus.values) {
      if (status.name == value) return status;
    }
    return null;
  }

  @override
  Future<Result<List<SpeakingReportReference>>> readReports() => _run(() async {
    final prefs = await _preferences();
    await prefs.reload();
    final raw = prefs.getString('$_key.reports');
    if (raw == null) return <SpeakingReportReference>[];
    final items = jsonDecode(raw) as List<dynamic>;
    return items
        .map((value) {
          final json = value as Map<String, dynamic>;
          final id = json['sessionId'] as int;
          final scenario = json['scenarioId'] as int;
          final status = _status(json['status']);
          if (id <= 0 ||
              scenario <= 0 ||
              !const {
                SpeakingSessionStatus.evaluating,
                SpeakingSessionStatus.evaluationFailed,
                SpeakingSessionStatus.completed,
              }.contains(status)) {
            throw const FormatException('Invalid report reference.');
          }
          return SpeakingReportReference(id, scenario, status!);
        })
        .toList(growable: false);
  });

  @override
  Future<Result<void>> writeReports(List<SpeakingReportReference> reports) =>
      _run(() async {
        final stored = await (await _preferences()).setString(
          '$_key.reports',
          jsonEncode([
            for (final report in reports)
              {
                'sessionId': report.sessionId,
                'scenarioId': report.scenarioId,
                'status': report.status.name,
              },
          ]),
        );
        if (!stored) throw const FileSystemException('Report write failed.');
      });

  @override
  Future<Result<String>> retainRecording(
    String originalPath,
    String inputKey,
  ) => _run(() async {
    if (!RegExp(r'^[A-Za-z0-9_-]{8,100}$').hasMatch(inputKey)) {
      throw const FormatException();
    }
    final root = await (await _root()).create(recursive: true);
    final target = File('${root.path}/$inputKey.wav');
    if (!await _owns(target.path) || await target.exists()) {
      throw const FileSystemException('Recording already retained.');
    }
    final original = File(originalPath);
    final size = await original.length();
    // Mono 16kHz PCM16 WAV, at least 500ms of payload; empty/header-only
    // recordings must never reach the input endpoint.
    if (size < 16044 || size > 5 * 1024 * 1024) throw const FormatException();
    // One byte-for-byte copy out of OS-evictable temp storage for crash recovery.
    try {
      await original.copy(target.path);
      if (await target.length() != size) {
        throw const FileSystemException('Incomplete recording copy.');
      }
    } on Object {
      if (await target.exists()) await target.delete();
      rethrow;
    }
    return target.path;
  });

  Future<bool> _owns(String path) => _storage.owns(_account, path);

  @override
  Future<Result<String>> retainText(String text, String inputKey) =>
      _run(() async {
        if (!RegExp(r'^[A-Za-z0-9_-]{8,100}$').hasMatch(inputKey) ||
            text.trim().isEmpty ||
            text.length > 4000) {
          throw const FormatException();
        }
        final root = await (await _root()).create(recursive: true);
        final file = File('${root.path}/$inputKey.txt');
        if (!await _owns(file.path) || await file.exists()) {
          throw const FileSystemException();
        }
        try {
          await file.writeAsString(text, encoding: utf8, flush: true);
        } on Object {
          if (await file.exists()) await file.delete();
          rethrow;
        }
        return file.path;
      });

  @override
  Future<Result<String>> readText(String ownedPath) => _run(() async {
    if (!await _owns(ownedPath) || !ownedPath.endsWith('.txt')) {
      throw const FormatException();
    }
    final file = File(ownedPath);
    if (await file.length() > 16000) throw const FormatException();
    return file.readAsString(encoding: utf8);
  });

  @override
  Future<void> releaseRecording(String ownedPath) async {
    if (!_active) return;
    await _storage.run(_account, () async {
      if (!_active || !await _owns(ownedPath)) return;
      final file = File(ownedPath);
      if (await file.exists()) await file.delete();
    });
  }

  Future<void> _claimQueue = Future.value();
  @override
  Future<Result<bool>> claimAutoplay(int sessionId, int turnId) {
    final next = _claimQueue.then(
      (_) => _run(() async {
        final prefs = await _preferences();
        final key = 'speaking.autoplay.v1.$_account.$sessionId';
        final played = {...?prefs.getStringList(key)};
        if (!played.add('$turnId')) return false;
        if (!await prefs.setStringList(key, played.toList())) {
          throw const FileSystemException();
        }
        return true;
      }),
    );
    _claimQueue = next.then((_) {});
    return next;
  }

  @override
  Future<Result<void>> clear() => _run(() async {
    if (!await (await _preferences()).remove(_key)) {
      throw const FileSystemException();
    }
  });
}
