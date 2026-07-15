import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

abstract interface class PronunciationAssessmentRepository {
  Future<Result<AssessmentResult>> assessPronunciation({
    required String targetText,
    required RecordedAudio audio,
    void Function(double progress)? onProgress,
  });
}
