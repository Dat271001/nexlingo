import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/bloc/classroom_cubit.dart';

import 'classroom_fixtures.dart';

void main() {
  test(
    'detail retains course during refresh and timeout, clears it on denial',
    () async {
      final repository = ClassroomFake();
      final cubit = ClassroomDetailCubit(ClassroomUseCases(repository), 10);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.course, same(courseFixture));

      repository.courseResult = const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'Timeout'),
      );
      final refresh = cubit.load();
      expect(cubit.state.loading, isTrue);
      expect(cubit.state.course, same(courseFixture));
      await refresh;
      expect(cubit.state.failure?.code, AppErrorCode.timeout);
      expect(cubit.state.course, same(courseFixture));

      repository.courseResult = const Result.failure(
        AppFailure(code: AppErrorCode.unauthorized, message: 'Forbidden'),
      );
      await cubit.load();
      expect(cubit.state.course, isNull);
    },
  );
  test('joins duplicate loads and appends the next page', () async {
    final first = Completer<Result<ClassroomPage<StudentCourse>>>();
    final calls = <int>[];
    final cubit = ClassroomListCubit<StudentCourse>((page) {
      calls.add(page);
      return page == 0
          ? first.future
          : Future.value(
              Result.success(
                classroomPage([courseFixture], page: 1, totalPages: 2),
              ),
            );
    });
    addTearDown(cubit.close);
    final request = cubit.load();
    expect(identical(request, cubit.load()), isTrue);
    first.complete(
      Result.success(classroomPage([courseFixture], totalPages: 2)),
    );
    await request;
    await cubit.load(more: true);
    expect(calls, [0, 1]);
    expect(cubit.state.items.length, 2);
    expect(cubit.state.hasMore, isFalse);
  });
  test(
    'access loss clears retained content; transient failures retain it',
    () async {
      Result<ClassroomPage<StudentCourse>> next = Result.success(
        classroomPage([courseFixture]),
      );
      final cubit = ClassroomListCubit<StudentCourse>((_) async => next);
      addTearDown(cubit.close);
      await cubit.load();
      next = const Result.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'Network'),
      );
      await cubit.load();
      expect(cubit.state.items, isNotEmpty);
      next = const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Denied',
          cause: ClassroomFailure(9007),
        ),
      );
      await cubit.load();
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.failure, isNotNull);
    },
  );
  test('closed cubit does not publish a late response', () async {
    final pending = Completer<Result<ClassroomPage<StudentCourse>>>();
    final cubit = ClassroomListCubit<StudentCourse>((_) => pending.future);
    final request = cubit.load();
    await cubit.close();
    pending.complete(Result.success(classroomPage([courseFixture])));
    await request;
    expect(cubit.state.items, isEmpty);
  });
}
