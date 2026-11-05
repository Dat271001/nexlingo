import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_cubit.dart';

void main() {
  const initial = AuthenticatedUser(
    id: 'a',
    fullName: 'First',
    email: 'a@example.test',
  );
  test(
    'profile keeps verified display during refresh, error and mismatched identity',
    () async {
      final repository = _Profile();
      final cubit = ProfileCubit(repository, initial);
      final done = cubit.load(force: true);
      expect(cubit.state.user, initial);
      expect(repository.forced, true);
      repository.events.add(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'offline'),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.user, initial);
      expect(cubit.state.failure, isNotNull);
      repository.events.add(
        const Result.success(
          AuthenticatedUser(
            id: 'b',
            fullName: 'Other',
            email: 'b@example.test',
          ),
        ),
      );
      await done;
      expect(cubit.state.user, initial);
      await repository.events.close();
      await cubit.close();
    },
  );
  test(
    'same account refresh updates once without duplicate concurrent reads',
    () async {
      final repository = _Profile();
      final cubit = ProfileCubit(repository, initial);
      final states = <ProfileState>[];
      final subscription = cubit.stream.listen(states.add);
      final a = cubit.load(), b = cubit.load();
      expect(repository.calls, 1);
      repository.events.add(const Result.success(initial));
      const updated = AuthenticatedUser(
        id: 'a',
        fullName: 'Updated',
        email: 'a@example.test',
      );
      repository.events.add(const Result.success(updated));
      await repository.events.close();
      await Future.wait([a, b]);
      expect(states.length, 1);
      expect(cubit.state.user, updated);
      await subscription.cancel();
      await cubit.close();
    },
  );
}

class _Profile implements ProfileRepository {
  @override
  Future<Result<ProfileAvatar?>> chooseAvatar() async =>
      const Result.success(null);
  @override
  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  }) => throw UnimplementedError();

  final events = StreamController<Result<AuthenticatedUser>>();
  bool forced = false;
  int calls = 0;
  @override
  Stream<Result<AuthenticatedUser>> read({bool force = false}) {
    calls++;
    forced = force;
    return events.stream;
  }
}
