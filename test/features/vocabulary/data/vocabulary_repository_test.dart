import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';

void main() {
  test('invalid word ID returns a validation failure', () async {
    final repository = VocabularyRepositoryImpl(remoteDataSource: _Remote());

    final result = await repository.getWord(0);

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull?.code, AppErrorCode.validation);
  });
}

class _Remote extends Mock implements VocabularyRemoteDataSource {}
