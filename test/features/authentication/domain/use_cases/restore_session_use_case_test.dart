import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('RestoreSessionUseCase', () {
    test('returns the repository restore result unchanged', () async {
      const session = AuthSession(
        user: AuthenticatedUser(
          id: '42',
          fullName: 'Test Learner',
          email: 'learner@example.test',
        ),
        tokenPair: TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      );
      final repository = FakeAuthenticationRepository(
        restoreSessionResult: const Result<AuthSession?>.success(session),
      );
      final useCase = RestoreSessionUseCase(repository);

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, session);
    });
  });
}
