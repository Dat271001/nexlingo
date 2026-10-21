import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/round_read_cubit.dart';

void main() {
  test('filter reset discards old response; append starts at zero', () async {
    final requests = <int>[];
    final gates = <Completer<Result<VocabPage<int>>>>[];
    final cubit = RoundPageCubit<int>((page) {
      requests.add(page);
      final gate = Completer<Result<VocabPage<int>>>();
      gates.add(gate);
      return gate.future;
    });
    addTearDown(cubit.close);
    final initial = cubit.load();
    await cubit.load();
    expect(requests, [0]);
    final reset = cubit.reset();
    gates[1].complete(
      const Result.success(
        VocabPage(items: [2], page: 0, totalPages: 2, totalElements: 2),
      ),
    );
    await reset;
    gates[0].complete(
      const Result.success(
        VocabPage(items: [1], page: 0, totalPages: 1, totalElements: 1),
      ),
    );
    await initial;
    expect(cubit.state.items, [2]);
    final next = cubit.load();
    gates[2].complete(
      const Result.success(
        VocabPage(items: [3], page: 1, totalPages: 2, totalElements: 2),
      ),
    );
    await next;
    expect(cubit.state.items, [2, 3]);
    expect(cubit.state.hasMore, isFalse);
    expect(requests, [0, 0, 1]);
  });

  test(
    'read refresh retains data and failure, suppresses disposed response',
    () async {
      var calls = 0;
      final gate = Completer<Result<int>>();
      final cubit = RoundReadCubit<int>(() {
        calls++;
        return calls == 1 ? Future.value(const Result.success(7)) : gate.future;
      });
      await cubit.load();
      final refreshing = cubit.load();
      final duplicate = cubit.load();
      expect(calls, 2);
      expect(cubit.state.data, 7);
      gate.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
        ),
      );
      await refreshing;
      await duplicate;
      expect(cubit.state.data, 7);
      expect(cubit.state.failure?.code, AppErrorCode.timeout);
      await cubit.close();
      await cubit.load();
      expect(calls, 2);
    },
  );
}
