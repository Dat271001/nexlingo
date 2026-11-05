import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:mime/mime.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:permission_handler/permission_handler.dart';

abstract interface class ProfilePhotoAccess {
  bool get requiresAuthorization;
  Future<PermissionStatus> check();
  Future<PermissionStatus> request();
}

final class NativeProfilePhotoAccess implements ProfilePhotoAccess {
  const NativeProfilePhotoAccess();
  // Android's native picker grants access only to the selected image.
  @override
  bool get requiresAuthorization =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  @override
  Future<PermissionStatus> check() => Permission.photos.status;
  @override
  Future<PermissionStatus> request() => Permission.photos.request();
}

final class ProfileAvatarPicker {
  ProfileAvatarPicker({ImagePicker? picker, ProfilePhotoAccess? access})
    : _picker = picker ?? ImagePicker(),
      _access = access ?? const NativeProfilePhotoAccess();
  final ImagePicker _picker;
  final ProfilePhotoAccess _access;

  Future<Result<ProfileAvatar?>> choose() async {
    try {
      final platform = ImagePickerPlatform.instance;
      if (platform is ImagePickerAndroid) {
        platform.useAndroidPhotoPicker = true;
      }
      if (_access.requiresAuthorization) {
        var status = await _access.check();
        if (status.isDenied) {
          status = await _access.request();
        }
        if (!status.isGranted && !status.isLimited) {
          return _invalid(
            status.isPermanentlyDenied || status.isRestricted
                ? ProfileUpdateIssue.photoPermissionBlocked
                : ProfileUpdateIssue.photoPermissionDenied,
          );
        }
      }
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null) return const Result.success(null);
      final size = await file.length();
      if (size > ProfileAvatar.maxBytes) {
        return _invalid(ProfileUpdateIssue.imageTooLarge);
      }
      if (size == 0) return _invalid(ProfileUpdateIssue.invalidImage);
      final bytes = await file.readAsBytes();
      if (bytes.length > ProfileAvatar.maxBytes) {
        return _invalid(ProfileUpdateIssue.imageTooLarge);
      }
      // Inspect the actual signature, never trust a renamed file extension.
      final type = lookupMimeType('', headerBytes: bytes);
      if (type == null || !type.startsWith('image/')) {
        return _invalid(ProfileUpdateIssue.invalidImage);
      }
      return Result.success(ProfileAvatar(bytes: bytes, mimeType: type));
    } on MissingPluginException {
      return _invalid(ProfileUpdateIssue.imagePickerUnavailable);
    } on PlatformException catch (error) {
      if (error.code == 'channel-error') {
        return _invalid(ProfileUpdateIssue.imagePickerUnavailable);
      }
      if (kDebugMode) {
        debugPrint('[ProfileAvatarPicker] platform error: ${error.code}');
      }
      if (error.code == 'photo_access_denied' ||
          error.code == 'photo_access_restricted') {
        return _invalid(ProfileUpdateIssue.photoPermissionBlocked);
      }
      return _invalid(ProfileUpdateIssue.imageSelectionFailed);
    } on Object {
      return _invalid(ProfileUpdateIssue.imageSelectionFailed);
    }
  }

  Result<ProfileAvatar?> _invalid(ProfileUpdateIssue issue) => Result.failure(
    AppFailure(
      code: AppErrorCode.validation,
      message: 'Could not select profile image.',
      cause: issue,
    ),
  );
}
