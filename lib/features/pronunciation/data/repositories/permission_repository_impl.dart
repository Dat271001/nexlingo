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

@LazySingleton(as: PermissionRepository)
final class PermissionRepositoryImpl implements PermissionRepository {
  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      return Result.success(_mapPermissionStatus(status));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<MicrophonePermissionStatus>>
      requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return Result.success(_mapPermissionStatus(status));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await permission_handler.openAppSettings();
      if (!opened) {
        return Result.failure(
          AppFailureExtensions.permissionDenied(
            'Could not open app settings',
          ),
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
