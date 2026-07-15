import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';

abstract interface class PermissionRepository {
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission();
  Future<Result<MicrophonePermissionStatus>> requestMicrophonePermission();
  Future<Result<void>> openAppSettings();
}
