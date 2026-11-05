import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/data/profile_image_api.dart';
import 'package:nexlingo/features/profile/data/profile_remote_data_source.dart';
import 'package:nexlingo/features/profile/data/profile_repository_impl.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/personal_information_cubit.dart';

import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

const user = AuthenticatedUser(
  id: '1',
  fullName: 'Learner',
  email: 'a@example.test',
  phone: '0123',
  avatarUrl: 'https://images.example.test/a.png',
);

void main() {
  final image = ProfileAvatar(
    bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
    mimeType: 'image/png',
  );
  test(
    'avatar uploads multipart before PUT and publishes only accepted profile URL',
    () async {
      final f = await _Fixture.create();
      final result = await f.repository.update(
        current: user,
        fullName: 'New',
        phone: '0987',
        avatar: image,
      );
      expect(result.isSuccess, isTrue);
      expect(f.adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'POST /api/v1/upload-image',
        'PUT /api/v1/users/me',
      ]);
      final upload = f.adapter.requests.first;
      expect(upload.headers['authorization'], 'Bearer access');
      final file = (upload.data as FormData).files.single;
      expect(file.key, 'file');
      expect(file.value.contentType.toString(), 'image/png');
      expect(file.value.length, image.bytes.length);
      expect((f.adapter.requests.last.data as Map)['avatarUrl'], f.uploadUrl);
      expect(result.dataOrNull?.avatarUrl, f.uploadUrl);
      expect(f.tokens.currentTokenPair!.snapshot!.avatarUrl, f.uploadUrl);
    },
  );

  test('invalid upload URL stops before PUT and keeps old profile', () async {
    final f = await _Fixture.create()
      ..uploadUrl = '';
    final result = await f.repository.update(
      current: user,
      fullName: 'New',
      phone: '',
      avatar: image,
    );
    expect(result.isFailure, isTrue);
    expect(f.adapter.requests, hasLength(1));
    expect(f.tokens.currentTokenPair!.snapshot!.fullName, user.fullName);
  });

  test(
    'failed upload never calls PUT; failed PUT does not publish uploaded avatar',
    () async {
      for (final failedPath in ['/api/v1/upload-image', '/api/v1/users/me']) {
        final f = await _Fixture.create();
        f.dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.path == failedPath) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.connectionError,
                  ),
                );
              } else {
                handler.next(options);
              }
            },
          ),
        );
        final result = await f.repository.update(
          current: user,
          fullName: 'New',
          phone: '',
          avatar: image,
        );
        expect(result.isFailure, isTrue);
        expect(
          f.adapter.requests.length,
          failedPath.endsWith('upload-image') ? 0 : 1,
        );
        expect(f.tokens.currentTokenPair!.snapshot!.fullName, user.fullName);
        expect(
          f.cache.get<AuthenticatedUser>(
            CacheKeys.profile,
            CachePolicies.profile,
          ),
          isNull,
        );
      }
    },
  );

  test(
    'account changes during upload stop the following profile PUT',
    () async {
      final f = await _Fixture.create();
      f.dio.interceptors.add(
        InterceptorsWrapper(
          onResponse: (response, handler) async {
            await f.tokens.clear();
            await f.cache.clearAccount();
            handler.next(response);
          },
        ),
      );
      final result = await f.repository.update(
        current: user,
        fullName: 'New',
        phone: '',
        avatar: image,
      );
      expect(result.isFailure, isTrue);
      expect(f.adapter.requests, hasLength(1));
      expect(f.adapter.requests.single.path, '/api/v1/upload-image');
    },
  );

  test('oversized image rejected before either HTTP mutation', () async {
    final f = await _Fixture.create();
    final result = await f.repository.update(
      current: user,
      fullName: 'New',
      phone: '',
      avatar: ProfileAvatar(
        bytes: Uint8List(ProfileAvatar.maxBytes + 1),
        mimeType: 'image/png',
      ),
    );
    expect(result.failureOrNull?.cause, ProfileUpdateIssue.imageTooLarge);
    expect(f.adapter.requests, isEmpty);
  });
  test(
    'GET maps phone; PUT sends only editable contract and preserves avatar, cache, secure identity',
    () async {
      final f = await _Fixture.create();
      final loaded = (await f.repository.read(force: true).first).dataOrNull!;
      expect(loaded.phone, '0123');
      final result = await f.repository.update(
        current: loaded,
        fullName: ' New Name ',
        phone: ' 0987 ',
      );
      expect(result.dataOrNull?.fullName, 'Server Name');
      expect(result.dataOrNull?.phone, '0987');
      final request = f.adapter.requests.last;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/users/me');
      expect(request.data, {
        'fullName': 'New Name',
        'phone': '0987',
        'avatarUrl': user.avatarUrl,
      });
      expect(request.headers['authorization'], 'Bearer access');
      expect(
        f.cache
            .get<AuthenticatedUser>(CacheKeys.profile, CachePolicies.profile)
            ?.data,
        result.dataOrNull,
      );
      expect(f.tokens.currentTokenPair!.snapshot!.fullName, 'Server Name');
      expect(f.tokens.accessToken, 'access');
    },
  );

  test(
    'duplicate phone maps backend code to localized profile issue without changing identity',
    () async {
      final f = await _Fixture.create();
      f.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: options,
                statusCode: 409,
                data: {'code': 2003, 'message': 'PHONE_ALREADY_EXISTS'},
              ),
            ),
          ),
        ),
      );
      final result = await f.repository.update(
        current: user,
        fullName: 'New',
        phone: '0987',
      );
      expect(
        result.failureOrNull?.cause,
        ProfileUpdateIssue.phoneAlreadyExists,
      );
      expect(f.tokens.currentTokenPair!.snapshot!.fullName, user.fullName);
    },
  );

  test(
    'mismatched response never overwrites profile or secure identity',
    () async {
      final f = await _Fixture.create();
      f.responseId = 2;
      final result = await f.repository.update(
        current: user,
        fullName: 'New',
        phone: '',
      );
      expect(result.failureOrNull?.code, AppErrorCode.parsing);
      expect(f.tokens.currentTokenPair!.snapshot!.fullName, user.fullName);
      expect(
        f.cache.get<AuthenticatedUser>(
          CacheKeys.profile,
          CachePolicies.profile,
        ),
        isNull,
      );
    },
  );

  test(
    'session changes during PUT prevent profile publishing and persistence',
    () async {
      final f = await _Fixture.create();
      final gate = Completer<void>();
      final started = Completer<void>();
      f.dio.interceptors.add(
        InterceptorsWrapper(
          onResponse: (response, handler) async {
            started.complete();
            await gate.future;
            handler.next(response);
          },
        ),
      );
      final pending = f.repository.update(
        current: user,
        fullName: 'New',
        phone: '',
      );
      await started.future;
      await f.tokens.clear();
      await f.cache.clearAccount();
      gate.complete();
      expect((await pending).isFailure, isTrue);
      expect(f.tokens.currentTokenPair, isNull);
    },
  );

  test(
    'secure profile mutation queued after rotation retains latest tokens and rejects old session',
    () async {
      final f = await _Fixture.create();
      final revision = f.tokens.sessionRevision;
      final rotation = f.tokens.writeTokenPairFromRefresh(
        const TokenPair(
          accessToken: 'rotated',
          refreshToken: 'rotated-refresh',
        ),
        expectedRevision: revision,
      );
      final update = f.tokens.updateProfileSnapshot(
        expectedRevision: revision,
        userId: '1',
        fullName: 'Updated',
        email: user.email,
        avatarUrl: user.avatarUrl,
      );
      await rotation;
      expect(await update, isTrue);
      expect(f.tokens.accessToken, 'rotated');
      expect(f.tokens.currentTokenPair!.snapshot!.fullName, 'Updated');
      await f.tokens.clear();
      expect(
        await f.tokens.updateProfileSnapshot(
          expectedRevision: revision,
          userId: '1',
          fullName: 'Late',
          email: user.email,
          avatarUrl: null,
        ),
        isFalse,
      );
      expect(f.tokens.currentTokenPair, isNull);
    },
  );

  test(
    'cubit blocks duplicate saves, keeps user on failure and publishes only server success',
    () async {
      final repo = _Repository();
      final cubit = PersonalInformationCubit(repo, user);
      await cubit.load();
      final a = cubit.save('New', '0987');
      await cubit.save('Duplicate', '0');
      expect(repo.saves, 1);
      expect(cubit.state.saving, isTrue);
      repo.pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      );
      await a;
      expect(cubit.state.user, user);
      expect(cubit.state.failure, isNotNull);
      repo.pending = Completer();
      final retry = cubit.save('New', '0987');
      repo.pending.complete(
        const Result.success(
          AuthenticatedUser(
            id: '1',
            fullName: 'Saved',
            email: 'a@example.test',
            phone: '0987',
          ),
        ),
      );
      await retry;
      expect(cubit.state.saved, isTrue);
      expect(cubit.state.user.fullName, 'Saved');
      await cubit.close();
    },
  );
}

