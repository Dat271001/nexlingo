// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get classroomLiveHistory => 'History';

  @override
  String get classroomLiveHistoryEmpty => 'No past online lessons yet.';

  @override
  String get classroomNoUpcomingLiveSessions => 'No upcoming online lessons.';

  @override
  String get vocabProficient => 'Proficient';

  @override
  String get todayPlanReasonRefresh => 'Keep your skills sharp';

  @override
  String todayPlanRecall(int percent) {
    return 'Word recall is at $percent%';
  }

  @override
  String get reviewV2Title => 'Vocabulary review';

  @override
  String get reviewV2Known => 'I already know this word';

  @override
  String get reviewV2History => 'Learning history';

  @override
  String get reviewV2Empty => 'No words are due for review';

  @override
  String get reviewV2Unavailable => 'This exercise is not available yet';

  @override
  String get reviewV2Expired => 'This review session has expired';

  @override
  String get reviewV2Missing =>
      'This session is no longer available. Start a new review.';

  @override
  String get reviewV2Ended => 'The session has ended. Check its latest result.';

  @override
  String get reviewV2Position =>
      'Your session has changed. Checking your current exercise.';

  @override
  String get reviewV2HintError => 'A hint is not available for this exercise.';

  @override
  String get reviewV2AnswerError => 'Please check your answer and try again.';

  @override
  String get reviewV2AlreadyKnown =>
      'This word is already in your review schedule.';

  @override
  String get reviewV2Error => 'Couldn\'t update the review. Please try again.';

  @override
  String get reviewV2Hint => 'Hint';

  @override
  String get reviewV2HintEffect =>
      'Using a hint reduces the XP for this answer.';

  @override
  String reviewV2FirstLetter(String letter, String lengths) {
    return 'Starts with $letter · lengths: $lengths';
  }

  @override
  String get reviewV2Submit => 'Check answer';

  @override
  String get reviewV2Continue => 'Continue';

  @override
  String get reviewV2Finish => 'View results';

  @override
  String get reviewV2Answer => 'Your answer';

  @override
  String get reviewV2Correct => 'Correct';

  @override
  String get reviewV2Incorrect => 'Let\'s remember this one';

  @override
  String reviewV2Expected(String answer) {
    return 'Answer: $answer';
  }

  @override
  String reviewV2Progress(int position, int total) {
    return 'Exercise $position / $total';
  }

  @override
  String get reviewV2Summary => 'Review results';

  @override
  String get reviewV2Remembered => 'Remembered';

  @override
  String get reviewV2Forgotten => 'Needs review';

  @override
  String get reviewV2Unfinished => 'Unfinished';

  @override
  String get reviewV2UnfinishedNote =>
      'Unfinished words keep their previous review schedule.';

  @override
  String get reviewV2Xp => 'XP earned';

  @override
  String get reviewV2LevelUps => 'Words strengthened';

  @override
  String get reviewV2LevelDowns => 'Words to revisit';

  @override
  String reviewV2Recall(int percent) {
    return 'Recall: $percent%';
  }

  @override
  String reviewV2NextReview(String date) {
    return 'Next review: $date';
  }

  @override
  String get reviewV2HistoryEmpty => 'No review history yet';

  @override
  String get reviewV2Hinted => 'Hint used';

  @override
  String get reviewV2ListenWord => 'Listen and choose the word';

  @override
  String get reviewV2ListenMeaning => 'Listen and choose the meaning';

  @override
  String get reviewV2ImageWord => 'Choose the word for this image';

  @override
  String get reviewV2Ipa => 'Choose the pronunciation';

  @override
  String get reviewV2Match => 'Match each word to its meaning';

  @override
  String get reviewV2Scramble => 'Arrange the letters';

  @override
  String get reviewV2ClozePick => 'Choose the missing word';

  @override
  String get reviewV2Collocation => 'Complete the phrase';

  @override
  String get reviewV2Dialogue => 'Complete the dialogue';

  @override
  String get reviewV2Usage => 'Choose the correct usage';

  @override
  String get reviewV2Type => 'Type the English word';

  @override
  String get reviewV2Dictation => 'Listen and type';

  @override
  String get reviewV2ClozeType => 'Type the missing word';

  @override
  String get reviewV2Media => 'Media is unavailable. Retry or return later.';

  @override
  String get reviewV2Listen => 'Listen';

  @override
  String get reviewV2Done => 'Done';

  @override
  String get chatGroup => 'Group';

  @override
  String get chatCreateGroup => 'Create group';

  @override
  String get chatGroupName => 'Group name';

  @override
  String get chatGroupError => 'Check the group name and selected members.';

  @override
  String get chatAddMembers => 'Add members';

  @override
  String get chatMembers => 'Group members';

  @override
  String get chatAdmin => 'Group admin';

  @override
  String get chatLeave => 'Leave group';

  @override
  String get chatRemoveMember => 'Remove from group';

  @override
  String get chatRename => 'Rename group';

  @override
  String get chatAvatar => 'Change group photo';

  @override
  String get chatRemoveAvatar => 'Remove group photo';

  @override
  String get chatReply => 'Reply';

  @override
  String get chatSearch => 'Search messages';

  @override
  String get chatNoResults => 'No matching messages';

  @override
  String get chatMessageMissing => 'Message unavailable';

  @override
  String get chatFile => 'Document, image, MP3 or MP4';

  @override
  String get chatFileError => 'Could not open this file.';

  @override
  String get chatRemoveAttachment => 'Remove attachment';

  @override
  String get chatGroupMinimum => 'Choose at least two members';

  @override
  String get chatContext => 'Conversation context';

  @override
  String get chatTitle => 'Messages';

  @override
  String get aiSharingTitle => 'Data sharing with AI services';

  @override
  String get aiSharingPrompt => 'Allow NexLingo to share data with AI?';

  @override
  String get aiSharingDetails =>
      'Depending on the feature, NexLingo may send questions, selected document content, voice recordings, transcripts and learning results to OpenAI, Google Gemini or Microsoft Azure to answer questions, practise conversations and assess pronunciation.';

  @override
  String get aiSharingChoice =>
      'You can decline and still use other features. Your choice applies to this account on this device. You can change it in Settings.';

  @override
  String get aiSharingAllow => 'Allow';

  @override
  String get aiSharingDecline => 'Don’t allow';

  @override
  String get aiSharingOn => 'Allowed on this device';

  @override
  String get aiSharingOff => 'Not allowed on this device';

  @override
  String get aiSharingRequired =>
      'To use this feature, enable data sharing with AI in Settings.';

  @override
  String get aiSharingSaveError =>
      'Couldn’t save your choice. Please try again.';

  @override
  String get chatClearConversation => 'Delete conversation';

  @override
  String chatClearPrompt(String name) {
    return 'Delete your chat history with $name? Others can still see past messages. The conversation will reappear when there’s a new message.';
  }

  @override
  String get chatClearFailed =>
      'Couldn’t delete the conversation. Please try again.';

  @override
  String get chatMessageTeacher => 'Message your teacher';

  @override
  String get chatTeacherAction => 'Message teacher';

  @override
  String get chatContacts => 'Teachers';

  @override
  String get chatSubtitle => 'Learning with NexLingo';

  @override
  String get chatEmpty => 'No conversations yet';

  @override
  String get chatEmptyBody =>
      'Choose a teacher from your courses to start a conversation.';

  @override
  String get chatNoContacts => 'No teachers available for messaging.';

  @override
  String get chatComposer => 'Message';

  @override
  String get chatSend => 'Send message';

  @override
  String get chatAttach => 'Attach';

  @override
  String get chatRemoveImage => 'Remove image';

  @override
  String get chatImage => 'Image';

  @override
  String get chatPreview => 'Image preview';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatSent => 'Sent';

  @override
  String get chatEdit => 'Edit message';

  @override
  String get chatEdited => 'Edited';

  @override
  String get chatEditInvalid => 'Enter between 1 and 2,000 characters.';

  @override
  String get chatDelete => 'Delete message';

  @override
  String get chatDeletePrompt =>
      'This will remove the message and any attachments for everyone. You can’t undo this.';

  @override
  String get chatDeleted => 'Message removed';

  @override
  String get chatReport => 'Report message';

  @override
  String get chatReportPrompt =>
      'NexLingo will open an email draft with the conversation and message IDs. Describe the issue and tap Send in your email app.';

  @override
  String get chatReportOpen => 'Compose email';

  @override
  String get chatReportUnavailable =>
      'Couldn’t open your email app. You can send your report to the address below.';

  @override
  String get chatRead => 'Read';

  @override
  String get chatFailed => 'Not sent';

  @override
  String get chatUncertain => 'Delivery not confirmed';

  @override
  String get chatNewMessages => 'New messages';

  @override
  String get chatReadOnly =>
      'This conversation is read-only. You can still view previous messages.';

  @override
  String get chatPlanRequired =>
      'Messaging requires an eligible Pro Max plan and course.';

  @override
  String get chatNotAllowed =>
      'Messaging with this person is not currently available.';

  @override
  String get chatUnavailable => 'This conversation is unavailable.';

  @override
  String get chatInvalid =>
      'Enter up to 2,000 characters or attach an image, document, MP3 or MP4 up to 25 MB.';

  @override
  String get chatRateLimit =>
      'You are sending too quickly. Please wait before trying again.';

  @override
  String get chatConnectionError =>
      'Could not update messages. Please try again.';

  @override
  String get chatConnecting => 'Reconnecting…';

  @override
  String get chatNoMessages => 'Start your conversation';

  @override
  String get chatLoadEarlier => 'Load earlier messages';

  @override
  String get chatLoadMore => 'Load more';

  @override
  String get leagueTitle => 'Weekly league';

  @override
  String get leaguePromotion => 'Promotion zone';

  @override
  String get leagueDemotion => 'Demotion zone';

  @override
  String get leagueSafe => 'Safe zone';

  @override
  String get leagueUnavailable => 'The league is currently unavailable.';

  @override
  String get leagueJoinHint => 'Learn and earn XP to join this week\'s league.';

  @override
  String leagueCohort(int count) {
    return '$count learners in the group';
  }

  @override
  String leaguePromoteSlots(int count) {
    return '$count promotion places';
  }

  @override
  String leagueDemoteSlots(int count) {
    return '$count demotion places';
  }

  @override
  String leagueMinimumXp(int count) {
    return 'At least $count XP for promotion';
  }

  @override
  String get leaderboardNotifications => 'Ranking notifications';

  @override
  String get leaderboardEnable => 'Enable';

  @override
  String get leaderboardDisable => 'Disable';

  @override
  String get leaderboardUnranked => 'Not ranked this period';

  @override
  String get leaderboardPromoted => 'You were promoted!';

  @override
  String get leaderboardDemoted => 'Demoted';

  @override
  String get leaderboardStayed => 'Stayed in tier';

  @override
  String leaderboardGap(String amount) {
    return '$amount to pass the next rank';
  }

  @override
  String get leaderboardResetSoon => 'Less than an hour left';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardLeagueTab => 'League';

  @override
  String get leaderboardGlobalTab => 'Global';

  @override
  String get leaderboardMetricLabel => 'Rank by';

  @override
  String get leaderboardMetricXp => 'XP';

  @override
  String get leaderboardMetricStudyTime => 'Study time';

  @override
  String get leaderboardPeriodLabel => 'Period';

  @override
  String get leaderboardPeriodDaily => 'Today';

  @override
  String get leaderboardPeriodWeekly => 'This week';

  @override
  String get leaderboardPeriodMonthly => 'This month';

  @override
  String get leaderboardPeriodAllTime => 'All time';

  @override
  String get leaderboardYourRank => 'Your rank';

  @override
  String leaderboardParticipants(int count) {
    return '$count participants';
  }

  @override
  String get leaderboardTopTitle => 'Top rankings';

  @override
  String get leaderboardAroundTitle => 'Around you';

  @override
  String get leaderboardPreviousWeek => 'Previous week';

  @override
  String get leagueResultTitle => 'League results';

  @override
  String get leagueNoResultYet => 'No weekly league result yet.';

  @override
  String get leaderboardVisibilityLabel => 'Show my ranking publicly';

  @override
  String get leaderboardHiddenTitle => 'You are hidden from leaderboards';

  @override
  String get leaderboardHiddenBody =>
      'Turn on visibility in settings to participate and view your rank.';

  @override
  String get leaderboardNotParticipatingTitle =>
      'You have not joined the league';

  @override
  String get leaderboardNoResults => 'No ranking data yet';

  @override
  String get leaderboardNoResultsBody =>
      'Keep learning to appear on the leaderboard.';

  @override
  String get leaderboardLoadError => 'Could not load the leaderboard.';

  @override
  String get leaderboardRetryBody => 'Check your connection and try again.';

  @override
  String get leaderboardAnonymous => 'NexLingo learner';

  @override
  String get leaderboardUnknownTier => 'League';

  @override
  String get leaderboardUnknownZone => 'Zone';

  @override
  String get leaderboardNoReset => 'No reset time available';

  @override
  String get leaderboardResetting => 'Updating results';

  @override
  String get leaderboardPeriodActive => 'Results for the selected period';

  @override
  String leaderboardResetsIn(int days, int hours) {
    return '${days}d ${hours}h remaining';
  }

  @override
  String get leaderboardTierBronze => 'Bronze';

  @override
  String get leaderboardTierSilver => 'Silver';

  @override
  String get leaderboardTierGold => 'Gold';

  @override
  String get leaderboardTierSapphire => 'Sapphire';

  @override
  String get leaderboardTierDiamond => 'Diamond';

  @override
  String get roadmapHistoryTitle => 'Roadmap history';

  @override
  String get roadmapHistoryDetailTitle => 'Roadmap details';

  @override
  String get roadmapHistoryCurrent => 'Current';

  @override
  String roadmapHistoryCreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String get roadmapHistoryContents => 'Roadmap content';

  @override
  String roadmapHistoryLevel(String level) {
    return 'Level $level';
  }

  @override
  String get roadmapStageModulesTitle => 'Modules in this stage';

  @override
  String roadmapVersionLabel(int version) {
    return 'Roadmap version $version';
  }

  @override
  String get roadmapHistoryEmpty => 'No roadmap history yet.';

  @override
  String get profilePhotoPermissionDenied =>
      'Photo access was not granted. Tap the picture button to try again.';

  @override
  String get profilePhotoPermissionBlocked =>
      'Photo access is unavailable. Allow photo access for NexLingo in your device Settings, then try again.';

  @override
  String get profileAvatar => 'Profile picture';

  @override
  String get profileChangeAvatar => 'Change picture';

  @override
  String get profileImageHint => 'Choose an image up to 5 MB. Save to apply.';

  @override
  String get profileImageTooLarge => 'Choose an image no larger than 5 MB.';

  @override
  String get profileImageInvalid =>
      'This file is not a supported image. Please choose another picture.';

  @override
  String get profileImageSelectionFailed =>
      'Could not open the picture. Please try again.';

  @override
  String get profileImagePickerUnavailable =>
      'The photo picker is not available in this installation. Update the app and try again.';

  @override
  String get profileEdit => 'Edit information';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profilePhone => 'Phone number (optional)';

  @override
  String get profilePhoneShort => 'Phone number';

  @override
  String get profileAccountInformation => 'Account information';

  @override
  String get profileNameRequired => 'Enter your full name.';

  @override
  String get profileLoadFailed =>
      'Could not load your information. Please try again.';

  @override
  String get profileSaveFailed =>
      'Could not save your information. Your changes are still here.';

  @override
  String get profileSaved => 'Personal information updated.';

  @override
  String get profileDiscardTitle => 'Discard changes?';

  @override
  String get profileDiscardMessage => 'Your changes have not been saved.';

  @override
  String get profileDiscard => 'Discard';

  @override
  String get profileKeepEditing => 'Keep editing';

  @override
  String get ipaScoreNotRated => 'Not classified';

  @override
  String get ipaScoreExcellent => 'Excellent';

  @override
  String get ipaScoreGood => 'Good';

  @override
  String get ipaScoreFair => 'Fair';

  @override
  String get ipaScorePoor => 'Needs improvement';

  @override
  String ipaScoreOther(String value) {
    return 'Other assessment: $value';
  }

  @override
  String get ipaErrorNone => 'No pronunciation error';

  @override
  String get ipaErrorMispronunciation => 'Mispronunciation';

  @override
  String get ipaErrorOmission => 'Missing sound';

  @override
  String get ipaErrorInsertion => 'Extra sound';

  @override
  String get ipaErrorSubstitution => 'Substituted sound';

  @override
  String ipaErrorOther(String value) {
    return 'Other feedback: $value';
  }

  @override
  String get goalOtherText => 'Tell us more about your goal (optional)';

  @override
  String get ipaPracticeSyllableScores => 'Syllables';

  @override
  String get ipaExpectedSound => 'Expected sound';

  @override
  String get ipaRecognizedSound => 'Recognized sound';

  @override
  String get ipaRateLimited =>
      'Pronunciation assessment is busy. Please try again later.';

  @override
  String ipaRetryAfter(int seconds) {
    return 'Try again in $seconds seconds.';
  }

  @override
  String get finalAssessmentAdjust => 'Adjust next roadmap';

  @override
  String get finalAssessmentDefaults =>
      'Optional: leave fields empty to use the recommended roadmap.';

  @override
  String get finalAssessmentTarget => 'Target CEFR (optional)';

  @override
  String get finalAssessmentMinutesRange => 'Enter 5–120 minutes per day.';

  @override
  String get finalAssessmentSkipped =>
      'This assessment was skipped. No new test comparison is available.';

  @override
  String get finalAssessmentPlacementSkipped =>
      'The placement test was skipped. There is no starting CEFR to compare.';

  @override
  String get finalAssessmentNotTested => 'Not assessed in this test';

  @override
  String get finalAssessmentLowEvidence =>
      'Limited evidence — this result needs more practice data.';

  @override
  String get authOtpIncorrect =>
      'That code is incorrect. Check your email and try again.';

  @override
  String get authOtpAttemptsExceeded =>
      'Too many incorrect attempts. Request a new code when available.';

  @override
  String get authRegistrationExpired =>
      'Your registration has expired. Submit the registration form again.';

  @override
  String get authEmailExists =>
      'This email is already registered. Log in or reset your password.';

  @override
  String get authPhoneExists =>
      'This phone number is already registered. Use another number.';

  @override
  String get finalAssessmentTitle => 'End-of-roadmap assessment';

  @override
  String get finalAssessmentJourney => 'Roadmap report';

  @override
  String get finalAssessmentMilestone => 'You completed your roadmap!';

  @override
  String get finalAssessmentIntro =>
      'Look back on what you have learned and discover your next step.';

  @override
  String get finalAssessmentResumeHint =>
      'You can leave and continue later. Submitted answers are saved to your assessment session.';

  @override
  String get finalAssessmentStart => 'Start assessment';

  @override
  String get finalAssessmentContinue => 'Continue assessment';

  @override
  String get finalAssessmentLater => 'Later';

  @override
  String get finalAssessmentResults => 'View progress results';

  @override
  String get finalAssessmentPending => 'Preparing your roadmap report';

  @override
  String get finalAssessmentPendingBody =>
      'Your report will appear here when it’s ready.';

  @override
  String get finalAssessmentWaitLonger =>
      'Your report is still being prepared. Refresh the status or come back later.';

  @override
  String get finalAssessmentGenerate => 'Create a new roadmap';

  @override
  String get finalReportWeeks => 'Weeks';

  @override
  String get finalReportDays => 'Study days';

  @override
  String get finalReportMinutes => 'Study minutes';

  @override
  String get finalReportActivities => 'Activities';

  @override
  String get finalReportDetails => 'Skill details';

  @override
  String get finalReportTarget => 'Target';

  @override
  String get finalReportPractice => 'Practice score';

  @override
  String get finalAssessmentGenerating => 'Preparing your next roadmap';

  @override
  String get finalAssessmentOpenRoadmap => 'Explore new roadmap';

  @override
  String get finalAssessmentNotEligible =>
      'An assessment is not available yet. Continue learning on your roadmap.';

  @override
  String get finalAssessmentError =>
      'Could not confirm the assessment status. Please refresh and try again.';

  @override
  String get finalAssessmentCompletionUncertain =>
      'Your submission may still be processing. Refresh to check your report without submitting it again.';

  @override
  String get finalAssessmentRefresh => 'Refresh status';

  @override
  String get finalAssessmentBefore => 'Before';

  @override
  String get finalAssessmentAfter => 'Now';

  @override
  String get finalAssessmentSkills => 'Skills';

  @override
  String get finalAssessmentOverview => 'Overview';

  @override
  String get finalAssessmentStrengths => 'Strengths';

  @override
  String get finalAssessmentWeaknesses => 'Areas to improve';

  @override
  String get finalAssessmentFeedback => 'Feedback';

  @override
  String get finalAssessmentFocus => 'Recommended focus';

  @override
  String get finalAssessmentComplete => 'Finish assessment';

  @override
  String get gameSoundMute => 'Mute game sounds';

  @override
  String gameCorrectStreak(int count) {
    return '$count correct in a row!';
  }

  @override
  String get gameSoundUnmute => 'Turn on game sounds';

  @override
  String get gameSoundSaveError =>
      'Could not save the sound setting. Please try again.';

  @override
  String get classroomTitle => 'My courses';

  @override
  String get coursesTitle => 'Courses';

  @override
  String get coursesLearning => 'Learning';

  @override
  String get coursesPendingShort => 'Pending';

  @override
  String get coursesExploreShort => 'Explore';

  @override
  String get coursesRequests => 'Enrollment requests';

  @override
  String get coursesContinue => 'Continue learning';

  @override
  String get coursesEnded => 'Ended';

  @override
  String get coursesIntro => 'Manage your courses and keep learning';

  @override
  String get coursesSubtitle =>
      'Join, follow and discover courses that suit you.';

  @override
  String coursesRequestedOn(String date) {
    return 'Sent: $date';
  }

  @override
  String get chatProMaxEntry => 'Explore Pro Max messaging';

  @override
  String get classroomDetailTitle => 'Course details';

  @override
  String get classroomSubtitle => 'Courses, assignments and learning materials';

  @override
  String get classroomEmpty => 'No courses yet';

  @override
  String get classroomEmptyBody =>
      'Your courses will appear here when a teacher approves your request or adds you.';

  @override
  String get classroomSyllabus => 'Course roadmap';

  @override
  String get classroomMaterials => 'Materials';

  @override
  String get classroomNoSyllabus => 'No lessons published yet';

  @override
  String get classroomNoMaterials => 'No materials published yet';

  @override
  String get classroomOpen => 'Open material';

  @override
  String get classroomTeacher => 'Teacher';

  @override
  String get classroomWeek => 'Week';

  @override
  String classroomActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get classroomLearningContent => 'Learning content';

  @override
  String get classroomOpenActivity => 'Open lesson';

  @override
  String get classroomLoadError =>
      'Unable to load your course. Please try again.';

  @override
  String get classroomAccessLost =>
      'You no longer have access to this course. Please contact your teacher.';

  @override
  String get classroomInactive => 'This course is no longer active.';

  @override
  String get classroomPlanRequired =>
      'Your plan does not meet this course\'s requirements.';

  @override
  String get classroomMaterialMissing =>
      'This material is no longer available.';

  @override
  String get classroomMaterialUnavailable =>
      'The material could not be downloaded. Please try again later.';

  @override
  String get classroomViewerUnavailable =>
      'This file type is not supported or no compatible viewer is installed.';

  @override
  String get classroomSeeAll => 'View all';

  @override
  String get classroomSelectedMaterial => 'Selected material';

  @override
  String get classroomDates => 'Course dates';

  @override
  String get classroomRelatedTopics => 'Vocabulary topics';

  @override
  String get classroomAttachment => 'Attached material';

  @override
  String get classroomMembership => 'Enrolled courses';

  @override
  String get classroomOtherFile => 'File';

  @override
  String get classroomNotAvailable => 'Course unavailable';

  @override
  String get homeCoursePromoTitle => 'Explore courses';

  @override
  String get homeCoursePromoSubtitle =>
      'Learn with teachers, practice along a structured roadmap, and build skills every day.';

  @override
  String get homeCoursePromoCta => 'Explore now';

  @override
  String get classroomExploreTab => 'Explore courses';

  @override
  String get classroomMyCoursesTab => 'My courses';

  @override
  String get classroomRequestsTab => 'My requests';

  @override
  String get classroomExploreEmpty => 'No available courses';

  @override
  String get classroomExploreEmptyBody => 'New courses will appear here.';

  @override
  String get classroomAssignmentComingSoon => 'Coming soon';

  @override
  String get classroomLiveCancelled => 'Cancelled';

  @override
  String get classroomLiveNotStarted =>
      'You can join from 15 minutes before the session starts.';

  @override
  String get dailyGoalOptionsChanged =>
      'Goal options have changed. Please select your daily XP goal again.';

  @override
  String get classroomUpgradeCta => 'Upgrade plan';

  @override
  String get classroomRequestsEmpty => 'No enrollment requests';

  @override
  String get classroomRequestsEmptyBody =>
      'Your course enrollment requests will appear here.';

  @override
  String get classroomRequestEnroll => 'Request enrollment';

  @override
  String get classroomRequestWaitlist => 'Join waitlist';

  @override
  String get classroomRequestCancel => 'Cancel request';

  @override
  String get classroomRequestPending => 'Pending approval';

  @override
  String get classroomRequestWaitlisted => 'Waitlisted';

  @override
  String get classroomRequestApproved => 'Approved';

  @override
  String get classroomRequestRejected => 'Rejected';

  @override
  String get classroomRequestCancelled => 'Cancelled';

  @override
  String get classroomRequestMessageHint =>
      'Message to teacher (optional, max 500 chars)';

  @override
  String get classroomRequestSend => 'Submit request';

  @override
  String get classroomRequestSuccess => 'Enrollment request submitted.';

  @override
  String get classroomRequestCancelSuccess => 'Enrollment request cancelled.';

  @override
  String classroomSeatsLeft(int count) {
    return '$count seats left';
  }

  @override
  String get classroomFull => 'Course full';

  @override
  String get classroomRoadmapTab => 'Course roadmap';

  @override
  String get classroomAssignmentsTab => 'Course assignments';

  @override
  String get classroomLeaderboardTab => 'Leaderboard';

  @override
  String get classroomReviewsTab => 'Teacher reviews';

  @override
  String get classroomAlumniBanner =>
      'This course has ended. You are viewing in Alumni mode.';

  @override
  String get classroomJoinLive => 'Join live session';

  @override
  String get classroomLiveSessions => 'Online lessons';

  @override
  String get classroomNoLiveSessions => 'No online lessons yet.';

  @override
  String get classroomLiveSessionsRefresh => 'Refresh online lessons';

  @override
  String get classroomLiveUpcoming => 'Upcoming';

  @override
  String get classroomLiveOngoing => 'Live now';

  @override
  String get classroomLiveEnded => 'Ended';

  @override
  String get classroomAttendanceAttended => 'Attended';

  @override
  String get classroomAttendanceLate => 'Joined late';

  @override
  String classroomStudyMinutes(int minutes) {
    return '$minutes study mins';
  }

  @override
  String get classroomLeaderboardWeek => 'This week';

  @override
  String get classroomLeaderboardCourse => 'Full course';

  @override
  String get classroomLeaderboardEmpty => 'No leaderboard data yet';

  @override
  String get classroomReviewsEmpty => 'No teacher reviews yet';

  @override
  String get classroomExtensionRequest => 'Request extension';

  @override
  String get classroomExtensionPending => 'Extension pending';

  @override
  String get classroomExtensionApproved => 'Extension approved';

  @override
  String get classroomExtensionRejected => 'Extension rejected';

  @override
  String get classroomExtensionReasonHint => 'Reason for extension';

  @override
  String get classroomExtensionSuccess => 'Extension request sent.';

  @override
  String get classroomErrorPlanRequired =>
      'A PREMIUM/MAX plan or matching CEFR level is required for this course.';

  @override
  String get classroomErrorNotEnrolling =>
      'Enrollment for this course is currently closed.';

  @override
  String get classroomErrorAlreadyEnrolled =>
      'You are already enrolled in this course.';

  @override
  String get classroomErrorDuplicateRequest =>
      'You have already submitted an enrollment request for this course.';

  @override
  String get classroomErrorRequestNotFound => 'Enrollment request not found.';

  @override
  String get classroomErrorRequestProcessed =>
      'This request has already been processed.';

  @override
  String get classroomErrorCourseEnded =>
      'This course has ended and no longer accepts this action.';

  @override
  String get classroomErrorLiveUnavailable =>
      'This live session is not ready or has no meeting link.';

  @override
  String get authCheckEmailTitle => 'Check your email';

  @override
  String get authCheckSpamHint =>
      'Email may take a few minutes to arrive. Please check your spam folder too.';

  @override
  String get authReturnToLogin => 'Back to login';

  @override
  String get authEmailRateLimited =>
      'Too many requests. Please wait before trying again.';

  @override
  String get authEmailWait => 'Please wait to try again';

  @override
  String get registerNameLength => 'Use 2 to 100 characters for your name.';

  @override
  String get forgotPasswordTitle => 'Forgot password?';

  @override
  String get forgotPasswordDescription =>
      'Enter your account email to receive a six-digit verification code.';

  @override
  String get forgotPasswordSendLink => 'Send verification code';

  @override
  String get authOtpTitle => 'Verify your email';

  @override
  String get authRegisterOtpDescription =>
      'Enter the six-digit code sent to your email to finish creating your account.';

  @override
  String get authResetOtpDescription =>
      'If this email is linked to an account, a six-digit code has been sent. Check your inbox and spam folder.';

  @override
  String get authOtpLabel => '6-digit code';

  @override
  String get authOtpVerify => 'Verify';

  @override
  String get authOtpInvalid => 'Enter all six digits.';

  @override
  String get authOtpExpired => 'This code has expired. Request a new one.';

  @override
  String authOtpExpires(String time) {
    return 'Code expires in $time';
  }

  @override
  String get authOtpResend => 'Resend';

  @override
  String get registrationSuccessTitle => 'Registration successful';

  @override
  String get registrationSuccessDescription =>
      'Your account is ready. Log in to start your learning journey.';

  @override
  String authOtpResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get authOtpSending => 'Sending code...';

  @override
  String get authOtpEditEmail => 'Change email';

  @override
  String get authOtpFailed =>
      'The code could not be verified. Check the latest code; it may be incorrect, expired or already used.';

  @override
  String get authOtpResendFailed =>
      'The new code could not be sent. Please try again.';

  @override
  String get authOtpNewCode => 'Request a new code';

  @override
  String get authResetTitle => 'Set a new password';

  @override
  String get authPasswordRules =>
      'Use 8-72 characters with uppercase and lowercase letters, a number and a special character (@#\$%^&+=!). No spaces.';

  @override
  String get authResetSubmit => 'Save new password';

  @override
  String get authResetExpired =>
      'Your verification has expired. Request a new code to continue.';

  @override
  String get authResetFailed =>
      'Your password has not been changed. Try again or request a new code if your verification is no longer valid.';

  @override
  String get authResetSuccess =>
      'Password changed. Sign in with your new password.';

  @override
  String get forgotPasswordEmailDescription =>
      'If this email belongs to an eligible account, enter the six-digit code to verify it, then set your new password.';

  @override
  String get forgotPasswordFailed =>
      'Unable to send a verification code. Check your connection and try again.';

  @override
  String get rlgLevelFilter => 'Level';

  @override
  String get rlgGrammarFilter => 'Topic';

  @override
  String get practiceReadingDescription => 'Read and understand';

  @override
  String get practiceListeningDescription => 'Listen for key ideas';

  @override
  String get practiceGrammarDescription => 'Build clear, correct sentences';

  @override
  String get rlgQuestions => 'Questions';

  @override
  String get rlgQuestionAnswered => 'Answered';

  @override
  String get rlgQuestionNotAnswered => 'Not answered';

  @override
  String get speakingRetryExhausted =>
      'This session cannot be retried. Return to practice to start a new session.';

  @override
  String get rlgFirstAttempt =>
      'The first submission counts toward this assignment.';

  @override
  String get assignmentNewSession =>
      'This session began before the assignment. Start a new session for this assignment.';

  @override
  String get rlgReading => 'Reading';

  @override
  String get rlgListening => 'Listening';

  @override
  String get rlgGrammar => 'Grammar';

  @override
  String get rlgPracticeSubtitle => 'Read, listen and use English';

  @override
  String get rlgAllLevels => 'All levels';

  @override
  String get rlgAllGrammar => 'All grammar points';

  @override
  String get rlgCatalogEmpty => 'No matching exercises yet';

  @override
  String get rlgHistory => 'Practice history';

  @override
  String get rlgHistoryEmpty => 'No submitted attempts yet';

  @override
  String get rlgMore => 'Load more';

  @override
  String get rlgSubmit => 'Submit';

  @override
  String get rlgSubmitTitle => 'Submit this exercise?';

  @override
  String get rlgSubmitBody =>
      'You can review your answers before submitting. Results and explanations appear after grading.';

  @override
  String get rlgCancel => 'Review answers';

  @override
  String rlgQuestion(int number) {
    return 'Question $number';
  }

  @override
  String rlgAnswered(int done, int total) {
    return '$done/$total answered';
  }

  @override
  String get rlgUnanswered => 'Unanswered questions';

  @override
  String get rlgAnswerHint => 'Enter your answer';

  @override
  String get rlgCorrectionHint => 'Enter the replacement word or phrase';

  @override
  String get rlgOrdering => 'Build the sentence';

  @override
  String get rlgMatching => 'Match the pairs';

  @override
  String get rlgTrue => 'True';

  @override
  String get rlgFalse => 'False';

  @override
  String get rlgNotGiven => 'Not given';

  @override
  String get rlgRule => 'Rule summary';

  @override
  String get rlgPassage => 'Reading passage';

  @override
  String rlgListeningCount(int count, int recommended) {
    return 'Played $count times · Recommended: $recommended';
  }

  @override
  String get rlgListenLimit =>
      'This exercise has reached the API limit of 100 listens.';

  @override
  String get rlgAudioError =>
      'Audio could not play. Try again when your connection is stable.';

  @override
  String get rlgPlay => 'Play';

  @override
  String get rlgPause => 'Pause';

  @override
  String get rlgReplayAudio => 'Replay from the beginning';

  @override
  String get rlgResults => 'Exercise results';

  @override
  String get rlgAnswerReview => 'Answer review';

  @override
  String get rlgCorrectStatus => 'Correct';

  @override
  String get rlgReviewNeeded => 'Review needed';

  @override
  String rlgCorrectCount(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String rlgDuration(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get rlgSelected => 'Your answer';

  @override
  String get rlgExpected => 'Expected answer';

  @override
  String get rlgExplanation => 'Explanation';

  @override
  String get rlgTranscript => 'Transcript';

  @override
  String get rlgReplay => 'Try again';

  @override
  String get rlgDone => 'Done';

  @override
  String get rlgPending =>
      'No result received yet. Your answers are frozen so they can be safely sent again.';

  @override
  String get rlgRetrySubmit => 'Retry submission';

  @override
  String get rlgLinkPending =>
      'Your exercise is graded. The teacher assignment is awaiting submission confirmation.';

  @override
  String get rlgLinkRetry => 'Submit assignment';

  @override
  String get rlgLinked => 'Assignment submitted';

  @override
  String get rlgStorageError =>
      'Your draft could not be saved on this device. Please retry before leaving.';

  @override
  String get rlgUnavailable =>
      'This exercise is no longer available. Choose another exercise.';

  @override
  String get rlgChanged =>
      'This exercise was updated. Please start a new attempt.';

  @override
  String get rlgExpired =>
      'This attempt is no longer available. Please start again.';

  @override
  String get rlgInvalid =>
      'The answers or attempt are not valid. Please review the exercise.';

  @override
  String get rlgError => 'Unable to load this exercise. Please retry.';

  @override
  String get rlgCatalog => 'Exercise catalog';

  @override
  String get rlgBusyExit =>
      'Submission is in progress. Please wait for confirmation before leaving.';

  @override
  String rlgBest(int score) {
    return 'Best: $score/100';
  }

  @override
  String rlgMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get rlgDraftConflict =>
      'Another assignment is pending for this attempt. Please finish that submission first.';

  @override
  String get progressSubtitle => 'See how far you have come.';

  @override
  String progressStudiedDays(int count) {
    return 'Studied on $count days in the last 7 days';
  }

  @override
  String get progressStudied => 'Studied';

  @override
  String get progressNotStudied => 'No study recorded';

  @override
  String get progressCurrentValue => 'Current';

  @override
  String get progressTargetValue => 'Target';

  @override
  String get progressCompletion => 'Completed';

  @override
  String get progressActivityHint => 'Study time and your learning rhythm';

  @override
  String get progressSkillsHint => 'Scores, changes and practice evidence';

  @override
  String get progressMilestonesHint => 'Upcoming goals and achievements';

  @override
  String get progressAbility => 'Your learning profile';

  @override
  String get progressMastery => 'Mastery score';

  @override
  String get progressActivity => 'Learning activity';

  @override
  String get progressMinutes => 'Minutes';

  @override
  String get homeTodayMinutes => 'Minutes today';

  @override
  String homeReviewDueTitle(int count) {
    return 'Review $count words today';
  }

  @override
  String get homeReviewDueSubtitle =>
      'A short review to keep what you\'ve learned.';

  @override
  String get homeNoDueWords => 'No words due for review';

  @override
  String get homeDiscover => 'Discover';

  @override
  String get homeNoDueWordsBody => 'Discover a few new words to keep learning.';

  @override
  String get homeReviewNow => 'Review now';

  @override
  String get homeExplorePractice => 'Explore practice';

  @override
  String get progressDailyMinutesTitle => 'Daily study time';

  @override
  String get progressDailyMasteryTitle => 'Daily mastery';

  @override
  String progressPeak(String value) {
    return 'Highest: $value';
  }

  @override
  String get progressDayDetailsTitle => 'Day details';

  @override
  String get progressKeepRhythmTitle => 'Keep your learning rhythm';

  @override
  String get progressKeepRhythmBody =>
      'Continue with activities tailored to you in today\'s plan.';

  @override
  String get progressStudyToday => 'Study today';

  @override
  String get progressPoints => 'Mastery';

  @override
  String progressRange(int count) {
    return '$count days';
  }

  @override
  String progressDayMinutes(int count) {
    return '$count min';
  }

  @override
  String progressDayActivities(int count) {
    return '$count activities';
  }

  @override
  String get progressNoData => 'No assessment yet';

  @override
  String get progressNoHistory => 'Your learning history will appear here.';

  @override
  String get progressPlacementSource => 'Placement assessment';

  @override
  String get progressPracticeSource => 'Practice assessment';

  @override
  String get progressLowEvidence => 'Limited practice data';

  @override
  String get progressUp => 'Improving';

  @override
  String get progressDown => 'Decreasing';

  @override
  String get progressStable => 'Stable';

  @override
  String get progressChanges => 'Changes & Focus';

  @override
  String progressCompared(String date) {
    return 'Compared with $date';
  }

  @override
  String progressDelta(String value) {
    return '$value points';
  }

  @override
  String get progressNoChanges => 'No notable changes in this period.';

  @override
  String get progressFocus => 'Recommended focus';

  @override
  String get progressFocusEmpty => 'No focus skills recommended yet.';

  @override
  String get progressMilestones => 'Milestones';

  @override
  String get progressNextMilestone => 'Next milestone';

  @override
  String get progressAchieved => 'Achieved';

  @override
  String get progressNoMilestones =>
      'Your milestones will appear as you learn.';

  @override
  String progressStreakMilestone(String value) {
    return '$value-day streak';
  }

  @override
  String progressActivityMilestone(String value) {
    return '$value learning activities';
  }

  @override
  String progressSkillMilestone(String skill, String value) {
    return '$skill: $value points';
  }

  @override
  String get progressModuleMilestone => 'Lesson completed';

  @override
  String get progressWeekMilestone => 'Roadmap stage completed';

  @override
  String get progressRoadmapMilestone => 'Roadmap completed';

  @override
  String get progressMoreMilestones => 'All achievements';

  @override
  String get progressMilestoneJourney => 'Your milestone journey';

  @override
  String get progressUpcomingGoals => 'Next goals';

  @override
  String get progressLearnNow => 'Learn now';

  @override
  String progressMilestoneCount(int count) {
    return '$count milestones';
  }

  @override
  String progressMilestoneRemaining(String amount, String milestone) {
    return '$amount to go · $milestone';
  }

  @override
  String progressMilestonePoints(String value) {
    return '$value points';
  }

  @override
  String progressMilestoneDays(String value) {
    return '$value days';
  }

  @override
  String progressMilestoneActivities(String value) {
    return '$value activities';
  }

  @override
  String progressMilestoneWeeks(String value) {
    return '$value stages';
  }

  @override
  String get progressMilestoneStreakHint => 'Keep learning on consecutive days';

  @override
  String get progressMilestoneActivityHint =>
      'Build progress through learning activities';

  @override
  String get progressMilestoneRoadmapHint =>
      'Complete the learning content in your roadmap';

  @override
  String get progressMilestoneSkillHint =>
      'Strengthen your skills through practice';

  @override
  String get progressKeepStreak => 'Learn today to keep your streak.';

  @override
  String get progressPlacementRequired =>
      'Take your placement test to see your learning profile.';

  @override
  String get progressSkillDetail => 'Skill details';

  @override
  String get progressRecentScore => 'Latest score';

  @override
  String get progressEvidenceLabel => 'Practice evidence';

  @override
  String get progressLastPracticeLabel => 'Last practice';

  @override
  String progressEvidence(int count) {
    return 'Practice evidence: $count';
  }

  @override
  String progressLastPractice(String date) {
    return 'Last practised: $date';
  }

  @override
  String get progressOpenReport => 'View details';

  @override
  String progressChartDay(String date, String value) {
    return '$date, $value';
  }

  @override
  String get roundWords => 'Word practice';

  @override
  String get roundNextWord => 'Play next word';

  @override
  String get roundNotStarted => 'Not started';

  @override
  String get roundInProgress => 'In progress';

  @override
  String get roundReplayNeeded => 'Play again';

  @override
  String get roundCompleted => 'Completed';

  @override
  String get roundExperience => 'Experience';

  @override
  String get roundGameBreakdown => 'Game breakdown';

  @override
  String get roundReplayReason =>
      'Play this word again to count towards this assignment.';

  @override
  String get roundAssignments => 'Assignments';

  @override
  String get roundVocabularyModule => 'Vocabulary';

  @override
  String get roundSpeakingModule => 'Speaking';

  @override
  String get roundPronunciationModule => 'Pronunciation';

  @override
  String get roundStartSpeaking => 'Start speaking practice';

  @override
  String get roundStartPronunciation => 'Practice pronunciation';

  @override
  String get roundSubmitFailure =>
      'The result could not be submitted. Reopen the assignment to try again.';

  @override
  String get roundSubmit => 'Submit assignment';

  @override
  String get roundResubmit => 'Resubmit';

  @override
  String get roundSubmission => 'Grading results';

  @override
  String get roundUnavailable => 'This assignment is temporarily unavailable.';

  @override
  String get roundMissingWords =>
      'Complete the highlighted words before submitting.';

  @override
  String get roundNoDeadline => 'No deadline';

  @override
  String get roundDeadline => 'Due';

  @override
  String get assignmentDateRangeTitle => 'Select due date range';

  @override
  String get assignmentClearDateRange => 'Clear date range';

  @override
  String get assignmentNoDateMatches => 'No assignments match these filters.';

  @override
  String get roundSubmitted => 'Submitted';

  @override
  String get roundLate => 'Submitted late';

  @override
  String get roundGraded => 'Graded';

  @override
  String get roundAll => 'All';

  @override
  String get roundTodo => 'To do';

  @override
  String get roundNoAssignments => 'No assignments here yet.';

  @override
  String get roundNotSubmitted => 'Not submitted yet';

  @override
  String get roundUnsupportedAssignment =>
      'This assignment type is not available yet.';

  @override
  String get roundTeacherFeedback => 'Teacher feedback';

  @override
  String get roundTeacherScore => 'Teacher score';

  @override
  String get roundListenFeedback => 'Listen to feedback';

  @override
  String get roundFeedbackPending => 'No teacher feedback yet.';

  @override
  String get roundPracticeResults => 'Practice results';

  @override
  String get roundSubmittedWords => 'Submitted words';

  @override
  String get roundNeedsReview => 'Review';

  @override
  String get roundAttempts => 'Attempts';

  @override
  String get roundAverageScore => 'Average score';

  @override
  String get roundTopicHistory => 'Topic overview';

  @override
  String get roundWrongWords => 'Words to revisit';

  @override
  String get roundSpeedBonus => 'Speed bonus';

  @override
  String get roundTypeAnswer => 'Type the missing word';

  @override
  String get roundMatchMeaning => 'Choose the meaning';

  @override
  String get roundUpgrade => 'Upgrade plan';

  @override
  String get roundAccessLost => 'You no longer have access to this assignment.';

  @override
  String get billingTitle => 'Upgrade plan';

  @override
  String get billingIntro => 'Choose your plan, go further together';

  @override
  String get billingFree => 'Free';

  @override
  String get billingSelected => 'Selected';

  @override
  String get billingCompare => 'What\'s included in an upgrade?';

  @override
  String get billingPlanLabel => 'Plan';

  @override
  String billingTutorDailyLimit(int count) {
    return 'AI tutor: $count questions per day';
  }

  @override
  String get billingBenefits => 'Benefits';

  @override
  String get billingDuration => 'Duration';

  @override
  String get billingBasicDescription =>
      'Learn English with basic features and usage limits.';

  @override
  String get billingBasicPlan => 'Basic';

  @override
  String get billingYourPlan => 'Your plan';

  @override
  String get billingRenew => 'Manage renewal';

  @override
  String get billingBasicFocus => 'Core learning';

  @override
  String get billingPremiumFocus => 'More with AI';

  @override
  String get billingProFocus => 'Teacher support';

  @override
  String get billingBenefitCore => 'Core learning features';

  @override
  String get billingBenefitAi => 'Unlimited AI uses';

  @override
  String get billingBenefitScenarios => 'Up to 20 custom scenarios';

  @override
  String get billingBenefitTurns => '20 speaking turns per session';

  @override
  String get billingBenefitTeacher => 'Teacher progress tracking';

  @override
  String get billingBenefitFeedback => 'Teacher assignments and feedback';

  @override
  String get billingBenefitAiDaily => 'AI tutor questions / day';

  @override
  String get billingBenefitScenariosShort => 'Custom scenarios';

  @override
  String get billingBenefitTurnsShort => 'Speaking turns / session';

  @override
  String get billingBenefitConversations => 'AI conversations / day';

  @override
  String get billingBenefitRoadmap => 'Personalized roadmap';

  @override
  String get billingBenefitBasicContent => 'Basic learning content';

  @override
  String get billingBenefitCourses => 'Course access';

  @override
  String get billingBenefitTeacherCourse => 'Advanced teacher-led course';

  @override
  String get billingIncluded => 'A higher plan is active';

  @override
  String get billingNotIncluded => 'This benefit is not included';

  @override
  String get billingPremiumDifference =>
      'Beyond Free: more AI speaking practice and custom scenarios.';

  @override
  String get billingProDifference =>
      'Everything in Premium, plus teacher support.';

  @override
  String get billingCatalogDetails => 'Plan details';

  @override
  String get billingHeading => 'A plan for your learning';

  @override
  String get billingOptions => 'Plan options';

  @override
  String get billingPriceUnavailable => 'Price unavailable';

  @override
  String get billingNotOpen => 'Upgrades aren\'t available yet';

  @override
  String get billingKeepLearning =>
      'You can keep learning with your current plan.';

  @override
  String get billingCurrentPlan => 'Current plan';

  @override
  String get billingBasicAccess => 'Keep learning at your own pace.';

  @override
  String get billingPaidAccess => 'Your plan benefits are active.';

  @override
  String get billingLoading => 'Loading plans...';

  @override
  String get billingQuerying => 'Loading prices...';

  @override
  String get billingBuy => 'Choose plan';

  @override
  String get billingUpgrade => 'Upgrade to PRO MAX';

  @override
  String get billingCurrent => 'Current plan';

  @override
  String get billingUnavailable => 'Plan currently unavailable';

  @override
  String get billingItemUnavailable =>
      'This plan cannot be purchased on Google Play right now. Check your Google Play account and app installation, then try again.';

  @override
  String get billingOfferChanged =>
      'The price or billing period was just updated. Please review the plan details before continuing to payment.';

  @override
  String get billingAlreadyOwned =>
      'Your Google Play account already owns this plan. Please contact support if your benefits have not been updated.';

  @override
  String get billingReload => 'Reload plans';

  @override
  String get billingRestore => 'Restore purchases';

  @override
  String get billingManage => 'Manage subscription';

  @override
  String get billingSecure =>
      'Payment through Google Play. Review the price and terms before purchasing.';

  @override
  String get billingAutoRenew => 'Renews automatically';

  @override
  String get billingNotRenewing => 'Auto-renewal is off';

  @override
  String billingExpires(String date) {
    return 'Active until $date';
  }

  @override
  String get billingLaunching => 'Opening checkout...';

  @override
  String get billingWaiting => 'Waiting for payment...';

  @override
  String get billingVerifying => 'Verifying purchase...';

  @override
  String get billingRestoring => 'Restoring purchases...';

  @override
  String get billingPending => 'Purchase is awaiting payment';

  @override
  String get billingRestored => 'Your subscription has been restored.';

  @override
  String get billingSuccess => 'Your plan has been updated.';

  @override
  String get billingNoPurchases => 'No purchases to restore.';

  @override
  String get billingCanceled => 'Payment canceled.';

  @override
  String get billingInactive => 'This purchase no longer has active benefits.';

  @override
  String get billingInvalidPurchase =>
      'Could not verify this purchase. Please contact support.';

  @override
  String get billingOtherAccount =>
      'This subscription is linked to another NexLingo account. Please sign in to the account that purchased it or use another store account to subscribe.';

  @override
  String get billingAppleMonth => '/ month';

  @override
  String get billingAppleRenewal =>
      'Subscriptions renew monthly unless canceled at least 24 hours before the end of the current period. Manage or cancel in your Apple Account.';

  @override
  String get billingAppleOwned =>
      'Your Apple Account already has this subscription. Try restoring purchases.';

  @override
  String get billingAppleUnavailable =>
      'This plan is currently unavailable on the App Store. Please try again later.';

  @override
  String get billingTestSubscription => 'Sandbox test subscription';

  @override
  String get billingConfiguration =>
      'Could not open checkout. Please try again later.';

  @override
  String get billingStoreUnavailable =>
      'Could not load payment details. Please try again later.';

  @override
  String get billingNetwork =>
      'Connection interrupted. Please try again when you are online.';

  @override
  String get billingRefreshFailed =>
      'Could not load your current plan. Please reload.';

  @override
  String get billingCompletionFailed =>
      'Could not complete the purchase. Please contact support if your benefits have not been updated.';

  @override
  String get billingError =>
      'Could not process the purchase. Please contact support if the problem persists.';

  @override
  String billingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'day',
    );
    return '/ $_temp0';
  }

  @override
  String billingWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: 'week',
    );
    return '/ $_temp0';
  }

  @override
  String billingMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: 'month',
    );
    return '/ $_temp0';
  }

  @override
  String billingYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: 'year',
    );
    return '/ $_temp0';
  }

  @override
  String get homePersonalizationTitle => 'Your space';

  @override
  String get homePersonalizationBody =>
      'Choose a favorite setting for your learning journey.';

  @override
  String get homePersonalize => 'Change scenery';

  @override
  String get homeSeasonSpring => 'Spring';

  @override
  String get homeSeasonSummer => 'Summer';

  @override
  String get homeSeasonAutumn => 'Autumn';

  @override
  String get homeSeasonWinter => 'Winter';

  @override
  String get homeSeasonApply => 'Apply';

  @override
  String get homeSeasonApplied => 'Already applied';

  @override
  String get homeSeasonSpringDescription =>
      'A fresh start, full of inspiration.';

  @override
  String get homeSeasonSummerDescription =>
      'Fresh energy for your learning journey.';

  @override
  String get homeSeasonAutumnDescription =>
      'A peaceful corner for everyday focus.';

  @override
  String get homeSeasonWinterDescription => 'A cozy space for new goals.';

  @override
  String get homeSeasonSaved => 'Your learning space is updated.';

  @override
  String get homeSeasonSaveError =>
      'Could not save your scenery. Please try again.';

  @override
  String get homeVocabularyXp => 'Vocabulary XP';

  @override
  String get homeMasteredWords => 'Words mastered';

  @override
  String get homeVocabularySection => 'Your vocabulary';

  @override
  String get speakingSystemLabel => 'NexLingo · System';

  @override
  String get speakingSystemInterrupted =>
      'We cannot continue the response right now. Your conversation is still saved. You can return later.';

  @override
  String get speakingConnectionInterrupted =>
      'Connection interrupted. Please try again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsReadAll => 'Mark all as read';

  @override
  String get notificationsAll => 'All';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyBody =>
      'New notifications will appear here when there are updates for you.';

  @override
  String get notificationsUnreadEmpty => 'You\'re all caught up!';

  @override
  String get notificationsUnreadEmptyBody =>
      'Switch to All to see your previous notifications.';

  @override
  String get notificationsNoLoadedMatches =>
      'No matching notifications in the loaded results. Load more to keep looking.';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsLoadError =>
      'Could not update notifications. Please try again.';

  @override
  String get notificationsOpenError =>
      'Could not open this activity. Please try again later.';

  @override
  String get notificationsOpen => 'Open';

  @override
  String get notificationsLoadMore => 'Load more';

  @override
  String get notificationsRead => 'Read';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String notificationsMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String notificationsHoursAgo(int count) {
    return '$count hr ago';
  }

  @override
  String get placementInvalidAudio =>
      'No usable speech was found. Please record your answer again.';

  @override
  String get placementServiceUnavailable =>
      'Pronunciation assessment is temporarily unavailable. Try sending the same recording again.';

  @override
  String get placementSubmissionProcessing =>
      'Your answer is still being processed. Please wait a moment, then try again.';

  @override
  String get placementSubmissionConflict =>
      'This answer could not be matched to its submission. Reload the current question before continuing.';

  @override
  String get placementInvalidPayload =>
      'Please check your answer before submitting again.';

  @override
  String get speakingHistoryTitle => 'Speaking history';

  @override
  String get speakingHistoryEmpty => 'No speaking reports yet';

  @override
  String get speakingHistoryEmptyBody =>
      'Complete a conversation to see your feedback and progress here.';

  @override
  String get speakingHistoryError => 'Couldn\'t load history';

  @override
  String get speakingHistoryErrorBody =>
      'There was a problem loading your speaking sessions.';

  @override
  String get speakingHistoryTask => 'Task';

  @override
  String get speakingHistoryFluency => 'Fluency';

  @override
  String get speakingHistoryIntonation => 'Intonation';

  @override
  String get speakingStartPractice => 'Start speaking';

  @override
  String get speakingEvaluationTitle => 'AI is evaluating your conversation';

  @override
  String get speakingEvaluationBody =>
      'NexLingo is analyzing your fluency, task completion and intonation.';

  @override
  String get speakingEvaluationFailedBody =>
      'There was a problem analyzing your conversation.';

  @override
  String get speakingEvaluationCanLeave =>
      'You don\'t need to wait here. You can check your result later.';

  @override
  String get speakingReturnToList => 'Back to Speaking';

  @override
  String get speakingReportChecking => 'Loading your report';

  @override
  String get speakingReportNotReady => 'Your report isn\'t ready yet.';

  @override
  String get speakingReportComeBackLater =>
      'Please come back later to view your results.';

  @override
  String get speakingReportLoadError =>
      'Couldn\'t update your report. Pull down to try again.';

  @override
  String get speakingEndEmptyConfirm =>
      'End this conversation? This session will not generate an evaluation report because you haven\'t spoken yet.';

  @override
  String get speakingEndSpokenConfirm =>
      'AI will evaluate your conversation and prepare a report. You won\'t be able to add more answers.';

  @override
  String get speakingCheckingActive => 'Checking your conversations...';

  @override
  String get speakingUnfinishedTitle => 'You have an unfinished conversation';

  @override
  String get speakingAssignmentResumeNotice =>
      'You can continue this conversation, but its result will not be submitted for the selected assignment.';

  @override
  String get speakingUnfinishedMessage =>
      'Continue your conversation, or end it to start a new practice session.';

  @override
  String get speakingEndAndStart => 'End and start new';

  @override
  String get speakingSwitchFailed =>
      'Could not confirm that the current conversation has ended. Check its status before starting a new one.';

  @override
  String get speakingTask => 'View task';

  @override
  String get speakingTaskTitle => 'Conversation task';

  @override
  String get speakingAllScenarios => 'Choose a topic';

  @override
  String get speakingRecognizing => 'Recognizing your speech...';

  @override
  String get speakingTranscriptUnavailable => 'Transcript not available yet.';

  @override
  String get speakingResponseUnavailable =>
      'The system is experiencing an interruption. Please try again later.';

  @override
  String get speakingRecordingTapStop => 'Recording, tap to stop';

  @override
  String get speakingTranslate => 'Translate to Vietnamese';

  @override
  String get speakingHideTranslation => 'Hide translation';

  @override
  String get speakingTranslationFailed =>
      'Translation unavailable. Tap to retry.';

  @override
  String get speakingTranslating => 'Preparing translation...';

  @override
  String get speakingRecoverPrevious => 'Check previous conversation';

  @override
  String get speakingRecoveryNeeded =>
      'Your previous action needs confirmation. Check its status to continue safely.';

  @override
  String speakingTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'No replies yet',
    );
    return '$_temp0';
  }

  @override
  String get speakingEmptySessionEndUnavailable =>
      'This conversation has no replies yet. Say at least one sentence, then try ending it again.';

  @override
  String get deleteAccountButton => 'Delete account';

  @override
  String get deleteAccountConfirmationTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmationMessage =>
      'Submit a request to delete your NexLingo account. You will be signed out once the request is accepted.';

  @override
  String get deleteAccountAppleSubscriptionWarning =>
      'If you subscribed through the App Store, Apple will continue billing you after you delete your account. Cancel your subscription before deleting your account to avoid future charges.';

  @override
  String get deleteAccountFailed =>
      'Could not confirm your account deletion request. Please check your connection and try again.';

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
    return 'Stage $week';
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
  String get setupCoachReady => 'Ready?';

  @override
  String get setupCoachCorrect => 'Keep it up!';

  @override
  String setupCoachStreak(int count) {
    return '$count in a row!';
  }

  @override
  String get setupCoachEncourage => 'Keep going!';

  @override
  String get setupCoachSupport => 'Take your time with the next one.';

  @override
  String get mascotComplete => 'Well done!';

  @override
  String get setupDailyXp => 'XP per day';

  @override
  String get placementFeedbackOverview => 'Feedback';

  @override
  String get placementFocusAreas => 'Focus areas';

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
  String get setupReadyBody => 'Your learning journey starts here.';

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
    return '$weeks stages';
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
  String get learnProgressJourney => 'On your journey to a richer vocabulary';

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
  String get homeGreetingMorning => 'Good morning,';

  @override
  String get homeGreetingAfternoon => 'Good afternoon,';

  @override
  String get homeGreetingEvening => 'Good evening,';

  @override
  String get homeLearnEveryDay => 'Learn a little every day';

  @override
  String get homeDailyPlan => 'Today\'s plan';

  @override
  String get homeReadyToBegin => 'Ready to get started?';

  @override
  String get homeExploreWords => 'Discover new words';

  @override
  String get homeBuildHabit => 'Keep your learning going';

  @override
  String get homeTodayPlanQuestion => 'What to learn today?';

  @override
  String get homeTodayPlanDiscover => 'Explore the lessons suggested for you.';

  @override
  String homeTodayPlanPreview(String activity) {
    return 'Suggested today: $activity.';
  }

  @override
  String get homeReviewWords => 'Vocabulary review';

  @override
  String get homeSuggestions => 'Recommended for you';

  @override
  String get homeBannerSpeakingTitle => 'Daily speaking practice';

  @override
  String get homeBannerSpeakingBody => 'Practise everyday conversations.';

  @override
  String get homeBannerSpeakingLabel => 'SPEAKING';

  @override
  String get homeBannerPronunciationLabel => 'IPA';

  @override
  String get homeBannerGamesTitle => 'Play with words';

  @override
  String get homeBannerGamesBody => 'Build your vocabulary through mini-games.';

  @override
  String get homeBannerTry => 'Try now';

  @override
  String get homeBannerPlay => 'Play now';

  @override
  String get homeBannerExplore => 'Explore more';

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
  String get speakingEvaluationDelayed =>
      'Waiting for your evaluation. Please come back later to view the report.';

  @override
  String get speakingReportDelayedTitle => 'Your report is not ready yet';

  @override
  String get speakingReportCheckAgain => 'Check again';

  @override
  String get speakingMicrophoneUnavailable =>
      'The microphone is unavailable. Please try again.';

  @override
  String get speakingEndUnconfirmed =>
      'The conversation end has not been confirmed. Check its status to continue.';

  @override
  String get speakingResponseDelayed =>
      'No response has arrived yet. Check the status or leave and continue later.';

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
  String get speakingResume => 'Continue';

  @override
  String get speakingStarting => 'Starting conversation...';

  @override
  String get speakingWaiting => 'AI is responding...';

  @override
  String get speakingProcessing => 'Recognizing your speech...';

  @override
  String get speakingProcessingDelayed =>
      'The response is not ready yet. Check again or leave and resume later.';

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
  String get speakingDismiss => 'Cancel';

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
  String get speakingSilence => 'No speech was detected. Please try again.';

  @override
  String get speakingEndQueued =>
      'Finishing the current reply before ending this conversation.';

  @override
  String get speakingImprove => 'Improve';

  @override
  String get speakingImproveSentence => 'Improve your sentence';

  @override
  String get speakingYouSaid => 'You said';

  @override
  String get speakingSuggestedPhrase => 'Suggested phrasing';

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
      'You have used all speaking attempts. Please come back tomorrow.';

  @override
  String get speakingLeaveTitle => 'Are you sure you want to leave?';

  @override
  String get speakingLeaveMessage =>
      'Leave to continue later, or end for feedback if you have spoken. Unsent recordings will be discarded.';

  @override
  String get speakingStay => 'Keep practicing';

  @override
  String get speakingLeave => 'Leave conversation';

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
  String get onboardingPage1Heading => 'Learn English';

  @override
  String get onboardingPage1Emphasis => 'Your Way';

  @override
  String get onboardingPage1Description =>
      'Build a learning journey based on your goals, level, and daily schedule.';

  @override
  String get onboardingPage2Title => 'Practice Every Day';

  @override
  String get onboardingPage2Heading => 'Practice';

  @override
  String get onboardingPage2Emphasis => 'Every Day';

  @override
  String get onboardingPage2Description =>
      'Improve your speaking, pronunciation, vocabulary, and communication skills through practical exercises.';

  @override
  String get onboardingPage3Title => 'Practice With Smart Feedback';

  @override
  String get onboardingPage3Heading => 'Practice With';

  @override
  String get onboardingPage3Emphasis => 'Smart Feedback';

  @override
  String get onboardingPage3Description =>
      'Get clear feedback from your practice to see your progress and know what to learn next.';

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
  String get placementReadingPassage => 'Reading passage';

  @override
  String get placementReadingChoose =>
      'Read the passage, then choose the best answer below.';

  @override
  String get placementReadingEnter =>
      'Read the passage, then enter your answer below.';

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
      'Create an account to start your learning journey.';

  @override
  String get registerSuccessMessage =>
      'Registration successful. Log in to continue.';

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
  String get homeUpgradePro => 'Upgrade PRO';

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
  String get registrationLegalPrefix => 'By continuing, you agree to our ';

  @override
  String get registrationLegalTerms => 'Terms';

  @override
  String get registrationLegalPrivacy => 'Privacy policy';

  @override
  String get registrationLegalJoiner => ' and ';

  @override
  String get registrationLegalSuffix => '.';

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
  String get otpSubtitle =>
      'Check your email and enter the 6-digit verification code to continue.';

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
  String get profileGaugeLevel => 'CEFR level';

  @override
  String get profileAbilityScore => 'Ability score';

  @override
  String get profileAssessedOn => 'Assessed on';

  @override
  String get profileRoadmapTitle => 'Your roadmap';

  @override
  String get profileRoadmapBody =>
      'Follow your personalized path to improve your English.';

  @override
  String get profilePremiumHeadline => 'More ways to learn with NexLingo';

  @override
  String get profilePremiumSpeaking => 'AI speaking practice';

  @override
  String get profilePremiumPronunciation => 'Pronunciation feedback';

  @override
  String get profilePremiumPlans => 'Plans for your learning';

  @override
  String get profilePremiumAction => 'Explore plans';

  @override
  String get profileLearningTitle => 'Your learning profile';

  @override
  String get profileCurrentLevel => 'Current CEFR level';

  @override
  String get profileSkillsTitle => 'Skill snapshot';

  @override
  String get profileLearningFootprint => 'Your learning journey';

  @override
  String get profileActivityCount => 'Learning activities';

  @override
  String get profileStreakCount => 'Consecutive days';

  @override
  String profileAssessmentDate(String date) {
    return 'Assessed on $date';
  }

  @override
  String get profileUnassessedBody =>
      'Your assessment results will appear as you learn.';

  @override
  String get profilePlacementAction => 'Check placement status';

  @override
  String get profileLearningPlan => 'Learning plan';

  @override
  String get profileSupportSection => 'Support & account access';

  @override
  String get profileApplicationSection => 'Application';

  @override
  String get profileSettingsSummary => 'Language and appearance';

  @override
  String get profileOtherSection => 'Other';

  @override
  String get profileTermsOfService => 'Terms of service';

  @override
  String get profilePrivacyPolicy => 'Privacy policy';

  @override
  String get profileCustomerSupport => 'Customer support';

  @override
  String get profileOpenLinkFailed =>
      'Could not open the page. Please try again.';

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
  String get settingsSystemSection => 'System settings';

  @override
  String get settingsSupportSection => 'Support';

  @override
  String get settingsManagementSection => 'Account management';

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
      'Your saved progress is preserved. You can resume the current question when you return.';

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
  String get authRequestTimeout =>
      'The system is taking too long to respond. Please try again later.';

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
  String get pronunciationRuleDetailTitle => 'Rule details';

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
  String get ipaMasteryOverview => 'Pronunciation overview';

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
  String get ipaMasteryOverallPercent => 'Overall';

  @override
  String get ipaMasteryPhonemeDetails => 'Phoneme details';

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
  String get ipaPracticePlayShort => 'Play';

  @override
  String get ipaPracticeStopShort => 'Stop';

  @override
  String get ipaPracticeRedoShort => 'Redo';

  @override
  String get ipaPracticeSendShort => 'Send';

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
  String get ipaAudioPlayMaleSample => 'American accent (US)';

  @override
  String get ipaAudioPlayFemaleSample => 'British accent (UK)';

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
  String get vocabProgress => 'Vocabulary progress';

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
  String get vocabAllStatuses => 'All';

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
  String get vocabHistoryEmptyMessage =>
      'Play a game to practice vocabulary and see your results here.';

  @override
  String get vocabPlayNow => 'Play now';

  @override
  String get vocabHistoryErrorTitle => 'Could not load game history';

  @override
  String get vocabHistoryErrorMessage =>
      'Something went wrong while loading your results. Please try again.';

  @override
  String get vocabHistoryRecordedResults => 'Recorded results';

  @override
  String get vocabHistoryLoadedResults => 'Results loaded';

  @override
  String vocabGameScore(int score) {
    return 'Score: $score';
  }

  @override
  String get vocabEmptyReview => 'You\'re all caught up on due words';

  @override
  String get vocabLearnNewWords => 'Learn new words';

  @override
  String get vocabStudyAgain => 'Study again';

  @override
  String vocabReviewedCount(int count) {
    return 'You reviewed $count words';
  }

  @override
  String vocabReviewDueCount(int count) {
    return 'Review $count due words';
  }

  @override
  String get vocabRecallPrompt => 'Can you recall this word\'s meaning?';

  @override
  String get vocabRecallInput => 'Type your answer';

  @override
  String get vocabCheckRecall => 'Check';

  @override
  String get vocabProgressMissing =>
      'Learning progress for this word was not found (8005). Your rating has not been saved.';

  @override
  String vocabUnconfirmedRating(String rating) {
    return 'The previous rating is unconfirmed. Tap \"$rating\" again to avoid saving twice.';
  }

  @override
  String get vocabRateRecall => 'How well did you remember?';

  @override
  String vocabReviewInterval(int days) {
    return 'Review again in $days days';
  }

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
  String get vocabReveal => 'Reveal answer';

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
  String get vocabResultTitle => 'Session result';

  @override
  String get vocabSessionEncouragement =>
      'A little practice, another step forward.';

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
  String get miniGameKeepGoing => 'Keep going!';

  @override
  String get miniGameInfo => 'Word information';

  @override
  String get miniGameYourWord => 'Your word';

  @override
  String miniGameCorrectCount(int count) {
    return '$count correct';
  }

  @override
  String get miniGameLetters => 'Letter bank';

  @override
  String get miniGameReady => 'Let\'s play!';

  @override
  String miniGameWinStreak(int count) {
    return '$count in a row!';
  }

  @override
  String get miniGameTryAgain => 'Take your time and try again.';

  @override
  String miniGameLetterSlot(int position) {
    return 'Letter position $position';
  }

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
  String get vocabMatchingFlash => 'Match the meaning';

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

  @override
  String get miniGameBackspace => 'Delete one character';

  @override
  String get roadmapTab => 'Roadmap';

  @override
  String get profileNavigationTab => 'Profile';

  @override
  String get roadmapTitle => 'Personalized roadmap';

  @override
  String get roadmapPathTitle => 'Roadmap';

  @override
  String get roadmapYourGoal => 'Your goal';

  @override
  String roadmapSummaryCompletion(String percent) {
    return '$percent% complete';
  }

  @override
  String roadmapSummaryModules(int completed, int total) {
    return '$completed / $total modules';
  }

  @override
  String roadmapJourneyLevels(String current, String target) {
    return 'Your personalized journey from $current to $target';
  }

  @override
  String roadmapModulesCompleted(int completed, int total) {
    return '$completed / $total modules completed';
  }

  @override
  String roadmapPreviousStageRequired(int stage) {
    return 'Complete stage $stage to unlock.';
  }

  @override
  String get roadmapReturnCurrent => 'Back to current stage';

  @override
  String get roadmapPathFinalTitle => 'End-of-roadmap assessment';

  @override
  String get roadmapSubtitle => 'Learn at your level. Make progress every day.';

  @override
  String get roadmapLevelDescription =>
      'Keep completing lessons to build your skills.';

  @override
  String roadmapLesson(int number) {
    return 'Lesson $number';
  }

  @override
  String roadmapLevel(String level) {
    return 'Level $level';
  }

  @override
  String get roadmapOverallProgress => 'Overall progress';

  @override
  String roadmapDay(int day) {
    return 'Day $day';
  }

  @override
  String roadmapWeek(int week) {
    return 'Stage $week';
  }

  @override
  String get roadmapUpcoming => 'Upcoming';

  @override
  String roadmapUpcomingWeek(int week) {
    return 'Stage $week · Upcoming';
  }

  @override
  String roadmapCurrentWeek(int week) {
    return 'Stage $week · In progress';
  }

  @override
  String get roadmapMilestone => 'Milestone';

  @override
  String get roadmapCompleted => 'Completed';

  @override
  String get roadmapAvailable => 'Ready';

  @override
  String get roadmapLocked => 'Not yet available';

  @override
  String get roadmapUnavailable => 'Unavailable';

  @override
  String get roadmapContinue => 'Continue';

  @override
  String get roadmapEmptyTitle => 'No roadmap yet';

  @override
  String get roadmapEmptyBody => 'Your learning roadmap is not ready yet.';

  @override
  String get roadmapErrorTitle => 'Could not load roadmap';

  @override
  String get roadmapErrorBody =>
      'Something went wrong while loading your learning roadmap.';

  @override
  String get roadmapModule => 'Learning module';

  @override
  String roadmapVocabularyCount(int count) {
    return '$count vocabulary words';
  }

  @override
  String roadmapPronunciationCount(int count) {
    return '$count pronunciation activities';
  }

  @override
  String roadmapSpeakingCount(int count) {
    return '$count speaking activities';
  }

  @override
  String roadmapDoneCount(int done, int total) {
    return '$done / $total completed';
  }

  @override
  String get roadmapExpeditionBadge => 'LEARNING EXPEDITION';

  @override
  String roadmapNextObjective(String title) {
    return 'Next step: $title';
  }

  @override
  String roadmapModulesProgress(int completed, int total) {
    return '$completed/$total lessons';
  }

  @override
  String roadmapStageLabel(int stage) {
    return 'Stage $stage';
  }

  @override
  String roadmapStageRestStop(int stage) {
    return 'Stage $stage camp';
  }

  @override
  String get roadmapInProgressBadge => 'In progress';

  @override
  String get roadmapSkillVocabulary => 'Vocabulary';

  @override
  String get roadmapSkillListening => 'Listening';

  @override
  String get roadmapSkillReading => 'Reading';

  @override
  String get roadmapSkillGrammar => 'Grammar';

  @override
  String get roadmapSkillSpeaking => 'Speaking';

  @override
  String get roadmapSkillPronunciation => 'Pronunciation';

  @override
  String get roadmapSummitBadge => 'FINAL SUMMIT';

  @override
  String get roadmapSummitTitle => 'Final course assessment';

  @override
  String get roadmapSummitSubtitle =>
      'Assess your current ability to build your next personalized roadmap.';

  @override
  String get roadmapSummitContinue => 'Continue assessment';

  @override
  String get roadmapSummitCompleted => 'Completed';

  @override
  String get roadmapSummitInProgressBadge => 'Session active';

  @override
  String get roadmapSummitLockedHint =>
      'Complete the remaining lessons in your roadmap to unlock the final assessment.';

  @override
  String get roadmapSummitLoading => 'Checking assessment status...';

  @override
  String get practiceLearningSection => 'Learn';

  @override
  String get practiceTrainingSection => 'Build your skills';

  @override
  String get practiceVocabularyDescription =>
      'Build your vocabulary with words and topics.';

  @override
  String get practiceSubtitle => 'What would you like to practise today?';

  @override
  String get practiceOtherActivities => 'Learning tools';

  @override
  String get practiceCommunicationSection => 'Communication';

  @override
  String get practiceSkillsSection => 'Build your skills';

  @override
  String get practiceStartSpeaking => 'Start';

  @override
  String get practiceAssignmentsSubtitle => 'Practise by topic and skill';

  @override
  String get practiceDictionarySubtitle => 'Find meanings, examples and usage';

  @override
  String get practiceFlashcardsSubtitle => 'Learn and remember with word cards';

  @override
  String get practiceWordLookup => 'Vocabulary lookup';

  @override
  String get vocabDictionary => 'Dictionary';

  @override
  String get vocabDictionarySubtitle => 'Look up meanings and pronunciation';

  @override
  String get practiceVocabularyCardDescription => 'Learn words that stick.';

  @override
  String get practicePronunciationCardDescription => 'Speak clearly with IPA.';

  @override
  String get practiceSpeakingCardTitle => 'Speak with AI';

  @override
  String get practiceSpeakingCardDescription =>
      'Speak English confidently in real-life situations.';

  @override
  String get practiceGamesCardTitle => 'Mini Games';

  @override
  String get practiceGamesCardDescription =>
      'Build your vocabulary through playful challenges';

  @override
  String get todayPlanTitle => 'Today\'s plan';

  @override
  String get todayPlanProgress => 'Today\'s progress';

  @override
  String get todayPlanActivities => 'Activities for today';

  @override
  String get todayPlanCompleted => 'Today\'s plan completed';

  @override
  String get todayPlanCompletedBody =>
      'You\'ve completed today\'s recommended activities.';

  @override
  String get todayPlanEmpty => 'No suitable activities right now';

  @override
  String get todayPlanEmptyBody =>
      'Continue with your roadmap or come back later.';

  @override
  String get todayPlanContinue => 'Continue today\'s plan';

  @override
  String get todayPlanView => 'View plan';

  @override
  String get todayPlanReview => 'Review plan';

  @override
  String get todayPlanError => 'Couldn\'t load your plan. Please try again.';

  @override
  String get todayPlanRefreshError =>
      'Couldn\'t update your plan. Your previous plan is still shown.';

  @override
  String get todayPlanUnavailable =>
      'This activity can\'t be opened right now. Please try again later.';

  @override
  String get todayPlanUnavailableLabel => 'Unavailable';

  @override
  String get todayPlanRemoved => 'No longer available';

  @override
  String get todayPlanDone => 'Done';

  @override
  String get todayPlanAssignment => 'Assignment';

  @override
  String get todayPlanActivity => 'Learning activity';

  @override
  String get todayPlanSkillVocabulary => 'Vocabulary';

  @override
  String get todayPlanSkillGrammar => 'Grammar';

  @override
  String get todayPlanSkillPronunciation => 'Pronunciation';

  @override
  String get todayPlanSkillCommunication => 'Communication';

  @override
  String get todayPlanSkillListening => 'Listening';

  @override
  String get todayPlanSkillReading => 'Reading';

  @override
  String get todayPlanSkillWriting => 'Writing';

  @override
  String get todayPlanSkillUnknown => 'Practice';

  @override
  String get todayPlanSkillVocabularyDescription =>
      'Review and use useful words.';

  @override
  String get todayPlanSkillGrammarDescription =>
      'Practise clear, correct sentences.';

  @override
  String get todayPlanSkillPronunciationDescription =>
      'Practise clear and accurate sounds.';

  @override
  String get todayPlanSkillCommunicationDescription =>
      'Practise communication in real-life situations.';

  @override
  String get todayPlanSkillListeningDescription =>
      'Listen for meaning and key ideas.';

  @override
  String get todayPlanSkillReadingDescription =>
      'Read and understand the main ideas.';

  @override
  String get todayPlanSkillWritingDescription =>
      'Practise writing clear sentences.';

  @override
  String get todayPlanSkillUnknownDescription =>
      'Strengthen your English skills.';

  @override
  String todayPlanMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String todayPlanMinutesProgress(int done, int budget) {
    return '$done / $budget min';
  }

  @override
  String todayPlanMinutesDone(int minutes) {
    return '$minutes min completed';
  }

  @override
  String todayPlanEstimate(int minutes) {
    return 'Plan: about $minutes min';
  }

  @override
  String todayPlanBudget(int minutes) {
    return 'Goal: $minutes min';
  }

  @override
  String todayPlanPercent(int percent) {
    return '$percent% complete';
  }

  @override
  String todayPlanUnits(int done, int total) {
    return '$done/$total';
  }

  @override
  String get todayPlanReasonSrs => 'Vocabulary is due for review';

  @override
  String get todayPlanReasonRoadmap => 'The next step in your roadmap';

  @override
  String get todayPlanReasonPhoneme => 'This sound needs more practice';

  @override
  String get todayPlanReasonSkill => 'A skill to strengthen';

  @override
  String get todayPlanReasonGoal => 'Matches your learning goal';

  @override
  String get todayPlanReasonOverdue => 'Assignment overdue';

  @override
  String get todayPlanReasonDue => 'Assignment due soon';

  @override
  String get todayPlanReasonCourse => 'Based on your course schedule';

  @override
  String get todayPlanReasonStreak => 'Keep your learning streak going';

  @override
  String get todayPlanReasonDefault => 'Recommended for you';

  @override
  String get todayPlanOverdue => 'Overdue';

  @override
  String get todayPlanDue => 'Due soon';

  @override
  String get scenarioDiscovery => 'English conversation';

  @override
  String get scenarioSearch => 'Search situations';

  @override
  String get scenarioCreateTitle => 'Personalize your AI';

  @override
  String get scenarioDetail => 'Situation details';

  @override
  String get scenarioCreateSubtitle =>
      'Create your own character and conversation.';

  @override
  String get scenarioCreate => 'Create situation';

  @override
  String get scenarioMine => 'My situations';

  @override
  String get scenarioEmpty => 'Your first conversation starts here.';

  @override
  String get scenarioEdit => 'Edit situation';

  @override
  String get scenarioDelete => 'Delete situation';

  @override
  String get scenarioDeleteConfirm =>
      'Delete this situation? Previous conversation reports remain available.';

  @override
  String get scenarioSave => 'Save situation';

  @override
  String get scenarioTitle => 'Situation name';

  @override
  String get scenarioSituation => 'Conversation setting';

  @override
  String get scenarioRole => 'AI character';

  @override
  String get scenarioBehavior => 'AI communication style';

  @override
  String get scenarioGoals => 'Practice goals';

  @override
  String get scenarioLevel => 'English level';

  @override
  String get scenarioHints => 'Suggested phrases';

  @override
  String get scenarioAdvanced => 'More options';

  @override
  String get scenarioProfileLevel => 'Use profile level';

  @override
  String get scenarioAddGoal => 'Add goal';

  @override
  String get scenarioAddHint => 'Add phrase';

  @override
  String get scenarioRemove => 'Remove';

  @override
  String get scenarioIdea => 'Describe your conversation idea';

  @override
  String get scenarioQuotaTitle => 'Usage limit reached';

  @override
  String get scenarioQuotaBody =>
      'You have reached your current plan\'s limit. Upgrade to keep practicing or come back tomorrow.';

  @override
  String get scenarioUpgrade => 'Upgrade now';

  @override
  String get scenarioLater => 'Not now';

  @override
  String get scenarioSystemTab => 'System';

  @override
  String get scenarioOwnedTab => 'My scenarios';

  @override
  String get scenarioAll => 'All';

  @override
  String get scenarioOngoing => 'In progress';

  @override
  String get scenarioNoOngoing => 'No conversations in progress.';

  @override
  String get scenarioProfileUnavailable =>
      'Your profile has no level yet. You can select a level below.';

  @override
  String scenarioInputLimit(String field, int count) {
    return '$field: up to $count characters.';
  }

  @override
  String get scenarioSuggest => 'Ask AI';

  @override
  String get scenarioSuggestCost =>
      'Each request uses one AI allowance, including rejected suggestions.';

  @override
  String get scenarioSuggesting => 'AI is preparing your situation...';

  @override
  String get scenarioPreview => 'Suggested situation';

  @override
  String get scenarioApply => 'Apply and create';

  @override
  String get scenarioEditMore => 'Edit further';

  @override
  String get scenarioRejected => 'This suggestion could not be accepted.';

  @override
  String get scenarioMissing =>
      'This situation no longer exists or is unavailable.';

  @override
  String get scenarioDuplicate =>
      'You already have a situation with this name.';

  @override
  String get scenarioLimit => 'Your plan\'s situation limit has been reached.';

  @override
  String get scenarioMalformed =>
      'AI could not prepare a valid situation. Please try again later.';

  @override
  String get scenarioUnavailable =>
      'AI is temporarily unavailable. Please try again later.';

  @override
  String get scenarioDiscardTitle => 'Discard changes?';

  @override
  String get scenarioDiscardMessage =>
      'Your unsaved changes will be lost. Keep editing to save them.';

  @override
  String get scenarioDiscard => 'Discard';

  @override
  String get scenarioKeepEditing => 'Keep editing';

  @override
  String get scenarioPractice => 'Start speaking';

  @override
  String get scenarioUsage => 'AI allowance';

  @override
  String get scenarioUnlimited => 'Unlimited';

  @override
  String scenarioUsageLeft(int count) {
    return '$count AI requests left today';
  }

  @override
  String scenarioCount(int count, int limit) {
    return '$count/$limit situations';
  }

  @override
  String scenarioTurnsPerSession(int count) {
    return '$count turns per custom session';
  }

  @override
  String scenarioLength(int min, int max) {
    return 'Enter $min–$max characters.';
  }

  @override
  String speakingTurnsLeft(int count) {
    return '$count speaking turns left';
  }

  @override
  String get speakingTurnLimit =>
      'You have used all speaking turns. End the conversation to view your report.';

  @override
  String get speakingRestoring => 'Restoring conversation...';

  @override
  String get speakingRestoringSubtitle =>
      'Reconnecting and syncing your messages.';

  @override
  String get ipaErrorNoSpeech =>
      'No speech detected. Please speak louder and more clearly.';

  @override
  String get ipaErrorUnsupportedAudioFormat =>
      'Unsupported audio format. Please record again.';

  @override
  String get ipaErrorEmptyOrCorruptedAudio =>
      'The recording is too short or corrupted. Please record clearly for at least 0.5 seconds.';

  @override
  String get ipaErrorQuotaExceeded =>
      'You have reached your AI pronunciation assessment limit. Upgrade your plan to continue practicing.';

  @override
  String get ipaErrorServiceUnavailable =>
      'The pronunciation assessment service is temporarily unavailable. Please try again shortly.';

  @override
  String get ipaErrorPhonemeNotFound => 'This IPA phoneme could not be found.';

  @override
  String get ipaErrorPracticeLogNotFound =>
      'This practice history record could not be found.';

  @override
  String get ipaResultPlayUserAudio => 'Play your recording';

  @override
  String get ipaResultPlayReferenceAudio => 'Play reference audio';

  @override
  String get ipaHistoryPracticeThisWord => 'Practice this word';

  @override
  String get ipaHistoryDetailTitle => 'Practice detail';

  @override
  String get ipaHistoryDetailBackAndRefresh => 'Back and refresh history';

  @override
  String get ipaHistoryLoadMoreError => 'Could not load more practice history.';

  @override
  String get ipaHistoryFilterAllWords => 'All words';

  @override
  String get speakingHistoryEvaluating => 'Preparing report';

  @override
  String get speakingHistoryEvaluationFailed => 'Report unavailable';

  @override
  String get speakingHistoryCompleted => 'Report ready';

  @override
  String get speakingHistoryStatusUnknown => 'Status unavailable';

  @override
  String get assessmentEstimatedProficiency => 'Estimated proficiency';

  @override
  String get assessmentSkillScore => 'Skill score / 100';

  @override
  String assessmentEstimatedProbability(int percent) {
    return 'Estimated probability: $percent%';
  }

  @override
  String get assessmentEstimateDisclaimer =>
      'This result estimates your proficiency using an adaptive assessment and is not an official CEFR certification.';

  @override
  String assessmentSkillNumber(int number) {
    return 'Skill $number';
  }

  @override
  String get assessmentComparisonNote =>
      'Scores from different assessment methods are not directly comparable.';

  @override
  String get tutorTitle => 'NexLingo AI';

  @override
  String get tutorMinimize => 'Minimize chat';

  @override
  String get tutorSubtitle => 'Your AI tutor';

  @override
  String get tutorNew => 'New conversation';

  @override
  String get tutorHistory => 'Conversations';

  @override
  String get tutorUntitled => 'New conversation';

  @override
  String get tutorEmpty => 'What would you like to learn?';

  @override
  String get tutorHello => 'Hello!';

  @override
  String get tutorStarterGrammar => 'Grammar';

  @override
  String get tutorStarterCorrect => 'Fix a sentence';

  @override
  String get tutorStarterVocabulary => 'New words';

  @override
  String get tutorEmptyHistory => 'Your conversations will appear here';

  @override
  String get tutorPromptGrammar => 'Explain the present perfect tense.';

  @override
  String get tutorPromptCorrect => 'Help me correct an English sentence.';

  @override
  String get tutorPromptVocabulary => 'Help me learn vocabulary in context.';

  @override
  String get tutorPromptMistakes => 'What mistakes do I often make?';

  @override
  String get tutorPromptToday => 'What should I study today?';

  @override
  String get tutorPromptCompare =>
      'Explain the difference between say and tell.';

  @override
  String get tutorComposer => 'Ask your tutor…';

  @override
  String get tutorSend => 'Send';

  @override
  String get tutorStop => 'Stop response';

  @override
  String get tutorRetry => 'Try again';

  @override
  String get tutorCheck => 'Check again';

  @override
  String get tutorLoadMore => 'Earlier conversations';

  @override
  String get tutorOlder => 'Earlier messages';

  @override
  String get tutorLatest => 'Latest message';

  @override
  String get tutorCopy => 'Copy response';

  @override
  String get tutorCopied => 'Copied';

  @override
  String get tutorSending => 'Sending';

  @override
  String get tutorThinking => 'Preparing a response';

  @override
  String get tutorWriting => 'Writing';

  @override
  String get tutorDisclaimer =>
      'AI-generated content. Please use it for reference only.';

  @override
  String get tutorCancelled => 'Response stopped';

  @override
  String get tutorFailed => 'Response interrupted';

  @override
  String get tutorWaiting =>
      'Still processing. You can return later or check again.';

  @override
  String get tutorUncertain => 'Delivery not confirmed';

  @override
  String get tutorDelete => 'Delete conversation';

  @override
  String get tutorDeleteBody =>
      'This removes the conversation and its attachments.';

  @override
  String get tutorCancel => 'Cancel';

  @override
  String get tutorSources => 'Sources';

  @override
  String get tutorSourceUnavailable =>
      'This source cannot be opened in the app yet.';

  @override
  String get tutorAttachment => 'Attach document';

  @override
  String get tutorDocuments => 'Documents';

  @override
  String get tutorSummary => 'Summarize';

  @override
  String get tutorProcessing => 'Processing document';

  @override
  String get tutorReady => 'Ready';

  @override
  String get tutorNoText => 'No readable text found';

  @override
  String get tutorDocumentFailed => 'Document unavailable';

  @override
  String get tutorTruncated =>
      'Only part of this document is available to the AI.';

  @override
  String get tutorExpires => 'Expires';

  @override
  String get tutorPage => 'Page';

  @override
  String get tutorUploadWaiting =>
      'Upload status is unconfirmed. Check attachments before uploading again.';

  @override
  String get tutorAskMaterial => 'Ask AI about this document';

  @override
  String get tutorUnknown => 'Status unavailable';

  @override
  String get tutorErrorGeneric => 'Unable to connect. Please try again.';

  @override
  String get tutorError9500 => 'Conversation not found or access denied.';

  @override
  String get tutorError9501 =>
      'Your question exceeds the current character limit.';

  @override
  String get tutorError9502 => 'The previous response is still being prepared.';

  @override
  String get tutorError9503 => 'The tutor is busy. Please try again shortly.';

  @override
  String get tutorError9504 =>
      'The response was interrupted. You can try again.';

  @override
  String get tutorError9505 => 'Document not found or access denied.';

  @override
  String get tutorError9506 => 'This document is still being processed.';

  @override
  String get tutorError9507 => 'No readable text was found in this document.';

  @override
  String get tutorError9508 => 'This file type is not supported.';

  @override
  String get tutorError9509 =>
      'This file is empty or exceeds the current size limit.';

  @override
  String get tutorError9510 =>
      'This conversation has reached its attachment limit.';

  @override
  String get tutorError9511 => 'This message is no longer available.';

  @override
  String get tutorError9512 => 'AI Tutor is temporarily unavailable.';

  @override
  String get tutorError9513 => 'You have reached today\'s question limit.';

  @override
  String get tutorError9514 =>
      'You are sending too quickly. Please wait before trying again.';

  @override
  String get tutorError9515 => 'This exercise result could not be found.';

  @override
  String get tutorAskQuestion => 'Ask AI about this question';

  @override
  String get tutorQuestionPrompt =>
      'Please explain this question and my answer.';

  @override
  String get tutorQuestionContext => 'Exercise question';

  @override
  String get tutorWithoutContext => 'Continue without context';

  @override
  String get tutorRemoved =>
      'This document has been removed. Your conversation is still available.';

  @override
  String get tutorConfigRetry => 'Check availability';

  @override
  String get tutorUnlimited => 'Unlimited Tutor questions';

  @override
  String tutorRemaining(int count) {
    return '$count questions left today';
  }

  @override
  String tutorResetAt(String time) {
    return 'New allowance at $time';
  }

  @override
  String tutorRetryAt(String time) {
    return 'Send again after $time';
  }

  @override
  String tutorUpgradeTo(String plan) {
    return 'Upgrade to $plan';
  }

  @override
  String get tutorLimitTitle => 'Usage limit reached';

  @override
  String get tutorLimitBody =>
      'You have reached the allowance for this feature.';

  @override
  String get tutorSlide => 'Slide';

  @override
  String get tutorSheet => 'Sheet';

  @override
  String get tutorSection => 'Section';

  @override
  String get tutorLocation => 'Location';

  @override
  String vocabPartOfSpeech(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'NOUN': 'Noun',
      'VERB': 'Verb',
      'MODAL_VERB': 'Modal verb',
      'PHRASAL_VERB': 'Phrasal verb',
      'ADJECTIVE': 'Adjective',
      'ADVERB': 'Adverb',
      'PRONOUN': 'Pronoun',
      'PREPOSITION': 'Preposition',
      'CONJUNCTION': 'Conjunction',
      'DETERMINER': 'Determiner',
      'INTERJECTION': 'Interjection',
      'NUMERAL': 'Numeral',
      'PHRASE': 'Phrase',
      'other': '',
    });
    return '$_temp0';
  }
}
