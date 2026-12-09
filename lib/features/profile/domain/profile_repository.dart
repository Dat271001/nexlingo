import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';

enum ProfileUpdateIssue {
  imagePickerUnavailable,
  phoneAlreadyExists,
  invalidImage,
  imageTooLarge,
  imageSelectionFailed,
  photoPermissionDenied,
  photoPermissionBlocked,
}

abstract interface class ProfileRepository {
  Stream<Result<AuthenticatedUser>> read({bool force = false});

  Future<Result<ProfileAvatar?>> chooseAvatar();

  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  });
}
