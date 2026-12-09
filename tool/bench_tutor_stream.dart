import 'dart:io';

import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/bloc/tutor_stream_reducer.dart';

// Compile with dart compile exe, then run both revisions on the same host.
void main() {
  final samples = <int>[];
  for (var run = 0; run < 12; run++) {
    final reducer = TutorStreamReducer(1)
      ..snapshot([
        for (var id = 298; id > 0; id--)
          TutorMessage(
            id: id,
            conversationId: 1,
            role: TutorRole.user,
            status: TutorMessageStatus.completed,
          ),
      ])
      ..acknowledge(
        const TutorSendReceipt(299, 300, TutorMessageStatus.streaming),
        const TutorSendRequest(clientMessageId: 'fixture', content: 'test'),
      );
    final clock = Stopwatch()..start();
    var checksum = 0;
    for (var seq = 1; seq <= 3000; seq++) {
      reducer.apply(TutorDelta(300, seq, 'x'));
      checksum += reducer.messages.last.content.length;
    }
    clock.stop();
    if (checksum != 4501500) throw StateError('Unexpected transcript');
    if (run >= 3) samples.add(clock.elapsedMicroseconds);
  }
  samples.sort();
  stdout.writeln(
    '300 messages / 3000 deltas: median ${samples[4]} us'
    ' (9 samples, 3 warmups), peak process RSS ${ProcessInfo.maxRss} bytes',
  );
}
