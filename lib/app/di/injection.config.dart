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
import 'package:nexlingo/core/logging/app_logger.dart' as _i989;
import 'package:nexlingo/core/network/dio_factory.dart' as _i987;
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart'
    as _i275;
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart'
    as _i414;
import 'package:nexlingo/core/network/network_config.dart' as _i301;
import 'package:nexlingo/core/storage/client_id_store.dart' as _i646;
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart'
    as _i753;
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart'
    as _i276;
import 'package:nexlingo/features/authentication/data/data_sources/backend_refresh_token_operation.dart'
    as _i559;
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart'
    as _i820;
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart'
    as _i828;
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart'
    as _i958;
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart'
    as _i230;
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart'
    as _i633;
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart'
    as _i50;
import 'package:nexlingo/features/pronunciation/data/data_sources/exercise_local_data_source.dart'
    as _i118;
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart'
    as _i949;
import 'package:nexlingo/features/pronunciation/data/repositories/audio_playback_repository_impl.dart'
    as _i148;
import 'package:nexlingo/features/pronunciation/data/repositories/audio_recording_repository_impl.dart'
    as _i809;
import 'package:nexlingo/features/pronunciation/data/repositories/permission_repository_impl.dart'
    as _i816;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart'
    as _i922;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart'
    as _i572;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_dialogue_repository_impl.dart'
    as _i524;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_exercise_repository_impl.dart'
    as _i442;
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart'
    as _i52;
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart'
    as _i663;
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart'
    as _i593;
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart'
    as _i204;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart'
    as _i1017;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart'
    as _i76;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart'
    as _i260;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart'
    as _i410;
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart'
    as _i1067;
import 'package:nexlingo/features/pronunciation/domain/services/dialogue_partner_speech_service.dart'
    as _i560;
import 'package:nexlingo/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart'
    as _i805;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart'
    as _i479;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_bloc.dart'
    as _i970;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_bloc.dart'
    as _i904;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart'
    as _i643;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart'
    as _i558;
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart'
    as _i500;