class _Repository implements ProfileRepository {
  @override
  Future<Result<ProfileAvatar?>> chooseAvatar() async =>
      const Result.success(null);
  int saves = 0;
  Completer<Result<AuthenticatedUser>> pending = Completer();
  @override
  Stream<Result<AuthenticatedUser>> read({bool force = false}) =>
      Stream.value(const Result.success(user));
  @override
  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  }) {
    saves++;
    return pending.future;
  }
}

class _Fixture {
  final storage = FakeTokenStorage();
  final cache = SwrCache();
  late final TokenManager tokens = TokenManager(storage);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  int responseId = 1;
  String uploadUrl = 'https://images.example.test/new.png';
  late final adapter = FakeDioAdapter(
    responseData: (options) => {
      'success': true,
      'data': options.path == '/api/v1/upload-image'
          ? {'url': uploadUrl}
          : {
              'id': responseId,
              'fullName': options.method == 'PUT' ? 'Server Name' : 'Learner',
              'email': user.email,
              'phone': options.method == 'PUT' ? '0987' : '0123',
              'avatarUrl': options.method == 'PUT'
                  ? (options.data as Map)['avatarUrl']
                  : user.avatarUrl,
              'role': 'STUDENT',
              'provider': 'LOCAL',
              'isActive': true,
              'createdAt': '2026-01-01T00:00:00Z',
            },
    },
  );
  late final ProfileRepositoryImpl repository;
  static Future<_Fixture> create() async {
    final f = _Fixture();
    await f.tokens.establishSession(
      TokenPair(
        accessToken: 'access',
        refreshToken: 'refresh',
        snapshot: SessionSnapshot(
          userId: user.id,
          fullName: user.fullName,
          email: user.email,
          updatedAt: DateTime.utc(2026),
        ),
      ),
    );
    await f.cache.activateAccount('1');
    f.dio.httpClientAdapter = f.adapter;
    f.dio.interceptors.add(AuthInterceptor(f.tokens));
    final api = AuthenticationApi(f.dio);
    f.repository = ProfileRepositoryImpl(
      ApiAuthenticationRemoteDataSource(publicApi: api, authenticatedApi: api),
      f.cache,
      ProfileRemoteDataSource(api, ProfileImageApi(f.dio)),
      f.tokens,
    );
    return f;
  }
}
