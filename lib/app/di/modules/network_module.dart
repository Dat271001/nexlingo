import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart' hide Environment;
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_storage.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/backend_connectivity.dart';
import 'package:nexlingo/core/network/backend_dio_qualifiers.dart';
import 'package:nexlingo/core/network/dio_factory.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';
import 'package:nexlingo/core/storage/secure_storage_service.dart';
import 'package:nexlingo/features/adaptive_learning/data/api/adaptive_learning_api.dart';
import 'package:nexlingo/features/adaptive_learning/data/data_sources/adaptive_learning_remote_data_source.dart';
import 'package:nexlingo/features/adaptive_learning/data/repositories/adaptive_learning_repository_impl.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/ai_tutor/data/tutor_repository_impl.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/backend_refresh_token_operation.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/chat/data/chat_realtime_service.dart';
import 'package:nexlingo/features/chat/data/chat_repository_impl.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/classroom/data/data_sources/classroom_material_files.dart';
import 'package:nexlingo/features/classroom/data/data_sources/classroom_remote_data_source.dart';
import 'package:nexlingo/features/classroom/data/repositories/classroom_repository_impl.dart';
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart';
import 'package:nexlingo/features/final_assessment/data/final_assessment_repository_impl.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/profile/data/profile_image_api.dart';
import 'package:nexlingo/features/profile/data/profile_remote_data_source.dart';
import 'package:nexlingo/features/profile/data/profile_repository_impl.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/progress/data/league_repository_impl.dart';
import 'package:nexlingo/features/progress/data/learning_progress_api.dart';
import 'package:nexlingo/features/progress/data/learning_progress_repository_impl.dart';
import 'package:nexlingo/features/progress/domain/league.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart';
import 'package:nexlingo/features/roadmap/data/roadmap_history_repository_impl.dart';
import 'package:nexlingo/features/roadmap/domain/roadmap_history.dart';
import 'package:nexlingo/features/skill_practice/data/exercise_draft_store.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_api.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_repository_impl.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart';
import 'package:nexlingo/features/speaking/data/repositories/custom_scenario_repository_impl.dart';
import 'package:nexlingo/features/speaking/data/repositories/speaking_repository_impl.dart';
import 'package:nexlingo/features/speaking/data/storage/speaking_recovery_storage.dart';
import 'package:nexlingo/features/speaking/domain/repositories/custom_scenario_repository.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/vocabulary/data/api/minigame_api.dart';
import 'package:nexlingo/features/vocabulary/data/api/review_api.dart';
import 'package:nexlingo/features/vocabulary/data/api/vocabulary_api.dart';
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/cached_vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/minigame_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/review_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/review_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  TutorRepository tutorRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
    TokenRefreshCoordinator refresh,
  ) => TutorRepositoryImpl(dio, tokens, refresh);

  @lazySingleton
  TutorRealtime tutorRealtime(ChatRealtime realtime) =>
      realtime as TutorRealtime;

  @lazySingleton
  ChatRepository chatRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => ChatRepositoryImpl(dio, tokens);

  @lazySingleton
  ChatRealtime chatRealtime(
    ChatRepository repository,
    NetworkConfig config,
    AppLogger logger,
  ) => ChatRealtimeService(
    repository,
    config.baseUrl,
    logger: logger,
    onlineEvents: Connectivity().onConnectivityChanged.map(
      (interfaces) => interfaces.any((i) => i != ConnectivityResult.none),
    ),
  );

  @lazySingleton
  FinalAssessmentRepository finalAssessmentRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => FinalAssessmentRepositoryImpl(dio, tokens);

  @lazySingleton
  ClassroomRepository classroomRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => ClassroomRepositoryImpl(ClassroomRemoteDataSource(dio), tokens);

  @lazySingleton
  LeagueRepository leagueRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => LeagueRepositoryImpl(dio, tokens);

  @lazySingleton
  RoadmapHistoryRepository roadmapHistoryRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => RoadmapHistoryRepositoryImpl(dio, tokens);

  @lazySingleton
  SkillExerciseRepository skillExerciseRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
    MinigameRepository assignments,
    TokenRefreshCoordinator refresh,
    SwrCache cache,
  ) => SkillExerciseRepositoryImpl(
    SkillExerciseApi(dio),
    tokens,
    assignments,
    refresh,
    cache: cache,
  );

  @lazySingleton
  LearningProgressRepository learningProgressRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    AdaptiveLearningRepository adaptive,
    TokenManager tokens,
    SwrCache cache,
  ) => LearningProgressRepositoryImpl(
    LearningProgressApi(dio),
    adaptive,
    tokens,
    cache: cache,
  );

  @lazySingleton
  MinigameRepository minigameRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
    TokenRefreshCoordinator refresh,
    SwrCache cache,
  ) => MinigameRepositoryImpl(MinigameApi(dio), tokens, refresh, cache: cache);

  @lazySingleton
  CustomScenarioRepository customScenarioRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokens,
  ) => CustomScenarioRepositoryImpl(dio, tokens);

  @lazySingleton
  AdaptiveLearningRepository adaptiveLearningRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) => AdaptiveLearningRepositoryImpl(
    AdaptiveLearningRemoteDataSource(AdaptiveLearningApi(dio)),
  );

  @lazySingleton
  SwrCache get swrCache => SwrCache(storage: PreferencesCacheStorage());

  @lazySingleton
  ProfileRepository profileRepository(
    AuthenticationRemoteDataSource remote,
    SwrCache cache,
    @Named(BackendDioQualifiers.authenticatedAuthenticationApi)
    AuthenticationApi api,
    TokenManager tokens,
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) => ProfileRepositoryImpl(
    remote,
    cache,
    ProfileRemoteDataSource(api, ProfileImageApi(dio)),
    tokens,
  );

  @lazySingleton
  SpeakingRepository speakingRepository(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
    TokenManager tokenManager,
    TokenRefreshCoordinator refreshCoordinator,
    AppLogger logger,
    SwrCache cache,
  ) => SpeakingRepositoryImpl(
    dio: dio,
    tokenManager: tokenManager,
    refreshCoordinator: refreshCoordinator,
    logger: logger,
    cache: cache,
  );

  @lazySingleton
  BackendConnectivity get backendConnectivity => BackendConnectivity();

  DioFactory dioFactory(BackendConnectivity connectivity) =>
      DioFactory(connectivity: connectivity);

  @lazySingleton
  NetworkConfig networkConfig(AppConfig config) {
    return NetworkConfig(baseUrl: config.buildConfig.baseUrl);
  }

  @lazySingleton
  RequestIdInterceptor get requestIdInterceptor => RequestIdInterceptor();

  @lazySingleton
  AppLogger appLogger(AppConfig config) {
    return kReleaseMode ? const NoopAppLogger() : const ConsoleAppLogger();
  }

  @lazySingleton
  SafeLoggingInterceptor safeLoggingInterceptor(AppLogger logger) {
    return SafeLoggingInterceptor(logger);
  }

  @lazySingleton
  SpeakingRecoveryStorage speakingRecoveryStorage(AppLogger logger) =>
      SpeakingRecoveryStorage(logger: logger);

  @lazySingleton
  TokenManager tokenManager(
    FlutterSecureStorage storage,
    SwrCache cache,
    SpeakingRecoveryStorage speakingStorage,
  ) {
    return TokenManager(
      SecureTokenStorage(storage),
      onSessionEnding: (accountId) async {
        await speakingStorage.purgeAccount(accountId);
        await ClassroomMaterialFiles.purge();
      },
      onSessionRestoring: (accountId) async {
        await speakingStorage.reconcile(accountId);
        await ClassroomMaterialFiles.purge();
      },
      onSessionCleared: () async {
        await cache.clearAccount();
        try {
          await PreferencesExerciseDraftStore.clearAll();
        } on Object {
          // Local storage failure must not prevent clearing authentication.
          // Drafts remain account-scoped and old session writes are rejected.
        }
      },
    );
  }

  @lazySingleton
  @Named(BackendDioQualifiers.publicBackendDio)
  Dio publicBackendDio(
    DioFactory factory,
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
  ) {
    return factory.create(config)
      ..interceptors.addAll(<Interceptor>[
        requestIdInterceptor,
        if (!kReleaseMode) safeLoggingInterceptor,
      ]);
  }

  @lazySingleton
  @Named(BackendDioQualifiers.authenticatedBackendDio)
  Dio authenticatedBackendDio(
    DioFactory factory,
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
    TokenManager tokenManager,
    TokenRefreshCoordinator refreshCoordinator,
  ) {
    final dio = factory.create(config, tokenManager: tokenManager)
      ..interceptors.addAll(<Interceptor>[
        requestIdInterceptor,
        if (!kReleaseMode) safeLoggingInterceptor,
      ]);
    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        tokenManager: tokenManager,
        refreshCoordinator: refreshCoordinator,
      ),
    );
    return dio;
  }

  @lazySingleton
  Dio dio(@Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio) {
    return dio;
  }

  @lazySingleton
  @Named(BackendDioQualifiers.publicAuthenticationApi)
  AuthenticationApi publicAuthenticationApi(
    @Named(BackendDioQualifiers.publicBackendDio) Dio dio,
  ) {
    return AuthenticationApi(dio);
  }

  @lazySingleton
  @Named(BackendDioQualifiers.authenticatedAuthenticationApi)
  AuthenticationApi authenticatedAuthenticationApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) {
    return AuthenticationApi(dio);
  }

  @lazySingleton
  BackendRefreshTokenOperation backendRefreshTokenOperation(
    @Named(BackendDioQualifiers.publicAuthenticationApi)
    AuthenticationApi publicAuthenticationApi,
  ) {
    return BackendRefreshTokenOperation(publicAuthenticationApi);
  }

  @lazySingleton
  TokenRefreshCoordinator tokenRefreshCoordinator(
    TokenManager tokenManager,
    SessionExpirationNotifier sessionExpirationNotifier,
    BackendRefreshTokenOperation refreshTokenOperation,
  ) {
    return TokenRefreshCoordinator(
      tokenManager: tokenManager,
      sessionExpirationNotifier: sessionExpirationNotifier,
      refresh: refreshTokenOperation.call,
    );
  }

  @lazySingleton
  AuthenticationRemoteDataSource authenticationRemoteDataSource(
    @Named(BackendDioQualifiers.publicAuthenticationApi)
    AuthenticationApi publicAuthenticationApi,
    @Named(BackendDioQualifiers.authenticatedAuthenticationApi)
    AuthenticationApi authenticatedAuthenticationApi,
  ) {
    return ApiAuthenticationRemoteDataSource(
      publicApi: publicAuthenticationApi,
      authenticatedApi: authenticatedAuthenticationApi,
    );
  }

  @lazySingleton
  AuthenticationRepository authenticationRepository(
    AuthenticationRemoteDataSource remoteDataSource,
    TokenManager tokenManager,
    SwrCache cache,
    TokenRefreshCoordinator refreshCoordinator,
  ) {
    return AuthenticationRepositoryImpl(
      remoteDataSource: remoteDataSource,
      tokenManager: tokenManager,
      cache: cache,
      refreshCoordinator: refreshCoordinator,
    );
  }

  @lazySingleton
  OnboardingApi onboardingApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) {
    return OnboardingApi(dio);
  }

  @lazySingleton
  OnboardingRemoteDataSource onboardingRemoteDataSource(OnboardingApi api) {
    return ApiOnboardingRemoteDataSource(api);
  }

  @lazySingleton
  PronunciationLearningApi pronunciationLearningApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) {
    return PronunciationLearningApi(dio);
  }

  @lazySingleton
  PronunciationLearningRemoteDataSource pronunciationLearningRemoteDataSource(
    PronunciationLearningApi api,
  ) {
    return ApiPronunciationLearningRemoteDataSource(api);
  }

  @lazySingleton
  OnboardingRepository onboardingRepository(
    OnboardingRemoteDataSource remoteDataSource,
  ) {
    return OnboardingRepositoryImpl(remoteDataSource: remoteDataSource);
  }

  @lazySingleton
  VocabularyApi vocabularyApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) => VocabularyApi(dio);

  @lazySingleton
  ReviewApi reviewApi(
    @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
  ) => ReviewApi(dio);

  @lazySingleton
  ReviewRepository reviewRepository(
    ReviewApi api,
    TokenManager tokens,
    TokenRefreshCoordinator refresh,
    SwrCache cache,
  ) => ReviewRepositoryImpl(api, tokens, refresh, cache: cache);

  @lazySingleton
  VocabularyRemoteDataSource vocabularyRemoteDataSource(
    VocabularyApi api,
    TokenManager tokenManager,
    TokenRefreshCoordinator refreshCoordinator,
  ) => ApiVocabularyRemoteDataSource(
    api,
    tokenManager: tokenManager,
    refreshCoordinator: refreshCoordinator,
  );

  @lazySingleton
  VocabularyRepository vocabularyRepository(
    VocabularyRemoteDataSource remoteDataSource,
    SwrCache cache,
  ) => CachedVocabularyRepository(
    VocabularyRepositoryImpl(remoteDataSource: remoteDataSource),
    cache,
  );
}