import 'package:record/record.dart' as _i1039;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    final storageModule = _$StorageModule();
    final pronunciationModule = _$PronunciationModule();
    final serviceModule = _$ServiceModule();
    gh.factory<_i987.DioFactory>(() => networkModule.dioFactory);
    gh.factory<_i558.FlutterSecureStorage>(() => storageModule.secureStorage);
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
    gh.lazySingleton<_i560.DialoguePartnerSpeechService>(
      () => const _i560.TextOnlyDialoguePartnerSpeechService(),
    );
    gh.lazySingleton<_i816.MicrophonePermissionGateway>(
      () => _i816.PermissionHandlerMicrophonePermissionGateway(),
    );
    gh.lazySingleton<_i920.TokenManager>(
      () => networkModule.tokenManager(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i646.ClientIdStore>(
      () => storageModule.clientIdStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i118.ExerciseDataSource>(
      () => _i118.ExerciseLocalDataSource(),
    );
    gh.lazySingleton<_i301.NetworkConfig>(
      () => networkModule.networkConfig(gh<_i405.AppConfig>()),
    );
    gh.lazySingleton<_i989.AppLogger>(
      () => networkModule.appLogger(gh<_i405.AppConfig>()),
    );
    gh.lazySingleton<_i593.AudioRecordingRepository>(
      () => _i809.AudioRecordingRepositoryImpl(gh<_i1039.AudioRecorder>()),
    );
    gh.lazySingleton<_i663.AudioPlaybackRepository>(
      () => _i148.AudioPlaybackRepositoryImpl(gh<_i501.AudioPlayer>()),
    );
    gh.lazySingleton<_i204.PermissionRepository>(
      () => _i816.PermissionRepositoryImpl(
        gh<_i816.MicrophonePermissionGateway>(),
      ),
    );
    gh.lazySingleton<_i410.PronunciationExerciseRepository>(
      () => _i442.PronunciationExerciseRepositoryImpl(
        gh<_i118.ExerciseDataSource>(),
      ),
    );
    gh.lazySingleton<_i414.SafeLoggingInterceptor>(
      () => networkModule.safeLoggingInterceptor(gh<_i989.AppLogger>()),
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
    gh.lazySingleton<_i633.PronunciationAssessmentApi>(
      () => _i633.PronunciationAssessmentApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i820.AuthenticationRepository>(
      () => networkModule.authenticationRepository(
        gh<_i276.AuthenticationRemoteDataSource>(),
        gh<_i920.TokenManager>(),
      ),
    );
    gh.lazySingleton<_i958.OnboardingRemoteDataSource>(
      () => networkModule.onboardingRemoteDataSource(gh<_i828.OnboardingApi>()),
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
    gh.lazySingleton<_i76.PronunciationAttemptRepository>(
      () => _i572.PronunciationAttemptRepositoryImpl(
        gh<_i633.PronunciationAssessmentApi>(),
      ),
    );
    gh.lazySingleton<_i260.PronunciationDialogueRepository>(
      () => _i524.PronunciationDialogueRepositoryImpl(
        gh<_i633.PronunciationAssessmentApi>(),
        gh<_i646.ClientIdStore>(),
      ),
    );
    gh.lazySingleton<_i1017.PronunciationAssessmentRepository>(
      () => _i922.PronunciationAssessmentRepositoryImpl(
        gh<_i633.PronunciationAssessmentApi>(),
      ),
    );
    gh.factory<_i970.PronunciationDialogueDetailBloc>(
      () => _i970.PronunciationDialogueDetailBloc(
        repository: gh<_i260.PronunciationDialogueRepository>(),
      ),
    );
    gh.factory<_i904.PronunciationDialogueListBloc>(
      () => _i904.PronunciationDialogueListBloc(
        repository: gh<_i260.PronunciationDialogueRepository>(),
      ),
    );
    gh.lazySingleton<_i1067.PronunciationLearningRepository>(
      () => _i52.PronunciationLearningRepositoryImpl(
        remoteDataSource: gh<_i949.PronunciationLearningRemoteDataSource>(),
      ),
    );
    gh.factory<_i500.PronunciationPracticeBloc>(
      () => _i500.PronunciationPracticeBloc(
        exerciseRepository: gh<_i410.PronunciationExerciseRepository>(),
        recordingRepository: gh<_i593.AudioRecordingRepository>(),
        playbackRepository: gh<_i663.AudioPlaybackRepository>(),
        assessmentRepository: gh<_i1017.PronunciationAssessmentRepository>(),
        attemptRepository: gh<_i76.PronunciationAttemptRepository>(),
        dialogueRepository: gh<_i260.PronunciationDialogueRepository>(),
        permissionRepository: gh<_i204.PermissionRepository>(),
        clientIdStore: gh<_i646.ClientIdStore>(),
      ),
    );
    gh.factory<_i479.PronunciationDetailBloc>(
      () => _i479.PronunciationDetailBloc(
        repository: gh<_i76.PronunciationAttemptRepository>(),
      ),
    );
    gh.factory<_i558.PronunciationHistoryBloc>(
      () => _i558.PronunciationHistoryBloc(
        repository: gh<_i76.PronunciationAttemptRepository>(),
      ),
    );
    gh.lazySingleton<_i805.PronunciationAttemptAnalysisCoordinator>(
      () => _i805.PronunciationAttemptAnalysisCoordinator(
        repository: gh<_i76.PronunciationAttemptRepository>(),
      ),
    );
    gh.factory<_i643.PronunciationDialogueSessionBloc>(
      () => _i643.PronunciationDialogueSessionBloc(
        repository: gh<_i260.PronunciationDialogueRepository>(),
        speechService: gh<_i560.DialoguePartnerSpeechService>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i997.NetworkModule {}

class _$StorageModule extends _i862.StorageModule {}

class _$PronunciationModule extends _i0.PronunciationModule {}

class _$ServiceModule extends _i279.ServiceModule {}
