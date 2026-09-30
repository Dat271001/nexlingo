// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loadingLabel => 'Loading';

  @override
  String get speakingAccepted => 'Received';

  @override
  String get speakingVoiceMessage => 'Voice message';

  @override
  String get setupCorrectAnswers => 'Correct answers';

  @override
  String get setupStopAudio => 'Stop listening';

  @override
  String get setupPlanDetails => 'Your learning journey';

  @override
  String get setupSavedSettings =>
      'Your daily goal is saved. You can review it here.';

  @override
  String get setupLearningContent => 'Learning content';

  @override
  String setupWeekLabel(int week) {
    return 'Week $week';
  }

  @override
  String setupModuleCount(int count) {
    return '$count activities';
  }

  @override
  String setupItemCount(int count) {
    return '$count items';
  }

  @override
  String get setupPauseAudio => 'Pause audio';

  @override
  String get setupStepGoals => 'Goals';

  @override
  String get setupStepPlacement => 'Placement';

  @override
  String get setupStepRoadmap => 'Roadmap';

  @override
  String get setupStepDailyGoal => 'Daily goal';

  @override
  String get setupStepReady => 'Ready';

  @override
  String setupStepProgress(int step, int total, String label) {
    return 'Step $step of $total · $label';
  }

  @override
  String get setupWelcomeTitle => 'Let\'s build your learning plan';

  @override
  String get setupWelcomeBody =>
      'A few questions and a short assessment will help us find your starting point and a routine that fits.';

  @override
  String get setupGetStarted => 'Get started';

  @override
  String get setupGoalsBody => 'A little about you, one question at a time.';

  @override
  String get setupGoalsSaved => 'Your goals are saved';

  @override
  String get setupGoalsSavedBody =>
      'We know what you want to achieve. Let\'s find your starting point.';

  @override
  String get setupOptional => 'Optional';

  @override
  String get setupAssessmentTitle => 'Let\'s find your current level';

  @override
  String get setupAssessmentBody =>
      'Answer naturally. Each question helps us build a plan at the right level for you.';

  @override
  String get setupAssessmentShort => 'A short assessment';

  @override
  String get setupAssessmentSkills => 'A mix of language skills';

  @override
  String get setupAssessmentPersonal => 'Your own starting point';

  @override
  String get setupCoachReady => 'Take your time. You\'ve got this.';

  @override
  String get setupCoachCorrect => 'Nice work. Keep going.';

  @override
  String setupCoachStreak(int count) {
    return '$count in a row. You\'re doing well.';
  }

  @override
  String get setupCoachEncourage => 'That one was tricky. Keep going.';

  @override
  String get setupCoachSupport =>
      'Some questions are meant to be challenging. This helps us find the right level.';

  @override
  String get setupPreviousAnswer => 'About your previous answer';

  @override
  String get setupAssessmentComplete => 'Assessment complete';

  @override
  String get setupResultBody =>
      'Here\'s your starting point. Your roadmap will build from here.';

  @override
  String get setupSkillOverview => 'Your skills';

  @override
  String get setupRoadmapBody =>
      'Your starting level and learning duration, brought together in one plan.';

  @override
  String get setupRoadmapNext => 'Next, choose a daily goal you can keep.';

  @override
  String get setupStartingLevel => 'Starting level';

  @override
  String get setupPlanDuration => 'Learning duration';

  @override
  String get setupDailyTitle => 'Make room for a little English';

  @override
  String get setupDailyBody =>
      'Choose a daily XP target that feels realistic for your routine.';

  @override
  String get setupGoalLight => 'Light';

  @override
  String get setupGoalRegular => 'Regular';

  @override
  String get setupGoalFocused => 'Focused';

  @override
  String get setupGoalIntensive => 'Intensive';

  @override
  String get setupGoalLightBody => 'A small daily target';

  @override
  String get setupGoalRegularBody => 'A steady daily target';

  @override
  String get setupGoalFocusedBody => 'More practice each day';

  @override
  String get setupGoalIntensiveBody => 'A higher daily target';

  @override
  String get setupReadyTitle => 'Your learning plan is ready';

  @override
  String get setupReadyBody =>
      'One step at a time. Your learning journey starts here.';

  @override
  String get setupReadyAction => 'Start learning';

  @override
  String get setupRoadmapThinking => 'Bringing your goals and level together';

  @override
  String get setupRoadmapWaiting => 'Finding the right starting point';

  @override
  String get onboardingRoadmapFailedTitle =>
      'Unable to create your learning plan yet';

  @override
  String get onboardingRoadmapFailedBody =>
      'NexLingo couldn\'t finish preparing your learning plan. You can try again without repeating earlier steps.';

  @override
  String get onboardingRoadmapTitle => 'Your learning plan';

  @override
  String onboardingRoadmapWeeks(int weeks) {
    return '$weeks weeks';
  }

  @override
  String get onboardingRoadmapEmpty =>
      'Your plan summary isn\'t available yet.';

  @override
  String get onboardingRoadmapLoadError =>
      'Unable to load your plan. Please try again.';

  @override
  String get onboardingStudySettings => 'Learning preferences';

  @override
  String get onboardingReminder => 'Study reminder';

  @override
  String get onboardingReminderOff => 'Not set';

  @override
  String get onboardingFinishTitle => 'Ready to begin';

  @override
  String get onboardingFinishBody => 'Your learning plan and goals are set up.';

  @override
  String get onboardingFinishAction => 'Finish';

  @override
  String get onboardingRoadmapWaitingTitle => 'Preparing your learning plan';

  @override
  String get onboardingRoadmapWaitingBody =>
      'NexLingo is bringing your results together to build a learning plan for you.';

  @override
  String get onboardingRoadmapReturnLater =>
      'You can wait here or come back later.';

  @override
  String get onboardingRoadmapLongWait =>
      'Your learning plan is taking longer than expected to prepare.';

  @override
  String get onboardingRecoveryNetworkTitle =>
      'Unable to update your progress yet';

  @override
  String get onboardingRecoveryNetworkBody =>
      'The connection is unstable. Please try again shortly.';

  @override
  String get onboardingRecoverySaved => 'Your results have been saved.';

  @override
  String get onboardingRecoveryCheckAgain => 'Check again';

  @override
  String get onboardingRecoveryBack => 'Go back';

  @override
  String get onboardingRecoveryHubTitle => 'Your setup progress';

  @override
  String get onboardingRecoveryHubBody =>
      'Check for updates when you are ready to continue.';

  @override
  String get onboardingRecoveryCompleted => 'Completed';

  @override
  String get onboardingRecoveryPending => 'Not confirmed yet';

  @override
  String get learnSubtitle =>
      'Learn every day, make a little progress each time!';

  @override
  String get learnModes => 'Learning modes';

  @override
  String get learnExplore => 'Explore more';

  @override
  String get learnProgressTitle => 'Vocabulary progress';

  @override
  String get learnProgressEmpty => 'Start with your first words.';

  @override
  String get learnProgressUnavailable =>
      'Your progress will appear when available.';

  @override
  String learnProgressCount(int mastered, int total) {
    return '$mastered of $total words mastered';
  }

  @override
  String get learnReviewSubtitle => 'Revisit the words you\'ve learned';

  @override
  String get learnTopicsSubtitle => 'Explore vocabulary by topic';

  @override
  String get learnFlashcardsSubtitle => 'Practice with your vocabulary cards';

  @override
  String get homeDailyEncouragement => 'Small steps. Big progress.';

  @override
  String get homeContinueTitle => 'Let\'s keep learning!';

  @override
  String get homeContinueSubtitle => 'A better you is closer than you think.';

  @override
  String get homeStreak => 'Day streak';

  @override
  String get homeStatsLoading => 'Loading your progress...';

  @override
  String get homeStatsError => 'Your stats could not be updated.';

  @override
  String get homeStatsEmpty => 'Your learning stats aren\'t available yet.';

  @override
  String get homeReviewLoading => 'Checking your review queue...';

  @override
  String get homeReviewError => 'Your review queue could not be updated.';

  @override
  String get homeReviewUnknown =>
      'Explore a learning activity at your own pace.';

  @override
  String get homeToday => 'Today';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeQuickPronunciation => 'Sounds';

  @override
  String get homeQuickSpeaking => 'Speaking';

  @override
  String get homeQuickGames => 'Games';

  @override
  String get homeRecommended => 'For you';

  @override
  String get homeGreeting => 'Hello,';

  @override
  String get homeVocabularyProgress => 'Vocabulary progress';

  @override
  String get homeJourney => 'Your journey';

  @override
  String get homeNotificationsUnavailable =>
      'Notifications are not available yet';

  @override
  String get homeVocabularySubtitle => 'Words in context';

  @override
  String get homePronunciationSubtitle => 'Listen. Say it clearly.';

  @override
  String get homeSpeakingAction => 'AI Speaking';

  @override
  String get homeSpeakingSubtitle => 'A conversation to try';

  @override
  String get homeGamesSubtitle => 'Play with words';

  @override
  String get homeConversationSuggestion => 'Make room for a conversation';

  @override
  String get homeConversationHint =>
      'Choose a scenario and practise with your AI speaking coach.';

  @override
  String get homeReviewHint =>
      'Revisit the words in your review queue, one at a time.';

  @override
  String get homeBegin => 'Get started';

  @override
  String get homeOverallVocabulary => 'Overall vocabulary progress';

  @override
  String get homeViewProgress => 'View your vocabulary progress';

  @override
  String get speakingTitle => 'AI Speaking Coach';

  @override
  String get speakingTextInput => 'Type a reply';

  @override
  String get speakingTextLabel => 'Your reply';

  @override
  String get speakingTextValidation =>
      'Enter a reply of 1 to 4,000 characters.';

  @override
  String get speakingSend => 'Send';

  @override
  String get speakingHints => 'Hints';

  @override
  String get speakingRequestHints => 'Get hints';

  @override
  String get speakingHintsEmpty => 'No hints available.';

  @override
  String get speakingEnd => 'End conversation';

  @override
  String get speakingEndConfirm =>
      'End this conversation? You cannot add replies afterwards. Pending answers will continue processing.';

  @override
  String get speakingEnding => 'Ending conversation...';

  @override
  String get speakingReport => 'Conversation report';

  @override
  String get speakingEvaluating => 'Your report is being prepared.';

  @override
  String get speakingEvaluationFailed => 'Your report could not be prepared.';

  @override
  String get speakingRetrySession => 'Retry session processing';

  @override
  String get speakingNotAssessed => 'Not assessed';

  @override
  String get speakingTaskScore => 'Task completion';

  @override
  String get speakingFluencyScore => 'Fluency score';

  @override
  String get speakingIntonationScore => 'Intonation score';

  @override
  String get speakingXp => 'XP earned';

  @override
  String get speakingStrengths => 'Strengths';

  @override
  String get speakingWeaknesses => 'Areas to improve';

  @override
  String get speakingFeedback => 'Feedback';

  @override
  String get speakingCorrections => 'Answer feedback';

  @override
  String get speakingNoCorrections => 'No corrections returned.';

  @override
  String get speakingEvaluationPending => 'Feedback is being prepared.';

  @override
  String get speakingActive => 'Unfinished conversations';

  @override
  String get speakingActiveEmpty => 'No unfinished conversations.';

  @override
  String get speakingDone => 'Back to scenarios';

  @override
  String get speakingChooseAnother => 'Choose another scenario';

  @override
  String get speakingAbandonConfirm =>
      'Leave this conversation and choose another? The current conversation will not be ended or deleted.';

  @override
  String get speakingWpm => 'Words per minute';

  @override
  String get speakingDuration => 'Duration (seconds)';

  @override
  String get speakingScenarios => 'Choose a situation';

  @override
  String get speakingStart => 'Start conversation';

  @override
  String get speakingResume => 'Continue conversation';

  @override
  String get speakingStarting => 'Starting conversation...';

  @override
  String get speakingWaiting => 'AI is responding...';

  @override
  String get speakingProcessing => 'Recognizing your speech...';

  @override
  String get speakingUploading => 'Sending your answer...';

  @override
  String get speakingRecovering => 'Restoring conversation...';

  @override
  String get speakingAudioPending => 'Preparing voice...';

  @override
  String get speakingReady => 'Your turn';

  @override
  String get speakingMic => 'Record your reply';

  @override
  String get speakingPreparing => 'Preparing microphone...';

  @override
  String get speakingListening => 'Listening...';

  @override
  String get speakingStop => 'Stop and send';

  @override
  String get speakingCancel => 'Cancel recording';

  @override
  String get speakingReplay => 'Replay response';

  @override
  String get speakingStopAudio => 'Stop audio';

  @override
  String get speakingCoach => 'Coach';

  @override
  String get speakingYou => 'You';

  @override
  String get speakingRetry => 'Try again';

  @override
  String get speakingCheckStatus => 'Check status';

  @override
  String get speakingRetryProcessing => 'Retry processing';

  @override
  String get speakingRetrying => 'Requesting processing retry...';

  @override
  String get speakingTurnFailed =>
      'This conversation turn could not be processed.';

  @override
  String get speakingLoadMore => 'Load more';

  @override
  String get speakingEmpty => 'No situations available yet.';

  @override
  String get speakingError =>
      'Unable to complete this action. Your conversation is retained.';

  @override
  String get speakingAudioUnavailable =>
      'This audio is unavailable. You can still read the response.';

  @override
  String get speakingPermission =>
      'Allow microphone access to record your reply.';

  @override
  String get speakingSettings => 'Open settings';

  @override
  String get speakingShort => 'Record at least one second before sending.';

  @override
  String get speakingSilence =>
      'No speech was detected. Please record in a quiet place.';

  @override
  String get speakingFormat =>
      'The recording cannot be used. Please record again.';

  @override
  String get speakingSize => 'The recording is too large or too long.';

  @override
  String get speakingConflict =>
      'This reply could not be matched safely. Restore the conversation before continuing.';

  @override
  String get speakingQuota =>
      'Your speaking allowance is currently unavailable.';

  @override
  String get speakingLeaveTitle => 'Leave this conversation?';

  @override
  String get speakingLeaveMessage =>
      'An unfinished recording will be discarded. Sent replies may continue processing.';

  @override
  String get speakingStay => 'Keep practicing';

  @override
  String get speakingLeave => 'Leave';

  @override
  String get speakingNewResponse => 'New response';

  @override
  String get appName => 'Nexlingo';

  @override
  String get splashTitle => 'Preparing your learning space';

  @override
  String get onboardingSkip => 'SKIP';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get appOnboardingWelcomeTitle => 'Welcome to Nexlingo';

  @override
  String get appOnboardingWelcomeDescription =>
      'Start with a short intro, then continue to sign in or restore your session.';

  @override
  String get appOnboardingStart => 'Start';

  @override
  String get onboardingPage1Title => 'Learn English Your Way';

  @override
  String get onboardingPage1Description =>
      'Build a learning journey based on your goals, level, and daily schedule.';

  @override
  String get onboardingPage2Title => 'Practice Every Day';

  @override
  String get onboardingPage2Description =>
      'Improve your speaking, pronunciation, vocabulary, and communication skills through practical exercises.';

  @override
  String get onboardingPage3Title => 'Practice With Feedback';

  @override
  String get onboardingPage3Description =>
      'Review feedback from supported practice and continue with the next setup step.';

  @override
  String get onboardingLoadingStatus => 'Checking your onboarding progress';

  @override
  String get onboardingStatusErrorTitle => 'Could not load onboarding';

  @override
  String get onboardingCompleting => 'Finishing your setup';

  @override
  String get accountSetupCongratulationsTitle => 'You\'re ready to start';

  @override
  String get accountSetupCongratulationsDescription =>
      'Your account setup is complete. Continue to Nexlingo.';

  @override
  String get accountSetupStartLearning => 'Start learning';

  @override
  String get placementLoading => 'Preparing your placement test';

  @override
  String get placementErrorTitle => 'Could not continue placement test';

  @override
  String get placementTitle => 'English placement test';

  @override
  String get placementIntroTitle => 'English placement test';

  @override
  String get placementIntroDescription =>
      'This short test helps determine your current level and choose a suitable learning path.';

  @override
  String get placementStartSurvey => 'Start survey';

  @override
  String get placementStartTest => 'Start placement test';

  @override
  String get placementSkip => 'Skip placement test';

  @override
  String get placementResumeSurvey => 'Continue placement test';

  @override
  String get placementLogoutTitle => 'Log out?';

  @override
  String get placementLogoutMessage =>
      'Are you sure you want to log out of this account?';

  @override
  String get placementLogoutCancel => 'Cancel';

  @override
  String get placementLogoutConfirm => 'Log out';

  @override
  String get onboardingUnsupportedTitle =>
      'We could not determine your setup step';

  @override
  String get onboardingUnsupportedMessage =>
      'Your session is active, but the backend returned an onboarding state the app cannot safely interpret.';

  @override
  String onboardingUnsupportedStatusEvidence(
    String nextStep,
    String placementCompleted,
    String goalSurveyCompleted,
    String settingsCompleted,
    String onboardingCompleted,
  ) {
    return 'Backend status: nextStep=$nextStep; placement completed=$placementCompleted; goal survey completed=$goalSurveyCompleted; settings completed=$settingsCompleted; onboarding completed=$onboardingCompleted.';
  }

  @override
  String get onboardingRetry => 'Retry';

  @override
  String placementProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get placementListeningCue =>
      'Listen to the prompt from the server, then choose the best answer.';

  @override
  String get placementAnswerLabel => 'Your answer';

  @override
  String get placementAnswerRequired =>
      'Choose or enter an answer to continue.';

  @override
  String get placementSubmitting => 'Submitting';

  @override
  String get placementSubmit => 'Submit answer';

  @override
  String get placementPronunciationPrompt => 'Record this word';

  @override
  String get placementStartRecording => 'Start recording';

  @override
  String get placementStopRecording => 'Stop recording';

  @override
  String get placementRetakeRecording => 'Record again';

  @override
  String get placementRecordingRequired =>
      'Record your pronunciation to continue.';

  @override
  String placementRecordingReady(String duration) {
    return 'Recording ready ($duration)';
  }

  @override
  String get placementSubmitRecording => 'Submit recording';

  @override
  String get placementResultTitle => 'Your placement result';

  @override
  String get placementResultSubtitle =>
      'Your result comes from the placement service.';

  @override
  String placementScoreSummary(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get placementStrengths => 'Strengths';

  @override
  String get placementWeaknesses => 'Focus areas';

  @override
  String get placementContinueGoal => 'Continue';

  @override
  String get placementLeaveTitle => 'Stay in placement test?';

  @override
  String get placementLeaveMessage =>
      'Your placement progress is managed by your account. Continue here to finish setup.';

  @override
  String get placementStay => 'Stay';

  @override
  String get onboardingGoalTitle => 'Tell us your goal';

  @override
  String get onboardingGoalDescription =>
      'These answers help the backend prepare your learning roadmap.';

  @override
  String get goalLearningPurposeLabel => 'Learning purpose';

  @override
  String get goalSurveyLearningPurposeDailyCommunication =>
      'Daily communication';

  @override
  String get goalSurveyLearningPurposeCareer => 'Work & career';

  @override
  String get goalSurveyLearningPurposeTravel => 'Travel';

  @override
  String get goalSurveyLearningPurposeStudyExam => 'Study & exams';

  @override
  String get goalSurveyLearningPurposeSelfImprovement => 'Self-improvement';

  @override
  String get goalFocusSkillsLabel => 'Focus skills';

  @override
  String goalFocusSkillsMaxError(int max) {
    return 'Choose up to $max focus skills.';
  }

  @override
  String get goalSurveyFocusSkillSpeaking => 'Speaking';

  @override
  String get goalSurveyFocusSkillListening => 'Listening';

  @override
  String get goalSurveyFocusSkillPronunciation => 'Pronunciation';

  @override
  String get goalSurveyFocusSkillVocabulary => 'Vocabulary';

  @override
  String get goalSurveyFocusSkillGrammar => 'Grammar';

  @override
  String get goalSurveyFocusSkillReading => 'Reading';

  @override
  String get goalSurveyFocusSkillWriting => 'Writing';

  @override
  String get goalEnvironmentLabel => 'Preferred study environment';

  @override
  String get goalSurveyPreferredEnvironmentMobile => 'Mobile & flexible';

  @override
  String get goalSurveyPreferredEnvironmentGuided => 'Guided learning';

  @override
  String get goalSurveyPreferredEnvironmentPracticeFirst => 'Practice-first';

  @override
  String get goalSurveyPreferredEnvironmentBalanced => 'Balanced';

  @override
  String get goalExperienceLabel => 'Previous English experience';

  @override
  String get goalSurveyPreviousExperienceBeginner => 'Just starting';

  @override
  String get goalSurveyPreviousExperienceBasic => 'Know the basics';

  @override
  String get goalSurveyPreviousExperienceIntermediate =>
      'Some practical experience';

  @override
  String get goalSurveyPreviousExperienceReturning => 'Returning learner';

  @override
  String get goalDailyMinutesLabel => 'Daily study minutes (optional)';

  @override
  String goalSurveyDailyMinutesOption(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get onboardingGoalSaved => 'Goal preferences saved.';

  @override
  String get goalSurveySubmit => 'Continue';

  @override
  String get onboardingSettingsTitle => 'Choose a daily goal';

  @override
  String get onboardingSettingsDescription =>
      'Select one of the daily XP goals supported by the backend.';

  @override
  String get settingsDailyGoalLabel => 'Daily XP goal';

  @override
  String dailyGoalXpOption(int goal) {
    return '$goal XP';
  }

  @override
  String get settingsSubmit => 'Finish setup';

  @override
  String get onboardingSettingsSaved => 'Daily goal saved.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Continue your English learning path.';

  @override
  String get loginHeaderTitle => 'Hello!';

  @override
  String get loginHeaderSubtitle => 'Welcome back to your learning journey.';

  @override
  String get loginFormDescription => 'Continue your English learning path.';

  @override
  String get registerHeaderTitle => 'Start learning today';

  @override
  String get registerHeaderSubtitle =>
      'Build your English skills one lesson at a time.';

  @override
  String get registerFormDescription =>
      'Create your account, then log in to continue.';

  @override
  String get registerSuccessMessage => 'Account created. Log in to continue.';

  @override
  String get registerFailed =>
      'Registration failed. Check your details and try again.';

  @override
  String get notificationErrorLabel => 'Error';

  @override
  String get notificationSuccessLabel => 'Success';

  @override
  String get notificationWarningLabel => 'Warning';

  @override
  String get notificationInfoLabel => 'Information';

  @override
  String get premiumTitle => 'NexLingo Premium';

  @override
  String get premiumSubtitle =>
      'Unlock the full learning path, pronunciation practice and advanced content.';

  @override
  String get premiumSixMonths => '6 months';

  @override
  String get premiumOneYear => '1 year';

  @override
  String get premiumLifetime => 'Lifetime';

  @override
  String get premiumFullAccess => 'Full access to features';

  @override
  String get premiumAdvancedAccess =>
      'Full access to features and advanced content';

  @override
  String get premiumLifetimeAccess =>
      'Permanent access. Buy once, use forever.';

  @override
  String get premiumPopular => 'Most popular plan';

  @override
  String get premiumSupportTitle => 'Need learning guidance or support?';

  @override
  String get premiumSupportSubtitle => 'NexLingo is here to help.';

  @override
  String get premiumSupportAction => 'Support';

  @override
  String get premiumUpgradeAction => 'Upgrade now';

  @override
  String get premiumSecurePayment => 'Safe and secure payment';

  @override
  String get premiumAnytime => 'Learn anytime';

  @override
  String get premiumUnlimited => 'Unlimited';

  @override
  String get premiumContent => 'Content';

  @override
  String get premiumExclusive => 'Exclusive';

  @override
  String get premiumProgress => 'Progress';

  @override
  String get premiumPersonalized => 'Personalized';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get dontHaveAccountPrompt => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get otpLabel => 'Verification code';

  @override
  String get rememberMeLabel => 'Remember me';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginInProgress => 'Signing in...';

  @override
  String get authOr => 'or';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get oauthSessionExpired =>
      'Your sign-in session has expired. Please try again.';

  @override
  String get oauthAccountLocked => 'Your account has been locked.';

  @override
  String get oauthLoginFailed =>
      'Google sign-in could not finish. Please try again.';

  @override
  String get oauthNetworkError =>
      'Unable to connect. Check your connection and try signing in again.';

  @override
  String get registerButton => 'Create account';

  @override
  String get createAccountPrompt => 'Create an account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get termsLabel => 'I agree to the terms';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidPassword =>
      'Use at least 8 characters with letters and numbers.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get termsRequired => 'Accept the terms to continue.';

  @override
  String get loginFailed =>
      'Login failed. Check your credentials and try again.';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Start with a secure profile and placement-ready setup.';

  @override
  String get otpTitle => 'Verify your email';

  @override
  String get otpSubtitle => 'Enter the 6-digit code sent to your email.';

  @override
  String get homeTab => 'Home';

  @override
  String get learningTab => 'Learn';

  @override
  String get progressTab => 'Progress';

  @override
  String get progressOverviewSection => 'Overview';

  @override
  String get progressDetailsSection => 'Learning details';

  @override
  String get progressSnapshot => 'Your progress';

  @override
  String get progressLongestStreak => 'Longest streak';

  @override
  String get progressHistorySection => 'Practice history';

  @override
  String get progressLoadFailure => 'Progress could not be updated.';

  @override
  String get progressNoMetrics => 'No progress available yet.';

  @override
  String get practiceSpeakingDescription =>
      'Conversation practice with your AI coach';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileApplicationSection => 'Application';

  @override
  String get profileSettingsSummary => 'Language and appearance';

  @override
  String get profilePersonalInformation => 'Personal information';

  @override
  String get profileNotProvided => 'Not provided';

  @override
  String get practiceTab => 'Practice';

  @override
  String get profileTab => 'Profile';

  @override
  String get settingsTab => 'Settings';

  @override
  String get homeTitle => 'Today';

  @override
  String homeGreetingWithName(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeGenericGreeting => 'Hi there';

  @override
  String get homePracticePrompt => 'What can you practice now?';

  @override
  String get homeHeroEyebrow => 'Pronunciation';

  @override
  String get homeHeroTitle => 'Practice a sentence';

  @override
  String get homeHeroPromise => 'Record a sentence and get feedback';

  @override
  String get homeHeroDescription =>
      'Choose a sentence exercise, record it, and review pronunciation feedback.';

  @override
  String get homeSentencePronunciationCta => 'Start sentence practice';

  @override
  String get homeSentencePronunciationSemantics =>
      'Open Pronunciation Learning';

  @override
  String get homeDialogueTitle => 'Dialogue practice';

  @override
  String get homeDialogueDescription =>
      'Practice speaking turns in dialogue scenarios.';

  @override
  String get homeDialogueAction => 'Open dialogues';

  @override
  String get homeDialogueSemantics => 'Open dialogue pronunciation practice';

  @override
  String get homeHistoryTitle => 'Pronunciation history';

  @override
  String get homeHistoryDescription =>
      'Review your previous pronunciation assessments.';

  @override
  String get homeHistoryAction => 'View pronunciation history';

  @override
  String get homeHistorySemantics => 'View pronunciation history';

  @override
  String get learningTitle => 'Learning path';

  @override
  String get practiceTitle => 'Practice';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get changePasswordAction => 'Change password';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordDescription =>
      'Update your password for this account.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmNewPasswordLabel => 'Confirm new password';

  @override
  String get changePasswordButton => 'Update password';

  @override
  String get changePasswordSuccessMessage => 'Password updated.';

  @override
  String get changePasswordFailed =>
      'Could not update your password. Check your details and try again.';

  @override
  String get logoutButton => 'Log out';

  @override
  String get logoutConfirmationTitle => 'Log out?';

  @override
  String get logoutConfirmationMessage =>
      'Are you sure you want to log out of NexLingo?';

  @override
  String get placementExitAction => 'Exit';

  @override
  String get placementExitTitle => 'Exit test?';

  @override
  String get placementExitMessage =>
      'Your current test is not finished. Are you sure you want to exit?';

  @override
  String get placementSubmitFailureTitle => 'Unable to submit answer';

  @override
  String get placementSubmitFailureMessage =>
      'We couldn\'t process your answer right now. You can continue and try again, or exit and come back later.';

  @override
  String get placementExitLater => 'Exit and try later';

  @override
  String get placementContinueTest => 'Continue test';

  @override
  String get placementIntroFailureMessage =>
      'We couldn\'t complete your request. Please try again in a moment.';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Vietnamese';

  @override
  String get comingSoon =>
      'Production module placeholder for the next iteration.';

  @override
  String get sessionExpired => 'Your session expired. Please log in again.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'The page you requested does not exist.';

  @override
  String get pronunciationTitle => 'Pronunciation';

  @override
  String get pronunciationPractice => 'Pronunciation Practice';

  @override
  String get pronunciationExercises => 'Pronunciation Exercises';

  @override
  String get pronunciationExerciseListSubtitle =>
      'Choose a sentence to practice';

  @override
  String get pronunciationExerciseIntroTitle => 'Practice your pronunciation';

  @override
  String get pronunciationExerciseIntroMessage =>
      'Choose a sentence, record your voice and receive detailed feedback.';

  @override
  String get pronunciationExerciseEmptyTitle => 'No pronunciation exercises';

  @override
  String get pronunciationExerciseEmptyMessage =>
      'New practice sentences will be added soon.';

  @override
  String get pronunciationExerciseErrorTitle => 'Could not load exercises';

  @override
  String get pronunciationExerciseErrorMessage =>
      'Please check your connection and try again.';

  @override
  String get selectExercise => 'Select an exercise to practice';

  @override
  String get exerciseFilterDifficulty => 'Filter by difficulty';

  @override
  String get exerciseDifficultyAll => 'All';

  @override
  String get exerciseDifficultyBeginner => 'Beginner';

  @override
  String get exerciseDifficultyIntermediate => 'Intermediate';

  @override
  String get exerciseDifficultyAdvanced => 'Advanced';

  @override
  String get targetSentence => 'Target sentence';

  @override
  String get translation => 'Translation';

  @override
  String get listenToReference => 'Listen to reference';

  @override
  String get playReference => 'Play reference audio';

  @override
  String get stopAudio => 'Stop audio';

  @override
  String get startRecording => 'Start recording';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get recording => 'Recording';

  @override
  String get recordingDuration => 'Duration';

  @override
  String get reRecord => 'Record again';

  @override
  String get playRecording => 'Play my recording';

  @override
  String get discardRecording => 'Discard recording';

  @override
  String get submitAssessment => 'Submit for assessment';

  @override
  String get uploading => 'Uploading';

  @override
  String get uploadProgress => 'Upload progress';

  @override
  String get assessmentResultTitle => 'Assessment Result';

  @override
  String get pronunciationScore => 'Pronunciation Score';

  @override
  String get classificationWrong => 'Needs Practice';

  @override
  String get classificationNearlyCorrect => 'Nearly Correct';

  @override
  String get classificationCorrect => 'Excellent';

  @override
  String get confidence => 'Confidence';

  @override
  String get retryExercise => 'Try Again';

  @override
  String get continueToNext => 'Continue';

  @override
  String get microphonePermissionRequired => 'Microphone Access Required';

  @override
  String get microphonePermissionExplanation =>
      'To practice pronunciation, we need access to your microphone to record your speech.';

  @override
  String get requestPermission => 'Grant Permission';

  @override
  String get microphonePermissionDenied => 'Microphone Permission Denied';

  @override
  String get microphonePermissionDeniedExplanation =>
      'You denied microphone permission. Please grant permission to continue practicing.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get microphonePermissionPermanentlyDenied =>
      'Microphone Permission Not Available';

  @override
  String get microphonePermissionPermanentlyDeniedExplanation =>
      'Microphone permission was permanently denied. Please enable it in your device settings.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get modelNotReadyTitle => 'Service Preparing';

  @override
  String get modelNotReadyMessage =>
      'The pronunciation assessment service is being prepared. Please try again in a moment.';

  @override
  String get retryUpload => 'Retry Upload';

  @override
  String get errorRecordingFailed => 'Recording failed. Please try again.';

  @override
  String get errorPlaybackFailed => 'Playback failed. Please try again.';

  @override
  String get errorNetworkConnection =>
      'No internet connection. Please check your network.';

  @override
  String get errorTimeout => 'Request timed out. Please try again.';

  @override
  String get errorValidation => 'Invalid input. Please check your recording.';

  @override
  String get errorPayloadTooLarge =>
      'Recording is too long. Please record a shorter clip.';

  @override
  String get errorUnsupportedFormat =>
      'Audio format not supported. Please try again.';

  @override
  String get errorServerError =>
      'Server error occurred. Please try again later.';

  @override
  String get errorUnexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String get noExercisesAvailable => 'No exercises available';

  @override
  String get loadingExercises => 'Loading exercises';

  @override
  String get loadingExercise => 'Loading exercise';

  @override
  String get assessmentHistory => 'Assessment history';

  @override
  String get viewHistory => 'View history';

  @override
  String get attemptDetail => 'Attempt detail';

  @override
  String get attemptId => 'Attempt ID';

  @override
  String get modelVersion => 'Model version';

  @override
  String get modelName => 'Model name';

  @override
  String get dataFreezeVersion => 'Data freeze';

  @override
  String get scoreMappingVersion => 'Score mapping';

  @override
  String get probabilityWrong => 'Wrong probability';

  @override
  String get probabilityNearlyCorrect => 'Nearly correct probability';

  @override
  String get probabilityCorrect => 'Correct probability';

  @override
  String get cancelUpload => 'Cancel upload';

  @override
  String get uploadCancelled => 'Upload cancelled';

  @override
  String get servicePreparing => 'Service preparing';

  @override
  String get requestInProgress => 'Assessment in progress';

  @override
  String get recoverableAssessmentError => 'Your recording was kept.';

  @override
  String get retrySameRecording => 'Retry same recording';

  @override
  String get startNewAssessment => 'Start new assessment';

  @override
  String get assessmentUnavailable => 'Assessment service unavailable';

  @override
  String get attemptNotFound => 'Assessment attempt was not found.';

  @override
  String get historyEmptyTitle => 'No assessment history';

  @override
  String get historyEmptyMessage =>
      'Completed assessments from this local environment will appear here.';

  @override
  String get historyOverviewSubtitle =>
      'Review recent pronunciation attempts and open details.';

  @override
  String get historyTotalAttempts => 'Total attempts';

  @override
  String get historyAverageScore => 'Average score';

  @override
  String get historyLatestAttempt => 'Latest attempt';

  @override
  String get historyLoadMore => 'Load more history';

  @override
  String historyPageIndicator(int page, int totalPages) {
    return 'Page $page of $totalPages';
  }

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusUnknown => 'Unknown status';

  @override
  String get failureCode => 'Failure code';

  @override
  String get failureMessage => 'Failure message';

  @override
  String get retryable => 'Retryable';

  @override
  String get completedAt => 'Completed at';

  @override
  String get pronunciationDetailedFeedbackTitle => 'Pronunciation details';

  @override
  String get pronunciationCorrect => 'Correct';

  @override
  String get pronunciationNearlyCorrect => 'Nearly correct';

  @override
  String get pronunciationWrong => 'Wrong';

  @override
  String get pronunciationUnassessed => 'Not assessed';

  @override
  String get pronunciationStatusHelpTitle => 'Color guide';

  @override
  String get pronunciationStatusHelpTooltip => 'Explain pronunciation colors';

  @override
  String get pronunciationStatusHelpMessage =>
      'Colors come from the assessment result returned by the server.';

  @override
  String get pronunciationHomeTitle => 'Pronunciation Learning';

  @override
  String get pronunciationHomeSubtitle =>
      'Explore IPA sounds and choose what to practice.';

  @override
  String get pronunciationHomeIpaLibraryTitle => 'IPA Library';

  @override
  String get pronunciationHomeIpaLibraryDescription =>
      'Explore English sounds and examples.';

  @override
  String get pronunciationHomeRulesTitle => 'Pronunciation Rules';

  @override
  String get pronunciationHomeRulesDescription =>
      'Review sound patterns and guidance.';

  @override
  String get pronunciationRulesTitle => 'Pronunciation Rules';

  @override
  String get pronunciationRulesSubtitle => 'Browse pronunciation guidance.';

  @override
  String get pronunciationRulesEmptyTitle => 'No pronunciation rules yet';

  @override
  String get pronunciationRulesEmptyMessage =>
      'Try another category or refresh the rules list.';

  @override
  String get pronunciationRulesErrorTitle =>
      'Could not load pronunciation rules';

  @override
  String get pronunciationRuleDetailErrorTitle =>
      'Could not load pronunciation rule';

  @override
  String get pronunciationRuleInvalidRouteTitle =>
      'Pronunciation rule unavailable';

  @override
  String get pronunciationRuleExamplesTitle => 'Examples';

  @override
  String get pronunciationRuleCategoryOther => 'Other';

  @override
  String get pronunciationRuleCategoryWordStress => 'Word stress';

  @override
  String get pronunciationRuleCategoryLinkingSounds => 'Linking sounds';

  @override
  String get pronunciationRuleCategoryEndingSounds => 'Ending sounds';

  @override
  String get pronunciationRuleCategoryConsonantClusters => 'Consonant clusters';

  @override
  String get pronunciationRuleCategoryIntonation => 'Intonation';

  @override
  String get pronunciationHomeMinimalPairsTitle => 'Minimal Pairs';

  @override
  String get pronunciationHomeMinimalPairsDescription =>
      'Compare sounds in similar words.';

  @override
  String get minimalPairsTitle => 'Minimal Pairs';

  @override
  String get minimalPairsSubtitle =>
      'Compare similar words by their contrasting IPA sounds.';

  @override
  String get minimalPairsEmptyTitle => 'No minimal pairs yet';

  @override
  String get minimalPairsEmptyMessage =>
      'Minimal pair comparisons from the pronunciation service will appear here.';

  @override
  String get minimalPairsErrorTitle => 'Could not load minimal pairs';

  @override
  String get minimalPairsListenFirst => 'First word';

  @override
  String get minimalPairsListenSecond => 'Second word';

  @override
  String get pronunciationHomeMasteryTitle => 'Mastery';

  @override
  String get pronunciationHomeMasteryDescription =>
      'Review your backend-reported pronunciation status.';

  @override
  String get ipaMasteryTitle => 'Mastery';

  @override
  String get ipaMasterySubtitle => 'Backend-reported IPA mastery status.';

  @override
  String get ipaMasteryErrorTitle => 'Could not load mastery';

  @override
  String get ipaMasteryTotalPhonemes => 'Total phonemes';

  @override
  String get ipaMasteryMastered => 'Mastered';

  @override
  String get ipaMasteryLearning => 'Learning';

  @override
  String get ipaMasteryNeedsPractice => 'Needs practice';

  @override
  String get ipaMasteryUnlearned => 'Unlearned';

  @override
  String get ipaMasteryOverallPercent => 'Overall mastery';

  @override
  String get ipaMasteryUnknownStatus => 'Unknown status';

  @override
  String get ipaMasteryOpenDetail => 'Open detail';

  @override
  String ipaMasteryAverageScore(String value) {
    return 'Average $value';
  }

  @override
  String ipaMasteryMaxScore(String value) {
    return 'Max $value';
  }

  @override
  String ipaMasteryPracticeCount(int count) {
    return 'Practice $count';
  }

  @override
  String get pronunciationHomeBookmarksTitle => 'Bookmarks';

  @override
  String get pronunciationHomeBookmarksDescription =>
      'Return to saved IPA sounds.';

  @override
  String get ipaBookmarksTitle => 'Bookmarks';

  @override
  String get ipaBookmarksEmptyTitle => 'No saved IPA sounds yet';

  @override
  String get ipaBookmarksEmptyMessage =>
      'Bookmark IPA sounds from the library to find them here.';

  @override
  String get ipaBookmarksBrowseLibraryAction => 'Browse IPA Library';

  @override
  String get ipaBookmarkAdd => 'Save IPA sound';

  @override
  String get ipaBookmarkRemove => 'Remove saved IPA sound';

  @override
  String get ipaBookmarkActionFailed =>
      'Bookmark could not be updated. Please try again.';

  @override
  String get pronunciationDialogueBlockedProductNote =>
      'Dialogue pronunciation is temporarily unavailable.';

  @override
  String get practicePronunciationLearningTitle => 'Pronunciation Learning';

  @override
  String get practicePronunciationLearningDescription =>
      'Explore IPA sounds, rules, minimal pairs, mastery, and bookmarks.';

  @override
  String get practicePronunciationLearningAction =>
      'Open Pronunciation Learning';

  @override
  String get ipaLibraryTitle => 'IPA Library';

  @override
  String get ipaLibrarySubtitle =>
      'Browse IPA sounds, filter by type, and open details to practice.';

  @override
  String get ipaLibraryEmptyTitle => 'No IPA sounds yet';

  @override
  String get ipaLibraryEmptyMessage =>
      'Try another filter or refresh the library.';

  @override
  String get ipaLibraryErrorTitle => 'Could not load IPA library';

  @override
  String get ipaLibraryFilterAll => 'All';

  @override
  String get ipaLibraryFilterVowelMono => 'Monophthongs';

  @override
  String get ipaLibraryFilterVowelDiph => 'Diphthongs';

  @override
  String get ipaLibraryFilterConsonant => 'Consonants';

  @override
  String get ipaLibraryFilterSpecial => 'Special';

  @override
  String get ipaLibraryFilterCommonErrors => 'Common Vietnamese errors';

  @override
  String get ipaLibraryTypeOther => 'Other/Future';

  @override
  String get ipaPhonemeCommonVietnameseError => 'Common Vietnamese error';

  @override
  String ipaPhonemeOpenDetailSemantics(String symbol) {
    return 'Open details for $symbol';
  }

  @override
  String get ipaDetailTitle => 'IPA Detail';

  @override
  String get ipaDetailExamplesTitle => 'Examples';

  @override
  String get ipaDetailHistoryTitle => 'Recent practice';

  @override
  String get ipaDetailHistoryAction => 'View history';

  @override
  String get ipaDetailPracticeExampleAction => 'Practice';

  @override
  String get ipaDetailNoExamplesTitle => 'No examples yet';

  @override
  String get ipaDetailNoExamplesMessage =>
      'This sound has no practice examples yet.';

  @override
  String get ipaDetailOptionalMediaUnavailable =>
      'Optional media is unavailable for this sound.';

  @override
  String get ipaDetailHistoryError => 'Recent history could not be loaded.';

  @override
  String get ipaDetailInvalidRouteTitle => 'IPA sound not found';

  @override
  String get ipaDetailInvalidRouteMessage =>
      'This IPA sound link is not valid.';

  @override
  String get ipaHistoryTitle => 'IPA History';

  @override
  String get ipaHistoryEmptyTitle => 'No practice history yet';

  @override
  String get ipaHistoryEmptyMessage =>
      'Practice results for this IPA sound will appear here.';

  @override
  String get ipaHistoryBackToDetail => 'Back to IPA detail';

  @override
  String get ipaHistoryErrorTitle => 'Could not load IPA history';

  @override
  String get ipaHistoryStressCorrect => 'Stress correct';

  @override
  String get ipaHistoryStressNeedsPractice => 'Stress needs practice';

  @override
  String ipaHistoryPracticedAt(String date) {
    return 'Practiced $date';
  }

  @override
  String get ipaPracticeTitle => 'IPA Practice';

  @override
  String get ipaPracticeLoadingTarget => 'Loading practice target';

  @override
  String get ipaPracticeTargetUnavailableTitle => 'Practice target unavailable';

  @override
  String get ipaPracticeTargetUnavailableMessage =>
      'This practice target could not be loaded.';

  @override
  String get ipaPracticeInvalidRouteMessage =>
      'This practice link is not valid.';

  @override
  String get ipaPracticeTargetMismatchMessage =>
      'This example is not available for this IPA sound.';

  @override
  String get ipaPracticeReadyTitle => 'Say this example';

  @override
  String get ipaPracticeReadyMessage =>
      'Record your version of the example word.';

  @override
  String get ipaPracticePhonemeLabel => 'IPA sound';

  @override
  String ipaPracticePhonemeFallback(int phonemeId) {
    return 'Sound #$phonemeId';
  }

  @override
  String get ipaPracticeExampleLabel => 'Example word';

  @override
  String ipaPracticeExampleFallback(int exampleWordId) {
    return 'Example #$exampleWordId';
  }

  @override
  String get ipaPracticeRecordedTitle => 'Recording ready';

  @override
  String ipaPracticeRecordedDuration(String duration) {
    return 'Recorded $duration';
  }

  @override
  String get ipaPracticePlayRecording => 'Play recording';

  @override
  String get ipaPracticeSubmit => 'Submit recording';

  @override
  String get ipaPracticeSubmitting => 'Submitting recording';

  @override
  String get ipaPracticeResultTitle => 'Practice result';

  @override
  String get ipaPracticeOverallScore => 'Overall score';

  @override
  String get ipaPracticeFluencyScore => 'Fluency score';

  @override
  String get ipaPracticeCompletenessScore => 'Completeness score';

  @override
  String get ipaPracticeStressCorrect => 'Stress correct';

  @override
  String get ipaPracticeStressNeedsWork => 'Stress needs work';

  @override
  String get ipaPracticePhonemeScores => 'Phoneme scores';

  @override
  String get ipaPracticeAgain => 'Practice again';

  @override
  String get ipaPracticeDone => 'Done';

  @override
  String get ipaPracticeUploadFailed =>
      'Upload failed. Your recording was kept.';

  @override
  String get ipaPracticeInvalidRecording => 'Record again before submitting.';

  @override
  String get ipaPracticeDiscardDialogTitle => 'Discard recording?';

  @override
  String get ipaPracticeDiscardDialogMessage =>
      'Leaving now will discard this recording.';

  @override
  String get ipaPracticeDiscardDialogKeep => 'Keep practicing';

  @override
  String get ipaPracticeDiscardDialogDiscard => 'Discard';

  @override
  String get ipaAudioPlayMaleSample => 'Play male sample';

  @override
  String get ipaAudioPlayFemaleSample => 'Play female sample';

  @override
  String get ipaAudioPlayExample => 'Play example';

  @override
  String get ipaAudioUnavailable => 'Audio unavailable';

  @override
  String get pronunciationDetailedUnavailable =>
      'Detailed pronunciation feedback is unavailable for this recording.';

  @override
  String get pronunciationOverallStillAvailable =>
      'Your overall result is still available.';

  @override
  String get pronunciationWordScore => 'Word score';

  @override
  String get pronunciationWordStatus => 'Word status';

  @override
  String get pronunciationAlignmentConfidence => 'Alignment confidence';

  @override
  String get pronunciationTechnicalDetails => 'Technical details';

  @override
  String get pronunciationDetailedAvailable => 'Detailed feedback available';

  @override
  String get pronunciationDetailedNotAvailable =>
      'Detailed feedback unavailable';

  @override
  String get pronunciationPhonemeDetails => 'Phoneme details';

  @override
  String get pronunciationOverallResult => 'Overall result';

  @override
  String get contentMatched => 'Content matched';

  @override
  String get contentPartiallyMatched => 'Partially matched';

  @override
  String get contentMismatched => 'Target sentence mismatch';

  @override
  String get contentUnverifiable => 'Content could not be verified';

  @override
  String get contentPartialWarning =>
      'You did not read the full target sentence. Some parts were assessed, but the score was limited.';

  @override
  String get contentMismatchWarning =>
      'You read a different target sentence. Read the displayed sentence and try again.';

  @override
  String get contentUnverifiableWarning =>
      'The recording content could not be recognized clearly. Record again in a quiet environment.';

  @override
  String get recognizedSentence => 'Recognized sentence';

  @override
  String get scoreStatusLabel => 'Score status';

  @override
  String get rawPronunciationScore => 'Raw pronunciation score';

  @override
  String get finalScore => 'Final score';

  @override
  String get scoreValid => 'Score valid';

  @override
  String get contentMatchVersion => 'Content match version';

  @override
  String get asrConfidence => 'ASR confidence';

  @override
  String get wordErrorRate => 'Word error rate';

  @override
  String get targetWordCoverage => 'Target coverage';

  @override
  String get missingWords => 'Missing words';

  @override
  String get substitutedWords => 'Substituted words';

  @override
  String get extraWords => 'Extra words';

  @override
  String get detailedFeedbackVersion => 'Detailed feedback version';

  @override
  String get detailedStatusThresholdVersion => 'Detailed threshold version';

  @override
  String get alignmentStatus => 'Alignment status';

  @override
  String get alignmentModelName => 'Alignment model';

  @override
  String get alignmentModelVersion => 'Alignment model version';

  @override
  String get createdAt => 'Created at';

  @override
  String get audioQualityStatusLabel => 'Audio quality';

  @override
  String get audioQualityVersion => 'Audio quality version';

  @override
  String get audioQualityValidSpeech => 'Valid speech';

  @override
  String get audioQualityTooShort => 'Too short';

  @override
  String get audioQualitySilence => 'Silence';

  @override
  String get audioQualityLowVolume => 'Low volume';

  @override
  String get audioQualityInsufficientSpeech => 'Insufficient speech';

  @override
  String get audioQualityInvalidAudio => 'Invalid audio';

  @override
  String get audioQualityRetryMessage =>
      'No clear speech was detected in the recording. Please record again in a quiet environment.';

  @override
  String get audioQualityTooShortMessage =>
      'The recording is too short to assess. Please record the full sentence.';

  @override
  String get audioQualityLowVolumeMessage =>
      'The recording volume is too low. Please move closer to the microphone and try again.';

  @override
  String get audioQualityInvalidAudioMessage =>
      'The recording could not be read. Please record again.';

  @override
  String get audioDuration => 'Audio duration';

  @override
  String get audioPeakAmplitude => 'Peak amplitude';

  @override
  String get audioRmsEnergy => 'RMS energy';

  @override
  String get audioNonSilentFrameRatio => 'Non-silent frames';

  @override
  String get audioDetectedSpeechRatio => 'Detected speech';

  @override
  String get audioSpeechDetected => 'Speech detected';

  @override
  String get vocabTitle => 'Vocabulary';

  @override
  String get vocabReviewToday => 'Review today';

  @override
  String get vocabReviewNow => 'Review now';

  @override
  String get vocabReviewClear => 'No words are due for review';

  @override
  String get vocabContinueLearning => 'Continue learning';

  @override
  String get vocabLearnWords => 'Learn words';

  @override
  String get vocabLearnByTopic => 'Learn by topic';

  @override
  String get vocabAllTopics => 'All topics';

  @override
  String get vocabBrowseWords => 'Explore words';

  @override
  String get vocabQuickPractice => 'Quick practice';

  @override
  String get vocabProgress => 'Learning progress';

  @override
  String get vocabHistory => 'Game history';

  @override
  String get vocabTotal => 'Words started';

  @override
  String get vocabNew => 'New';

  @override
  String get vocabLearning => 'Learning';

  @override
  String get vocabReviewing => 'Reviewing';

  @override
  String get vocabMastered => 'Mastered';

  @override
  String get vocabUnknownStatus => 'Status unavailable';

  @override
  String get vocabDue => 'Due for review';

  @override
  String get vocabXp => 'XP';

  @override
  String get vocabStreak => 'Day streak';

  @override
  String get vocabSearch => 'Search vocabulary';

  @override
  String get vocabSearchTopics => 'Search topics';

  @override
  String get vocabClearSearch => 'Clear search';

  @override
  String get vocabAllLevels => 'All';

  @override
  String get vocabLevelFilter => 'Filter by level';

  @override
  String get vocabAllStatuses => 'All statuses';

  @override
  String get vocabDueOnly => 'Due only';

  @override
  String get vocabLoadMore => 'Load more';

  @override
  String get vocabRefresh => 'Refresh';

  @override
  String get vocabRetry => 'Try again';

  @override
  String get vocabLoadError => 'Unable to load this content. Please try again.';

  @override
  String get vocabSubmitError =>
      'Your answer has not been confirmed. Retry to continue.';

  @override
  String get vocabAudioError => 'Unable to play this audio. Please try again.';

  @override
  String get vocabAudioUnavailable => 'Audio unavailable';

  @override
  String get vocabImageUnavailable => 'Image unavailable';

  @override
  String get vocabEmptyTopics => 'No vocabulary topics are available yet.';

  @override
  String get vocabEmptyWords => 'No matching vocabulary found.';

  @override
  String get vocabEmptyProgress =>
      'You haven\'t started learning any words yet.';

  @override
  String get vocabEmptyHistory => 'No game results yet.';

  @override
  String get vocabEmptyReview => 'No words are due for review.';

  @override
  String get vocabEmptyGame =>
      'Not enough suitable vocabulary is available for this game.';

  @override
  String get vocabNotFound => 'This word is unavailable.';

  @override
  String get vocabExamples => 'In a sentence';

  @override
  String get vocabDetailTitle => 'Vocabulary detail';

  @override
  String get vocabCollocations => 'Common combinations';

  @override
  String get vocabNuance => 'Usage notes';

  @override
  String get vocabDialogue => 'In context';

  @override
  String get vocabShowMore => 'Show more';

  @override
  String get vocabShowLess => 'Show less';

  @override
  String get vocabPracticeWord => 'Practice this word';

  @override
  String get vocabFlashcards => 'Flashcards';

  @override
  String get vocabReviewFlashcards => 'Review with flashcards';

  @override
  String get vocabAudioUs => 'US pronunciation';

  @override
  String get vocabAudioUk => 'UK pronunciation';

  @override
  String get vocabPlay => 'Play audio';

  @override
  String get vocabReplay => 'Replay';

  @override
  String get vocabStopAudio => 'Stop audio';

  @override
  String get vocabReveal => 'Reveal meaning';

  @override
  String get vocabFlipHint => 'Tap to flip';

  @override
  String get vocabFlipBackHint => 'Tap to flip back';

  @override
  String get vocabFlipFrontSemantics =>
      'Vocabulary card. Tap to reveal the meaning';

  @override
  String get vocabFlipBackSemantics =>
      'Word meaning. Tap to return to the front';

  @override
  String get vocabNext => 'Next';

  @override
  String get vocabPrevious => 'Previous';

  @override
  String get vocabDone => 'Done';

  @override
  String get vocabClose => 'Close';

  @override
  String get vocabStart => 'Start';

  @override
  String get vocabAgain => 'Forgot';

  @override
  String get vocabHard => 'Hard';

  @override
  String get vocabFair => 'Fair';

  @override
  String get vocabGood => 'Good';

  @override
  String get vocabEasy => 'Easy';

  @override
  String get vocabReviewTitle => 'Vocabulary review';

  @override
  String get vocabSessionComplete => 'Session complete';

  @override
  String get vocabReviewBatchComplete => 'Review batch complete';

  @override
  String get vocabCheckMoreReviews => 'Check for more reviews';

  @override
  String get vocabPlayAgain => 'Play again';

  @override
  String get vocabBackToVocabulary => 'Back to vocabulary';

  @override
  String get vocabBackToGames => 'Back to games';

  @override
  String get vocabCorrect => 'Correct!';

  @override
  String get miniGameGreat => 'Great job!';

  @override
  String get miniGameNextTry => 'Try the next one!';

  @override
  String get miniGameKeepGoing => 'It\'s okay, let\'s keep going!';

  @override
  String get miniGameInfo => 'Word information';

  @override
  String get vocabIncorrect => 'Not quite';

  @override
  String get vocabCorrectAnswer => 'Correct answer';

  @override
  String get vocabCheckAnswer => 'Check answer';

  @override
  String get vocabReset => 'Reset letters';

  @override
  String get vocabGames => 'Quick games';

  @override
  String get vocabListenChoose => 'Listen & choose';

  @override
  String get vocabListenChooseDescription => 'Choose the word you hear.';

  @override
  String get vocabWordScramble => 'Word scramble';

  @override
  String get vocabWordScrambleDescription =>
      'Arrange the letters to form the word.';

  @override
  String get vocabFillContext => 'Fill the sentence';

  @override
  String get vocabFillContextDescription =>
      'Choose the word that fits the sentence.';

  @override
  String get vocabMatchingFlash => 'Match words';

  @override
  String get vocabMatchingFlashDescription =>
      'Match each word with its meaning.';

  @override
  String get vocabWordColumn => 'Words';

  @override
  String get vocabMeaningColumn => 'Meanings';

  @override
  String get vocabMatched => 'Matched';

  @override
  String get vocabSelected => 'Selected';

  @override
  String get vocabSubmitting => 'Saving answer';

  @override
  String get vocabSaved => 'Answer saved';

  @override
  String get vocabXpEarned => 'XP earned';

  @override
  String get vocabAccuracy => 'Correct answers';

  @override
  String get vocabDuration => 'Time practiced';

  @override
  String get vocabLevelUp => 'Level up!';

  @override
  String get vocabLevelUpMessage => 'Your learning level has increased.';

  @override
  String get vocabExitTitle => 'Leave this session?';

  @override
  String get vocabExitMessage =>
      'Your saved answers are kept. Remaining questions won\'t be submitted.';

  @override
  String get vocabStay => 'Keep practicing';

  @override
  String get vocabLeave => 'Leave session';

  @override
  String get vocabPendingExitMessage =>
      'An answer is awaiting confirmation. Retry before continuing, or leave and check your progress later.';

  @override
  String get vocabFilters => 'Filters';

  @override
  String get vocabNextReview => 'Next review';

  @override
  String get vocabNoDefinition => 'Meaning unavailable';

  @override
  String vocabSessionProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String vocabDueCount(int count) {
    return '$count words due for review';
  }

  @override
  String vocabWordCount(int count) {
    return '$count words';
  }

  @override
  String vocabAnswerCount(int count) {
    return '$count answers';
  }

  @override
  String vocabMasteryCount(int mastered, int total) {
    return '$mastered / $total mastered';
  }

  @override
  String vocabPlayWord(String word) {
    return 'Play pronunciation for $word';
  }

  @override
  String vocabEarnedXp(int count) {
    return '+$count XP';
  }

  @override
  String vocabStreakDays(int count) {
    return '$count day streak';
  }

  @override
  String vocabSeconds(int count) {
    return '$count seconds';
  }

  @override
  String vocabSelectLetter(String letter) {
    return 'Select letter $letter';
  }

  @override
  String vocabRemoveLetter(String letter) {
    return 'Return letter $letter';
  }
}
