import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/permission_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

void main() {
  late FakeMicrophonePermissionGateway gateway;
  late PermissionRepositoryImpl repository;

  setUp(() {
    gateway = FakeMicrophonePermissionGateway();
    repository = PermissionRepositoryImpl(gateway);
  });

  group('PermissionRepositoryImpl', () {
    test(
      'iOS checks silently and requests through the recording plugin',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final recorder = _Recorder();
        final gateway = PermissionHandlerMicrophonePermissionGateway(recorder);
        expect(await gateway.checkStatus(), PermissionStatus.granted);
        expect(await gateway.request(), PermissionStatus.granted);
        recorder.allowed = false;
        expect(await gateway.request(), PermissionStatus.permanentlyDenied);
        expect(recorder.requests, [false, true, true]);
      },
    );
    test('checkMicrophonePermission maps granted status', () async {
      gateway.checkStatusResult = PermissionStatus.granted;

      final result = await repository.checkMicrophonePermission();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, MicrophonePermissionStatus.granted);
    });

    test('requestMicrophonePermission maps denied status', () async {
      gateway.requestResult = PermissionStatus.denied;

      final result = await repository.requestMicrophonePermission();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, MicrophonePermissionStatus.denied);
    });

    test('maps permanently denied status', () async {
      gateway.checkStatusResult = PermissionStatus.permanentlyDenied;

      final result = await repository.checkMicrophonePermission();

      expect(result.dataOrNull, MicrophonePermissionStatus.permanentlyDenied);
    });

    test('maps restricted status to denied', () async {
      gateway.checkStatusResult = PermissionStatus.restricted;

      final result = await repository.checkMicrophonePermission();

      expect(result.dataOrNull, MicrophonePermissionStatus.denied);
    });

    test('maps limited status to granted', () async {
      gateway.checkStatusResult = PermissionStatus.limited;

      final result = await repository.checkMicrophonePermission();

      expect(result.dataOrNull, MicrophonePermissionStatus.granted);
    });

    test(
      'openAppSettings returns success when platform opens settings',
      () async {
        gateway.openSettingsResult = true;

        final result = await repository.openAppSettings();

        expect(result.isSuccess, isTrue);
      },
    );

    test(
      'openAppSettings returns failure when platform refuses settings',
      () async {
        gateway.openSettingsResult = false;

        final result = await repository.openAppSettings();

        expect(result.isFailure, isTrue);
      },
    );
  });
}

class _Recorder extends Fake implements AudioRecorder {
  bool allowed = true;
  final requests = <bool>[];
  @override
  Future<bool> hasPermission({bool request = true}) async {
    requests.add(request);
    return allowed;
  }
}

final class FakeMicrophonePermissionGateway
    implements MicrophonePermissionGateway {
  PermissionStatus checkStatusResult = PermissionStatus.denied;
  PermissionStatus requestResult = PermissionStatus.denied;
  bool openSettingsResult = true;

  @override
  Future<PermissionStatus> checkStatus() async => checkStatusResult;

  @override
  Future<bool> openSettings() async => openSettingsResult;

  @override
  Future<PermissionStatus> request() async => requestResult;
}
