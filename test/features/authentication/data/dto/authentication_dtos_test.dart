import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

void main() {
  group('RegisterRequestDto', () {
    test('omits an absent phone value from backend JSON', () {
      const request = RegisterRequestDto(
        fullName: 'Test Learner',
        email: 'learner@example.test',
        password: 'test',
      );

      final json = request.toJson();

      expect(json.containsKey('phone'), isFalse);
      expect(json.values.contains(''), isFalse);
    });

    test('omits a blank phone value from backend JSON', () {
      const request = RegisterRequestDto(
        fullName: 'Test Learner',
        email: 'learner@example.test',
        password: 'test',
        phone: '',
      );

      final json = request.toJson();

      expect(json.containsKey('phone'), isFalse);
      expect(json.values.contains(''), isFalse);
    });
  });

  group('API response envelopes', () {
    test('maps successful auth data only when the envelope is successful', () {
      final response = ApiResponseAuthResponseDto.fromJson(_authEnvelope());

      final session = response.requireData().toDomain();

      expect(session.user.id, '42');
    });

    test('rejects a failed auth envelope as contract failure input', () {
      final response = ApiResponseAuthResponseDto.fromJson(
        _authEnvelope(success: false),
      );

      expect(
        response.requireData,
        throwsA(isA<ApiResponseContractException>()),
      );
    });

    test('rejects a successful user envelope with missing data', () {
      final response = ApiResponseUserResponseDto.fromJson(<String, dynamic>{
        'success': true,
        'message': 'ok',
        'data': null,
        'timestamp': '2026-08-19T00:00:00Z',
      });

      expect(
        response.requireData,
        throwsA(isA<ApiResponseContractException>()),
      );
    });

    test('rejects a failed void envelope as contract failure input', () {
      final response = ApiResponseVoidDto.fromJson(<String, dynamic>{
        'success': false,
        'message': 'request failed',
        'timestamp': '2026-08-19T00:00:00Z',
      });

      expect(
        response.requireSuccess,
        throwsA(isA<ApiResponseContractException>()),
      );
    });
  });
}

Map<String, dynamic> _authEnvelope({bool success = true}) {
  return <String, dynamic>{
    'success': success,
    'message': success ? 'ok' : 'request failed',
    'data': <String, dynamic>{
      'accessToken': 'access-token-for-test',
      'refreshToken': 'refresh-token-for-test',
      'tokenType': 'Bearer',
      'expiresIn': 3600,
      'userId': 42,
      'email': 'learner@example.test',
      'fullName': 'Test Learner',
      'role': 'LEARNER',
      'provider': 'LOCAL',
    },
    'timestamp': '2026-08-19T00:00:00Z',
  };
}
