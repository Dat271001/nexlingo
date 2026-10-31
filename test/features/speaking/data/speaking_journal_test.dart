import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/features/speaking/data/storage/speaking_journal_impl.dart';
import 'package:nexlingo/features/speaking/data/storage/speaking_recovery_storage.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_token_storage.dart';

void main() {
  late Directory root;
  late SpeakingJournalImpl journal;
  late Map<String, TokenManager> tokens;
  late SpeakingRecoveryStorage storage;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('speaking-test-');
    storage = SpeakingRecoveryStorage(supportDirectory: () async => root);
    tokens = {};
    for (final account in ['account-a', 'account-b', 'other']) {
      final manager = TokenManager(FakeTokenStorage());
      await manager.establishSession(
        TokenPair(
          accessToken: account,
          refreshToken: 'refresh',
          snapshot: SessionSnapshot(
            userId: account,
            fullName: 'Test',
            email: 'test@example.test',
            updatedAt: DateTime(2026),
          ),
        ),
      );
      tokens[account] = manager;
    }
    journal = SpeakingJournalImpl(
      accountId: 'account-a',
      tokenManager: tokens['account-a']!,
      storage: storage,
      supportDirectory: () async => root,
    );
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });
  test('journal is account scoped and survives owner recreation', () async {
    const entry = SpeakingJournalEntry(
      scenarioId: 1,
      startKey: 'original-start-key',
    );
    expect((await journal.write(entry)).isSuccess, true);
    final next = SpeakingJournalImpl(
      accountId: 'account-a',
      tokenManager: tokens['account-a']!,
      storage: storage,
      supportDirectory: () async => root,
    );
    final other = SpeakingJournalImpl(
      accountId: 'account-b',
      tokenManager: tokens['account-b']!,
      storage: storage,
      supportDirectory: () async => root,
    );
    expect((await next.read()).dataOrNull!.startKey, entry.startKey);
    expect((await other.read()).dataOrNull, isNull);
  });
  test(
    'private text payload is frozen, account-scoped and absent from preferences',
    () async {
      const text = 'Private learner answer with spaces  ';
      final path = (await journal.retainText(
        text,
        'original-text-key',
      )).dataOrNull!;
      final entry =
          const SpeakingJournalEntry(
                scenarioId: 1,
                startKey: 'original-start-key',
                sessionId: 42,
              )
              .textInput('original-text-key', path, 3)
              .actions(hintKey: 'pending-hints-key', endRequested: true);
      await journal.write(entry);
      final recovered = (await journal.read()).dataOrNull!;
      expect(recovered.textPath, path);
      expect(recovered.hintKey, 'pending-hints-key');
      expect(recovered.endRequested, true);
      expect((await journal.readText(path)).dataOrNull, text);
      expect(
        (await journal.retainText('different', 'original-text-key')).isFailure,
        true,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().map(prefs.get).join(), isNot(contains(text)));
      final other = SpeakingJournalImpl(
        accountId: 'other',
        tokenManager: tokens['other']!,
        storage: storage,
        supportDirectory: () async => root,
      );
      expect((await other.readText(path)).isFailure, true);
      await other.releaseRecording(path);
      expect(await File(path).exists(), true);
      await journal.releaseRecording(path);
      expect(await File(path).exists(), false);
    },
  );
  test(
    'retained bytes never change; cannot overwrite or delete another file',
    () async {
      final original = File('${root.path}/original.wav');
      final bytes = List.generate(32044, (i) => i % 256);
      await original.writeAsBytes(bytes);
      final retained = (await journal.retainRecording(
        original.path,
        'frozen-input-key',
      )).dataOrNull!;
      expect(await File(retained).readAsBytes(), bytes);
      expect(
        (await journal.retainRecording(
          original.path,
          'frozen-input-key',
        )).isFailure,
        true,
      );
      await journal.releaseRecording(original.path);
      expect(await original.exists(), true);
      await journal.releaseRecording(retained);
      expect(await File(retained).exists(), false);
    },
  );
  test(
    'autoplay guard survives recovery, with account/session isolation',
    () async {
      expect((await journal.claimAutoplay(42, 103)).dataOrNull, true);
      final next = SpeakingJournalImpl(
        accountId: 'account-a',
        tokenManager: tokens['account-a']!,
        storage: storage,
        supportDirectory: () async => root,
      );
      expect((await next.claimAutoplay(42, 103)).dataOrNull, false);
      expect((await next.claimAutoplay(43, 103)).dataOrNull, true);
      final other = SpeakingJournalImpl(
        accountId: 'account-b',
        tokenManager: tokens['account-b']!,
        storage: storage,
        supportDirectory: () async => root,
      );
      expect((await other.claimAutoplay(42, 103)).dataOrNull, true);
    },
  );
  test('deferred End and independent report IDs survive recreation', () async {
    await journal.write(
      const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'original-key',
        sessionId: 42,
        pendingEnd: true,
        sessionStatus: SpeakingSessionStatus.ongoing,
      ),
    );
    await journal.writeReports(const [
      SpeakingReportReference(9, 2, SpeakingSessionStatus.evaluating),
    ]);
    final next = SpeakingJournalImpl(
      accountId: 'account-a',
      tokenManager: tokens['account-a']!,
      storage: storage,
      supportDirectory: () async => root,
    );
    expect((await next.read()).dataOrNull!.pendingEnd, true);
    expect(
      (await next.read()).dataOrNull!.sessionStatus,
      SpeakingSessionStatus.ongoing,
    );
    await next.clear();
    expect((await next.readReports()).dataOrNull!.single.sessionId, 9);
  });
}
