import 'dart:convert';
import '../../domain/entities/speaking_event.dart';
import '../../domain/entities/speaking_models.dart';
import '../dto/speaking_dtos.dart';

enum SpeakingSseProblem {
  json,
  object,
  session,
  turn,
  role,
  audio,
  done,
  error,
}

final class SpeakingSseException extends FormatException {
  const SpeakingSseException(this.problem)
    : super('Unsupported Speaking event.');
  final SpeakingSseProblem problem;
}

final class SpeakingSseParser {
  const SpeakingSseParser();
  Stream<SpeakingEvent> parse(Stream<List<int>> bytes) async* {
    var name = '';
    final data = <String>[];
    var length = 0;
    // UTF-8 decoding and line splitting retain partial transport chunks.
    // Dio supplies Stream<Uint8List>; normalize the runtime generic before
    // applying a List<int> transformer (parameter covariance otherwise throws).
    await for (final line
        in bytes
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (line.isEmpty) {
        if (data.isNotEmpty) {
          final event = _event(name, data.join('\n'));
          if (event != null) yield event;
        }
        name = '';
        data.clear();
        length = 0;
        continue;
      }
      if (line.startsWith(':')) {
        yield const SpeakingHeartbeatEvent();
        continue;
      }
      length += line.length;
      if (length > 1024 * 1024) {
        throw const FormatException('Speaking event too large.');
      }
      final colon = line.indexOf(':');
      final field = colon < 0 ? line : line.substring(0, colon);
      var value = colon < 0 ? '' : line.substring(colon + 1);
      if (value.startsWith(' ')) value = value.substring(1);
      if (field == 'event') name = value;
      if (field == 'data') data.add(value);
    }
    // An unterminated event at EOF is not an acknowledged server snapshot.
  }

  SpeakingEvent? _event(String name, String raw) {
    if (!const {
      'session',
      'transcript',
      'text',
      'text-final',
      'audio',
      'done',
      'error',
    }.contains(name)) {
      return null;
    }
    var problem = SpeakingSseProblem.json;
    try {
      final decoded = jsonDecode(raw);
      problem = SpeakingSseProblem.object;
      final json = speakingObject(decoded);
      int id(String key) =>
          speakingId(json[key] is int ? json[key] as int : null);
      switch (name) {
        case 'session':
          problem = SpeakingSseProblem.session;
          return SpeakingSessionEvent(
            id('sessionId'),
            sessionStatus(json['status'] as String?),
            studentTurnLimit: json['studentTurnLimit'] == null
                ? null
                : const SpeakingInteger().fromJson(
                    json['studentTurnLimit'] as Object,
                  ),
            turnLimitIncluded: json.containsKey('studentTurnLimit'),
          );
        case 'transcript':
        case 'text':
        case 'text-final':
          problem = SpeakingSseProblem.turn;
          final turn = SpeakingTurnDto.fromJson(json).toDomain();
          final expected = name == 'transcript'
              ? SpeakingRole.student
              : SpeakingRole.ai;
          if (turn.speaker != expected) {
            problem = SpeakingSseProblem.role;
            throw const FormatException('Speaking role mismatch.');
          }
          return SpeakingTurnEvent(turn, textFinal: name == 'text-final');
        case 'audio':
          problem = SpeakingSseProblem.audio;
          return SpeakingAudioEvent(id('turnId'), json['audioUrl'] as String);
        case 'done':
          problem = SpeakingSseProblem.done;
          return SpeakingDoneEvent(
            id('sessionId'),
            json['turnId'] == null ? null : id('turnId'),
          );
        case 'error':
          problem = SpeakingSseProblem.error;
          final code = json['errorCode'] as String?;
          return SpeakingErrorEvent(
            id('sessionId'),
            json['turnId'] == null ? null : id('turnId'),
            code == null
                ? null
                : RegExp(r'^[A-Z0-9_]{1,100}$').hasMatch(code)
                ? code
                : 'UNKNOWN',
          );
      }
    } on Object {
      // Never retain raw JSON/transcripts inside a diagnostic exception.
      throw SpeakingSseException(problem);
    }
    return null;
  }
}
