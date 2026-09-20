import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote, this._cache);
  final AuthenticationRemoteDataSource _remote;
  final SwrCache _cache;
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
