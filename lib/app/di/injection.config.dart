// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:just_audio/just_audio.dart' as _i501;
import 'package:nexlingo/app/app_config.dart' as _i405;
import 'package:nexlingo/app/di/modules/network_module.dart' as _i997;
import 'package:nexlingo/app/di/modules/pronunciation_module.dart' as _i0;
import 'package:nexlingo/app/di/modules/service_module.dart' as _i279;
import 'package:nexlingo/app/di/modules/storage_module.dart' as _i862;
import 'package:nexlingo/core/auth/session_expiration_notifier.dart' as _i843;
import 'package:nexlingo/core/auth/token_manager.dart' as _i920;
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart' as _i590;
import 'package:nexlingo/core/cache/swr_cache.dart' as _i519;
import 'package:nexlingo/core/logging/app_logger.dart' as _i989;
import 'package:nexlingo/core/network/backend_connectivity.dart' as _i814;
import 'package:nexlingo/core/network/dio_factory.dart' as _i987;
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart'
    as _i275;
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart'
    as _i414;
import 'package:nexlingo/core/network/network_config.dart' as _i301;
import 'package:nexlingo/core/storage/client_id_store.dart' as _i646;
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart'
    as _i386;
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart' as _i1009;
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart'
    as _i753;
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart'
    as _i276;
import 'package:nexlingo/features/authentication/data/data_sources/backend_refresh_token_operation.dart'
    as _i559;
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart'
    as _i820;
import 'package:nexlingo/features/chat/domain/chat.dart' as _i220;
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart'
    as _i708;
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart'
    as _i610;
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart'
    as _i828;
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart'
    as _i958;
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart'
    as _i230;
import 'package:nexlingo/features/profile/domain/profile_repository.dart'
    as _i719;
import 'package:nexlingo/features/progress/domain/league.dart' as _i498;
import 'package:nexlingo/features/progress/domain/learning_progress.dart'
    as _i943;
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart'
    as _i50;
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart'
    as _i949;
import 'package:nexlingo/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart'
    as _i242;
import 'package:nexlingo/features/pronunciation/data/repositories/audio_playback_repository_impl.dart'
    as _i148;
import 'package:nexlingo/features/pronunciation/data/repositories/audio_recording_repository_impl.dart'
    as _i809;
import 'package:nexlingo/features/pronunciation/data/repositories/permission_repository_impl.dart'
    as _i816;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart'
    as _i52;
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart'
    as _i663;
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart'
    as _i593;
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart'
    as _i204;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart'
    as _i1067;
import 'package:nexlingo/features/roadmap/domain/roadmap_history.dart' as _i675;
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart'
    as _i969;
import 'package:nexlingo/features/speaking/data/storage/speaking_recovery_storage.dart'
    as _i500;
import 'package:nexlingo/features/speaking/domain/repositories/custom_scenario_repository.dart'
    as _i525;
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart'
    as _i234;
import 'package:nexlingo/features/vocabulary/data/api/review_api.dart' as _i942;
import 'package:nexlingo/features/vocabulary/data/api/vocabulary_api.dart'
    as _i802;
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart'
    as _i621;
import 'package:nexlingo/features/vocabulary/data/repositories/game_feedback_repository_impl.dart'
    as _i362;
import 'package:nexlingo/features/vocabulary/domain/repositories/game_feedback_repository.dart'
    as _i877;
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart'
    as _i1044;
import 'package:nexlingo/features/vocabulary/domain/repositories/review_repository.dart'
    as _i896;
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart'
    as _i618;
