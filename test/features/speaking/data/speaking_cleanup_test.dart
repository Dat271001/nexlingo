import 'dart:async';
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
  late SpeakingRecoveryStorage storage;
  late TokenManager tokens;
  late FakeTokenStorage secure;
  late SpeakingJournalImpl journal;
  TokenPair pair(String id) => TokenPair(
    accessToken: id,
    refreshToken: 'refresh-$id',
    snapshot: SessionSnapshot(
      userId: id,
      fullName: 'Test',
      email: 'test@example.test',
      updatedAt: DateTime(2026),
    ),
  );
  SpeakingJournalImpl owner(String id) => SpeakingJournalImpl(
    accountId: id,
    tokenManager: tokens,
    storage: storage,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('speaking-cleanup-');
    storage = SpeakingRecoveryStorage(supportDirectory: () async => root);
    secure = FakeTokenStorage();
    tokens = TokenManager(
      secure,
      onSessionEnding: storage.purgeAccount,
      onSessionRestoring: storage.reconcile,
    );
    await tokens.establishSession(pair('A'));
    journal = owner('A');
  });
  tearDown(() async => root.delete(recursive: true));

  for (final transition in [
    'logout',
    'expiry',
    'accepted deletion',
    'replacement',
  ]) {
    test(
      '$transition purges audio, text, reports and autoplay; blocks old writes',
      () async {
        final original = File('${root.path}/original.wav');
        await original.writeAsBytes(List.filled(16044, 1));
        final audio = (await journal.retainRecording(
          original.path,
          'audio-input-key',
        )).dataOrNull!;
        final text = (await journal.retainText(
          'Private text',
          'text-input-key',
        )).dataOrNull!;
        await journal.write(
          const SpeakingJournalEntry(scenarioId: 1, startKey: 'start-key-1'),
        );
        await journal.writeReports(const [
          SpeakingReportReference(1, 1, SpeakingSessionStatus.completed),
        ]);
        await journal.claimAutoplay(1, 1);
        if (transition == 'replacement') {
          await tokens.establishSession(pair('B'));
        } else {
          await tokens.clear();
        }
        expect(await File(audio).exists(), isFalse);
        expect(await File(text).exists(), isFalse);
        expect(await original.exists(), isTrue);
        expect(
          (await SharedPreferences.getInstance()).getKeys().where(
            (key) => key.startsWith('speaking.'),
          ),
          isEmpty,
        );
        expect(
          (await journal.retainText('Late', 'late-input-key')).isFailure,
          isTrue,
        );
        expect((await journal.read()).isFailure, isTrue);
      },
    );
  }

  test(
    'write in progress drains before cleanup and cannot recreate a file',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      var delayWrite = false;
      storage = SpeakingRecoveryStorage(
        supportDirectory: () async {
          if (delayWrite && !entered.isCompleted) {
            entered.complete();
            await release.future;
          }
          return root;
        },
      );
      tokens = TokenManager(secure, onSessionEnding: storage.purgeAccount);
      await tokens.establishSession(pair('A'));
      journal = owner('A');
      delayWrite = true;
      final write = journal.retainText('Delayed', 'delayed-input-key');
      await entered.future;
      final logout = tokens.clear();
      release.complete();
      expect((await write).isFailure, isTrue);
      await logout;
      expect(
        await Directory('${root.path}/speaking_uploads/A').exists(),
        isFalse,
      );
      await tokens.establishSession(pair('A'));
      expect((await owner('A').read()).dataOrNull, isNull);
    },
  );

  test(
    'cleanup of A never removes active B files or dot-prefixed account keys',
    () async {
      await journal.retainText('A', 'account-a-input');
      await tokens.establishSession(pair('A.B'));
      final b = owner('A.B');
      final path = (await b.retainText('B', 'account-b-input')).dataOrNull!;
      await b.claimAutoplay(12, 1);
      await storage.purgeAccount('A');
      expect(await File(path).exists(), isTrue);
      expect((await b.claimAutoplay(12, 1)).dataOrNull, isFalse);
      expect((await b.readText(path)).dataOrNull, 'B');
    },
  );

  test(
    'failed deletion leaves tombstone, clears credentials and retries safely',
    () async {
      var failDeletion = true;
      storage = SpeakingRecoveryStorage(
        supportDirectory: () async => root,
        deleteFile: (file) async {
          if (failDeletion) {
            throw const FileSystemException('Simulated deletion failure');
          }
          await file.delete();
        },
      );
      tokens = TokenManager(
        secure,
        onSessionEnding: storage.purgeAccount,
        onSessionRestoring: storage.reconcile,
      );
      await tokens.establishSession(pair('A'));
      journal = owner('A');
      final path = (await journal.retainText(
        'Private',
        'failed-input-key',
      )).dataOrNull!;
      await expectLater(tokens.clear(), throwsA(isA<FileSystemException>()));
      expect(tokens.currentTokenPair, isNull);
      expect(await secure.readTokenPair(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('speaking.cleanup.v1.A'), isTrue);
      await expectLater(
        tokens.establishSession(pair('A')),
        throwsA(isA<FileSystemException>()),
      );
      expect((await owner('A').readText(path)).isFailure, isTrue);
      failDeletion = false;
      await storage.reconcile('A');
      expect(await File(path).exists(), isFalse);
      expect(prefs.getBool('speaking.cleanup.v1.A'), isNull);
    },
  );

  test(
    'restoration removes abandoned files but keeps active session recovery',
    () async {
      final kept = (await journal.retainText(
        'Keep',
        'active-input-key',
      )).dataOrNull!;
      final orphan = File(
        '${root.path}/speaking_uploads/B/orphan-input-key.txt',
      );
      await orphan.parent.create(recursive: true);
      await orphan.writeAsString('Orphan');
      final restored = TokenManager(
        secure,
        onSessionRestoring: storage.reconcile,
      );
      await restored.restore();
      expect(await orphan.exists(), isFalse);
      expect(await File(kept).exists(), isTrue);
      expect(
        (await SpeakingJournalImpl(
          accountId: 'A',
          tokenManager: restored,
          storage: storage,
        ).readText(kept)).dataOrNull,
        'Keep',
      );
    },
  );

  test('unverified entries are not recursively deleted', () async {
    final unrelated = File('${root.path}/speaking_uploads/A/unrelated.json');
    await unrelated.parent.create(recursive: true);
    await unrelated.writeAsString('{}');
    await expectLater(
      storage.purgeAccount('A'),
      throwsA(isA<FileSystemException>()),
    );
    expect(await unrelated.exists(), isTrue);
    expect(() => SpeakingRecoveryStorage.accountKey('..'), throwsArgumentError);
  });
}
