import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_failure_extensions.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:permission_handler/permission_handler.dart'
    as permission_handler;
import 'package:permission_handler/permission_handler.dart'
    show Permission, PermissionStatus;
import 'package:record/record.dart';

abstract interface class MicrophonePermissionGateway {
  Future<PermissionStatus> checkStatus();

  Future<PermissionStatus> request();

  Future<bool> openSettings();
}

@LazySingleton(as: MicrophonePermissionGateway)
final class PermissionHandlerMicrophonePermissionGateway
    implements MicrophonePermissionGateway {
  PermissionHandlerMicrophonePermissionGateway(this._recorder);
  final AudioRecorder _recorder;
  bool get _ios => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<PermissionStatus> checkStatus() async {
    if (_ios && await _recorder.hasPermission(request: false)) {
      return PermissionStatus.granted;
    }
    return Permission.microphone.status;
  }

  @override
  Future<PermissionStatus> request() async {
    if (!_ios) return Permission.microphone.request();
    return await _recorder.hasPermission()
        ? PermissionStatus.granted
        : PermissionStatus.permanentlyDenied;
  }

  @override
  Future<bool> openSettings() => permission_handler.openAppSettings();
}

@LazySingleton(as: PermissionRepository)
final class PermissionRepositoryImpl implements PermissionRepository {
  const PermissionRepositoryImpl(this._gateway);

  final MicrophonePermissionGateway _gateway;

  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    try {
      final status = await _gateway.checkStatus();
      return Result.success(_mapPermissionStatus(status));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async {
    try {
      final status = await _gateway.request();
      return Result.success(_mapPermissionStatus(status));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await _gateway.openSettings();
      if (!opened) {
        return Result.failure(
          AppFailureExtensions.permissionDenied('Could not open app settings'),
        );
      }
      return const Result.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  MicrophonePermissionStatus _mapPermissionStatus(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted => MicrophonePermissionStatus.granted,
      PermissionStatus.denied => MicrophonePermissionStatus.denied,
      PermissionStatus.permanentlyDenied =>
        MicrophonePermissionStatus.permanentlyDenied,
      PermissionStatus.restricted => MicrophonePermissionStatus.denied,
      PermissionStatus.limited => MicrophonePermissionStatus.granted,
      PermissionStatus.provisional => MicrophonePermissionStatus.granted,
    };
  }
}