import 'package:record/record.dart' as _i1039;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final storageModule = _$StorageModule();
    final networkModule = _$NetworkModule();
    final pronunciationModule = _$PronunciationModule();
    final serviceModule = _$ServiceModule();
    gh.factory<_i558.FlutterSecureStorage>(() => storageModule.secureStorage);
    gh.lazySingleton<_i519.SwrCache>(() => networkModule.swrCache);
    gh.lazySingleton<_i814.BackendConnectivity>(
      () => networkModule.backendConnectivity,
    );
    gh.lazySingleton<_i275.RequestIdInterceptor>(
      () => networkModule.requestIdInterceptor,
    );
    gh.lazySingleton<_i1039.AudioRecorder>(
      () => pronunciationModule.audioRecorder,
    );
    gh.lazySingleton<_i501.AudioPlayer>(() => pronunciationModule.audioPlayer);
    gh.lazySingleton<_i843.SessionExpirationNotifier>(
      () => serviceModule.sessionExpirationNotifier,
    );
    gh.lazySingleton<_i242.PronunciationTtsTempFileStore>(
      () => const _i242.PronunciationTtsTempFileStore(),
    );
    gh.lazySingleton<_i646.ClientIdStore>(
      () => storageModule.clientIdStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i877.GameFeedbackRepository>(
      () => _i362.GameFeedbackRepositoryImpl(),
    );
    gh.lazySingleton<_i301.NetworkConfig>(
      () => networkModule.networkConfig(gh<_i405.AppConfig>()),
    );
    gh.lazySingleton<_i989.AppLogger>(
      () => networkModule.appLogger(gh<_i405.AppConfig>()),
    );
    gh.factory<_i987.DioFactory>(
      () => networkModule.dioFactory(gh<_i814.BackendConnectivity>()),
    );
    gh.lazySingleton<_i593.AudioRecordingRepository>(
      () => _i809.AudioRecordingRepositoryImpl(gh<_i1039.AudioRecorder>()),
    );
    gh.lazySingleton<_i816.MicrophonePermissionGateway>(
      () => _i816.PermissionHandlerMicrophonePermissionGateway(
        gh<_i1039.AudioRecorder>(),
      ),
    );
    gh.lazySingleton<_i663.AudioPlaybackRepository>(
      () => _i148.AudioPlaybackRepositoryImpl(gh<_i501.AudioPlayer>()),
    );
    gh.lazySingleton<_i204.PermissionRepository>(
      () => _i816.PermissionRepositoryImpl(
        gh<_i816.MicrophonePermissionGateway>(),
      ),
    );
    gh.lazySingleton<_i414.SafeLoggingInterceptor>(
      () => networkModule.safeLoggingInterceptor(gh<_i989.AppLogger>()),
    );
    gh.lazySingleton<_i500.SpeakingRecoveryStorage>(
      () => networkModule.speakingRecoveryStorage(gh<_i989.AppLogger>()),
    );
    gh.lazySingleton<_i920.TokenManager>(
      () => networkModule.tokenManager(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i519.SwrCache>(),
        gh<_i500.SpeakingRecoveryStorage>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.publicBackendDio(
        gh<_i987.DioFactory>(),
        gh<_i301.NetworkConfig>(),
        gh<_i275.RequestIdInterceptor>(),
        gh<_i414.SafeLoggingInterceptor>(),
      ),
      instanceName: 'PublicBackendDio',
    );
    gh.lazySingleton<_i753.AuthenticationApi>(
      () => networkModule.publicAuthenticationApi(
        gh<_i361.Dio>(instanceName: 'PublicBackendDio'),
      ),
      instanceName: 'PublicAuthenticationApi',
    );
    gh.lazySingleton<_i559.BackendRefreshTokenOperation>(
      () => networkModule.backendRefreshTokenOperation(
        gh<_i753.AuthenticationApi>(instanceName: 'PublicAuthenticationApi'),
      ),
    );
    gh.lazySingleton<_i590.TokenRefreshCoordinator>(
      () => networkModule.tokenRefreshCoordinator(
        gh<_i920.TokenManager>(),
        gh<_i843.SessionExpirationNotifier>(),
        gh<_i559.BackendRefreshTokenOperation>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.authenticatedBackendDio(
        gh<_i987.DioFactory>(),
        gh<_i301.NetworkConfig>(),
        gh<_i275.RequestIdInterceptor>(),
        gh<_i414.SafeLoggingInterceptor>(),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
      ),
      instanceName: 'AuthenticatedBackendDio',
    );
    gh.lazySingleton<_i234.SpeakingRepository>(
      () => networkModule.speakingRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
        gh<_i989.AppLogger>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i220.ChatRepository>(
      () => networkModule.chatRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i610.FinalAssessmentRepository>(
      () => networkModule.finalAssessmentRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i708.ClassroomRepository>(
      () => networkModule.classroomRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i498.LeagueRepository>(
      () => networkModule.leagueRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i675.RoadmapHistoryRepository>(
      () => networkModule.roadmapHistoryRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i525.CustomScenarioRepository>(
      () => networkModule.customScenarioRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i220.ChatRealtime>(
      () => networkModule.chatRealtime(
        gh<_i220.ChatRepository>(),
        gh<_i301.NetworkConfig>(),
        gh<_i989.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i753.AuthenticationApi>(
      () => networkModule.authenticatedAuthenticationApi(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
      instanceName: 'AuthenticatedAuthenticationApi',
    );
    gh.lazySingleton<_i276.AuthenticationRemoteDataSource>(
      () => networkModule.authenticationRemoteDataSource(
        gh<_i753.AuthenticationApi>(instanceName: 'PublicAuthenticationApi'),
        gh<_i753.AuthenticationApi>(
          instanceName: 'AuthenticatedAuthenticationApi',
        ),
      ),
    );
    gh.lazySingleton<_i386.AdaptiveLearningRepository>(
      () => networkModule.adaptiveLearningRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i828.OnboardingApi>(
      () => networkModule.onboardingApi(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i50.PronunciationLearningApi>(
      () => networkModule.pronunciationLearningApi(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i802.VocabularyApi>(
      () => networkModule.vocabularyApi(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i942.ReviewApi>(
      () => networkModule.reviewApi(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i1044.MinigameRepository>(
      () => networkModule.minigameRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i621.VocabularyRemoteDataSource>(
      () => networkModule.vocabularyRemoteDataSource(
        gh<_i802.VocabularyApi>(),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
      ),
    );
    gh.lazySingleton<_i943.LearningProgressRepository>(
      () => networkModule.learningProgressRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i386.AdaptiveLearningRepository>(),
        gh<_i920.TokenManager>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i958.OnboardingRemoteDataSource>(
      () => networkModule.onboardingRemoteDataSource(gh<_i828.OnboardingApi>()),
    );
    gh.lazySingleton<_i1009.TutorRealtime>(
      () => networkModule.tutorRealtime(gh<_i220.ChatRealtime>()),
    );
    gh.lazySingleton<_i1009.TutorRepository>(
      () => networkModule.tutorRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
      ),
    );
    gh.lazySingleton<_i820.AuthenticationRepository>(
      () => networkModule.authenticationRepository(
        gh<_i276.AuthenticationRemoteDataSource>(),
        gh<_i920.TokenManager>(),
        gh<_i519.SwrCache>(),
        gh<_i590.TokenRefreshCoordinator>(),
      ),
    );
    gh.lazySingleton<_i969.SkillExerciseRepository>(
      () => networkModule.skillExerciseRepository(
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
        gh<_i920.TokenManager>(),
        gh<_i1044.MinigameRepository>(),
        gh<_i590.TokenRefreshCoordinator>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i896.ReviewRepository>(
      () => networkModule.reviewRepository(
        gh<_i942.ReviewApi>(),
        gh<_i920.TokenManager>(),
        gh<_i590.TokenRefreshCoordinator>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i949.PronunciationLearningRemoteDataSource>(
      () => networkModule.pronunciationLearningRemoteDataSource(
        gh<_i50.PronunciationLearningApi>(),
      ),
    );
    gh.lazySingleton<_i230.OnboardingRepository>(
      () => networkModule.onboardingRepository(
        gh<_i958.OnboardingRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i719.ProfileRepository>(
      () => networkModule.profileRepository(
        gh<_i276.AuthenticationRemoteDataSource>(),
        gh<_i519.SwrCache>(),
        gh<_i753.AuthenticationApi>(
          instanceName: 'AuthenticatedAuthenticationApi',
        ),
        gh<_i920.TokenManager>(),
        gh<_i361.Dio>(instanceName: 'AuthenticatedBackendDio'),
      ),
    );
    gh.lazySingleton<_i618.VocabularyRepository>(
      () => networkModule.vocabularyRepository(
        gh<_i621.VocabularyRemoteDataSource>(),
        gh<_i519.SwrCache>(),
      ),
    );
    gh.lazySingleton<_i1067.PronunciationLearningRepository>(
      () => _i52.PronunciationLearningRepositoryImpl(
        remoteDataSource: gh<_i949.PronunciationLearningRemoteDataSource>(),
        tokenManager: gh<_i920.TokenManager>(),
        cache: gh<_i519.SwrCache>(),
        networkConfig: gh<_i301.NetworkConfig>(),
        ttsTempFileStore: gh<_i242.PronunciationTtsTempFileStore>(),
      ),
    );
    return this;
  }
}

class _$StorageModule extends _i862.StorageModule {}

class _$NetworkModule extends _i997.NetworkModule {}

class _$PronunciationModule extends _i0.PronunciationModule {}

class _$ServiceModule extends _i279.ServiceModule {}
