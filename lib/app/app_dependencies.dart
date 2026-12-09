import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/domain/notification_repository.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/premium/domain/billing_repository.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';

final class AppDependencies {
  AppDependencies({
    required this.sessionBloc,
    required this.themeCubit,
    required this.localeCubit,
    required this.loginUseCase,
    required this.registerUseCase,
    required this.changePasswordUseCase,
    required this.logoutUseCase,
    required this.restoreSessionUseCase,
    required this.onboardingRepository,
    required this.goalSurveyRepository,
    required this.placementTestRepository,
    required this.createPlayback,
    required this.createRecording,
    this.profileRepository,
    this.adaptiveLearningRepository,
    this.oauthBrowser,
    this.exchangeOAuthCode,
    this.notificationRepository,
    this.fcmService,
    this.billingCubit,
    this.billingRepository,
    this.forgotPasswordUseCase,
  });

  final SessionBloc sessionBloc;
  final ThemeCubit themeCubit;
  final LocaleCubit localeCubit;
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final ForgotPasswordUseCase? forgotPasswordUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final LogoutUseCase logoutUseCase;
  final RestoreSessionUseCase restoreSessionUseCase;
  final OnboardingRepository onboardingRepository;
  final GoalSurveyRepository goalSurveyRepository;
  final PlacementTestRepository placementTestRepository;
  final AudioPlaybackRepository Function() createPlayback;
  final AudioRecordingRepository Function() createRecording;
  AudioPlaybackRepository? _playback;
  AudioPlaybackRepository get audioPlaybackRepository =>
      _playback ??= createPlayback();
  late final AudioRecordingRepository audioRecordingRepository =
      createRecording();

  Future<void> stopActivePlayback() async => _playback?.stop();
  final ProfileRepository? profileRepository;
  final AdaptiveLearningRepository? adaptiveLearningRepository;
  final OAuthBrowser? oauthBrowser;
  final ExchangeOAuthCodeUseCase? exchangeOAuthCode;
  final NotificationRepository? notificationRepository;
  final FcmService? fcmService;
  final BillingCubit? billingCubit;
  final BillingRepository? billingRepository;
}
