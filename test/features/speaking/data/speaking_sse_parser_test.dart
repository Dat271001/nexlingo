import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/data/stream/speaking_sse_parser.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import '../speaking_fixtures.dart';

void main() {
  const parser = SpeakingSseParser();
  test(
    'session SSE distinguishes absent, null and finite turn allowance',
    () async {
      for (final fields in <Map<String, dynamic>>[
        {},
        {'studentTurnLimit': null},
        {'studentTurnLimit': 7},
      ]) {
        final events = await parser
            .parse(
              Stream.value(
                utf8.encode(
                  'event: session\ndata: ${jsonEncode({'sessionId': 42, 'status': 'ONGOING', ...fields})}\n\n',
                ),
              ),
            )
            .toList();
        final event = events.single as SpeakingSessionEvent;
        expect(event.turnLimitIncluded, fields.containsKey('studentTurnLimit'));
        expect(event.studentTurnLimit, fields['studentTurnLimit']);
      }
    },
  );
  test('session-only terminal events support the runtime contract', () async {
    final events = await parser
        .parse(
          Stream.value(
            utf8.encode(
              'event: done\ndata: {"sessionId":2}\n\n'
              'event: error\ndata: {"sessionId":2}\n\n',
            ),
          ),
        )
        .toList();
    final done = events.first as SpeakingDoneEvent;
    final error = events.last as SpeakingErrorEvent;
    expect(done.sessionId, 2);
    expect(done.turnId, isNull);
    expect(error.sessionId, 2);
    expect(error.turnId, isNull);
    expect(error.errorCode, isNull);
  });

  test(
    'optional terminal metadata remains strictly validated when present',
    () async {
      for (final payload in [
        '{"turnId":0}',
        '{"turnId":"2"}',
        '{"errorCode":42}',
      ]) {
        final json = <String, dynamic>{
          'sessionId': 2,
          ...jsonDecode(payload) as Map<String, dynamic>,
        };
        await expectLater(
          parser
              .parse(
                Stream.value(
                  utf8.encode('event: error\ndata: ${jsonEncode(json)}\n\n'),
                ),
              )
              .toList(),
          throwsA(isA<SpeakingSseException>()),
        );
      }
    },
  );
  test(
    'Dio Uint8List stream decodes without runtime transformer type error',
    () async {
      final wire = utf8.encode(
        'event: session\ndata: {"sessionId":42,"status":"ONGOING"}\n\n',
      );
      final chunks = Stream<Uint8List>.fromIterable([
        Uint8List.fromList(wire.sublist(0, 13)),
        Uint8List.fromList(wire.sublist(13)),
      ]);
      final events = await parser.parse(chunks).toList();
      expect(events.single, isA<SpeakingSessionEvent>());
    },
  );
  test(
    'UTF8 byte splits, CRLF, comments, multiline data, multiple events',
    () async {
      final json = jsonEncode(speakingTurnJson(text: 'Xin ch\u00e0o.'));
      final wire =
          ':heartbeat\r\nevent: text\r\ndata: $json\r\n\r\n'
          'event: session\ndata: {"sessionId":42,\ndata: "status":"ONGOING"}\n\n'
          'event: done\ndata: {"sessionId":42,"turnId":103}\n\n';
      final events = await parser
          .parse(Stream.fromIterable(utf8.encode(wire).map((b) => [b])))
          .toList();
      expect(events, hasLength(4));
      expect(events.first, isA<SpeakingHeartbeatEvent>());
      expect(
        (events[1] as SpeakingTurnEvent).turn.transcriptText,
        'Xin ch\u00e0o.',
      );
      expect(events[2], isA<SpeakingSessionEvent>());
      expect(events[3], isA<SpeakingDoneEvent>());
    },
  );
  test(
    'unknown events are ignored; comments signal transport activity only',
    () async {
      expect(
        await parser
            .parse(
              Stream.value(
                utf8.encode('event: future\ndata: not-json\n\n:heartbeat\n\n'),
              ),
            )
            .toList(),
        [isA<SpeakingHeartbeatEvent>()],
      );
    },
  );
  test('partial event without blank terminator is not delivered', () async {
    expect(
      await parser
          .parse(
            Stream.value(
              utf8.encode('event: done\ndata: {"sessionId":42,"turnId":103}'),
            ),
          )
          .toList(),
      isEmpty,
    );
  });
  test('malformed payload error never includes transcript', () async {
    await expectLater(
      parser
          .parse(
            Stream.value(
              utf8.encode('event: text\ndata: private invalid content\n\n'),
            ),
          )
          .toList(),
      throwsA(
        isA<FormatException>().having(
          (e) => e.toString(),
          'privacy',
          isNot(contains('private')),
        ),
      ),
    );
  });
  test('role mismatch is unsupported; final and audio/error are typed', () async {
    final wrong =
        'event: transcript\ndata: ${jsonEncode(speakingTurnJson())}\n\n';
    await expectLater(
      parser.parse(Stream.value(utf8.encode(wrong))).toList(),
      throwsFormatException,
    );
    final wire =
        'event: text-final\ndata: ${jsonEncode(speakingTurnJson())}\n\n'
        'event: audio\ndata: {"turnId":103,"audioUrl":"/audio"}\n\n'
        'event: error\ndata: {"sessionId":42,"turnId":103,"errorCode":"SPEAKING_TTS_UNAVAILABLE"}\n\n';
    final events = await parser.parse(Stream.value(utf8.encode(wire))).toList();
    expect((events[0] as SpeakingTurnEvent).textFinal, true);
    expect(events[1], isA<SpeakingAudioEvent>());
    expect(events[2], isA<SpeakingErrorEvent>());
  });
}
