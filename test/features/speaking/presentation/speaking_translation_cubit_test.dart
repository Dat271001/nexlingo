import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/repositories/translation_service.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_translation_cubit.dart';

final class _Translation implements TranslationService {
  final requests = <String>[];
  Completer<Result<String>>? pending;
  Result<String> result = const Result.success('Xin chao');
  int closed = 0;
  @override
  Future<Result<String>> translateEnglishToVietnamese(String text) {
    requests.add(text);
    return pending?.future ?? Future.value(result);
  }

  @override
  Future<void> close() async {
    closed++;
  }
}

void main() {
  const key = (sessionId: 42, turnId: 10, text: 'Hello');
  test(
    'session change clears cached content and rejects late translation',
    () async {
      final service = _Translation()..pending = Completer();
      final cubit = SpeakingTranslationCubit(service);
      final operation = cubit.toggle(key);
      cubit.clear();
      service.pending!.complete(const Result.success('Late'));
      await operation;
      expect(cubit.state, isEmpty);
      await cubit.close();
    },
  );
  test(
    'on-demand translation locks duplicates, caches and toggles locally',
    () async {
      final service = _Translation()..pending = Completer();
      final cubit = SpeakingTranslationCubit(service);
      expect(service.requests, isEmpty);
      final first = cubit.toggle(key);
      await cubit.toggle(key);
      expect(service.requests, ['Hello']);
      expect(cubit.state[key]!.loading, true);
      service.pending!.complete(const Result.success('Xin chao'));
      await first;
      expect(cubit.state[key]!.text, 'Xin chao');
      await cubit.toggle(key);
      expect(cubit.state[key]!.expanded, false);
      await cubit.toggle(key);
      expect(cubit.state[key]!.expanded, true);
      expect(service.requests, hasLength(1));
      await cubit.close();
    },
  );

  test(
    'failures are local and retryable; cache includes session and full text',
    () async {
      final service = _Translation();
      final cubit = SpeakingTranslationCubit(service);
      await cubit.toggle(key);
      const other = (sessionId: 43, turnId: 10, text: 'Hello');
      service.result = const Result.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'Offline'),
      );
      await cubit.toggle(other);
      expect(cubit.state[other]!.failed, true);
      expect(cubit.state[key]!.text, 'Xin chao');
      service.result = const Result.success('Xin chao ban');
      await cubit.toggle(other);
      await cubit.toggle((sessionId: 42, turnId: 10, text: 'Hello again'));
      expect(service.requests, hasLength(4));
      expect(cubit.state[other]!.failed, false);
      await cubit.close();
    },
  );

  test('closing detaches without accepting late translation', () async {
    final service = _Translation()..pending = Completer();
    final cubit = SpeakingTranslationCubit(service);
    final operation = cubit.toggle(key);
    await cubit.close();
    final state = cubit.state;
    service.pending!.complete(const Result.success('Late'));
    await operation;
    expect(cubit.state, same(state));
    expect(service.closed, 1);
  });
}
