import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

import '../repositories/pronunciation_learning_repository.dart';

/// The assignment ref is an example ID, never a phoneme ID.
final class ResolveAssignedExample {
  const ResolveAssignedExample(this._repository);
  final PronunciationLearningRepository _repository;

  Future<Result<int>> call(
    int exampleId, {
    required bool Function() isCurrent,
  }) async {
    final phonemes = await _repository.getPhonemes();
    if (phonemes.isFailure) return Result.failure(phonemes.failureOrNull!);
    // Existing detail reads are cached by the repository. Replace this bounded
    // catalog lookup when the backend exposes an example-to-phoneme endpoint.
    for (final phoneme in phonemes.dataOrNull!) {
      if (!isCurrent()) break;
      final result = await _repository.getPhonemeDetail(phoneme.id);
      if (!isCurrent()) break;
      if (result.isFailure) return Result.failure(result.failureOrNull!);
      final detail = result.dataOrNull!;
      if (detail.phoneme.id == phoneme.id &&
          detail.examples.any((example) => example.id == exampleId)) {
        return Result.success(phoneme.id);
      }
    }
    return const Result.failure(
      AppFailure(
        code: AppErrorCode.validation,
        message: 'Assigned example unavailable',
      ),
    );
  }
}
