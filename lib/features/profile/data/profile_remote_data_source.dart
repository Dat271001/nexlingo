import 'package:dio/dio.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/profile/data/profile_image_api.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';

final class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._api, this._images);
  final AuthenticationApi _api;
  final ProfileImageApi _images;

  Future<String> upload(ProfileAvatar avatar, int sessionRevision) async =>
      (await _images.uploadImage(
        MultipartFile.fromBytes(
          avatar.bytes,
          filename: 'avatar.${avatar.mimeType.split('/').last}',
          contentType: DioMediaType.parse(avatar.mimeType),
        ),
        {
          RequestExtraKeys.sessionRevision: sessionRevision,
          RequestExtraKeys.skipTokenRefresh: true,
        },
      )).url;

  Future<UserResponseDto> update({
    required String fullName,
    required String phone,
    required String? avatarUrl,
    required int sessionRevision,
  }) async => (await _api.updateProfile(
    {'fullName': fullName, 'phone': phone, 'avatarUrl': avatarUrl},
    {
      RequestExtraKeys.sessionRevision: sessionRevision,
      RequestExtraKeys.skipTokenRefresh: true,
    },
  )).requireData();
}
