import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/data/profile_avatar_picker.dart';
import 'package:nexlingo/features/profile/data/profile_remote_data_source.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote, this._cache, this._updates, this._tokens);
  final AuthenticationRemoteDataSource _remote;
  final SwrCache _cache;
  final ProfileRemoteDataSource _updates;
  final TokenManager _tokens;

  @override
  Future<Result<ProfileAvatar?>> chooseAvatar() =>
      ProfileAvatarPicker().choose();

  @override
  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  }) async {
    final revision = _tokens.sessionRevision;
    final generation = _cache.generation;
    bool active() =>
        _tokens.sessionRevision == revision &&
        _cache.generation == generation &&
        _cache.accountId == current.id;
    const cancelled = AppFailure(
      code: AppErrorCode.unauthorized,
      message: 'Profile owner changed.',
    );
    if (!active()) return const Result.failure(cancelled);
    if (fullName.trim().isEmpty) {
      return const Result.failure(
        AppFailure(code: AppErrorCode.validation, message: 'Name is required.'),
      );
    }
    try {
      var avatarUrl = current.avatarUrl;
      if (avatar != null) {
        if (avatar.bytes.isEmpty || !avatar.mimeType.startsWith('image/')) {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Invalid image.',
              cause: ProfileUpdateIssue.invalidImage,
            ),
          );
        }
        if (avatar.bytes.length > ProfileAvatar.maxBytes) {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Image exceeds 5 MB.',
              cause: ProfileUpdateIssue.imageTooLarge,
            ),
          );
        }
        avatarUrl = await _updates.upload(avatar, revision);
        if (!active()) return const Result.failure(cancelled);
      }
      final user = (await _updates.update(
        fullName: fullName.trim(),
        phone: phone.trim(),
        avatarUrl: avatarUrl,
        sessionRevision: revision,
      )).toDomain();
      if (!active()) return const Result.failure(cancelled);
      if (user.id != current.id) {
        throw const FormatException('Profile identity mismatch.');
      }
      // put invalidates older in-flight reads, preventing pre-save data replacing it.
      await _cache.put(CacheKeys.profile, user);
      if (!active()) return const Result.failure(cancelled);
      try {
        await _tokens.updateProfileSnapshot(
          expectedRevision: revision,
          userId: user.id,
          fullName: user.fullName,
          email: user.email,
          avatarUrl: user.avatarUrl,
        );
      } on Object {
        // Backend accepted the save; secure display-cache IO must not imply failure.
      }
      return active() ? Result.success(user) : const Result.failure(cancelled);
    } catch (error) {
      if (error is DioException && error.response?.data is Map) {
        final data = error.response!.data as Map;
        final code = data['code'] ?? data['errorCode'];
        if (code == 2003 || code == '2003' || code == 'PHONE_ALREADY_EXISTS') {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Phone already exists.',
              cause: ProfileUpdateIssue.phoneAlreadyExists,
            ),
          );
        }
      }
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Stream<Result<AuthenticatedUser>> read({bool force = false}) {
    final account = _cache.accountId;
    return _cache.read(CacheKeys.profile, CachePolicies.profile, () async {
      try {
        final user = (await _remote.me()).toDomain();
        if (user.id != account) {
          throw const FormatException('Profile identity mismatch.');
        }
        return Result.success(user);
      } catch (error) {
        return Result.failure(ExceptionMapper.toFailure(error));
      }
    }, force: force);
  }
}
