import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/ai_tutor/data/tutor_mapper.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/bloc/tutor_stream_reducer.dart';
import 'tutor_fakes.dart';

const request = TutorSendRequest(
  clientMessageId: 'test-uuid',
  content: 'Question',
);
const receipt = TutorSendReceipt(10, 11, TutorMessageStatus.streaming);
void main() {
  test(
    'lagging partial snapshot does not erase received text or silence deltas',
    () {
      final reducer = TutorStreamReducer(1)..acknowledge(receipt, request);
      reducer.apply(const TutorDelta(11, 1, 'Question [42]'));
      reducer.snapshot([tutorMessage(11, content: 'Question')]);
      reducer.apply(const TutorDelta(11, 2, ' explained'));
      expect(reducer.message(11)!.content, 'Question [42] explained');
      reducer.apply(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
      expect(reducer.message(11)!.terminal, isTrue);
    },
  );
  test(
    'an older REST correction does not reorder or mutate published rows',
    () {
      final r = TutorStreamReducer(1)
        ..snapshot([
          tutorMessage(9, content: 'last'),
          tutorMessage(3, content: 'old'),
        ]);
      final before = r.messages;
      r.snapshot([tutorMessage(3, content: 'corrected')]);
      expect(r.messages.map((m) => m.id), [3, 9]);
      expect(before.first.content, 'old');
      expect(r.messages.first.content, 'corrected');
      expect(r.messages.last, same(before.last));
    },
  );
  test('message snapshots are cached, immutable and invalidated on change', () {
    final r = TutorStreamReducer(1)..acknowledge(receipt, request);
    final initial = r.messages;
    expect(identical(initial, r.messages), isTrue);
    expect(() => initial.clear(), throwsUnsupportedError);
    r.apply(const TutorDelta(11, 1, 'Hello'));
    final updated = r.messages;
    expect(identical(initial, updated), isFalse);
    expect(initial.last.content, isEmpty);
    expect(updated.last.content, 'Hello');
    expect(identical(updated, r.messages), isTrue);
    r.apply(const TutorDelta(11, 1, 'duplicate'));
    expect(identical(updated, r.messages), isTrue);
    r.clear();
    expect(r.messages, isEmpty);
    expect(updated.last.content, 'Hello');
  });
  test('a conflict arriving during REST keeps reconciliation pending', () {
    final r = TutorStreamReducer(1)..acknowledge(receipt, request);
    r.apply(const TutorDone(11, TutorMessageStatus.completed, 'First'));
    final versions = r.versions;
    r.apply(const TutorDone(11, TutorMessageStatus.cancelled, 'Cancelled'));
    r.snapshot([
      tutorMessage(11, content: 'Stale', status: TutorMessageStatus.completed),
    ], startedAt: versions);
    expect(r.needsReconcile, isTrue);
    expect(r.message(11)!.content, 'First');
  });
  test(
    'same-status conflicting terminal content reconciles instead of replacing',
    () {
      final r = TutorStreamReducer(1)..acknowledge(receipt, request);
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'First'));
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Different'));
      expect(r.message(11)!.content, 'First');
      expect(r.needsReconcile, isTrue);
      r.snapshot([tutorMessage(1, status: TutorMessageStatus.completed)]);
      expect(r.needsReconcile, isTrue);
      r.snapshot([
        tutorMessage(
          11,
          content: 'Authoritative',
          status: TutorMessageStatus.completed,
        ),
      ]);
      expect(r.needsReconcile, isFalse);
      expect(r.message(11)!.content, 'Authoritative');
    },
  );
  test('ordered contiguous deltas deduplicated; gaps remain buffered', () {
    final r = TutorStreamReducer(1)..acknowledge(receipt, request);
    r.apply(const TutorDelta(11, 3, 'C'));
    expect(r.message(11)!.content, '');
    r.apply(const TutorDelta(11, 1, 'A'));
    r.apply(const TutorDelta(11, 1, 'duplicate'));
    expect(r.message(11)!.content, 'A');
    r.apply(const TutorDelta(11, 2, 'B'));
    expect(r.message(11)!.content, 'ABC');
  });
  test(
    'done before acknowledgement replaces gaps; late delta cannot append',
    () {
      final r = TutorStreamReducer(1);
      r.apply(const TutorDelta(11, 5, 'lost'));
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
      expect(r.messages, isEmpty);
      r.acknowledge(receipt, request);
      r.apply(const TutorDelta(11, 1, 'late'));
      r.acknowledge(receipt, request);
      expect(r.messages.length, 2);
      expect(r.message(11)!.content, 'Final');
    },
  );
  test('error without content retains partial text and requests REST', () {
    final r = TutorStreamReducer(1)..acknowledge(receipt, request);
    r.apply(const TutorDelta(11, 1, 'Partial'));
    r.apply(const TutorError(11, 9504));
    expect(r.message(11)!.content, 'Partial');
    expect(r.message(11)!.status, TutorMessageStatus.failed);
    expect(r.needsReconcile, isTrue);
  });
  test(
    'late metadata accepted after done and repeated terminal is idempotent',
    () {
      final r = TutorStreamReducer(1)..acknowledge(receipt, request);
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
      r.apply(
        const TutorCitations(11, [
          TutorCitation(
            number: 2,
            sourceType: 'VOCABULARY',
            sourceId: 8,
            title: 'Word',
          ),
        ]),
      );
      r.apply(
        const TutorActions(11, [
          TutorAction(type: 'OPEN_VOCABULARY', id: 8, label: 'Open'),
        ]),
      );
      expect(r.message(11)!.citations.single.number, 2);
      expect(r.message(11)!.actions.single.id, 8);
      expect(r.needsReconcile, isFalse);
    },
  );
  test(
    'conflicting terminal events require REST, cancellation ignores delta',
    () {
      final r = TutorStreamReducer(1)..acknowledge(receipt, request);
      r.apply(const TutorDone(11, TutorMessageStatus.cancelled, 'Stopped'));
      r.apply(const TutorDelta(11, 1, 'late'));
      r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Conflict'));
      expect(r.message(11)!.content, 'Stopped');
      expect(r.needsReconcile, isTrue);
      r.snapshot([
        tutorMessage(
          11,
          content: 'Server',
          status: TutorMessageStatus.completed,
        ),
      ]);
      expect(r.message(11)!.content, 'Server');
      expect(r.needsReconcile, isFalse);
    },
  );
  test('REST streaming snapshot never appends deltas without baseline', () {
    final r = TutorStreamReducer(1)
      ..snapshot([tutorMessage(11, content: 'Snapshot')]);
    r.apply(const TutorDelta(11, 1, 'duplicate'));
    expect(r.message(11)!.content, 'Snapshot');
    r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Authoritative'));
    expect(r.message(11)!.content, 'Authoritative');
  });
  test('stale REST cannot regress newer terminal or late metadata', () {
    final r = TutorStreamReducer(1)..acknowledge(receipt, request);
    final versions = r.versions;
    r.apply(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
    r.snapshot([tutorMessage(11, content: 'Old')], startedAt: versions);
    expect(r.message(11)!.content, 'Final');
  });
  test(
    'foreign conversation and orphan events never create visible bubbles',
    () {
      final r = TutorStreamReducer(1)
        ..snapshot([tutorMessage(77, conversation: 2)]);
      r.apply(const TutorDone(77, TutorMessageStatus.completed, 'Other user'));
      r.acknowledge(receipt, request);
      expect(r.messages.map((m) => m.id), [10, 11]);
    },
  );
  test(
    'orphan buffers expire, have count and size bounds, clear on session end',
    () {
      var time = DateTime(2026);
      final r = TutorStreamReducer(1, now: () => time);
      for (var i = 1; i < 100; i++) {
        r.apply(TutorDelta(i, 1, 'x'));
      }
      expect(r.orphanCount, lessThanOrEqualTo(16));
      time = time.add(const Duration(seconds: 31));
      r.apply(const TutorDelta(100, 1, 'x'));
      expect(r.orphanCount, 1);
      r.clear();
      expect(r.orphanCount, 0);
    },
  );
  test(
    'unknown/malformed optional metadata does not crash; identities strict',
    () {
      final m = TutorMapper.message({
        'id': 1,
        'conversationId': 2,
        'role': 'FUTURE',
        'status': 'FUTURE',
        'citations': [
          null,
          <String, Object?>{},
          {'n': 1, 'sourceId': 5, 'sourceType': 'FUTURE', 'title': 'Title'},
        ],
        'actions': 'bad',
      });
      expect(m.role, TutorRole.unknown);
      expect(m.status, TutorMessageStatus.unknown);
      expect(m.citations.single.sourceType, 'FUTURE');
      expect(m.actions, isEmpty);
      expect(() => TutorMapper.message({'id': 1}), throwsFormatException);
      expect(TutorMapper.event('tutor.future', {'messageId': 1}), isNull);
      expect(
        TutorMapper.event('tutor.delta', {'messageId': 1, 'seq': null}),
        isNull,
      );
    },
  );
  test('summary serialization omits content and optional bound document', () {
    expect(
      TutorMapper.request(
        const TutorSendRequest(
          clientMessageId: 'uuid-test',
          mode: TutorMessageMode.summary,
        ),
      ),
      {'clientMessageId': 'uuid-test', 'mode': 'SUMMARY'},
    );
    expect(
      TutorMapper.request(
        const TutorSendRequest(
          clientMessageId: 'uuid-test',
          mode: TutorMessageMode.summary,
          documentId: 70,
        ),
      )['documentId'],
      70,
    );
  });
  test(
    'attachment validation follows configured types and size including XLSX',
    () {
      TutorFile file(String name, int size) => TutorFile(
        name: name,
        size: size,
        openRead: () => const Stream.empty(),
      );
      final policy = FakeTutorRepository.settings.attachment;
      expect(policy.validate(file('a.PDF', 20)), isNull);
      expect(policy.validate(file('a.xlsx', 20)), isNull);
      expect(policy.validate(file('a.exe', 20)), 9508);
      expect(policy.validate(file('a.txt', 0)), 9509);
      expect(policy.validate(file('a.docx', policy.maxBytes + 1)), 9509);
    },
  );
}
