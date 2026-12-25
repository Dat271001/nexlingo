import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @classroomLiveHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get classroomLiveHistory;

  /// No description provided for @classroomLiveHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No past online lessons yet.'**
  String get classroomLiveHistoryEmpty;

  /// No description provided for @classroomNoUpcomingLiveSessions.
  ///
  /// In en, this message translates to:
  /// **'No upcoming online lessons.'**
  String get classroomNoUpcomingLiveSessions;

  /// No description provided for @vocabProficient.
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get vocabProficient;

  /// No description provided for @todayPlanReasonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Keep your skills sharp'**
  String get todayPlanReasonRefresh;

  /// No description provided for @todayPlanRecall.
  ///
  /// In en, this message translates to:
  /// **'Word recall is at {percent}%'**
  String todayPlanRecall(int percent);

  /// No description provided for @reviewV2Title.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary review'**
  String get reviewV2Title;

  /// No description provided for @reviewV2Known.
  ///
  /// In en, this message translates to:
  /// **'I already know this word'**
  String get reviewV2Known;

  /// No description provided for @reviewV2History.
  ///
  /// In en, this message translates to:
  /// **'Learning history'**
  String get reviewV2History;

  /// No description provided for @reviewV2Empty.
  ///
  /// In en, this message translates to:
  /// **'No words are due for review'**
  String get reviewV2Empty;

  /// No description provided for @reviewV2Unavailable.
  ///
  /// In en, this message translates to:
  /// **'This exercise is not available yet'**
  String get reviewV2Unavailable;

  /// No description provided for @reviewV2Expired.
  ///
  /// In en, this message translates to:
  /// **'This review session has expired'**
  String get reviewV2Expired;

  /// No description provided for @reviewV2Missing.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer available. Start a new review.'**
  String get reviewV2Missing;

  /// No description provided for @reviewV2Ended.
  ///
  /// In en, this message translates to:
  /// **'The session has ended. Check its latest result.'**
  String get reviewV2Ended;

  /// No description provided for @reviewV2Position.
  ///
  /// In en, this message translates to:
  /// **'Your session has changed. Checking your current exercise.'**
  String get reviewV2Position;

  /// No description provided for @reviewV2HintError.
  ///
  /// In en, this message translates to:
  /// **'A hint is not available for this exercise.'**
  String get reviewV2HintError;

  /// No description provided for @reviewV2AnswerError.
  ///
  /// In en, this message translates to:
  /// **'Please check your answer and try again.'**
  String get reviewV2AnswerError;

  /// No description provided for @reviewV2AlreadyKnown.
  ///
  /// In en, this message translates to:
  /// **'This word is already in your review schedule.'**
  String get reviewV2AlreadyKnown;

  /// No description provided for @reviewV2Error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the review. Please try again.'**
  String get reviewV2Error;

  /// No description provided for @reviewV2Hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get reviewV2Hint;

  /// No description provided for @reviewV2HintEffect.
  ///
  /// In en, this message translates to:
  /// **'Using a hint reduces the XP for this answer.'**
  String get reviewV2HintEffect;

  /// No description provided for @reviewV2FirstLetter.
  ///
  /// In en, this message translates to:
  /// **'Starts with {letter} · lengths: {lengths}'**
  String reviewV2FirstLetter(String letter, String lengths);

  /// No description provided for @reviewV2Submit.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get reviewV2Submit;

  /// No description provided for @reviewV2Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get reviewV2Continue;

  /// No description provided for @reviewV2Finish.
  ///
  /// In en, this message translates to:
  /// **'View results'**
  String get reviewV2Finish;

  /// No description provided for @reviewV2Answer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get reviewV2Answer;

  /// No description provided for @reviewV2Correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get reviewV2Correct;

  /// No description provided for @reviewV2Incorrect.
  ///
  /// In en, this message translates to:
  /// **'Let\'s remember this one'**
  String get reviewV2Incorrect;

  /// No description provided for @reviewV2Expected.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String reviewV2Expected(String answer);

  /// No description provided for @reviewV2Progress.
  ///
  /// In en, this message translates to:
  /// **'Exercise {position} / {total}'**
  String reviewV2Progress(int position, int total);

  /// No description provided for @reviewV2Summary.
  ///
  /// In en, this message translates to:
  /// **'Review results'**
  String get reviewV2Summary;

  /// No description provided for @reviewV2Remembered.
  ///
  /// In en, this message translates to:
  /// **'Remembered'**
  String get reviewV2Remembered;

  /// No description provided for @reviewV2Forgotten.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get reviewV2Forgotten;

  /// No description provided for @reviewV2Unfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get reviewV2Unfinished;

  /// No description provided for @reviewV2UnfinishedNote.
  ///
  /// In en, this message translates to:
  /// **'Unfinished words keep their previous review schedule.'**
  String get reviewV2UnfinishedNote;

  /// No description provided for @reviewV2Xp.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get reviewV2Xp;

  /// No description provided for @reviewV2LevelUps.
  ///
  /// In en, this message translates to:
  /// **'Words strengthened'**
  String get reviewV2LevelUps;

  /// No description provided for @reviewV2LevelDowns.
  ///
  /// In en, this message translates to:
  /// **'Words to revisit'**
  String get reviewV2LevelDowns;

  /// No description provided for @reviewV2Recall.
  ///
  /// In en, this message translates to:
  /// **'Recall: {percent}%'**
  String reviewV2Recall(int percent);

  /// No description provided for @reviewV2NextReview.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String reviewV2NextReview(String date);

  /// No description provided for @reviewV2HistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No review history yet'**
  String get reviewV2HistoryEmpty;

  /// No description provided for @reviewV2Hinted.
  ///
  /// In en, this message translates to:
  /// **'Hint used'**
  String get reviewV2Hinted;

  /// No description provided for @reviewV2ListenWord.
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the word'**
  String get reviewV2ListenWord;

  /// No description provided for @reviewV2ListenMeaning.
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the meaning'**
  String get reviewV2ListenMeaning;

  /// No description provided for @reviewV2ImageWord.
  ///
  /// In en, this message translates to:
  /// **'Choose the word for this image'**
  String get reviewV2ImageWord;

  /// No description provided for @reviewV2Ipa.
  ///
  /// In en, this message translates to:
  /// **'Choose the pronunciation'**
  String get reviewV2Ipa;

  /// No description provided for @reviewV2Match.
  ///
  /// In en, this message translates to:
  /// **'Match each word to its meaning'**
  String get reviewV2Match;

  /// No description provided for @reviewV2Scramble.
  ///
  /// In en, this message translates to:
  /// **'Arrange the letters'**
  String get reviewV2Scramble;

  /// No description provided for @reviewV2ClozePick.
  ///
  /// In en, this message translates to:
  /// **'Choose the missing word'**
  String get reviewV2ClozePick;

  /// No description provided for @reviewV2Collocation.
  ///
  /// In en, this message translates to:
  /// **'Complete the phrase'**
  String get reviewV2Collocation;

  /// No description provided for @reviewV2Dialogue.
  ///
  /// In en, this message translates to:
  /// **'Complete the dialogue'**
  String get reviewV2Dialogue;

  /// No description provided for @reviewV2Usage.
  ///
  /// In en, this message translates to:
  /// **'Choose the correct usage'**
  String get reviewV2Usage;

  /// No description provided for @reviewV2Type.
  ///
  /// In en, this message translates to:
  /// **'Type the English word'**
  String get reviewV2Type;

  /// No description provided for @reviewV2Dictation.
  ///
  /// In en, this message translates to:
  /// **'Listen and type'**
  String get reviewV2Dictation;

  /// No description provided for @reviewV2ClozeType.
  ///
  /// In en, this message translates to:
  /// **'Type the missing word'**
  String get reviewV2ClozeType;

  /// No description provided for @reviewV2Media.
  ///
  /// In en, this message translates to:
  /// **'Media is unavailable. Retry or return later.'**
  String get reviewV2Media;

  /// No description provided for @reviewV2Listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get reviewV2Listen;

  /// No description provided for @reviewV2Done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewV2Done;

  /// No description provided for @chatGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get chatGroup;

  /// No description provided for @chatCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get chatCreateGroup;

  /// No description provided for @chatGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get chatGroupName;

  /// No description provided for @chatGroupError.
  ///
  /// In en, this message translates to:
  /// **'Check the group name and selected members.'**
  String get chatGroupError;

  /// No description provided for @chatAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get chatAddMembers;

  /// No description provided for @chatMembers.
  ///
  /// In en, this message translates to:
  /// **'Group members'**
  String get chatMembers;

  /// No description provided for @chatAdmin.
  ///
  /// In en, this message translates to:
  /// **'Group admin'**
  String get chatAdmin;

  /// No description provided for @chatLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get chatLeave;

  /// No description provided for @chatRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get chatRemoveMember;

  /// No description provided for @chatRename.
  ///
  /// In en, this message translates to:
  /// **'Rename group'**
  String get chatRename;

  /// No description provided for @chatAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change group photo'**
  String get chatAvatar;

  /// No description provided for @chatRemoveAvatar.
  ///
  /// In en, this message translates to:
  /// **'Remove group photo'**
  String get chatRemoveAvatar;

  /// No description provided for @chatReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatReply;

  /// No description provided for @chatSearch.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get chatSearch;

  /// No description provided for @chatNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching messages'**
  String get chatNoResults;

  /// No description provided for @chatMessageMissing.
  ///
  /// In en, this message translates to:
  /// **'Message unavailable'**
  String get chatMessageMissing;

  /// No description provided for @chatFile.
  ///
  /// In en, this message translates to:
  /// **'Document, image, MP3 or MP4'**
  String get chatFile;

  /// No description provided for @chatFileError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file.'**
  String get chatFileError;

  /// No description provided for @chatRemoveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get chatRemoveAttachment;

  /// No description provided for @chatGroupMinimum.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two members'**
  String get chatGroupMinimum;

  /// No description provided for @chatContext.
  ///
  /// In en, this message translates to:
  /// **'Conversation context'**
  String get chatContext;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatTitle;

  /// No description provided for @aiSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Data sharing with AI services'**
  String get aiSharingTitle;

  /// No description provided for @aiSharingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Allow NexLingo to share data with AI?'**
  String get aiSharingPrompt;

  /// No description provided for @aiSharingDetails.
  ///
  /// In en, this message translates to:
  /// **'Depending on the feature, NexLingo may send questions, selected document content, voice recordings, transcripts and learning results to OpenAI, Google Gemini or Microsoft Azure to answer questions, practise conversations and assess pronunciation.'**
  String get aiSharingDetails;

  /// No description provided for @aiSharingChoice.
  ///
  /// In en, this message translates to:
  /// **'You can decline and still use other features. Your choice applies to this account on this device. You can change it in Settings.'**
  String get aiSharingChoice;

  /// No description provided for @aiSharingAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get aiSharingAllow;

  /// No description provided for @aiSharingDecline.
  ///
  /// In en, this message translates to:
  /// **'Don’t allow'**
  String get aiSharingDecline;

  /// No description provided for @aiSharingOn.
  ///
  /// In en, this message translates to:
  /// **'Allowed on this device'**
  String get aiSharingOn;

  /// No description provided for @aiSharingOff.
  ///
  /// In en, this message translates to:
  /// **'Not allowed on this device'**
  String get aiSharingOff;

  /// No description provided for @aiSharingRequired.
  ///
  /// In en, this message translates to:
  /// **'To use this feature, enable data sharing with AI in Settings.'**
  String get aiSharingRequired;

  /// No description provided for @aiSharingSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your choice. Please try again.'**
  String get aiSharingSaveError;

  /// No description provided for @chatClearConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get chatClearConversation;

  /// No description provided for @chatClearPrompt.
  ///
  /// In en, this message translates to:
  /// **'Delete your chat history with {name}? Others can still see past messages. The conversation will reappear when there’s a new message.'**
  String chatClearPrompt(String name);

  /// No description provided for @chatClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the conversation. Please try again.'**
  String get chatClearFailed;

  /// No description provided for @chatMessageTeacher.
  ///
  /// In en, this message translates to:
  /// **'Message your teacher'**
  String get chatMessageTeacher;

  /// No description provided for @chatTeacherAction.
  ///
  /// In en, this message translates to:
  /// **'Message teacher'**
  String get chatTeacherAction;

  /// No description provided for @chatContacts.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get chatContacts;

  /// No description provided for @chatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learning with NexLingo'**
  String get chatSubtitle;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatEmpty;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a teacher from your courses to start a conversation.'**
  String get chatEmptyBody;

  /// No description provided for @chatNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No teachers available for messaging.'**
  String get chatNoContacts;

  /// No description provided for @chatComposer.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatComposer;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSend;

  /// No description provided for @chatAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get chatAttach;

  /// No description provided for @chatRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get chatRemoveImage;

  /// No description provided for @chatImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get chatImage;

  /// No description provided for @chatPreview.
  ///
  /// In en, this message translates to:
  /// **'Image preview'**
  String get chatPreview;

  /// No description provided for @chatSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get chatSending;

  /// No description provided for @chatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatSent;

  /// No description provided for @chatEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get chatEdit;

  /// No description provided for @chatEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get chatEdited;

  /// No description provided for @chatEditInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter between 1 and 2,000 characters.'**
  String get chatEditInvalid;

  /// No description provided for @chatDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get chatDelete;

  /// No description provided for @chatDeletePrompt.
  ///
  /// In en, this message translates to:
  /// **'This will remove the message and any attachments for everyone. You can’t undo this.'**
  String get chatDeletePrompt;

  /// No description provided for @chatDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message removed'**
  String get chatDeleted;

  /// No description provided for @chatReport.
  ///
  /// In en, this message translates to:
  /// **'Report message'**
  String get chatReport;

  /// No description provided for @chatReportPrompt.
  ///
  /// In en, this message translates to:
  /// **'NexLingo will open an email draft with the conversation and message IDs. Describe the issue and tap Send in your email app.'**
  String get chatReportPrompt;

  /// No description provided for @chatReportOpen.
  ///
  /// In en, this message translates to:
  /// **'Compose email'**
  String get chatReportOpen;

  /// No description provided for @chatReportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your email app. You can send your report to the address below.'**
  String get chatReportUnavailable;

  /// No description provided for @chatRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get chatRead;

  /// No description provided for @chatFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get chatFailed;

  /// No description provided for @chatUncertain.
  ///
  /// In en, this message translates to:
  /// **'Delivery not confirmed'**
  String get chatUncertain;

  /// No description provided for @chatNewMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chatNewMessages;

  /// No description provided for @chatReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This conversation is read-only. You can still view previous messages.'**
  String get chatReadOnly;

  /// No description provided for @chatPlanRequired.
  ///
  /// In en, this message translates to:
  /// **'Messaging requires an eligible Pro Max plan and course.'**
  String get chatPlanRequired;

  /// No description provided for @chatNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Messaging with this person is not currently available.'**
  String get chatNotAllowed;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation is unavailable.'**
  String get chatUnavailable;

  /// No description provided for @chatInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter up to 2,000 characters or attach an image, document, MP3 or MP4 up to 25 MB.'**
  String get chatInvalid;

  /// No description provided for @chatRateLimit.
  ///
  /// In en, this message translates to:
  /// **'You are sending too quickly. Please wait before trying again.'**
  String get chatRateLimit;

  /// No description provided for @chatConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Could not update messages. Please try again.'**
  String get chatConnectionError;

  /// No description provided for @chatConnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get chatConnecting;

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'Start your conversation'**
  String get chatNoMessages;

  /// No description provided for @chatLoadEarlier.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get chatLoadEarlier;

  /// No description provided for @chatLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get chatLoadMore;

  /// No description provided for @leagueTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly league'**
  String get leagueTitle;

  /// No description provided for @leaguePromotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion zone'**
  String get leaguePromotion;

  /// No description provided for @leagueDemotion.
  ///
  /// In en, this message translates to:
  /// **'Demotion zone'**
  String get leagueDemotion;

  /// No description provided for @leagueSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe zone'**
  String get leagueSafe;

  /// No description provided for @leagueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The league is currently unavailable.'**
  String get leagueUnavailable;

  /// No description provided for @leagueJoinHint.
  ///
  /// In en, this message translates to:
  /// **'Learn and earn XP to join this week\'s league.'**
  String get leagueJoinHint;

  /// No description provided for @leagueCohort.
  ///
  /// In en, this message translates to:
  /// **'{count} learners in the group'**
  String leagueCohort(int count);

  /// No description provided for @leaguePromoteSlots.
  ///
  /// In en, this message translates to:
  /// **'{count} promotion places'**
  String leaguePromoteSlots(int count);

  /// No description provided for @leagueDemoteSlots.
  ///
  /// In en, this message translates to:
  /// **'{count} demotion places'**
  String leagueDemoteSlots(int count);

  /// No description provided for @leagueMinimumXp.
  ///
  /// In en, this message translates to:
  /// **'At least {count} XP for promotion'**
  String leagueMinimumXp(int count);

  /// No description provided for @leaderboardNotifications.
  ///
  /// In en, this message translates to:
  /// **'Ranking notifications'**
  String get leaderboardNotifications;

  /// No description provided for @leaderboardEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get leaderboardEnable;

  /// No description provided for @leaderboardDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get leaderboardDisable;

  /// No description provided for @leaderboardUnranked.
  ///
  /// In en, this message translates to:
  /// **'Not ranked this period'**
  String get leaderboardUnranked;

  /// No description provided for @leaderboardPromoted.
  ///
  /// In en, this message translates to:
  /// **'You were promoted!'**
  String get leaderboardPromoted;

  /// No description provided for @leaderboardDemoted.
  ///
  /// In en, this message translates to:
  /// **'Demoted'**
  String get leaderboardDemoted;

  /// No description provided for @leaderboardStayed.
  ///
  /// In en, this message translates to:
  /// **'Stayed in tier'**
  String get leaderboardStayed;

  /// No description provided for @leaderboardGap.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pass the next rank'**
  String leaderboardGap(String amount);

  /// No description provided for @leaderboardResetSoon.
  ///
  /// In en, this message translates to:
  /// **'Less than an hour left'**
  String get leaderboardResetSoon;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardLeagueTab.
  ///
  /// In en, this message translates to:
  /// **'League'**
  String get leaderboardLeagueTab;

  /// No description provided for @leaderboardGlobalTab.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get leaderboardGlobalTab;

  /// No description provided for @leaderboardMetricLabel.
  ///
  /// In en, this message translates to:
  /// **'Rank by'**
  String get leaderboardMetricLabel;

  /// No description provided for @leaderboardMetricXp.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get leaderboardMetricXp;

  /// No description provided for @leaderboardMetricStudyTime.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get leaderboardMetricStudyTime;

  /// No description provided for @leaderboardPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get leaderboardPeriodLabel;

  /// No description provided for @leaderboardPeriodDaily.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get leaderboardPeriodDaily;

  /// No description provided for @leaderboardPeriodWeekly.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get leaderboardPeriodWeekly;

  /// No description provided for @leaderboardPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get leaderboardPeriodMonthly;

  /// No description provided for @leaderboardPeriodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get leaderboardPeriodAllTime;

  /// No description provided for @leaderboardYourRank.
  ///
  /// In en, this message translates to:
  /// **'Your rank'**
  String get leaderboardYourRank;

  /// No description provided for @leaderboardParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count} participants'**
  String leaderboardParticipants(int count);

  /// No description provided for @leaderboardTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Top rankings'**
  String get leaderboardTopTitle;

  /// No description provided for @leaderboardAroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Around you'**
  String get leaderboardAroundTitle;

  /// No description provided for @leaderboardPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get leaderboardPreviousWeek;

  /// No description provided for @leagueResultTitle.
  ///
  /// In en, this message translates to:
  /// **'League results'**
  String get leagueResultTitle;

  /// No description provided for @leagueNoResultYet.
  ///
  /// In en, this message translates to:
  /// **'No weekly league result yet.'**
  String get leagueNoResultYet;

  /// No description provided for @leaderboardVisibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Show my ranking publicly'**
  String get leaderboardVisibilityLabel;

  /// No description provided for @leaderboardHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'You are hidden from leaderboards'**
  String get leaderboardHiddenTitle;

  /// No description provided for @leaderboardHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on visibility in settings to participate and view your rank.'**
  String get leaderboardHiddenBody;

  /// No description provided for @leaderboardNotParticipatingTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not joined the league'**
  String get leaderboardNotParticipatingTitle;

  /// No description provided for @leaderboardNoResults.
  ///
  /// In en, this message translates to:
  /// **'No ranking data yet'**
  String get leaderboardNoResults;

  /// No description provided for @leaderboardNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Keep learning to appear on the leaderboard.'**
  String get leaderboardNoResultsBody;

  /// No description provided for @leaderboardLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard.'**
  String get leaderboardLoadError;

  /// No description provided for @leaderboardRetryBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get leaderboardRetryBody;

  /// No description provided for @leaderboardAnonymous.
  ///
  /// In en, this message translates to:
  /// **'NexLingo learner'**
  String get leaderboardAnonymous;

  /// No description provided for @leaderboardUnknownTier.
  ///
  /// In en, this message translates to:
  /// **'League'**
  String get leaderboardUnknownTier;

  /// No description provided for @leaderboardUnknownZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get leaderboardUnknownZone;

  /// No description provided for @leaderboardNoReset.
  ///
  /// In en, this message translates to:
  /// **'No reset time available'**
  String get leaderboardNoReset;

  /// No description provided for @leaderboardResetting.
  ///
  /// In en, this message translates to:
  /// **'Updating results'**
  String get leaderboardResetting;

  /// No description provided for @leaderboardPeriodActive.
  ///
  /// In en, this message translates to:
  /// **'Results for the selected period'**
  String get leaderboardPeriodActive;

  /// No description provided for @leaderboardResetsIn.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h remaining'**
  String leaderboardResetsIn(int days, int hours);

  /// No description provided for @leaderboardTierBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get leaderboardTierBronze;

  /// No description provided for @leaderboardTierSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get leaderboardTierSilver;

  /// No description provided for @leaderboardTierGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get leaderboardTierGold;

  /// No description provided for @leaderboardTierSapphire.
  ///
  /// In en, this message translates to:
  /// **'Sapphire'**
  String get leaderboardTierSapphire;

  /// No description provided for @leaderboardTierDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get leaderboardTierDiamond;

  /// No description provided for @roadmapHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Roadmap history'**
  String get roadmapHistoryTitle;

  /// No description provided for @roadmapHistoryDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Roadmap details'**
  String get roadmapHistoryDetailTitle;

  /// No description provided for @roadmapHistoryCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get roadmapHistoryCurrent;

  /// No description provided for @roadmapHistoryCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String roadmapHistoryCreatedAt(String date);

  /// No description provided for @roadmapHistoryContents.
  ///
  /// In en, this message translates to:
  /// **'Roadmap content'**
  String get roadmapHistoryContents;

  /// No description provided for @roadmapHistoryLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String roadmapHistoryLevel(String level);

  /// No description provided for @roadmapStageModulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Modules in this stage'**
  String get roadmapStageModulesTitle;

  /// No description provided for @roadmapVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Roadmap version {version}'**
  String roadmapVersionLabel(int version);

  /// No description provided for @roadmapHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No roadmap history yet.'**
  String get roadmapHistoryEmpty;

  /// No description provided for @profilePhotoPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access was not granted. Tap the picture button to try again.'**
  String get profilePhotoPermissionDenied;

  /// No description provided for @profilePhotoPermissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Photo access is unavailable. Allow photo access for NexLingo in your device Settings, then try again.'**
  String get profilePhotoPermissionBlocked;

  /// No description provided for @profileAvatar.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get profileAvatar;

  /// No description provided for @profileChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change picture'**
  String get profileChangeAvatar;

  /// No description provided for @profileImageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an image up to 5 MB. Save to apply.'**
  String get profileImageHint;

  /// No description provided for @profileImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose an image no larger than 5 MB.'**
  String get profileImageTooLarge;

  /// No description provided for @profileImageInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a supported image. Please choose another picture.'**
  String get profileImageInvalid;

  /// No description provided for @profileImageSelectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the picture. Please try again.'**
  String get profileImageSelectionFailed;

  /// No description provided for @profileImagePickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The photo picker is not available in this installation. Update the app and try again.'**
  String get profileImagePickerUnavailable;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit information'**
  String get profileEdit;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get profilePhone;

  /// No description provided for @profilePhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneShort;

  /// No description provided for @profileAccountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get profileAccountInformation;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get profileNameRequired;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your information. Please try again.'**
  String get profileLoadFailed;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your information. Your changes are still here.'**
  String get profileSaveFailed;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Personal information updated.'**
  String get profileSaved;

  /// No description provided for @profileDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get profileDiscardTitle;

  /// No description provided for @profileDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes have not been saved.'**
  String get profileDiscardMessage;

  /// No description provided for @profileDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get profileDiscard;

  /// No description provided for @profileKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get profileKeepEditing;

  /// No description provided for @ipaScoreNotRated.
  ///
  /// In en, this message translates to:
  /// **'Not classified'**
  String get ipaScoreNotRated;

  /// No description provided for @ipaScoreExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get ipaScoreExcellent;

  /// No description provided for @ipaScoreGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ipaScoreGood;

  /// No description provided for @ipaScoreFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ipaScoreFair;

  /// No description provided for @ipaScorePoor.
  ///
  /// In en, this message translates to:
  /// **'Needs improvement'**
  String get ipaScorePoor;

  /// No description provided for @ipaScoreOther.
  ///
  /// In en, this message translates to:
  /// **'Other assessment: {value}'**
  String ipaScoreOther(String value);

  /// No description provided for @ipaErrorNone.
  ///
  /// In en, this message translates to:
  /// **'No pronunciation error'**
  String get ipaErrorNone;

  /// No description provided for @ipaErrorMispronunciation.
  ///
  /// In en, this message translates to:
  /// **'Mispronunciation'**
  String get ipaErrorMispronunciation;

  /// No description provided for @ipaErrorOmission.
  ///
  /// In en, this message translates to:
  /// **'Missing sound'**
  String get ipaErrorOmission;

  /// No description provided for @ipaErrorInsertion.
  ///
  /// In en, this message translates to:
  /// **'Extra sound'**
  String get ipaErrorInsertion;

  /// No description provided for @ipaErrorSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substituted sound'**
  String get ipaErrorSubstitution;

  /// No description provided for @ipaErrorOther.
  ///
  /// In en, this message translates to:
  /// **'Other feedback: {value}'**
  String ipaErrorOther(String value);

  /// No description provided for @goalOtherText.
  ///
  /// In en, this message translates to:
  /// **'Tell us more about your goal (optional)'**
  String get goalOtherText;

  /// No description provided for @ipaPracticeSyllableScores.
  ///
  /// In en, this message translates to:
  /// **'Syllables'**
  String get ipaPracticeSyllableScores;

  /// No description provided for @ipaExpectedSound.
  ///
  /// In en, this message translates to:
  /// **'Expected sound'**
  String get ipaExpectedSound;

  /// No description provided for @ipaRecognizedSound.
  ///
  /// In en, this message translates to:
  /// **'Recognized sound'**
  String get ipaRecognizedSound;

  /// No description provided for @ipaRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation assessment is busy. Please try again later.'**
  String get ipaRateLimited;

  /// No description provided for @ipaRetryAfter.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds} seconds.'**
  String ipaRetryAfter(int seconds);

  /// No description provided for @finalAssessmentAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust next roadmap'**
  String get finalAssessmentAdjust;

  /// No description provided for @finalAssessmentDefaults.
  ///
  /// In en, this message translates to:
  /// **'Optional: leave fields empty to use the recommended roadmap.'**
  String get finalAssessmentDefaults;

  /// No description provided for @finalAssessmentTarget.
  ///
  /// In en, this message translates to:
  /// **'Target CEFR (optional)'**
  String get finalAssessmentTarget;

  /// No description provided for @finalAssessmentMinutesRange.
  ///
  /// In en, this message translates to:
  /// **'Enter 5–120 minutes per day.'**
  String get finalAssessmentMinutesRange;

  /// No description provided for @finalAssessmentSkipped.
  ///
  /// In en, this message translates to:
  /// **'This assessment was skipped. No new test comparison is available.'**
  String get finalAssessmentSkipped;

  /// No description provided for @finalAssessmentPlacementSkipped.
  ///
  /// In en, this message translates to:
  /// **'The placement test was skipped. There is no starting CEFR to compare.'**
  String get finalAssessmentPlacementSkipped;

  /// No description provided for @finalAssessmentNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not assessed in this test'**
  String get finalAssessmentNotTested;

  /// No description provided for @finalAssessmentLowEvidence.
  ///
  /// In en, this message translates to:
  /// **'Limited evidence — this result needs more practice data.'**
  String get finalAssessmentLowEvidence;

  /// No description provided for @authOtpIncorrect.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Check your email and try again.'**
  String get authOtpIncorrect;

  /// No description provided for @authOtpAttemptsExceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Request a new code when available.'**
  String get authOtpAttemptsExceeded;

  /// No description provided for @authRegistrationExpired.
  ///
  /// In en, this message translates to:
  /// **'Your registration has expired. Submit the registration form again.'**
  String get authRegistrationExpired;

  /// No description provided for @authEmailExists.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Log in or reset your password.'**
  String get authEmailExists;

  /// No description provided for @authPhoneExists.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered. Use another number.'**
  String get authPhoneExists;

  /// No description provided for @finalAssessmentTitle.
  ///
  /// In en, this message translates to:
  /// **'End-of-roadmap assessment'**
  String get finalAssessmentTitle;

  /// No description provided for @finalAssessmentJourney.
  ///
  /// In en, this message translates to:
  /// **'Roadmap report'**
  String get finalAssessmentJourney;

  /// No description provided for @finalAssessmentMilestone.
  ///
  /// In en, this message translates to:
  /// **'You completed your roadmap!'**
  String get finalAssessmentMilestone;

  /// No description provided for @finalAssessmentIntro.
  ///
  /// In en, this message translates to:
  /// **'Look back on what you have learned and discover your next step.'**
  String get finalAssessmentIntro;

  /// No description provided for @finalAssessmentResumeHint.
  ///
  /// In en, this message translates to:
  /// **'You can leave and continue later. Submitted answers are saved to your assessment session.'**
  String get finalAssessmentResumeHint;

  /// No description provided for @finalAssessmentStart.
  ///
  /// In en, this message translates to:
  /// **'Start assessment'**
  String get finalAssessmentStart;

  /// No description provided for @finalAssessmentContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue assessment'**
  String get finalAssessmentContinue;

  /// No description provided for @finalAssessmentLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get finalAssessmentLater;

  /// No description provided for @finalAssessmentResults.
  ///
  /// In en, this message translates to:
  /// **'View progress results'**
  String get finalAssessmentResults;

  /// No description provided for @finalAssessmentPending.
  ///
  /// In en, this message translates to:
  /// **'Preparing your roadmap report'**
  String get finalAssessmentPending;

  /// No description provided for @finalAssessmentPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your report will appear here when it’s ready.'**
  String get finalAssessmentPendingBody;

  /// No description provided for @finalAssessmentWaitLonger.
  ///
  /// In en, this message translates to:
  /// **'Your report is still being prepared. Refresh the status or come back later.'**
  String get finalAssessmentWaitLonger;

  /// No description provided for @finalAssessmentGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create a new roadmap'**
  String get finalAssessmentGenerate;

  /// No description provided for @finalReportWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get finalReportWeeks;

  /// No description provided for @finalReportDays.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get finalReportDays;

  /// No description provided for @finalReportMinutes.
  ///
  /// In en, this message translates to:
  /// **'Study minutes'**
  String get finalReportMinutes;

  /// No description provided for @finalReportActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get finalReportActivities;

  /// No description provided for @finalReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Skill details'**
  String get finalReportDetails;

  /// No description provided for @finalReportTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get finalReportTarget;

  /// No description provided for @finalReportPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice score'**
  String get finalReportPractice;

  /// No description provided for @finalAssessmentGenerating.
  ///
  /// In en, this message translates to:
  /// **'Preparing your next roadmap'**
  String get finalAssessmentGenerating;

  /// No description provided for @finalAssessmentOpenRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Explore new roadmap'**
  String get finalAssessmentOpenRoadmap;

  /// No description provided for @finalAssessmentNotEligible.
  ///
  /// In en, this message translates to:
  /// **'An assessment is not available yet. Continue learning on your roadmap.'**
  String get finalAssessmentNotEligible;

  /// No description provided for @finalAssessmentError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the assessment status. Please refresh and try again.'**
  String get finalAssessmentError;

  /// No description provided for @finalAssessmentCompletionUncertain.
  ///
  /// In en, this message translates to:
  /// **'Your submission may still be processing. Refresh to check your report without submitting it again.'**
  String get finalAssessmentCompletionUncertain;

  /// No description provided for @finalAssessmentRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get finalAssessmentRefresh;

  /// No description provided for @finalAssessmentBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get finalAssessmentBefore;

  /// No description provided for @finalAssessmentAfter.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get finalAssessmentAfter;

  /// No description provided for @finalAssessmentSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get finalAssessmentSkills;

  /// No description provided for @finalAssessmentOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get finalAssessmentOverview;

  /// No description provided for @finalAssessmentStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get finalAssessmentStrengths;

  /// No description provided for @finalAssessmentWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Areas to improve'**
  String get finalAssessmentWeaknesses;

  /// No description provided for @finalAssessmentFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get finalAssessmentFeedback;

  /// No description provided for @finalAssessmentFocus.
  ///
  /// In en, this message translates to:
  /// **'Recommended focus'**
  String get finalAssessmentFocus;

  /// No description provided for @finalAssessmentComplete.
  ///
  /// In en, this message translates to:
  /// **'Finish assessment'**
  String get finalAssessmentComplete;

  /// No description provided for @gameSoundMute.
  ///
  /// In en, this message translates to:
  /// **'Mute game sounds'**
  String get gameSoundMute;

  /// No description provided for @gameCorrectStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} correct in a row!'**
  String gameCorrectStreak(int count);

  /// No description provided for @gameSoundUnmute.
  ///
  /// In en, this message translates to:
  /// **'Turn on game sounds'**
  String get gameSoundUnmute;

  /// No description provided for @gameSoundSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the sound setting. Please try again.'**
  String get gameSoundSaveError;

  /// No description provided for @classroomTitle.
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get classroomTitle;

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// No description provided for @coursesLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get coursesLearning;

  /// No description provided for @coursesPendingShort.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get coursesPendingShort;

  /// No description provided for @coursesExploreShort.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get coursesExploreShort;

  /// No description provided for @coursesRequests.
  ///
  /// In en, this message translates to:
  /// **'Enrollment requests'**
  String get coursesRequests;

  /// No description provided for @coursesContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get coursesContinue;

  /// No description provided for @coursesEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get coursesEnded;

  /// No description provided for @coursesIntro.
  ///
  /// In en, this message translates to:
  /// **'Manage your courses and keep learning'**
  String get coursesIntro;

  /// No description provided for @coursesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join, follow and discover courses that suit you.'**
  String get coursesSubtitle;

  /// No description provided for @coursesRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Sent: {date}'**
  String coursesRequestedOn(String date);

  /// No description provided for @chatProMaxEntry.
  ///
  /// In en, this message translates to:
  /// **'Explore Pro Max messaging'**
  String get chatProMaxEntry;

  /// No description provided for @classroomDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Course details'**
  String get classroomDetailTitle;

  /// No description provided for @classroomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Courses, assignments and learning materials'**
  String get classroomSubtitle;

  /// No description provided for @classroomEmpty.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get classroomEmpty;

  /// No description provided for @classroomEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your courses will appear here when a teacher approves your request or adds you.'**
  String get classroomEmptyBody;

  /// No description provided for @classroomSyllabus.
  ///
  /// In en, this message translates to:
  /// **'Course roadmap'**
  String get classroomSyllabus;

  /// No description provided for @classroomMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get classroomMaterials;

  /// No description provided for @classroomNoSyllabus.
  ///
  /// In en, this message translates to:
  /// **'No lessons published yet'**
  String get classroomNoSyllabus;

  /// No description provided for @classroomNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials published yet'**
  String get classroomNoMaterials;

  /// No description provided for @classroomOpen.
  ///
  /// In en, this message translates to:
  /// **'Open material'**
  String get classroomOpen;

  /// No description provided for @classroomTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get classroomTeacher;

  /// No description provided for @classroomWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get classroomWeek;

  /// No description provided for @classroomActivityCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String classroomActivityCount(int count);

  /// No description provided for @classroomLearningContent.
  ///
  /// In en, this message translates to:
  /// **'Learning content'**
  String get classroomLearningContent;

  /// No description provided for @classroomOpenActivity.
  ///
  /// In en, this message translates to:
  /// **'Open lesson'**
  String get classroomOpenActivity;

  /// No description provided for @classroomLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your course. Please try again.'**
  String get classroomLoadError;

  /// No description provided for @classroomAccessLost.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this course. Please contact your teacher.'**
  String get classroomAccessLost;

  /// No description provided for @classroomInactive.
  ///
  /// In en, this message translates to:
  /// **'This course is no longer active.'**
  String get classroomInactive;

  /// No description provided for @classroomPlanRequired.
  ///
  /// In en, this message translates to:
  /// **'Your plan does not meet this course\'s requirements.'**
  String get classroomPlanRequired;

  /// No description provided for @classroomMaterialMissing.
  ///
  /// In en, this message translates to:
  /// **'This material is no longer available.'**
  String get classroomMaterialMissing;

  /// No description provided for @classroomMaterialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The material could not be downloaded. Please try again later.'**
  String get classroomMaterialUnavailable;

  /// No description provided for @classroomViewerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This file type is not supported or no compatible viewer is installed.'**
  String get classroomViewerUnavailable;

  /// No description provided for @classroomSeeAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get classroomSeeAll;

  /// No description provided for @classroomSelectedMaterial.
  ///
  /// In en, this message translates to:
  /// **'Selected material'**
  String get classroomSelectedMaterial;

  /// No description provided for @classroomDates.
  ///
  /// In en, this message translates to:
  /// **'Course dates'**
  String get classroomDates;

  /// No description provided for @classroomRelatedTopics.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary topics'**
  String get classroomRelatedTopics;

  /// No description provided for @classroomAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attached material'**
  String get classroomAttachment;

  /// No description provided for @classroomMembership.
  ///
  /// In en, this message translates to:
  /// **'Enrolled courses'**
  String get classroomMembership;

  /// No description provided for @classroomOtherFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get classroomOtherFile;

  /// No description provided for @classroomNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Course unavailable'**
  String get classroomNotAvailable;

  /// No description provided for @homeCoursePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore courses'**
  String get homeCoursePromoTitle;

  /// No description provided for @homeCoursePromoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn with teachers, practice along a structured roadmap, and build skills every day.'**
  String get homeCoursePromoSubtitle;

  /// No description provided for @homeCoursePromoCta.
  ///
  /// In en, this message translates to:
  /// **'Explore now'**
  String get homeCoursePromoCta;

  /// No description provided for @classroomExploreTab.
  ///
  /// In en, this message translates to:
  /// **'Explore courses'**
  String get classroomExploreTab;

  /// No description provided for @classroomMyCoursesTab.
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get classroomMyCoursesTab;

  /// No description provided for @classroomRequestsTab.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get classroomRequestsTab;

  /// No description provided for @classroomExploreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No available courses'**
  String get classroomExploreEmpty;

  /// No description provided for @classroomExploreEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New courses will appear here.'**
  String get classroomExploreEmptyBody;

  /// No description provided for @classroomAssignmentComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get classroomAssignmentComingSoon;

  /// No description provided for @classroomLiveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get classroomLiveCancelled;

  /// No description provided for @classroomLiveNotStarted.
  ///
  /// In en, this message translates to:
  /// **'You can join from 15 minutes before the session starts.'**
  String get classroomLiveNotStarted;

  /// No description provided for @dailyGoalOptionsChanged.
  ///
  /// In en, this message translates to:
  /// **'Goal options have changed. Please select your daily XP goal again.'**
  String get dailyGoalOptionsChanged;

  /// No description provided for @classroomUpgradeCta.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get classroomUpgradeCta;

  /// No description provided for @classroomRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No enrollment requests'**
  String get classroomRequestsEmpty;

  /// No description provided for @classroomRequestsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your course enrollment requests will appear here.'**
  String get classroomRequestsEmptyBody;

  /// No description provided for @classroomRequestEnroll.
  ///
  /// In en, this message translates to:
  /// **'Request enrollment'**
  String get classroomRequestEnroll;

  /// No description provided for @classroomRequestWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get classroomRequestWaitlist;

  /// No description provided for @classroomRequestCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get classroomRequestCancel;

  /// No description provided for @classroomRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get classroomRequestPending;

  /// No description provided for @classroomRequestWaitlisted.
  ///
  /// In en, this message translates to:
  /// **'Waitlisted'**
  String get classroomRequestWaitlisted;

  /// No description provided for @classroomRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get classroomRequestApproved;

  /// No description provided for @classroomRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get classroomRequestRejected;

  /// No description provided for @classroomRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get classroomRequestCancelled;

  /// No description provided for @classroomRequestMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message to teacher (optional, max 500 chars)'**
  String get classroomRequestMessageHint;

  /// No description provided for @classroomRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get classroomRequestSend;

  /// No description provided for @classroomRequestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Enrollment request submitted.'**
  String get classroomRequestSuccess;

  /// No description provided for @classroomRequestCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Enrollment request cancelled.'**
  String get classroomRequestCancelSuccess;

  /// No description provided for @classroomSeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String classroomSeatsLeft(int count);

  /// No description provided for @classroomFull.
  ///
  /// In en, this message translates to:
  /// **'Course full'**
  String get classroomFull;

  /// No description provided for @classroomRoadmapTab.
  ///
  /// In en, this message translates to:
  /// **'Course roadmap'**
  String get classroomRoadmapTab;

  /// No description provided for @classroomAssignmentsTab.
  ///
  /// In en, this message translates to:
  /// **'Course assignments'**
  String get classroomAssignmentsTab;

  /// No description provided for @classroomLeaderboardTab.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get classroomLeaderboardTab;

  /// No description provided for @classroomReviewsTab.
  ///
  /// In en, this message translates to:
  /// **'Teacher reviews'**
  String get classroomReviewsTab;

  /// No description provided for @classroomAlumniBanner.
  ///
  /// In en, this message translates to:
  /// **'This course has ended. You are viewing in Alumni mode.'**
  String get classroomAlumniBanner;

  /// No description provided for @classroomJoinLive.
  ///
  /// In en, this message translates to:
  /// **'Join live session'**
  String get classroomJoinLive;

  /// No description provided for @classroomLiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Online lessons'**
  String get classroomLiveSessions;

  /// No description provided for @classroomNoLiveSessions.
  ///
  /// In en, this message translates to:
  /// **'No online lessons yet.'**
  String get classroomNoLiveSessions;

  /// No description provided for @classroomLiveSessionsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh online lessons'**
  String get classroomLiveSessionsRefresh;

  /// No description provided for @classroomLiveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get classroomLiveUpcoming;

  /// No description provided for @classroomLiveOngoing.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get classroomLiveOngoing;

  /// No description provided for @classroomLiveEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get classroomLiveEnded;

  /// No description provided for @classroomAttendanceAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get classroomAttendanceAttended;

  /// No description provided for @classroomAttendanceLate.
  ///
  /// In en, this message translates to:
  /// **'Joined late'**
  String get classroomAttendanceLate;

  /// No description provided for @classroomStudyMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} study mins'**
  String classroomStudyMinutes(int minutes);

  /// No description provided for @classroomLeaderboardWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get classroomLeaderboardWeek;

  /// No description provided for @classroomLeaderboardCourse.
  ///
  /// In en, this message translates to:
  /// **'Full course'**
  String get classroomLeaderboardCourse;

  /// No description provided for @classroomLeaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No leaderboard data yet'**
  String get classroomLeaderboardEmpty;

  /// No description provided for @classroomReviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No teacher reviews yet'**
  String get classroomReviewsEmpty;

  /// No description provided for @classroomExtensionRequest.
  ///
  /// In en, this message translates to:
  /// **'Request extension'**
  String get classroomExtensionRequest;

  /// No description provided for @classroomExtensionPending.
  ///
  /// In en, this message translates to:
  /// **'Extension pending'**
  String get classroomExtensionPending;

  /// No description provided for @classroomExtensionApproved.
  ///
  /// In en, this message translates to:
  /// **'Extension approved'**
  String get classroomExtensionApproved;

  /// No description provided for @classroomExtensionRejected.
  ///
  /// In en, this message translates to:
  /// **'Extension rejected'**
  String get classroomExtensionRejected;

  /// No description provided for @classroomExtensionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for extension'**
  String get classroomExtensionReasonHint;

  /// No description provided for @classroomExtensionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Extension request sent.'**
  String get classroomExtensionSuccess;

  /// No description provided for @classroomErrorPlanRequired.
  ///
  /// In en, this message translates to:
  /// **'A PREMIUM/MAX plan or matching CEFR level is required for this course.'**
  String get classroomErrorPlanRequired;

  /// No description provided for @classroomErrorNotEnrolling.
  ///
  /// In en, this message translates to:
  /// **'Enrollment for this course is currently closed.'**
  String get classroomErrorNotEnrolling;

  /// No description provided for @classroomErrorAlreadyEnrolled.
  ///
  /// In en, this message translates to:
  /// **'You are already enrolled in this course.'**
  String get classroomErrorAlreadyEnrolled;

  /// No description provided for @classroomErrorDuplicateRequest.
  ///
  /// In en, this message translates to:
  /// **'You have already submitted an enrollment request for this course.'**
  String get classroomErrorDuplicateRequest;

  /// No description provided for @classroomErrorRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Enrollment request not found.'**
  String get classroomErrorRequestNotFound;

  /// No description provided for @classroomErrorRequestProcessed.
  ///
  /// In en, this message translates to:
  /// **'This request has already been processed.'**
  String get classroomErrorRequestProcessed;

  /// No description provided for @classroomErrorCourseEnded.
  ///
  /// In en, this message translates to:
  /// **'This course has ended and no longer accepts this action.'**
  String get classroomErrorCourseEnded;

  /// No description provided for @classroomErrorLiveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This live session is not ready or has no meeting link.'**
  String get classroomErrorLiveUnavailable;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authCheckEmailTitle;

  /// No description provided for @authCheckSpamHint.
  ///
  /// In en, this message translates to:
  /// **'Email may take a few minutes to arrive. Please check your spam folder too.'**
  String get authCheckSpamHint;

  /// No description provided for @authReturnToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get authReturnToLogin;

  /// No description provided for @authEmailRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait before trying again.'**
  String get authEmailRateLimited;

  /// No description provided for @authEmailWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait to try again'**
  String get authEmailWait;

  /// No description provided for @registerNameLength.
  ///
  /// In en, this message translates to:
  /// **'Use 2 to 100 characters for your name.'**
  String get registerNameLength;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to receive a six-digit verification code.'**
  String get forgotPasswordDescription;

  /// No description provided for @forgotPasswordSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get forgotPasswordSendLink;

  /// No description provided for @authOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authOtpTitle;

  /// No description provided for @authRegisterOtpDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code sent to your email to finish creating your account.'**
  String get authRegisterOtpDescription;

  /// No description provided for @authResetOtpDescription.
  ///
  /// In en, this message translates to:
  /// **'If this email is linked to an account, a six-digit code has been sent. Check your inbox and spam folder.'**
  String get authResetOtpDescription;

  /// No description provided for @authOtpLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authOtpLabel;

  /// No description provided for @authOtpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authOtpVerify;

  /// No description provided for @authOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter all six digits.'**
  String get authOtpInvalid;

  /// No description provided for @authOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one.'**
  String get authOtpExpired;

  /// No description provided for @authOtpExpires.
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String authOtpExpires(String time);

  /// No description provided for @authOtpResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authOtpResend;

  /// No description provided for @registrationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get registrationSuccessTitle;

  /// No description provided for @registrationSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Log in to start your learning journey.'**
  String get registrationSuccessDescription;

  /// No description provided for @authOtpResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String authOtpResendIn(String time);

  /// No description provided for @authOtpSending.
  ///
  /// In en, this message translates to:
  /// **'Sending code...'**
  String get authOtpSending;

  /// No description provided for @authOtpEditEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get authOtpEditEmail;

  /// No description provided for @authOtpFailed.
  ///
  /// In en, this message translates to:
  /// **'The code could not be verified. Check the latest code; it may be incorrect, expired or already used.'**
  String get authOtpFailed;

  /// No description provided for @authOtpResendFailed.
  ///
  /// In en, this message translates to:
  /// **'The new code could not be sent. Please try again.'**
  String get authOtpResendFailed;

  /// No description provided for @authOtpNewCode.
  ///
  /// In en, this message translates to:
  /// **'Request a new code'**
  String get authOtpNewCode;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get authResetTitle;

  /// No description provided for @authPasswordRules.
  ///
  /// In en, this message translates to:
  /// **'Use 8-72 characters with uppercase and lowercase letters, a number and a special character (@#\$%^&+=!). No spaces.'**
  String get authPasswordRules;

  /// No description provided for @authResetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get authResetSubmit;

  /// No description provided for @authResetExpired.
  ///
  /// In en, this message translates to:
  /// **'Your verification has expired. Request a new code to continue.'**
  String get authResetExpired;

  /// No description provided for @authResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Your password has not been changed. Try again or request a new code if your verification is no longer valid.'**
  String get authResetFailed;

  /// No description provided for @authResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with your new password.'**
  String get authResetSuccess;

  /// No description provided for @forgotPasswordEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'If this email belongs to an eligible account, enter the six-digit code to verify it, then set your new password.'**
  String get forgotPasswordEmailDescription;

  /// No description provided for @forgotPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to send a verification code. Check your connection and try again.'**
  String get forgotPasswordFailed;

  /// No description provided for @rlgLevelFilter.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get rlgLevelFilter;

  /// No description provided for @rlgGrammarFilter.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get rlgGrammarFilter;

  /// No description provided for @practiceReadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Read and understand'**
  String get practiceReadingDescription;

  /// No description provided for @practiceListeningDescription.
  ///
  /// In en, this message translates to:
  /// **'Listen for key ideas'**
  String get practiceListeningDescription;

  /// No description provided for @practiceGrammarDescription.
  ///
  /// In en, this message translates to:
  /// **'Build clear, correct sentences'**
  String get practiceGrammarDescription;

  /// No description provided for @rlgQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get rlgQuestions;

  /// No description provided for @rlgQuestionAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get rlgQuestionAnswered;

  /// No description provided for @rlgQuestionNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get rlgQuestionNotAnswered;

  /// No description provided for @speakingRetryExhausted.
  ///
  /// In en, this message translates to:
  /// **'This session cannot be retried. Return to practice to start a new session.'**
  String get speakingRetryExhausted;

  /// No description provided for @rlgFirstAttempt.
  ///
  /// In en, this message translates to:
  /// **'The first submission counts toward this assignment.'**
  String get rlgFirstAttempt;

  /// No description provided for @assignmentNewSession.
  ///
  /// In en, this message translates to:
  /// **'This session began before the assignment. Start a new session for this assignment.'**
  String get assignmentNewSession;

  /// No description provided for @rlgReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get rlgReading;

  /// No description provided for @rlgListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get rlgListening;

  /// No description provided for @rlgGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get rlgGrammar;

  /// No description provided for @rlgPracticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read, listen and use English'**
  String get rlgPracticeSubtitle;

  /// No description provided for @rlgAllLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get rlgAllLevels;

  /// No description provided for @rlgAllGrammar.
  ///
  /// In en, this message translates to:
  /// **'All grammar points'**
  String get rlgAllGrammar;

  /// No description provided for @rlgCatalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching exercises yet'**
  String get rlgCatalogEmpty;

  /// No description provided for @rlgHistory.
  ///
  /// In en, this message translates to:
  /// **'Practice history'**
  String get rlgHistory;

  /// No description provided for @rlgHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No submitted attempts yet'**
  String get rlgHistoryEmpty;

  /// No description provided for @rlgMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get rlgMore;

  /// No description provided for @rlgSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get rlgSubmit;

  /// No description provided for @rlgSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit this exercise?'**
  String get rlgSubmitTitle;

  /// No description provided for @rlgSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'You can review your answers before submitting. Results and explanations appear after grading.'**
  String get rlgSubmitBody;

  /// No description provided for @rlgCancel.
  ///
  /// In en, this message translates to:
  /// **'Review answers'**
  String get rlgCancel;

  /// No description provided for @rlgQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String rlgQuestion(int number);

  /// No description provided for @rlgAnswered.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} answered'**
  String rlgAnswered(int done, int total);

  /// No description provided for @rlgUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered questions'**
  String get rlgUnanswered;

  /// No description provided for @rlgAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your answer'**
  String get rlgAnswerHint;

  /// No description provided for @rlgCorrectionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the replacement word or phrase'**
  String get rlgCorrectionHint;

  /// No description provided for @rlgOrdering.
  ///
  /// In en, this message translates to:
  /// **'Build the sentence'**
  String get rlgOrdering;

  /// No description provided for @rlgMatching.
  ///
  /// In en, this message translates to:
  /// **'Match the pairs'**
  String get rlgMatching;

  /// No description provided for @rlgTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get rlgTrue;

  /// No description provided for @rlgFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get rlgFalse;

  /// No description provided for @rlgNotGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get rlgNotGiven;

  /// No description provided for @rlgRule.
  ///
  /// In en, this message translates to:
  /// **'Rule summary'**
  String get rlgRule;

  /// No description provided for @rlgPassage.
  ///
  /// In en, this message translates to:
  /// **'Reading passage'**
  String get rlgPassage;

  /// No description provided for @rlgListeningCount.
  ///
  /// In en, this message translates to:
  /// **'Played {count} times · Recommended: {recommended}'**
  String rlgListeningCount(int count, int recommended);

  /// No description provided for @rlgListenLimit.
  ///
  /// In en, this message translates to:
  /// **'This exercise has reached the API limit of 100 listens.'**
  String get rlgListenLimit;

  /// No description provided for @rlgAudioError.
  ///
  /// In en, this message translates to:
  /// **'Audio could not play. Try again when your connection is stable.'**
  String get rlgAudioError;

  /// No description provided for @rlgPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get rlgPlay;

  /// No description provided for @rlgPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get rlgPause;

  /// No description provided for @rlgReplayAudio.
  ///
  /// In en, this message translates to:
  /// **'Replay from the beginning'**
  String get rlgReplayAudio;

  /// No description provided for @rlgResults.
  ///
  /// In en, this message translates to:
  /// **'Exercise results'**
  String get rlgResults;

  /// No description provided for @rlgAnswerReview.
  ///
  /// In en, this message translates to:
  /// **'Answer review'**
  String get rlgAnswerReview;

  /// No description provided for @rlgCorrectStatus.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get rlgCorrectStatus;

  /// No description provided for @rlgReviewNeeded.
  ///
  /// In en, this message translates to:
  /// **'Review needed'**
  String get rlgReviewNeeded;

  /// No description provided for @rlgCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total} correct'**
  String rlgCorrectCount(int correct, int total);

  /// No description provided for @rlgDuration.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String rlgDuration(int seconds);

  /// No description provided for @rlgSelected.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get rlgSelected;

  /// No description provided for @rlgExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected answer'**
  String get rlgExpected;

  /// No description provided for @rlgExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get rlgExplanation;

  /// No description provided for @rlgTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get rlgTranscript;

  /// No description provided for @rlgReplay.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rlgReplay;

  /// No description provided for @rlgDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rlgDone;

  /// No description provided for @rlgPending.
  ///
  /// In en, this message translates to:
  /// **'No result received yet. Your answers are frozen so they can be safely sent again.'**
  String get rlgPending;

  /// No description provided for @rlgRetrySubmit.
  ///
  /// In en, this message translates to:
  /// **'Retry submission'**
  String get rlgRetrySubmit;

  /// No description provided for @rlgLinkPending.
  ///
  /// In en, this message translates to:
  /// **'Your exercise is graded. The teacher assignment is awaiting submission confirmation.'**
  String get rlgLinkPending;

  /// No description provided for @rlgLinkRetry.
  ///
  /// In en, this message translates to:
  /// **'Submit assignment'**
  String get rlgLinkRetry;

  /// No description provided for @rlgLinked.
  ///
  /// In en, this message translates to:
  /// **'Assignment submitted'**
  String get rlgLinked;

  /// No description provided for @rlgStorageError.
  ///
  /// In en, this message translates to:
  /// **'Your draft could not be saved on this device. Please retry before leaving.'**
  String get rlgStorageError;

  /// No description provided for @rlgUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This exercise is no longer available. Choose another exercise.'**
  String get rlgUnavailable;

  /// No description provided for @rlgChanged.
  ///
  /// In en, this message translates to:
  /// **'This exercise was updated. Please start a new attempt.'**
  String get rlgChanged;

  /// No description provided for @rlgExpired.
  ///
  /// In en, this message translates to:
  /// **'This attempt is no longer available. Please start again.'**
  String get rlgExpired;

  /// No description provided for @rlgInvalid.
  ///
  /// In en, this message translates to:
  /// **'The answers or attempt are not valid. Please review the exercise.'**
  String get rlgInvalid;

  /// No description provided for @rlgError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this exercise. Please retry.'**
  String get rlgError;

  /// No description provided for @rlgCatalog.
  ///
  /// In en, this message translates to:
  /// **'Exercise catalog'**
  String get rlgCatalog;

  /// No description provided for @rlgBusyExit.
  ///
  /// In en, this message translates to:
  /// **'Submission is in progress. Please wait for confirmation before leaving.'**
  String get rlgBusyExit;

  /// No description provided for @rlgBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {score}/100'**
  String rlgBest(int score);

  /// No description provided for @rlgMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String rlgMinutes(int minutes);

  /// No description provided for @rlgDraftConflict.
  ///
  /// In en, this message translates to:
  /// **'Another assignment is pending for this attempt. Please finish that submission first.'**
  String get rlgDraftConflict;

  /// No description provided for @progressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See how far you have come.'**
  String get progressSubtitle;

  /// No description provided for @progressStudiedDays.
  ///
  /// In en, this message translates to:
  /// **'Studied on {count} days in the last 7 days'**
  String progressStudiedDays(int count);

  /// No description provided for @progressStudied.
  ///
  /// In en, this message translates to:
  /// **'Studied'**
  String get progressStudied;

  /// No description provided for @progressNotStudied.
  ///
  /// In en, this message translates to:
  /// **'No study recorded'**
  String get progressNotStudied;

  /// No description provided for @progressCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get progressCurrentValue;

  /// No description provided for @progressTargetValue.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get progressTargetValue;

  /// No description provided for @progressCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get progressCompletion;

  /// No description provided for @progressActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Study time and your learning rhythm'**
  String get progressActivityHint;

  /// No description provided for @progressSkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Scores, changes and practice evidence'**
  String get progressSkillsHint;

  /// No description provided for @progressMilestonesHint.
  ///
  /// In en, this message translates to:
  /// **'Upcoming goals and achievements'**
  String get progressMilestonesHint;

  /// No description provided for @progressAbility.
  ///
  /// In en, this message translates to:
  /// **'Your learning profile'**
  String get progressAbility;

  /// No description provided for @progressMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery score'**
  String get progressMastery;

  /// No description provided for @progressActivity.
  ///
  /// In en, this message translates to:
  /// **'Learning activity'**
  String get progressActivity;

  /// No description provided for @progressMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get progressMinutes;

  /// No description provided for @homeTodayMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes today'**
  String get homeTodayMinutes;

  /// No description provided for @homeReviewDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Review {count} words today'**
  String homeReviewDueTitle(int count);

  /// No description provided for @homeReviewDueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A short review to keep what you\'ve learned.'**
  String get homeReviewDueSubtitle;

  /// No description provided for @homeNoDueWords.
  ///
  /// In en, this message translates to:
  /// **'No words due for review'**
  String get homeNoDueWords;

  /// No description provided for @homeDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get homeDiscover;

  /// No description provided for @homeNoDueWordsBody.
  ///
  /// In en, this message translates to:
  /// **'Discover a few new words to keep learning.'**
  String get homeNoDueWordsBody;

  /// No description provided for @homeReviewNow.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get homeReviewNow;

  /// No description provided for @homeExplorePractice.
  ///
  /// In en, this message translates to:
  /// **'Explore practice'**
  String get homeExplorePractice;

  /// No description provided for @progressDailyMinutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily study time'**
  String get progressDailyMinutesTitle;

  /// No description provided for @progressDailyMasteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily mastery'**
  String get progressDailyMasteryTitle;

  /// No description provided for @progressPeak.
  ///
  /// In en, this message translates to:
  /// **'Highest: {value}'**
  String progressPeak(String value);

  /// No description provided for @progressDayDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Day details'**
  String get progressDayDetailsTitle;

  /// No description provided for @progressKeepRhythmTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your learning rhythm'**
  String get progressKeepRhythmTitle;

  /// No description provided for @progressKeepRhythmBody.
  ///
  /// In en, this message translates to:
  /// **'Continue with activities tailored to you in today\'s plan.'**
  String get progressKeepRhythmBody;

  /// No description provided for @progressStudyToday.
  ///
  /// In en, this message translates to:
  /// **'Study today'**
  String get progressStudyToday;

  /// No description provided for @progressPoints.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get progressPoints;

  /// No description provided for @progressRange.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String progressRange(int count);

  /// No description provided for @progressDayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String progressDayMinutes(int count);

  /// No description provided for @progressDayActivities.
  ///
  /// In en, this message translates to:
  /// **'{count} activities'**
  String progressDayActivities(int count);

  /// No description provided for @progressNoData.
  ///
  /// In en, this message translates to:
  /// **'No assessment yet'**
  String get progressNoData;

  /// No description provided for @progressNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Your learning history will appear here.'**
  String get progressNoHistory;

  /// No description provided for @progressPlacementSource.
  ///
  /// In en, this message translates to:
  /// **'Placement assessment'**
  String get progressPlacementSource;

  /// No description provided for @progressPracticeSource.
  ///
  /// In en, this message translates to:
  /// **'Practice assessment'**
  String get progressPracticeSource;

  /// No description provided for @progressLowEvidence.
  ///
  /// In en, this message translates to:
  /// **'Limited practice data'**
  String get progressLowEvidence;

  /// No description provided for @progressUp.
  ///
  /// In en, this message translates to:
  /// **'Improving'**
  String get progressUp;

  /// No description provided for @progressDown.
  ///
  /// In en, this message translates to:
  /// **'Decreasing'**
  String get progressDown;

  /// No description provided for @progressStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get progressStable;

  /// No description provided for @progressChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes & Focus'**
  String get progressChanges;

  /// No description provided for @progressCompared.
  ///
  /// In en, this message translates to:
  /// **'Compared with {date}'**
  String progressCompared(String date);

  /// No description provided for @progressDelta.
  ///
  /// In en, this message translates to:
  /// **'{value} points'**
  String progressDelta(String value);

  /// No description provided for @progressNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No notable changes in this period.'**
  String get progressNoChanges;

  /// No description provided for @progressFocus.
  ///
  /// In en, this message translates to:
  /// **'Recommended focus'**
  String get progressFocus;

  /// No description provided for @progressFocusEmpty.
  ///
  /// In en, this message translates to:
  /// **'No focus skills recommended yet.'**
  String get progressFocusEmpty;

  /// No description provided for @progressMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get progressMilestones;

  /// No description provided for @progressNextMilestone.
  ///
  /// In en, this message translates to:
  /// **'Next milestone'**
  String get progressNextMilestone;

  /// No description provided for @progressAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get progressAchieved;

  /// No description provided for @progressNoMilestones.
  ///
  /// In en, this message translates to:
  /// **'Your milestones will appear as you learn.'**
  String get progressNoMilestones;

  /// No description provided for @progressStreakMilestone.
  ///
  /// In en, this message translates to:
  /// **'{value}-day streak'**
  String progressStreakMilestone(String value);

  /// No description provided for @progressActivityMilestone.
  ///
  /// In en, this message translates to:
  /// **'{value} learning activities'**
  String progressActivityMilestone(String value);

  /// No description provided for @progressSkillMilestone.
  ///
  /// In en, this message translates to:
  /// **'{skill}: {value} points'**
  String progressSkillMilestone(String skill, String value);

  /// No description provided for @progressModuleMilestone.
  ///
  /// In en, this message translates to:
  /// **'Lesson completed'**
  String get progressModuleMilestone;

  /// No description provided for @progressWeekMilestone.
  ///
  /// In en, this message translates to:
  /// **'Roadmap stage completed'**
  String get progressWeekMilestone;

  /// No description provided for @progressRoadmapMilestone.
  ///
  /// In en, this message translates to:
  /// **'Roadmap completed'**
  String get progressRoadmapMilestone;

  /// No description provided for @progressMoreMilestones.
  ///
  /// In en, this message translates to:
  /// **'All achievements'**
  String get progressMoreMilestones;

  /// No description provided for @progressMilestoneJourney.
  ///
  /// In en, this message translates to:
  /// **'Your milestone journey'**
  String get progressMilestoneJourney;

  /// No description provided for @progressUpcomingGoals.
  ///
  /// In en, this message translates to:
  /// **'Next goals'**
  String get progressUpcomingGoals;

  /// No description provided for @progressLearnNow.
  ///
  /// In en, this message translates to:
  /// **'Learn now'**
  String get progressLearnNow;

  /// No description provided for @progressMilestoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count} milestones'**
  String progressMilestoneCount(int count);

  /// No description provided for @progressMilestoneRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go · {milestone}'**
  String progressMilestoneRemaining(String amount, String milestone);

  /// No description provided for @progressMilestonePoints.
  ///
  /// In en, this message translates to:
  /// **'{value} points'**
  String progressMilestonePoints(String value);

  /// No description provided for @progressMilestoneDays.
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String progressMilestoneDays(String value);

  /// No description provided for @progressMilestoneActivities.
  ///
  /// In en, this message translates to:
  /// **'{value} activities'**
  String progressMilestoneActivities(String value);

  /// No description provided for @progressMilestoneWeeks.
  ///
  /// In en, this message translates to:
  /// **'{value} stages'**
  String progressMilestoneWeeks(String value);

  /// No description provided for @progressMilestoneStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Keep learning on consecutive days'**
  String get progressMilestoneStreakHint;

  /// No description provided for @progressMilestoneActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Build progress through learning activities'**
  String get progressMilestoneActivityHint;

  /// No description provided for @progressMilestoneRoadmapHint.
  ///
  /// In en, this message translates to:
  /// **'Complete the learning content in your roadmap'**
  String get progressMilestoneRoadmapHint;

  /// No description provided for @progressMilestoneSkillHint.
  ///
  /// In en, this message translates to:
  /// **'Strengthen your skills through practice'**
  String get progressMilestoneSkillHint;

  /// No description provided for @progressKeepStreak.
  ///
  /// In en, this message translates to:
  /// **'Learn today to keep your streak.'**
  String get progressKeepStreak;

  /// No description provided for @progressPlacementRequired.
  ///
  /// In en, this message translates to:
  /// **'Take your placement test to see your learning profile.'**
  String get progressPlacementRequired;

  /// No description provided for @progressSkillDetail.
  ///
  /// In en, this message translates to:
  /// **'Skill details'**
  String get progressSkillDetail;

  /// No description provided for @progressRecentScore.
  ///
  /// In en, this message translates to:
  /// **'Latest score'**
  String get progressRecentScore;

  /// No description provided for @progressEvidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Practice evidence'**
  String get progressEvidenceLabel;

  /// No description provided for @progressLastPracticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Last practice'**
  String get progressLastPracticeLabel;

  /// No description provided for @progressEvidence.
  ///
  /// In en, this message translates to:
  /// **'Practice evidence: {count}'**
  String progressEvidence(int count);

  /// No description provided for @progressLastPractice.
  ///
  /// In en, this message translates to:
  /// **'Last practised: {date}'**
  String progressLastPractice(String date);

  /// No description provided for @progressOpenReport.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get progressOpenReport;

  /// No description provided for @progressChartDay.
  ///
  /// In en, this message translates to:
  /// **'{date}, {value}'**
  String progressChartDay(String date, String value);

  /// No description provided for @roundWords.
  ///
  /// In en, this message translates to:
  /// **'Word practice'**
  String get roundWords;

  /// No description provided for @roundNextWord.
  ///
  /// In en, this message translates to:
  /// **'Play next word'**
  String get roundNextWord;

  /// No description provided for @roundNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get roundNotStarted;

  /// No description provided for @roundInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get roundInProgress;

  /// No description provided for @roundReplayNeeded.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get roundReplayNeeded;

  /// No description provided for @roundCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get roundCompleted;

  /// No description provided for @roundExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get roundExperience;

  /// No description provided for @roundGameBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Game breakdown'**
  String get roundGameBreakdown;

  /// No description provided for @roundReplayReason.
  ///
  /// In en, this message translates to:
  /// **'Play this word again to count towards this assignment.'**
  String get roundReplayReason;

  /// No description provided for @roundAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get roundAssignments;

  /// No description provided for @roundVocabularyModule.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get roundVocabularyModule;

  /// No description provided for @roundSpeakingModule.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get roundSpeakingModule;

  /// No description provided for @roundPronunciationModule.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get roundPronunciationModule;

  /// No description provided for @roundStartSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Start speaking practice'**
  String get roundStartSpeaking;

  /// No description provided for @roundStartPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Practice pronunciation'**
  String get roundStartPronunciation;

  /// No description provided for @roundSubmitFailure.
  ///
  /// In en, this message translates to:
  /// **'The result could not be submitted. Reopen the assignment to try again.'**
  String get roundSubmitFailure;

  /// No description provided for @roundSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit assignment'**
  String get roundSubmit;

  /// No description provided for @roundResubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit'**
  String get roundResubmit;

  /// No description provided for @roundSubmission.
  ///
  /// In en, this message translates to:
  /// **'Grading results'**
  String get roundSubmission;

  /// No description provided for @roundUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This assignment is temporarily unavailable.'**
  String get roundUnavailable;

  /// No description provided for @roundMissingWords.
  ///
  /// In en, this message translates to:
  /// **'Complete the highlighted words before submitting.'**
  String get roundMissingWords;

  /// No description provided for @roundNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get roundNoDeadline;

  /// No description provided for @roundDeadline.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get roundDeadline;

  /// No description provided for @assignmentDateRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select due date range'**
  String get assignmentDateRangeTitle;

  /// No description provided for @assignmentClearDateRange.
  ///
  /// In en, this message translates to:
  /// **'Clear date range'**
  String get assignmentClearDateRange;

  /// No description provided for @assignmentNoDateMatches.
  ///
  /// In en, this message translates to:
  /// **'No assignments match these filters.'**
  String get assignmentNoDateMatches;

  /// No description provided for @roundSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get roundSubmitted;

  /// No description provided for @roundLate.
  ///
  /// In en, this message translates to:
  /// **'Submitted late'**
  String get roundLate;

  /// No description provided for @roundGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get roundGraded;

  /// No description provided for @roundAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get roundAll;

  /// No description provided for @roundTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get roundTodo;

  /// No description provided for @roundNoAssignments.
  ///
  /// In en, this message translates to:
  /// **'No assignments here yet.'**
  String get roundNoAssignments;

  /// No description provided for @roundNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted yet'**
  String get roundNotSubmitted;

  /// No description provided for @roundUnsupportedAssignment.
  ///
  /// In en, this message translates to:
  /// **'This assignment type is not available yet.'**
  String get roundUnsupportedAssignment;

  /// No description provided for @roundTeacherFeedback.
  ///
  /// In en, this message translates to:
  /// **'Teacher feedback'**
  String get roundTeacherFeedback;

  /// No description provided for @roundTeacherScore.
  ///
  /// In en, this message translates to:
  /// **'Teacher score'**
  String get roundTeacherScore;

  /// No description provided for @roundListenFeedback.
  ///
  /// In en, this message translates to:
  /// **'Listen to feedback'**
  String get roundListenFeedback;

  /// No description provided for @roundFeedbackPending.
  ///
  /// In en, this message translates to:
  /// **'No teacher feedback yet.'**
  String get roundFeedbackPending;

  /// No description provided for @roundPracticeResults.
  ///
  /// In en, this message translates to:
  /// **'Practice results'**
  String get roundPracticeResults;

  /// No description provided for @roundSubmittedWords.
  ///
  /// In en, this message translates to:
  /// **'Submitted words'**
  String get roundSubmittedWords;

  /// No description provided for @roundNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get roundNeedsReview;

  /// No description provided for @roundAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get roundAttempts;

  /// No description provided for @roundAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get roundAverageScore;

  /// No description provided for @roundTopicHistory.
  ///
  /// In en, this message translates to:
  /// **'Topic overview'**
  String get roundTopicHistory;

  /// No description provided for @roundWrongWords.
  ///
  /// In en, this message translates to:
  /// **'Words to revisit'**
  String get roundWrongWords;

  /// No description provided for @roundSpeedBonus.
  ///
  /// In en, this message translates to:
  /// **'Speed bonus'**
  String get roundSpeedBonus;

  /// No description provided for @roundTypeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Type the missing word'**
  String get roundTypeAnswer;

  /// No description provided for @roundMatchMeaning.
  ///
  /// In en, this message translates to:
  /// **'Choose the meaning'**
  String get roundMatchMeaning;

  /// No description provided for @roundUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get roundUpgrade;

  /// No description provided for @roundAccessLost.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this assignment.'**
  String get roundAccessLost;

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get billingTitle;

  /// No description provided for @billingIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan, go further together'**
  String get billingIntro;

  /// No description provided for @billingFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get billingFree;

  /// No description provided for @billingSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get billingSelected;

  /// No description provided for @billingCompare.
  ///
  /// In en, this message translates to:
  /// **'What\'s included in an upgrade?'**
  String get billingCompare;

  /// No description provided for @billingPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get billingPlanLabel;

  /// No description provided for @billingTutorDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'AI tutor: {count} questions per day'**
  String billingTutorDailyLimit(int count);

  /// No description provided for @billingBenefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get billingBenefits;

  /// No description provided for @billingDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get billingDuration;

  /// No description provided for @billingBasicDescription.
  ///
  /// In en, this message translates to:
  /// **'Learn English with basic features and usage limits.'**
  String get billingBasicDescription;

  /// No description provided for @billingBasicPlan.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get billingBasicPlan;

  /// No description provided for @billingYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get billingYourPlan;

  /// No description provided for @billingRenew.
  ///
  /// In en, this message translates to:
  /// **'Manage renewal'**
  String get billingRenew;

  /// No description provided for @billingBasicFocus.
  ///
  /// In en, this message translates to:
  /// **'Core learning'**
  String get billingBasicFocus;

  /// No description provided for @billingPremiumFocus.
  ///
  /// In en, this message translates to:
  /// **'More with AI'**
  String get billingPremiumFocus;

  /// No description provided for @billingProFocus.
  ///
  /// In en, this message translates to:
  /// **'Teacher support'**
  String get billingProFocus;

  /// No description provided for @billingBenefitCore.
  ///
  /// In en, this message translates to:
  /// **'Core learning features'**
  String get billingBenefitCore;

  /// No description provided for @billingBenefitAi.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI uses'**
  String get billingBenefitAi;

  /// No description provided for @billingBenefitScenarios.
  ///
  /// In en, this message translates to:
  /// **'Up to 20 custom scenarios'**
  String get billingBenefitScenarios;

  /// No description provided for @billingBenefitTurns.
  ///
  /// In en, this message translates to:
  /// **'20 speaking turns per session'**
  String get billingBenefitTurns;

  /// No description provided for @billingBenefitTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher progress tracking'**
  String get billingBenefitTeacher;

  /// No description provided for @billingBenefitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Teacher assignments and feedback'**
  String get billingBenefitFeedback;

  /// No description provided for @billingBenefitAiDaily.
  ///
  /// In en, this message translates to:
  /// **'AI tutor questions / day'**
  String get billingBenefitAiDaily;

  /// No description provided for @billingBenefitScenariosShort.
  ///
  /// In en, this message translates to:
  /// **'Custom scenarios'**
  String get billingBenefitScenariosShort;

  /// No description provided for @billingBenefitTurnsShort.
  ///
  /// In en, this message translates to:
  /// **'Speaking turns / session'**
  String get billingBenefitTurnsShort;

  /// No description provided for @billingBenefitConversations.
  ///
  /// In en, this message translates to:
  /// **'AI conversations / day'**
  String get billingBenefitConversations;

  /// No description provided for @billingBenefitRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Personalized roadmap'**
  String get billingBenefitRoadmap;

  /// No description provided for @billingBenefitBasicContent.
  ///
  /// In en, this message translates to:
  /// **'Basic learning content'**
  String get billingBenefitBasicContent;

  /// No description provided for @billingBenefitCourses.
  ///
  /// In en, this message translates to:
  /// **'Course access'**
  String get billingBenefitCourses;

  /// No description provided for @billingBenefitTeacherCourse.
  ///
  /// In en, this message translates to:
  /// **'Advanced teacher-led course'**
  String get billingBenefitTeacherCourse;

  /// No description provided for @billingIncluded.
  ///
  /// In en, this message translates to:
  /// **'A higher plan is active'**
  String get billingIncluded;

  /// No description provided for @billingNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'This benefit is not included'**
  String get billingNotIncluded;

  /// No description provided for @billingPremiumDifference.
  ///
  /// In en, this message translates to:
  /// **'Beyond Free: more AI speaking practice and custom scenarios.'**
  String get billingPremiumDifference;

  /// No description provided for @billingProDifference.
  ///
  /// In en, this message translates to:
  /// **'Everything in Premium, plus teacher support.'**
  String get billingProDifference;

  /// No description provided for @billingCatalogDetails.
  ///
  /// In en, this message translates to:
  /// **'Plan details'**
  String get billingCatalogDetails;

  /// No description provided for @billingHeading.
  ///
  /// In en, this message translates to:
  /// **'A plan for your learning'**
  String get billingHeading;

  /// No description provided for @billingOptions.
  ///
  /// In en, this message translates to:
  /// **'Plan options'**
  String get billingOptions;

  /// No description provided for @billingPriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Price unavailable'**
  String get billingPriceUnavailable;

  /// No description provided for @billingNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Upgrades aren\'t available yet'**
  String get billingNotOpen;

  /// No description provided for @billingKeepLearning.
  ///
  /// In en, this message translates to:
  /// **'You can keep learning with your current plan.'**
  String get billingKeepLearning;

  /// No description provided for @billingCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get billingCurrentPlan;

  /// No description provided for @billingBasicAccess.
  ///
  /// In en, this message translates to:
  /// **'Keep learning at your own pace.'**
  String get billingBasicAccess;

  /// No description provided for @billingPaidAccess.
  ///
  /// In en, this message translates to:
  /// **'Your plan benefits are active.'**
  String get billingPaidAccess;

  /// No description provided for @billingLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading plans...'**
  String get billingLoading;

  /// No description provided for @billingQuerying.
  ///
  /// In en, this message translates to:
  /// **'Loading prices...'**
  String get billingQuerying;

  /// No description provided for @billingBuy.
  ///
  /// In en, this message translates to:
  /// **'Choose plan'**
  String get billingBuy;

  /// No description provided for @billingUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to PRO MAX'**
  String get billingUpgrade;

  /// No description provided for @billingCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get billingCurrent;

  /// No description provided for @billingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plan currently unavailable'**
  String get billingUnavailable;

  /// No description provided for @billingItemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan cannot be purchased on Google Play right now. Check your Google Play account and app installation, then try again.'**
  String get billingItemUnavailable;

  /// No description provided for @billingOfferChanged.
  ///
  /// In en, this message translates to:
  /// **'The price or billing period was just updated. Please review the plan details before continuing to payment.'**
  String get billingOfferChanged;

  /// No description provided for @billingAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'Your Google Play account already owns this plan. Please contact support if your benefits have not been updated.'**
  String get billingAlreadyOwned;

  /// No description provided for @billingReload.
  ///
  /// In en, this message translates to:
  /// **'Reload plans'**
  String get billingReload;

  /// No description provided for @billingRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get billingRestore;

  /// No description provided for @billingManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get billingManage;

  /// No description provided for @billingSecure.
  ///
  /// In en, this message translates to:
  /// **'Payment through Google Play. Review the price and terms before purchasing.'**
  String get billingSecure;

  /// No description provided for @billingAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically'**
  String get billingAutoRenew;

  /// No description provided for @billingNotRenewing.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewal is off'**
  String get billingNotRenewing;

  /// No description provided for @billingExpires.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String billingExpires(String date);

  /// No description provided for @billingLaunching.
  ///
  /// In en, this message translates to:
  /// **'Opening checkout...'**
  String get billingLaunching;

  /// No description provided for @billingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment...'**
  String get billingWaiting;

  /// No description provided for @billingVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying purchase...'**
  String get billingVerifying;

  /// No description provided for @billingRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring purchases...'**
  String get billingRestoring;

  /// No description provided for @billingPending.
  ///
  /// In en, this message translates to:
  /// **'Purchase is awaiting payment'**
  String get billingPending;

  /// No description provided for @billingRestored.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has been restored.'**
  String get billingRestored;

  /// No description provided for @billingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your plan has been updated.'**
  String get billingSuccess;

  /// No description provided for @billingNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases to restore.'**
  String get billingNoPurchases;

  /// No description provided for @billingCanceled.
  ///
  /// In en, this message translates to:
  /// **'Payment canceled.'**
  String get billingCanceled;

  /// No description provided for @billingInactive.
  ///
  /// In en, this message translates to:
  /// **'This purchase no longer has active benefits.'**
  String get billingInactive;

  /// No description provided for @billingInvalidPurchase.
  ///
  /// In en, this message translates to:
  /// **'Could not verify this purchase. Please contact support.'**
  String get billingInvalidPurchase;

  /// No description provided for @billingOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'This subscription is linked to another NexLingo account. Please sign in to the account that purchased it or use another store account to subscribe.'**
  String get billingOtherAccount;

  /// No description provided for @billingAppleMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get billingAppleMonth;

  /// No description provided for @billingAppleRenewal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew monthly unless canceled at least 24 hours before the end of the current period. Manage or cancel in your Apple Account.'**
  String get billingAppleRenewal;

  /// No description provided for @billingAppleOwned.
  ///
  /// In en, this message translates to:
  /// **'Your Apple Account already has this subscription. Try restoring purchases.'**
  String get billingAppleOwned;

  /// No description provided for @billingAppleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan is currently unavailable on the App Store. Please try again later.'**
  String get billingAppleUnavailable;

  /// No description provided for @billingTestSubscription.
  ///
  /// In en, this message translates to:
  /// **'Sandbox test subscription'**
  String get billingTestSubscription;

  /// No description provided for @billingConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Could not open checkout. Please try again later.'**
  String get billingConfiguration;

  /// No description provided for @billingStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load payment details. Please try again later.'**
  String get billingStoreUnavailable;

  /// No description provided for @billingNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connection interrupted. Please try again when you are online.'**
  String get billingNetwork;

  /// No description provided for @billingRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your current plan. Please reload.'**
  String get billingRefreshFailed;

  /// No description provided for @billingCompletionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the purchase. Please contact support if your benefits have not been updated.'**
  String get billingCompletionFailed;

  /// No description provided for @billingError.
  ///
  /// In en, this message translates to:
  /// **'Could not process the purchase. Please contact support if the problem persists.'**
  String get billingError;

  /// No description provided for @billingDays.
  ///
  /// In en, this message translates to:
  /// **'/ {count, plural, =1{day} other{{count} days}}'**
  String billingDays(int count);

  /// No description provided for @billingWeeks.
  ///
  /// In en, this message translates to:
  /// **'/ {count, plural, =1{week} other{{count} weeks}}'**
  String billingWeeks(int count);

  /// No description provided for @billingMonths.
  ///
  /// In en, this message translates to:
  /// **'/ {count, plural, =1{month} other{{count} months}}'**
  String billingMonths(int count);

  /// No description provided for @billingYears.
  ///
  /// In en, this message translates to:
  /// **'/ {count, plural, =1{year} other{{count} years}}'**
  String billingYears(int count);

  /// No description provided for @homePersonalizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get homePersonalizationTitle;

  /// No description provided for @homePersonalizationBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a favorite setting for your learning journey.'**
  String get homePersonalizationBody;

  /// No description provided for @homePersonalize.
  ///
  /// In en, this message translates to:
  /// **'Change scenery'**
  String get homePersonalize;

  /// No description provided for @homeSeasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get homeSeasonSpring;

  /// No description provided for @homeSeasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get homeSeasonSummer;

  /// No description provided for @homeSeasonAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get homeSeasonAutumn;

  /// No description provided for @homeSeasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get homeSeasonWinter;

  /// No description provided for @homeSeasonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get homeSeasonApply;

  /// No description provided for @homeSeasonApplied.
  ///
  /// In en, this message translates to:
  /// **'Already applied'**
  String get homeSeasonApplied;

  /// No description provided for @homeSeasonSpringDescription.
  ///
  /// In en, this message translates to:
  /// **'A fresh start, full of inspiration.'**
  String get homeSeasonSpringDescription;

  /// No description provided for @homeSeasonSummerDescription.
  ///
  /// In en, this message translates to:
  /// **'Fresh energy for your learning journey.'**
  String get homeSeasonSummerDescription;

  /// No description provided for @homeSeasonAutumnDescription.
  ///
  /// In en, this message translates to:
  /// **'A peaceful corner for everyday focus.'**
  String get homeSeasonAutumnDescription;

  /// No description provided for @homeSeasonWinterDescription.
  ///
  /// In en, this message translates to:
  /// **'A cozy space for new goals.'**
  String get homeSeasonWinterDescription;

  /// No description provided for @homeSeasonSaved.
  ///
  /// In en, this message translates to:
  /// **'Your learning space is updated.'**
  String get homeSeasonSaved;

  /// No description provided for @homeSeasonSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your scenery. Please try again.'**
  String get homeSeasonSaveError;

  /// No description provided for @homeVocabularyXp.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary XP'**
  String get homeVocabularyXp;

  /// No description provided for @homeMasteredWords.
  ///
  /// In en, this message translates to:
  /// **'Words mastered'**
  String get homeMasteredWords;

  /// No description provided for @homeVocabularySection.
  ///
  /// In en, this message translates to:
  /// **'Your vocabulary'**
  String get homeVocabularySection;

  /// No description provided for @speakingSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'NexLingo · System'**
  String get speakingSystemLabel;

  /// No description provided for @speakingSystemInterrupted.
  ///
  /// In en, this message translates to:
  /// **'We cannot continue the response right now. Your conversation is still saved. You can return later.'**
  String get speakingSystemInterrupted;

  /// No description provided for @speakingConnectionInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Connection interrupted. Please try again.'**
  String get speakingConnectionInterrupted;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsReadAll;

  /// No description provided for @notificationsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsAll;

  /// No description provided for @notificationsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsYesterday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New notifications will appear here when there are updates for you.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsUnreadEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get notificationsUnreadEmpty;

  /// No description provided for @notificationsUnreadEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Switch to All to see your previous notifications.'**
  String get notificationsUnreadEmptyBody;

  /// No description provided for @notificationsNoLoadedMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching notifications in the loaded results. Load more to keep looking.'**
  String get notificationsNoLoadedMatches;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not update notifications. Please try again.'**
  String get notificationsLoadError;

  /// No description provided for @notificationsOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this activity. Please try again later.'**
  String get notificationsOpenError;

  /// No description provided for @notificationsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationsOpen;

  /// No description provided for @notificationsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get notificationsLoadMore;

  /// No description provided for @notificationsRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notificationsRead;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsUnread;

  /// No description provided for @notificationsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationsJustNow;

  /// No description provided for @notificationsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String notificationsMinutesAgo(int count);

  /// No description provided for @notificationsHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String notificationsHoursAgo(int count);

  /// No description provided for @placementInvalidAudio.
  ///
  /// In en, this message translates to:
  /// **'No usable speech was found. Please record your answer again.'**
  String get placementInvalidAudio;

  /// No description provided for @placementServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation assessment is temporarily unavailable. Try sending the same recording again.'**
  String get placementServiceUnavailable;

  /// No description provided for @placementSubmissionProcessing.
  ///
  /// In en, this message translates to:
  /// **'Your answer is still being processed. Please wait a moment, then try again.'**
  String get placementSubmissionProcessing;

  /// No description provided for @placementSubmissionConflict.
  ///
  /// In en, this message translates to:
  /// **'This answer could not be matched to its submission. Reload the current question before continuing.'**
  String get placementSubmissionConflict;

  /// No description provided for @placementInvalidPayload.
  ///
  /// In en, this message translates to:
  /// **'Please check your answer before submitting again.'**
  String get placementInvalidPayload;

  /// No description provided for @speakingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaking history'**
  String get speakingHistoryTitle;

  /// No description provided for @speakingHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No speaking reports yet'**
  String get speakingHistoryEmpty;

  /// No description provided for @speakingHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Complete a conversation to see your feedback and progress here.'**
  String get speakingHistoryEmptyBody;

  /// No description provided for @speakingHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load history'**
  String get speakingHistoryError;

  /// No description provided for @speakingHistoryErrorBody.
  ///
  /// In en, this message translates to:
  /// **'There was a problem loading your speaking sessions.'**
  String get speakingHistoryErrorBody;

  /// No description provided for @speakingHistoryTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get speakingHistoryTask;

  /// No description provided for @speakingHistoryFluency.
  ///
  /// In en, this message translates to:
  /// **'Fluency'**
  String get speakingHistoryFluency;

  /// No description provided for @speakingHistoryIntonation.
  ///
  /// In en, this message translates to:
  /// **'Intonation'**
  String get speakingHistoryIntonation;

  /// No description provided for @speakingStartPractice.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get speakingStartPractice;

  /// No description provided for @speakingEvaluationTitle.
  ///
  /// In en, this message translates to:
  /// **'AI is evaluating your conversation'**
  String get speakingEvaluationTitle;

  /// No description provided for @speakingEvaluationBody.
  ///
  /// In en, this message translates to:
  /// **'NexLingo is analyzing your fluency, task completion and intonation.'**
  String get speakingEvaluationBody;

  /// No description provided for @speakingEvaluationFailedBody.
  ///
  /// In en, this message translates to:
  /// **'There was a problem analyzing your conversation.'**
  String get speakingEvaluationFailedBody;

  /// No description provided for @speakingEvaluationCanLeave.
  ///
  /// In en, this message translates to:
  /// **'You don\'t need to wait here. You can check your result later.'**
  String get speakingEvaluationCanLeave;

  /// No description provided for @speakingReturnToList.
  ///
  /// In en, this message translates to:
  /// **'Back to Speaking'**
  String get speakingReturnToList;

  /// No description provided for @speakingReportChecking.
  ///
  /// In en, this message translates to:
  /// **'Loading your report'**
  String get speakingReportChecking;

  /// No description provided for @speakingReportNotReady.
  ///
  /// In en, this message translates to:
  /// **'Your report isn\'t ready yet.'**
  String get speakingReportNotReady;

  /// No description provided for @speakingReportComeBackLater.
  ///
  /// In en, this message translates to:
  /// **'Please come back later to view your results.'**
  String get speakingReportComeBackLater;

  /// No description provided for @speakingReportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your report. Pull down to try again.'**
  String get speakingReportLoadError;

  /// No description provided for @speakingEndEmptyConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this conversation? This session will not generate an evaluation report because you haven\'t spoken yet.'**
  String get speakingEndEmptyConfirm;

  /// No description provided for @speakingEndSpokenConfirm.
  ///
  /// In en, this message translates to:
  /// **'AI will evaluate your conversation and prepare a report. You won\'t be able to add more answers.'**
  String get speakingEndSpokenConfirm;

  /// No description provided for @speakingCheckingActive.
  ///
  /// In en, this message translates to:
  /// **'Checking your conversations...'**
  String get speakingCheckingActive;

  /// No description provided for @speakingUnfinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished conversation'**
  String get speakingUnfinishedTitle;

  /// No description provided for @speakingAssignmentResumeNotice.
  ///
  /// In en, this message translates to:
  /// **'You can continue this conversation, but its result will not be submitted for the selected assignment.'**
  String get speakingAssignmentResumeNotice;

  /// No description provided for @speakingUnfinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Continue your conversation, or end it to start a new practice session.'**
  String get speakingUnfinishedMessage;

  /// No description provided for @speakingEndAndStart.
  ///
  /// In en, this message translates to:
  /// **'End and start new'**
  String get speakingEndAndStart;

  /// No description provided for @speakingSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm that the current conversation has ended. Check its status before starting a new one.'**
  String get speakingSwitchFailed;

  /// No description provided for @speakingTask.
  ///
  /// In en, this message translates to:
  /// **'View task'**
  String get speakingTask;

  /// No description provided for @speakingTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation task'**
  String get speakingTaskTitle;

  /// No description provided for @speakingAllScenarios.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get speakingAllScenarios;

  /// No description provided for @speakingRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing your speech...'**
  String get speakingRecognizing;

  /// No description provided for @speakingTranscriptUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Transcript not available yet.'**
  String get speakingTranscriptUnavailable;

  /// No description provided for @speakingResponseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The system is experiencing an interruption. Please try again later.'**
  String get speakingResponseUnavailable;

  /// No description provided for @speakingRecordingTapStop.
  ///
  /// In en, this message translates to:
  /// **'Recording, tap to stop'**
  String get speakingRecordingTapStop;

  /// No description provided for @speakingTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate to Vietnamese'**
  String get speakingTranslate;

  /// No description provided for @speakingHideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get speakingHideTranslation;

  /// No description provided for @speakingTranslationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable. Tap to retry.'**
  String get speakingTranslationFailed;

  /// No description provided for @speakingTranslating.
  ///
  /// In en, this message translates to:
  /// **'Preparing translation...'**
  String get speakingTranslating;

  /// No description provided for @speakingRecoverPrevious.
  ///
  /// In en, this message translates to:
  /// **'Check previous conversation'**
  String get speakingRecoverPrevious;

  /// No description provided for @speakingRecoveryNeeded.
  ///
  /// In en, this message translates to:
  /// **'Your previous action needs confirmation. Check its status to continue safely.'**
  String get speakingRecoveryNeeded;

  /// No description provided for @speakingTurnCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No replies yet} =1{1 reply} other{{count} replies}}'**
  String speakingTurnCount(int count);

  /// No description provided for @speakingEmptySessionEndUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation has no replies yet. Say at least one sentence, then try ending it again.'**
  String get speakingEmptySessionEndUnavailable;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmationTitle;

  /// No description provided for @deleteAccountConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Submit a request to delete your NexLingo account. You will be signed out once the request is accepted.'**
  String get deleteAccountConfirmationMessage;

  /// No description provided for @deleteAccountAppleSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'If you subscribed through the App Store, Apple will continue billing you after you delete your account. Cancel your subscription before deleting your account to avoid future charges.'**
  String get deleteAccountAppleSubscriptionWarning;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your account deletion request. Please check your connection and try again.'**
  String get deleteAccountFailed;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @speakingAccepted.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get speakingAccepted;

  /// No description provided for @speakingVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get speakingVoiceMessage;

  /// No description provided for @setupCorrectAnswers.
  ///
  /// In en, this message translates to:
  /// **'Correct answers'**
  String get setupCorrectAnswers;

  /// No description provided for @setupStopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get setupStopAudio;

  /// No description provided for @setupPlanDetails.
  ///
  /// In en, this message translates to:
  /// **'Your learning journey'**
  String get setupPlanDetails;

  /// No description provided for @setupSavedSettings.
  ///
  /// In en, this message translates to:
  /// **'Your daily goal is saved. You can review it here.'**
  String get setupSavedSettings;

  /// No description provided for @setupLearningContent.
  ///
  /// In en, this message translates to:
  /// **'Learning content'**
  String get setupLearningContent;

  /// No description provided for @setupWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage {week}'**
  String setupWeekLabel(int week);

  /// No description provided for @setupModuleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} activities'**
  String setupModuleCount(int count);

  /// No description provided for @setupItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String setupItemCount(int count);

  /// No description provided for @setupPauseAudio.
  ///
  /// In en, this message translates to:
  /// **'Pause audio'**
  String get setupPauseAudio;

  /// No description provided for @setupStepGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get setupStepGoals;

  /// No description provided for @setupStepPlacement.
  ///
  /// In en, this message translates to:
  /// **'Placement'**
  String get setupStepPlacement;

  /// No description provided for @setupStepRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get setupStepRoadmap;

  /// No description provided for @setupStepDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get setupStepDailyGoal;

  /// No description provided for @setupStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get setupStepReady;

  /// No description provided for @setupStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {label}'**
  String setupStepProgress(int step, int total, String label);

  /// No description provided for @setupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s build your learning plan'**
  String get setupWelcomeTitle;

  /// No description provided for @setupWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A few questions and a short assessment will help us find your starting point and a routine that fits.'**
  String get setupWelcomeBody;

  /// No description provided for @setupGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get setupGetStarted;

  /// No description provided for @setupGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'A little about you, one question at a time.'**
  String get setupGoalsBody;

  /// No description provided for @setupGoalsSaved.
  ///
  /// In en, this message translates to:
  /// **'Your goals are saved'**
  String get setupGoalsSaved;

  /// No description provided for @setupGoalsSavedBody.
  ///
  /// In en, this message translates to:
  /// **'We know what you want to achieve. Let\'s find your starting point.'**
  String get setupGoalsSavedBody;

  /// No description provided for @setupOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get setupOptional;

  /// No description provided for @setupAssessmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s find your current level'**
  String get setupAssessmentTitle;

  /// No description provided for @setupAssessmentBody.
  ///
  /// In en, this message translates to:
  /// **'Answer naturally. Each question helps us build a plan at the right level for you.'**
  String get setupAssessmentBody;

  /// No description provided for @setupAssessmentShort.
  ///
  /// In en, this message translates to:
  /// **'A short assessment'**
  String get setupAssessmentShort;

  /// No description provided for @setupAssessmentSkills.
  ///
  /// In en, this message translates to:
  /// **'A mix of language skills'**
  String get setupAssessmentSkills;

  /// No description provided for @setupAssessmentPersonal.
  ///
  /// In en, this message translates to:
  /// **'Your own starting point'**
  String get setupAssessmentPersonal;

  /// No description provided for @setupCoachReady.
  ///
  /// In en, this message translates to:
  /// **'Ready?'**
  String get setupCoachReady;

  /// No description provided for @setupCoachCorrect.
  ///
  /// In en, this message translates to:
  /// **'Keep it up!'**
  String get setupCoachCorrect;

  /// No description provided for @setupCoachStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row!'**
  String setupCoachStreak(int count);

  /// No description provided for @setupCoachEncourage.
  ///
  /// In en, this message translates to:
  /// **'Keep going!'**
  String get setupCoachEncourage;

  /// No description provided for @setupCoachSupport.
  ///
  /// In en, this message translates to:
  /// **'Take your time with the next one.'**
  String get setupCoachSupport;

  /// No description provided for @mascotComplete.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get mascotComplete;

  /// No description provided for @setupDailyXp.
  ///
  /// In en, this message translates to:
  /// **'XP per day'**
  String get setupDailyXp;

  /// No description provided for @placementFeedbackOverview.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get placementFeedbackOverview;

  /// No description provided for @placementFocusAreas.
  ///
  /// In en, this message translates to:
  /// **'Focus areas'**
  String get placementFocusAreas;

  /// No description provided for @setupPreviousAnswer.
  ///
  /// In en, this message translates to:
  /// **'About your previous answer'**
  String get setupPreviousAnswer;

  /// No description provided for @setupAssessmentComplete.
  ///
  /// In en, this message translates to:
  /// **'Assessment complete'**
  String get setupAssessmentComplete;

  /// No description provided for @setupResultBody.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your starting point. Your roadmap will build from here.'**
  String get setupResultBody;

  /// No description provided for @setupSkillOverview.
  ///
  /// In en, this message translates to:
  /// **'Your skills'**
  String get setupSkillOverview;

  /// No description provided for @setupRoadmapBody.
  ///
  /// In en, this message translates to:
  /// **'Your starting level and learning duration, brought together in one plan.'**
  String get setupRoadmapBody;

  /// No description provided for @setupRoadmapNext.
  ///
  /// In en, this message translates to:
  /// **'Next, choose a daily goal you can keep.'**
  String get setupRoadmapNext;

  /// No description provided for @setupStartingLevel.
  ///
  /// In en, this message translates to:
  /// **'Starting level'**
  String get setupStartingLevel;

  /// No description provided for @setupPlanDuration.
  ///
  /// In en, this message translates to:
  /// **'Learning duration'**
  String get setupPlanDuration;

  /// No description provided for @setupDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Make room for a little English'**
  String get setupDailyTitle;

  /// No description provided for @setupDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a daily XP target that feels realistic for your routine.'**
  String get setupDailyBody;

  /// No description provided for @setupGoalLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get setupGoalLight;

  /// No description provided for @setupGoalRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get setupGoalRegular;

  /// No description provided for @setupGoalFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get setupGoalFocused;

  /// No description provided for @setupGoalIntensive.
  ///
  /// In en, this message translates to:
  /// **'Intensive'**
  String get setupGoalIntensive;

  /// No description provided for @setupGoalLightBody.
  ///
  /// In en, this message translates to:
  /// **'A small daily target'**
  String get setupGoalLightBody;

  /// No description provided for @setupGoalRegularBody.
  ///
  /// In en, this message translates to:
  /// **'A steady daily target'**
  String get setupGoalRegularBody;

  /// No description provided for @setupGoalFocusedBody.
  ///
  /// In en, this message translates to:
  /// **'More practice each day'**
  String get setupGoalFocusedBody;

  /// No description provided for @setupGoalIntensiveBody.
  ///
  /// In en, this message translates to:
  /// **'A higher daily target'**
  String get setupGoalIntensiveBody;

  /// No description provided for @setupReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning plan is ready'**
  String get setupReadyTitle;

  /// No description provided for @setupReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Your learning journey starts here.'**
  String get setupReadyBody;

  /// No description provided for @setupReadyAction.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get setupReadyAction;

  /// No description provided for @setupRoadmapThinking.
  ///
  /// In en, this message translates to:
  /// **'Bringing your goals and level together'**
  String get setupRoadmapThinking;

  /// No description provided for @setupRoadmapWaiting.
  ///
  /// In en, this message translates to:
  /// **'Finding the right starting point'**
  String get setupRoadmapWaiting;

  /// No description provided for @onboardingRoadmapFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to create your learning plan yet'**
  String get onboardingRoadmapFailedTitle;

  /// No description provided for @onboardingRoadmapFailedBody.
  ///
  /// In en, this message translates to:
  /// **'NexLingo couldn\'t finish preparing your learning plan. You can try again without repeating earlier steps.'**
  String get onboardingRoadmapFailedBody;

  /// No description provided for @onboardingRoadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning plan'**
  String get onboardingRoadmapTitle;

  /// No description provided for @onboardingRoadmapWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks} stages'**
  String onboardingRoadmapWeeks(int weeks);

  /// No description provided for @onboardingRoadmapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your plan summary isn\'t available yet.'**
  String get onboardingRoadmapEmpty;

  /// No description provided for @onboardingRoadmapLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your plan. Please try again.'**
  String get onboardingRoadmapLoadError;

  /// No description provided for @onboardingStudySettings.
  ///
  /// In en, this message translates to:
  /// **'Learning preferences'**
  String get onboardingStudySettings;

  /// No description provided for @onboardingReminder.
  ///
  /// In en, this message translates to:
  /// **'Study reminder'**
  String get onboardingReminder;

  /// No description provided for @onboardingReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get onboardingReminderOff;

  /// No description provided for @onboardingFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to begin'**
  String get onboardingFinishTitle;

  /// No description provided for @onboardingFinishBody.
  ///
  /// In en, this message translates to:
  /// **'Your learning plan and goals are set up.'**
  String get onboardingFinishBody;

  /// No description provided for @onboardingFinishAction.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinishAction;

  /// No description provided for @onboardingRoadmapWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing your learning plan'**
  String get onboardingRoadmapWaitingTitle;

  /// No description provided for @onboardingRoadmapWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'NexLingo is bringing your results together to build a learning plan for you.'**
  String get onboardingRoadmapWaitingBody;

  /// No description provided for @onboardingRoadmapReturnLater.
  ///
  /// In en, this message translates to:
  /// **'You can wait here or come back later.'**
  String get onboardingRoadmapReturnLater;

  /// No description provided for @onboardingRoadmapLongWait.
  ///
  /// In en, this message translates to:
  /// **'Your learning plan is taking longer than expected to prepare.'**
  String get onboardingRoadmapLongWait;

  /// No description provided for @onboardingRecoveryNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to update your progress yet'**
  String get onboardingRecoveryNetworkTitle;

  /// No description provided for @onboardingRecoveryNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'The connection is unstable. Please try again shortly.'**
  String get onboardingRecoveryNetworkBody;

  /// No description provided for @onboardingRecoverySaved.
  ///
  /// In en, this message translates to:
  /// **'Your results have been saved.'**
  String get onboardingRecoverySaved;

  /// No description provided for @onboardingRecoveryCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get onboardingRecoveryCheckAgain;

  /// No description provided for @onboardingRecoveryBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get onboardingRecoveryBack;

  /// No description provided for @onboardingRecoveryHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Your setup progress'**
  String get onboardingRecoveryHubTitle;

  /// No description provided for @onboardingRecoveryHubBody.
  ///
  /// In en, this message translates to:
  /// **'Check for updates when you are ready to continue.'**
  String get onboardingRecoveryHubBody;

  /// No description provided for @onboardingRecoveryCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get onboardingRecoveryCompleted;

  /// No description provided for @onboardingRecoveryPending.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet'**
  String get onboardingRecoveryPending;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn every day, make a little progress each time!'**
  String get learnSubtitle;

  /// No description provided for @learnModes.
  ///
  /// In en, this message translates to:
  /// **'Learning modes'**
  String get learnModes;

  /// No description provided for @learnExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore more'**
  String get learnExplore;

  /// No description provided for @learnProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary progress'**
  String get learnProgressTitle;

  /// No description provided for @learnProgressJourney.
  ///
  /// In en, this message translates to:
  /// **'On your journey to a richer vocabulary'**
  String get learnProgressJourney;

  /// No description provided for @learnProgressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start with your first words.'**
  String get learnProgressEmpty;

  /// No description provided for @learnProgressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your progress will appear when available.'**
  String get learnProgressUnavailable;

  /// No description provided for @learnProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{mastered} of {total} words mastered'**
  String learnProgressCount(int mastered, int total);

  /// No description provided for @learnReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Revisit the words you\'ve learned'**
  String get learnReviewSubtitle;

  /// No description provided for @learnTopicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore vocabulary by topic'**
  String get learnTopicsSubtitle;

  /// No description provided for @learnFlashcardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practice with your vocabulary cards'**
  String get learnFlashcardsSubtitle;

  /// No description provided for @homeDailyEncouragement.
  ///
  /// In en, this message translates to:
  /// **'Small steps. Big progress.'**
  String get homeDailyEncouragement;

  /// No description provided for @homeContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s keep learning!'**
  String get homeContinueTitle;

  /// No description provided for @homeContinueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A better you is closer than you think.'**
  String get homeContinueSubtitle;

  /// No description provided for @homeStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get homeStreak;

  /// No description provided for @homeStatsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your progress...'**
  String get homeStatsLoading;

  /// No description provided for @homeStatsError.
  ///
  /// In en, this message translates to:
  /// **'Your stats could not be updated.'**
  String get homeStatsError;

  /// No description provided for @homeStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your learning stats aren\'t available yet.'**
  String get homeStatsEmpty;

  /// No description provided for @homeReviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking your review queue...'**
  String get homeReviewLoading;

  /// No description provided for @homeReviewError.
  ///
  /// In en, this message translates to:
  /// **'Your review queue could not be updated.'**
  String get homeReviewError;

  /// No description provided for @homeReviewUnknown.
  ///
  /// In en, this message translates to:
  /// **'Explore a learning activity at your own pace.'**
  String get homeReviewUnknown;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeQuickPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get homeQuickPronunciation;

  /// No description provided for @homeQuickSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get homeQuickSpeaking;

  /// No description provided for @homeQuickGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get homeQuickGames;

  /// No description provided for @homeRecommended.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get homeRecommended;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,'**
  String get homeGreeting;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get homeGreetingEvening;

  /// No description provided for @homeLearnEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Learn a little every day'**
  String get homeLearnEveryDay;

  /// No description provided for @homeDailyPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get homeDailyPlan;

  /// No description provided for @homeReadyToBegin.
  ///
  /// In en, this message translates to:
  /// **'Ready to get started?'**
  String get homeReadyToBegin;

  /// No description provided for @homeExploreWords.
  ///
  /// In en, this message translates to:
  /// **'Discover new words'**
  String get homeExploreWords;

  /// No description provided for @homeBuildHabit.
  ///
  /// In en, this message translates to:
  /// **'Keep your learning going'**
  String get homeBuildHabit;

  /// No description provided for @homeTodayPlanQuestion.
  ///
  /// In en, this message translates to:
  /// **'What to learn today?'**
  String get homeTodayPlanQuestion;

  /// No description provided for @homeTodayPlanDiscover.
  ///
  /// In en, this message translates to:
  /// **'Explore the lessons suggested for you.'**
  String get homeTodayPlanDiscover;

  /// No description provided for @homeTodayPlanPreview.
  ///
  /// In en, this message translates to:
  /// **'Suggested today: {activity}.'**
  String homeTodayPlanPreview(String activity);

  /// No description provided for @homeReviewWords.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary review'**
  String get homeReviewWords;

  /// No description provided for @homeSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get homeSuggestions;

  /// No description provided for @homeBannerSpeakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily speaking practice'**
  String get homeBannerSpeakingTitle;

  /// No description provided for @homeBannerSpeakingBody.
  ///
  /// In en, this message translates to:
  /// **'Practise everyday conversations.'**
  String get homeBannerSpeakingBody;

  /// No description provided for @homeBannerSpeakingLabel.
  ///
  /// In en, this message translates to:
  /// **'SPEAKING'**
  String get homeBannerSpeakingLabel;

  /// No description provided for @homeBannerPronunciationLabel.
  ///
  /// In en, this message translates to:
  /// **'IPA'**
  String get homeBannerPronunciationLabel;

  /// No description provided for @homeBannerGamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Play with words'**
  String get homeBannerGamesTitle;

  /// No description provided for @homeBannerGamesBody.
  ///
  /// In en, this message translates to:
  /// **'Build your vocabulary through mini-games.'**
  String get homeBannerGamesBody;

  /// No description provided for @homeBannerTry.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get homeBannerTry;

  /// No description provided for @homeBannerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get homeBannerPlay;

  /// No description provided for @homeBannerExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore more'**
  String get homeBannerExplore;

  /// No description provided for @homeVocabularyProgress.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary progress'**
  String get homeVocabularyProgress;

  /// No description provided for @homeJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get homeJourney;

  /// No description provided for @homeNotificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not available yet'**
  String get homeNotificationsUnavailable;

  /// No description provided for @homeVocabularySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Words in context'**
  String get homeVocabularySubtitle;

  /// No description provided for @homePronunciationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen. Say it clearly.'**
  String get homePronunciationSubtitle;

  /// No description provided for @homeSpeakingAction.
  ///
  /// In en, this message translates to:
  /// **'AI Speaking'**
  String get homeSpeakingAction;

  /// No description provided for @homeSpeakingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A conversation to try'**
  String get homeSpeakingSubtitle;

  /// No description provided for @homeGamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play with words'**
  String get homeGamesSubtitle;

  /// No description provided for @homeConversationSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Make room for a conversation'**
  String get homeConversationSuggestion;

  /// No description provided for @homeConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a scenario and practise with your AI speaking coach.'**
  String get homeConversationHint;

  /// No description provided for @homeReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Revisit the words in your review queue, one at a time.'**
  String get homeReviewHint;

  /// No description provided for @homeBegin.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get homeBegin;

  /// No description provided for @homeOverallVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Overall vocabulary progress'**
  String get homeOverallVocabulary;

  /// No description provided for @homeViewProgress.
  ///
  /// In en, this message translates to:
  /// **'View your vocabulary progress'**
  String get homeViewProgress;

  /// No description provided for @speakingTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Speaking Coach'**
  String get speakingTitle;

  /// No description provided for @speakingTextInput.
  ///
  /// In en, this message translates to:
  /// **'Type a reply'**
  String get speakingTextInput;

  /// No description provided for @speakingTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get speakingTextLabel;

  /// No description provided for @speakingTextValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a reply of 1 to 4,000 characters.'**
  String get speakingTextValidation;

  /// No description provided for @speakingSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get speakingSend;

  /// No description provided for @speakingHints.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get speakingHints;

  /// No description provided for @speakingRequestHints.
  ///
  /// In en, this message translates to:
  /// **'Get hints'**
  String get speakingRequestHints;

  /// No description provided for @speakingHintsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hints available.'**
  String get speakingHintsEmpty;

  /// No description provided for @speakingEnd.
  ///
  /// In en, this message translates to:
  /// **'End conversation'**
  String get speakingEnd;

  /// No description provided for @speakingEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this conversation? You cannot add replies afterwards. Pending answers will continue processing.'**
  String get speakingEndConfirm;

  /// No description provided for @speakingEnding.
  ///
  /// In en, this message translates to:
  /// **'Ending conversation...'**
  String get speakingEnding;

  /// No description provided for @speakingEvaluationDelayed.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your evaluation. Please come back later to view the report.'**
  String get speakingEvaluationDelayed;

  /// No description provided for @speakingReportDelayedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your report is not ready yet'**
  String get speakingReportDelayedTitle;

  /// No description provided for @speakingReportCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get speakingReportCheckAgain;

  /// No description provided for @speakingMicrophoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone is unavailable. Please try again.'**
  String get speakingMicrophoneUnavailable;

  /// No description provided for @speakingEndUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'The conversation end has not been confirmed. Check its status to continue.'**
  String get speakingEndUnconfirmed;

  /// No description provided for @speakingResponseDelayed.
  ///
  /// In en, this message translates to:
  /// **'No response has arrived yet. Check the status or leave and continue later.'**
  String get speakingResponseDelayed;

  /// No description provided for @speakingReport.
  ///
  /// In en, this message translates to:
  /// **'Conversation report'**
  String get speakingReport;

  /// No description provided for @speakingEvaluating.
  ///
  /// In en, this message translates to:
  /// **'Your report is being prepared.'**
  String get speakingEvaluating;

  /// No description provided for @speakingEvaluationFailed.
  ///
  /// In en, this message translates to:
  /// **'Your report could not be prepared.'**
  String get speakingEvaluationFailed;

  /// No description provided for @speakingRetrySession.
  ///
  /// In en, this message translates to:
  /// **'Retry session processing'**
  String get speakingRetrySession;

  /// No description provided for @speakingNotAssessed.
  ///
  /// In en, this message translates to:
  /// **'Not assessed'**
  String get speakingNotAssessed;

  /// No description provided for @speakingTaskScore.
  ///
  /// In en, this message translates to:
  /// **'Task completion'**
  String get speakingTaskScore;

  /// No description provided for @speakingFluencyScore.
  ///
  /// In en, this message translates to:
  /// **'Fluency score'**
  String get speakingFluencyScore;

  /// No description provided for @speakingIntonationScore.
  ///
  /// In en, this message translates to:
  /// **'Intonation score'**
  String get speakingIntonationScore;

  /// No description provided for @speakingXp.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get speakingXp;

  /// No description provided for @speakingStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get speakingStrengths;

  /// No description provided for @speakingWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Areas to improve'**
  String get speakingWeaknesses;

  /// No description provided for @speakingFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get speakingFeedback;

  /// No description provided for @speakingCorrections.
  ///
  /// In en, this message translates to:
  /// **'Answer feedback'**
  String get speakingCorrections;

  /// No description provided for @speakingNoCorrections.
  ///
  /// In en, this message translates to:
  /// **'No corrections returned.'**
  String get speakingNoCorrections;

  /// No description provided for @speakingEvaluationPending.
  ///
  /// In en, this message translates to:
  /// **'Feedback is being prepared.'**
  String get speakingEvaluationPending;

  /// No description provided for @speakingActive.
  ///
  /// In en, this message translates to:
  /// **'Unfinished conversations'**
  String get speakingActive;

  /// No description provided for @speakingActiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unfinished conversations.'**
  String get speakingActiveEmpty;

  /// No description provided for @speakingDone.
  ///
  /// In en, this message translates to:
  /// **'Back to scenarios'**
  String get speakingDone;

  /// No description provided for @speakingChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another scenario'**
  String get speakingChooseAnother;

  /// No description provided for @speakingAbandonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this conversation and choose another? The current conversation will not be ended or deleted.'**
  String get speakingAbandonConfirm;

  /// No description provided for @speakingWpm.
  ///
  /// In en, this message translates to:
  /// **'Words per minute'**
  String get speakingWpm;

  /// No description provided for @speakingDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (seconds)'**
  String get speakingDuration;

  /// No description provided for @speakingScenarios.
  ///
  /// In en, this message translates to:
  /// **'Choose a situation'**
  String get speakingScenarios;

  /// No description provided for @speakingStart.
  ///
  /// In en, this message translates to:
  /// **'Start conversation'**
  String get speakingStart;

  /// No description provided for @speakingResume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get speakingResume;

  /// No description provided for @speakingStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting conversation...'**
  String get speakingStarting;

  /// No description provided for @speakingWaiting.
  ///
  /// In en, this message translates to:
  /// **'AI is responding...'**
  String get speakingWaiting;

  /// No description provided for @speakingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing your speech...'**
  String get speakingProcessing;

  /// No description provided for @speakingProcessingDelayed.
  ///
  /// In en, this message translates to:
  /// **'The response is not ready yet. Check again or leave and resume later.'**
  String get speakingProcessingDelayed;

  /// No description provided for @speakingUploading.
  ///
  /// In en, this message translates to:
  /// **'Sending your answer...'**
  String get speakingUploading;

  /// No description provided for @speakingRecovering.
  ///
  /// In en, this message translates to:
  /// **'Restoring conversation...'**
  String get speakingRecovering;

  /// No description provided for @speakingAudioPending.
  ///
  /// In en, this message translates to:
  /// **'Preparing voice...'**
  String get speakingAudioPending;

  /// No description provided for @speakingReady.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get speakingReady;

  /// No description provided for @speakingMic.
  ///
  /// In en, this message translates to:
  /// **'Record your reply'**
  String get speakingMic;

  /// No description provided for @speakingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing microphone...'**
  String get speakingPreparing;

  /// No description provided for @speakingListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get speakingListening;

  /// No description provided for @speakingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and send'**
  String get speakingStop;

  /// No description provided for @speakingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get speakingCancel;

  /// No description provided for @speakingDismiss.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get speakingDismiss;

  /// No description provided for @speakingReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay response'**
  String get speakingReplay;

  /// No description provided for @speakingStopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get speakingStopAudio;

  /// No description provided for @speakingCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get speakingCoach;

  /// No description provided for @speakingYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get speakingYou;

  /// No description provided for @speakingRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get speakingRetry;

  /// No description provided for @speakingCheckStatus.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get speakingCheckStatus;

  /// No description provided for @speakingRetryProcessing.
  ///
  /// In en, this message translates to:
  /// **'Retry processing'**
  String get speakingRetryProcessing;

  /// No description provided for @speakingRetrying.
  ///
  /// In en, this message translates to:
  /// **'Requesting processing retry...'**
  String get speakingRetrying;

  /// No description provided for @speakingTurnFailed.
  ///
  /// In en, this message translates to:
  /// **'This conversation turn could not be processed.'**
  String get speakingTurnFailed;

  /// No description provided for @speakingLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get speakingLoadMore;

  /// No description provided for @speakingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No situations available yet.'**
  String get speakingEmpty;

  /// No description provided for @speakingError.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete this action. Your conversation is retained.'**
  String get speakingError;

  /// No description provided for @speakingAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This audio is unavailable. You can still read the response.'**
  String get speakingAudioUnavailable;

  /// No description provided for @speakingPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record your reply.'**
  String get speakingPermission;

  /// No description provided for @speakingSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get speakingSettings;

  /// No description provided for @speakingShort.
  ///
  /// In en, this message translates to:
  /// **'Record at least one second before sending.'**
  String get speakingShort;

  /// No description provided for @speakingSilence.
  ///
  /// In en, this message translates to:
  /// **'No speech was detected. Please try again.'**
  String get speakingSilence;

  /// No description provided for @speakingEndQueued.
  ///
  /// In en, this message translates to:
  /// **'Finishing the current reply before ending this conversation.'**
  String get speakingEndQueued;

  /// No description provided for @speakingImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve'**
  String get speakingImprove;

  /// No description provided for @speakingImproveSentence.
  ///
  /// In en, this message translates to:
  /// **'Improve your sentence'**
  String get speakingImproveSentence;

  /// No description provided for @speakingYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get speakingYouSaid;

  /// No description provided for @speakingSuggestedPhrase.
  ///
  /// In en, this message translates to:
  /// **'Suggested phrasing'**
  String get speakingSuggestedPhrase;

  /// No description provided for @speakingFormat.
  ///
  /// In en, this message translates to:
  /// **'The recording cannot be used. Please record again.'**
  String get speakingFormat;

  /// No description provided for @speakingSize.
  ///
  /// In en, this message translates to:
  /// **'The recording is too large or too long.'**
  String get speakingSize;

  /// No description provided for @speakingConflict.
  ///
  /// In en, this message translates to:
  /// **'This reply could not be matched safely. Restore the conversation before continuing.'**
  String get speakingConflict;

  /// No description provided for @speakingQuota.
  ///
  /// In en, this message translates to:
  /// **'You have used all speaking attempts. Please come back tomorrow.'**
  String get speakingQuota;

  /// No description provided for @speakingLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave?'**
  String get speakingLeaveTitle;

  /// No description provided for @speakingLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Leave to continue later, or end for feedback if you have spoken. Unsent recordings will be discarded.'**
  String get speakingLeaveMessage;

  /// No description provided for @speakingStay.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get speakingStay;

  /// No description provided for @speakingLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave conversation'**
  String get speakingLeave;

  /// No description provided for @speakingNewResponse.
  ///
  /// In en, this message translates to:
  /// **'New response'**
  String get speakingNewResponse;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Nexlingo'**
  String get appName;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing your learning space'**
  String get splashTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @appOnboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Nexlingo'**
  String get appOnboardingWelcomeTitle;

  /// No description provided for @appOnboardingWelcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Start with a short intro, then continue to sign in or restore your session.'**
  String get appOnboardingWelcomeDescription;

  /// No description provided for @appOnboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get appOnboardingStart;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Learn English Your Way'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Heading.
  ///
  /// In en, this message translates to:
  /// **'Learn English'**
  String get onboardingPage1Heading;

  /// No description provided for @onboardingPage1Emphasis.
  ///
  /// In en, this message translates to:
  /// **'Your Way'**
  String get onboardingPage1Emphasis;

  /// No description provided for @onboardingPage1Description.
  ///
  /// In en, this message translates to:
  /// **'Build a learning journey based on your goals, level, and daily schedule.'**
  String get onboardingPage1Description;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Practice Every Day'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Heading.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get onboardingPage2Heading;

  /// No description provided for @onboardingPage2Emphasis.
  ///
  /// In en, this message translates to:
  /// **'Every Day'**
  String get onboardingPage2Emphasis;

  /// No description provided for @onboardingPage2Description.
  ///
  /// In en, this message translates to:
  /// **'Improve your speaking, pronunciation, vocabulary, and communication skills through practical exercises.'**
  String get onboardingPage2Description;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Practice With Smart Feedback'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Heading.
  ///
  /// In en, this message translates to:
  /// **'Practice With'**
  String get onboardingPage3Heading;

  /// No description provided for @onboardingPage3Emphasis.
  ///
  /// In en, this message translates to:
  /// **'Smart Feedback'**
  String get onboardingPage3Emphasis;

  /// No description provided for @onboardingPage3Description.
  ///
  /// In en, this message translates to:
  /// **'Get clear feedback from your practice to see your progress and know what to learn next.'**
  String get onboardingPage3Description;

  /// No description provided for @onboardingLoadingStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking your onboarding progress'**
  String get onboardingLoadingStatus;

  /// No description provided for @onboardingStatusErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load onboarding'**
  String get onboardingStatusErrorTitle;

  /// No description provided for @onboardingCompleting.
  ///
  /// In en, this message translates to:
  /// **'Finishing your setup'**
  String get onboardingCompleting;

  /// No description provided for @accountSetupCongratulationsTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re ready to start'**
  String get accountSetupCongratulationsTitle;

  /// No description provided for @accountSetupCongratulationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account setup is complete. Continue to Nexlingo.'**
  String get accountSetupCongratulationsDescription;

  /// No description provided for @accountSetupStartLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get accountSetupStartLearning;

  /// No description provided for @placementLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your placement test'**
  String get placementLoading;

  /// No description provided for @placementErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not continue placement test'**
  String get placementErrorTitle;

  /// No description provided for @placementTitle.
  ///
  /// In en, this message translates to:
  /// **'English placement test'**
  String get placementTitle;

  /// No description provided for @placementIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'English placement test'**
  String get placementIntroTitle;

  /// No description provided for @placementIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'This short test helps determine your current level and choose a suitable learning path.'**
  String get placementIntroDescription;

  /// No description provided for @placementStartSurvey.
  ///
  /// In en, this message translates to:
  /// **'Start survey'**
  String get placementStartSurvey;

  /// No description provided for @placementStartTest.
  ///
  /// In en, this message translates to:
  /// **'Start placement test'**
  String get placementStartTest;

  /// No description provided for @placementSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip placement test'**
  String get placementSkip;

  /// No description provided for @placementResumeSurvey.
  ///
  /// In en, this message translates to:
  /// **'Continue placement test'**
  String get placementResumeSurvey;

  /// No description provided for @placementLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get placementLogoutTitle;

  /// No description provided for @placementLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of this account?'**
  String get placementLogoutMessage;

  /// No description provided for @placementLogoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get placementLogoutCancel;

  /// No description provided for @placementLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get placementLogoutConfirm;

  /// No description provided for @onboardingUnsupportedTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not determine your setup step'**
  String get onboardingUnsupportedTitle;

  /// No description provided for @onboardingUnsupportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session is active, but the backend returned an onboarding state the app cannot safely interpret.'**
  String get onboardingUnsupportedMessage;

  /// No description provided for @onboardingUnsupportedStatusEvidence.
  ///
  /// In en, this message translates to:
  /// **'Backend status: nextStep={nextStep}; placement completed={placementCompleted}; goal survey completed={goalSurveyCompleted}; settings completed={settingsCompleted}; onboarding completed={onboardingCompleted}.'**
  String onboardingUnsupportedStatusEvidence(
    String nextStep,
    String placementCompleted,
    String goalSurveyCompleted,
    String settingsCompleted,
    String onboardingCompleted,
  );

  /// No description provided for @onboardingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get onboardingRetry;

  /// No description provided for @placementProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String placementProgress(int current, int total);

  /// No description provided for @placementListeningCue.
  ///
  /// In en, this message translates to:
  /// **'Listen to the prompt from the server, then choose the best answer.'**
  String get placementListeningCue;

  /// No description provided for @placementAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get placementAnswerLabel;

  /// No description provided for @placementReadingPassage.
  ///
  /// In en, this message translates to:
  /// **'Reading passage'**
  String get placementReadingPassage;

  /// No description provided for @placementReadingChoose.
  ///
  /// In en, this message translates to:
  /// **'Read the passage, then choose the best answer below.'**
  String get placementReadingChoose;

  /// No description provided for @placementReadingEnter.
  ///
  /// In en, this message translates to:
  /// **'Read the passage, then enter your answer below.'**
  String get placementReadingEnter;

  /// No description provided for @placementAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose or enter an answer to continue.'**
  String get placementAnswerRequired;

  /// No description provided for @placementSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting'**
  String get placementSubmitting;

  /// No description provided for @placementSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit answer'**
  String get placementSubmit;

  /// No description provided for @placementPronunciationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Record this word'**
  String get placementPronunciationPrompt;

  /// No description provided for @placementStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get placementStartRecording;

  /// No description provided for @placementStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get placementStopRecording;

  /// No description provided for @placementRetakeRecording.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get placementRetakeRecording;

  /// No description provided for @placementRecordingRequired.
  ///
  /// In en, this message translates to:
  /// **'Record your pronunciation to continue.'**
  String get placementRecordingRequired;

  /// No description provided for @placementRecordingReady.
  ///
  /// In en, this message translates to:
  /// **'Recording ready ({duration})'**
  String placementRecordingReady(String duration);

  /// No description provided for @placementSubmitRecording.
  ///
  /// In en, this message translates to:
  /// **'Submit recording'**
  String get placementSubmitRecording;

  /// No description provided for @placementResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your placement result'**
  String get placementResultTitle;

  /// No description provided for @placementResultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your result comes from the placement service.'**
  String get placementResultSubtitle;

  /// No description provided for @placementScoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String placementScoreSummary(int correct, int total);

  /// No description provided for @placementStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get placementStrengths;

  /// No description provided for @placementWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Focus areas'**
  String get placementWeaknesses;

  /// No description provided for @placementContinueGoal.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get placementContinueGoal;

  /// No description provided for @placementLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in placement test?'**
  String get placementLeaveTitle;

  /// No description provided for @placementLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Your placement progress is managed by your account. Continue here to finish setup.'**
  String get placementLeaveMessage;

  /// No description provided for @placementStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get placementStay;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us your goal'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'These answers help the backend prepare your learning roadmap.'**
  String get onboardingGoalDescription;

  /// No description provided for @goalLearningPurposeLabel.
  ///
  /// In en, this message translates to:
  /// **'Learning purpose'**
  String get goalLearningPurposeLabel;

  /// No description provided for @goalSurveyLearningPurposeDailyCommunication.
  ///
  /// In en, this message translates to:
  /// **'Daily communication'**
  String get goalSurveyLearningPurposeDailyCommunication;

  /// No description provided for @goalSurveyLearningPurposeCareer.
  ///
  /// In en, this message translates to:
  /// **'Work & career'**
  String get goalSurveyLearningPurposeCareer;

  /// No description provided for @goalSurveyLearningPurposeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get goalSurveyLearningPurposeTravel;

  /// No description provided for @goalSurveyLearningPurposeStudyExam.
  ///
  /// In en, this message translates to:
  /// **'Study & exams'**
  String get goalSurveyLearningPurposeStudyExam;

  /// No description provided for @goalSurveyLearningPurposeSelfImprovement.
  ///
  /// In en, this message translates to:
  /// **'Self-improvement'**
  String get goalSurveyLearningPurposeSelfImprovement;

  /// No description provided for @goalFocusSkillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus skills'**
  String get goalFocusSkillsLabel;

  /// No description provided for @goalFocusSkillsMaxError.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {max} focus skills.'**
  String goalFocusSkillsMaxError(int max);

  /// No description provided for @goalSurveyFocusSkillSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get goalSurveyFocusSkillSpeaking;

  /// No description provided for @goalSurveyFocusSkillListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get goalSurveyFocusSkillListening;

  /// No description provided for @goalSurveyFocusSkillPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get goalSurveyFocusSkillPronunciation;

  /// No description provided for @goalSurveyFocusSkillVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get goalSurveyFocusSkillVocabulary;

  /// No description provided for @goalSurveyFocusSkillGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get goalSurveyFocusSkillGrammar;

  /// No description provided for @goalSurveyFocusSkillReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get goalSurveyFocusSkillReading;

  /// No description provided for @goalSurveyFocusSkillWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get goalSurveyFocusSkillWriting;

  /// No description provided for @goalEnvironmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred study environment'**
  String get goalEnvironmentLabel;

  /// No description provided for @goalSurveyPreferredEnvironmentMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile & flexible'**
  String get goalSurveyPreferredEnvironmentMobile;

  /// No description provided for @goalSurveyPreferredEnvironmentGuided.
  ///
  /// In en, this message translates to:
  /// **'Guided learning'**
  String get goalSurveyPreferredEnvironmentGuided;

  /// No description provided for @goalSurveyPreferredEnvironmentPracticeFirst.
  ///
  /// In en, this message translates to:
  /// **'Practice-first'**
  String get goalSurveyPreferredEnvironmentPracticeFirst;

  /// No description provided for @goalSurveyPreferredEnvironmentBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get goalSurveyPreferredEnvironmentBalanced;

  /// No description provided for @goalExperienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous English experience'**
  String get goalExperienceLabel;

  /// No description provided for @goalSurveyPreviousExperienceBeginner.
  ///
  /// In en, this message translates to:
  /// **'Just starting'**
  String get goalSurveyPreviousExperienceBeginner;

  /// No description provided for @goalSurveyPreviousExperienceBasic.
  ///
  /// In en, this message translates to:
  /// **'Know the basics'**
  String get goalSurveyPreviousExperienceBasic;

  /// No description provided for @goalSurveyPreviousExperienceIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Some practical experience'**
  String get goalSurveyPreviousExperienceIntermediate;

  /// No description provided for @goalSurveyPreviousExperienceReturning.
  ///
  /// In en, this message translates to:
  /// **'Returning learner'**
  String get goalSurveyPreviousExperienceReturning;

  /// No description provided for @goalDailyMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily study minutes (optional)'**
  String get goalDailyMinutesLabel;

  /// No description provided for @goalSurveyDailyMinutesOption.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String goalSurveyDailyMinutesOption(int minutes);

  /// No description provided for @onboardingGoalSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal preferences saved.'**
  String get onboardingGoalSaved;

  /// No description provided for @goalSurveySubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get goalSurveySubmit;

  /// No description provided for @onboardingSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a daily goal'**
  String get onboardingSettingsTitle;

  /// No description provided for @onboardingSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Select one of the daily XP goals supported by the backend.'**
  String get onboardingSettingsDescription;

  /// No description provided for @settingsDailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily XP goal'**
  String get settingsDailyGoalLabel;

  /// No description provided for @dailyGoalXpOption.
  ///
  /// In en, this message translates to:
  /// **'{goal} XP'**
  String dailyGoalXpOption(int goal);

  /// No description provided for @settingsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get settingsSubmit;

  /// No description provided for @onboardingSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Daily goal saved.'**
  String get onboardingSettingsSaved;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your English learning path.'**
  String get loginSubtitle;

  /// No description provided for @loginHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get loginHeaderTitle;

  /// No description provided for @loginHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to your learning journey.'**
  String get loginHeaderSubtitle;

  /// No description provided for @loginFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Continue your English learning path.'**
  String get loginFormDescription;

  /// No description provided for @registerHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Start learning today'**
  String get registerHeaderTitle;

  /// No description provided for @registerHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your English skills one lesson at a time.'**
  String get registerHeaderSubtitle;

  /// No description provided for @registerFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Create an account to start your learning journey.'**
  String get registerFormDescription;

  /// No description provided for @registerSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Registration successful. Log in to continue.'**
  String get registerSuccessMessage;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Check your details and try again.'**
  String get registerFailed;

  /// No description provided for @notificationErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get notificationErrorLabel;

  /// No description provided for @notificationSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get notificationSuccessLabel;

  /// No description provided for @notificationWarningLabel.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get notificationWarningLabel;

  /// No description provided for @notificationInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get notificationInfoLabel;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'NexLingo Premium'**
  String get premiumTitle;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full learning path, pronunciation practice and advanced content.'**
  String get premiumSubtitle;

  /// No description provided for @premiumSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get premiumSixMonths;

  /// No description provided for @premiumOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get premiumOneYear;

  /// No description provided for @premiumLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get premiumLifetime;

  /// No description provided for @premiumFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access to features'**
  String get premiumFullAccess;

  /// No description provided for @premiumAdvancedAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access to features and advanced content'**
  String get premiumAdvancedAccess;

  /// No description provided for @premiumLifetimeAccess.
  ///
  /// In en, this message translates to:
  /// **'Permanent access. Buy once, use forever.'**
  String get premiumLifetimeAccess;

  /// No description provided for @premiumPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular plan'**
  String get premiumPopular;

  /// No description provided for @premiumSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Need learning guidance or support?'**
  String get premiumSupportTitle;

  /// No description provided for @premiumSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'NexLingo is here to help.'**
  String get premiumSupportSubtitle;

  /// No description provided for @premiumSupportAction.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get premiumSupportAction;

  /// No description provided for @premiumUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade now'**
  String get premiumUpgradeAction;

  /// No description provided for @homeUpgradePro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade PRO'**
  String get homeUpgradePro;

  /// No description provided for @premiumSecurePayment.
  ///
  /// In en, this message translates to:
  /// **'Safe and secure payment'**
  String get premiumSecurePayment;

  /// No description provided for @premiumAnytime.
  ///
  /// In en, this message translates to:
  /// **'Learn anytime'**
  String get premiumAnytime;

  /// No description provided for @premiumUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get premiumUnlimited;

  /// No description provided for @premiumContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get premiumContent;

  /// No description provided for @premiumExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get premiumExclusive;

  /// No description provided for @premiumProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get premiumProgress;

  /// No description provided for @premiumPersonalized.
  ///
  /// In en, this message translates to:
  /// **'Personalized'**
  String get premiumPersonalized;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @dontHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccountPrompt;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @rememberMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMeLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginInProgress.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get loginInProgress;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @loginWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginWithGoogle;

  /// No description provided for @oauthSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in session has expired. Please try again.'**
  String get oauthSessionExpired;

  /// No description provided for @oauthAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Your account has been locked.'**
  String get oauthAccountLocked;

  /// No description provided for @oauthLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in could not finish. Please try again.'**
  String get oauthLoginFailed;

  /// No description provided for @oauthNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your connection and try signing in again.'**
  String get oauthNetworkError;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @registrationLegalPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our '**
  String get registrationLegalPrefix;

  /// No description provided for @registrationLegalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get registrationLegalTerms;

  /// No description provided for @registrationLegalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get registrationLegalPrivacy;

  /// No description provided for @registrationLegalJoiner.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get registrationLegalJoiner;

  /// No description provided for @registrationLegalSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get registrationLegalSuffix;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with letters and numbers.'**
  String get invalidPassword;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Check your credentials and try again.'**
  String get loginFailed;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a secure profile and placement-ready setup.'**
  String get registerSubtitle;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email and enter the 6-digit verification code to continue.'**
  String get otpSubtitle;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @learningTab.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learningTab;

  /// No description provided for @progressTab.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTab;

  /// No description provided for @progressOverviewSection.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get progressOverviewSection;

  /// No description provided for @progressDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Learning details'**
  String get progressDetailsSection;

  /// No description provided for @progressSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressSnapshot;

  /// No description provided for @progressLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get progressLongestStreak;

  /// No description provided for @progressHistorySection.
  ///
  /// In en, this message translates to:
  /// **'Practice history'**
  String get progressHistorySection;

  /// No description provided for @progressLoadFailure.
  ///
  /// In en, this message translates to:
  /// **'Progress could not be updated.'**
  String get progressLoadFailure;

  /// No description provided for @progressNoMetrics.
  ///
  /// In en, this message translates to:
  /// **'No progress available yet.'**
  String get progressNoMetrics;

  /// No description provided for @practiceSpeakingDescription.
  ///
  /// In en, this message translates to:
  /// **'Conversation practice with your AI coach'**
  String get practiceSpeakingDescription;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileGaugeLevel.
  ///
  /// In en, this message translates to:
  /// **'CEFR level'**
  String get profileGaugeLevel;

  /// No description provided for @profileAbilityScore.
  ///
  /// In en, this message translates to:
  /// **'Ability score'**
  String get profileAbilityScore;

  /// No description provided for @profileAssessedOn.
  ///
  /// In en, this message translates to:
  /// **'Assessed on'**
  String get profileAssessedOn;

  /// No description provided for @profileRoadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Your roadmap'**
  String get profileRoadmapTitle;

  /// No description provided for @profileRoadmapBody.
  ///
  /// In en, this message translates to:
  /// **'Follow your personalized path to improve your English.'**
  String get profileRoadmapBody;

  /// No description provided for @profilePremiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'More ways to learn with NexLingo'**
  String get profilePremiumHeadline;

  /// No description provided for @profilePremiumSpeaking.
  ///
  /// In en, this message translates to:
  /// **'AI speaking practice'**
  String get profilePremiumSpeaking;

  /// No description provided for @profilePremiumPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation feedback'**
  String get profilePremiumPronunciation;

  /// No description provided for @profilePremiumPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans for your learning'**
  String get profilePremiumPlans;

  /// No description provided for @profilePremiumAction.
  ///
  /// In en, this message translates to:
  /// **'Explore plans'**
  String get profilePremiumAction;

  /// No description provided for @profileLearningTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning profile'**
  String get profileLearningTitle;

  /// No description provided for @profileCurrentLevel.
  ///
  /// In en, this message translates to:
  /// **'Current CEFR level'**
  String get profileCurrentLevel;

  /// No description provided for @profileSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill snapshot'**
  String get profileSkillsTitle;

  /// No description provided for @profileLearningFootprint.
  ///
  /// In en, this message translates to:
  /// **'Your learning journey'**
  String get profileLearningFootprint;

  /// No description provided for @profileActivityCount.
  ///
  /// In en, this message translates to:
  /// **'Learning activities'**
  String get profileActivityCount;

  /// No description provided for @profileStreakCount.
  ///
  /// In en, this message translates to:
  /// **'Consecutive days'**
  String get profileStreakCount;

  /// No description provided for @profileAssessmentDate.
  ///
  /// In en, this message translates to:
  /// **'Assessed on {date}'**
  String profileAssessmentDate(String date);

  /// No description provided for @profileUnassessedBody.
  ///
  /// In en, this message translates to:
  /// **'Your assessment results will appear as you learn.'**
  String get profileUnassessedBody;

  /// No description provided for @profilePlacementAction.
  ///
  /// In en, this message translates to:
  /// **'Check placement status'**
  String get profilePlacementAction;

  /// No description provided for @profileLearningPlan.
  ///
  /// In en, this message translates to:
  /// **'Learning plan'**
  String get profileLearningPlan;

  /// No description provided for @profileSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support & account access'**
  String get profileSupportSection;

  /// No description provided for @profileApplicationSection.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get profileApplicationSection;

  /// No description provided for @profileSettingsSummary.
  ///
  /// In en, this message translates to:
  /// **'Language and appearance'**
  String get profileSettingsSummary;

  /// No description provided for @profileOtherSection.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileOtherSection;

  /// No description provided for @profileTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get profileTermsOfService;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileCustomerSupport.
  ///
  /// In en, this message translates to:
  /// **'Customer support'**
  String get profileCustomerSupport;

  /// No description provided for @profileOpenLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page. Please try again.'**
  String get profileOpenLinkFailed;

  /// No description provided for @profilePersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get profilePersonalInformation;

  /// No description provided for @profileNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get profileNotProvided;

  /// No description provided for @practiceTab.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTab;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTitle;

  /// No description provided for @homeGreetingWithName.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreetingWithName(String name);

  /// No description provided for @homeGenericGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get homeGenericGreeting;

  /// No description provided for @homePracticePrompt.
  ///
  /// In en, this message translates to:
  /// **'What can you practice now?'**
  String get homePracticePrompt;

  /// No description provided for @homeHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get homeHeroEyebrow;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice a sentence'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroPromise.
  ///
  /// In en, this message translates to:
  /// **'Record a sentence and get feedback'**
  String get homeHeroPromise;

  /// No description provided for @homeHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a sentence exercise, record it, and review pronunciation feedback.'**
  String get homeHeroDescription;

  /// No description provided for @homeSentencePronunciationCta.
  ///
  /// In en, this message translates to:
  /// **'Start sentence practice'**
  String get homeSentencePronunciationCta;

  /// No description provided for @homeSentencePronunciationSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open Pronunciation Learning'**
  String get homeSentencePronunciationSemantics;

  /// No description provided for @homeDialogueTitle.
  ///
  /// In en, this message translates to:
  /// **'Dialogue practice'**
  String get homeDialogueTitle;

  /// No description provided for @homeDialogueDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice speaking turns in dialogue scenarios.'**
  String get homeDialogueDescription;

  /// No description provided for @homeDialogueAction.
  ///
  /// In en, this message translates to:
  /// **'Open dialogues'**
  String get homeDialogueAction;

  /// No description provided for @homeDialogueSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open dialogue pronunciation practice'**
  String get homeDialogueSemantics;

  /// No description provided for @homeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation history'**
  String get homeHistoryTitle;

  /// No description provided for @homeHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review your previous pronunciation assessments.'**
  String get homeHistoryDescription;

  /// No description provided for @homeHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'View pronunciation history'**
  String get homeHistoryAction;

  /// No description provided for @homeHistorySemantics.
  ///
  /// In en, this message translates to:
  /// **'View pronunciation history'**
  String get homeHistorySemantics;

  /// No description provided for @learningTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning path'**
  String get learningTitle;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSystemSection.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get settingsSystemSection;

  /// No description provided for @settingsSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportSection;

  /// No description provided for @settingsManagementSection.
  ///
  /// In en, this message translates to:
  /// **'Account management'**
  String get settingsManagementSection;

  /// No description provided for @changePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordAction;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Update your password for this account.'**
  String get changePasswordDescription;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordButton;

  /// No description provided for @changePasswordSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get changePasswordSuccessMessage;

  /// No description provided for @changePasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your password. Check your details and try again.'**
  String get changePasswordFailed;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutButton;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of NexLingo?'**
  String get logoutConfirmationMessage;

  /// No description provided for @placementExitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get placementExitAction;

  /// No description provided for @placementExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit test?'**
  String get placementExitTitle;

  /// No description provided for @placementExitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your saved progress is preserved. You can resume the current question when you return.'**
  String get placementExitMessage;

  /// No description provided for @placementSubmitFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit answer'**
  String get placementSubmitFailureTitle;

  /// No description provided for @placementSubmitFailureMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t process your answer right now. You can continue and try again, or exit and come back later.'**
  String get placementSubmitFailureMessage;

  /// No description provided for @placementExitLater.
  ///
  /// In en, this message translates to:
  /// **'Exit and try later'**
  String get placementExitLater;

  /// No description provided for @placementContinueTest.
  ///
  /// In en, this message translates to:
  /// **'Continue test'**
  String get placementContinueTest;

  /// No description provided for @placementIntroFailureMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete your request. Please try again in a moment.'**
  String get placementIntroFailureMessage;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get languageVietnamese;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Production module placeholder for the next iteration.'**
  String get comingSoon;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The page you requested does not exist.'**
  String get notFoundMessage;

  /// No description provided for @pronunciationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get pronunciationTitle;

  /// No description provided for @pronunciationPractice.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Practice'**
  String get pronunciationPractice;

  /// No description provided for @pronunciationExercises.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Exercises'**
  String get pronunciationExercises;

  /// No description provided for @pronunciationExerciseListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a sentence to practice'**
  String get pronunciationExerciseListSubtitle;

  /// No description provided for @pronunciationExerciseIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice your pronunciation'**
  String get pronunciationExerciseIntroTitle;

  /// No description provided for @pronunciationExerciseIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a sentence, record your voice and receive detailed feedback.'**
  String get pronunciationExerciseIntroMessage;

  /// No description provided for @pronunciationExerciseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pronunciation exercises'**
  String get pronunciationExerciseEmptyTitle;

  /// No description provided for @pronunciationExerciseEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New practice sentences will be added soon.'**
  String get pronunciationExerciseEmptyMessage;

  /// No description provided for @pronunciationExerciseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load exercises'**
  String get pronunciationExerciseErrorTitle;

  /// No description provided for @pronunciationExerciseErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get pronunciationExerciseErrorMessage;

  /// No description provided for @selectExercise.
  ///
  /// In en, this message translates to:
  /// **'Select an exercise to practice'**
  String get selectExercise;

  /// No description provided for @exerciseFilterDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Filter by difficulty'**
  String get exerciseFilterDifficulty;

  /// No description provided for @exerciseDifficultyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exerciseDifficultyAll;

  /// No description provided for @exerciseDifficultyBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get exerciseDifficultyBeginner;

  /// No description provided for @exerciseDifficultyIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get exerciseDifficultyIntermediate;

  /// No description provided for @exerciseDifficultyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get exerciseDifficultyAdvanced;

  /// No description provided for @targetSentence.
  ///
  /// In en, this message translates to:
  /// **'Target sentence'**
  String get targetSentence;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @listenToReference.
  ///
  /// In en, this message translates to:
  /// **'Listen to reference'**
  String get listenToReference;

  /// No description provided for @playReference.
  ///
  /// In en, this message translates to:
  /// **'Play reference audio'**
  String get playReference;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get stopAudio;

  /// No description provided for @startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get startRecording;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recording;

  /// No description provided for @recordingDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get recordingDuration;

  /// No description provided for @reRecord.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get reRecord;

  /// No description provided for @playRecording.
  ///
  /// In en, this message translates to:
  /// **'Play my recording'**
  String get playRecording;

  /// No description provided for @discardRecording.
  ///
  /// In en, this message translates to:
  /// **'Discard recording'**
  String get discardRecording;

  /// No description provided for @submitAssessment.
  ///
  /// In en, this message translates to:
  /// **'Submit for assessment'**
  String get submitAssessment;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get uploading;

  /// No description provided for @uploadProgress.
  ///
  /// In en, this message translates to:
  /// **'Upload progress'**
  String get uploadProgress;

  /// No description provided for @assessmentResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment Result'**
  String get assessmentResultTitle;

  /// No description provided for @pronunciationScore.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Score'**
  String get pronunciationScore;

  /// No description provided for @classificationWrong.
  ///
  /// In en, this message translates to:
  /// **'Needs Practice'**
  String get classificationWrong;

  /// No description provided for @classificationNearlyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Nearly Correct'**
  String get classificationNearlyCorrect;

  /// No description provided for @classificationCorrect.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get classificationCorrect;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @retryExercise.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retryExercise;

  /// No description provided for @continueToNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueToNext;

  /// No description provided for @microphonePermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone Access Required'**
  String get microphonePermissionRequired;

  /// No description provided for @microphonePermissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'To practice pronunciation, we need access to your microphone to record your speech.'**
  String get microphonePermissionExplanation;

  /// No description provided for @requestPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get requestPermission;

  /// No description provided for @microphonePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone Permission Denied'**
  String get microphonePermissionDenied;

  /// No description provided for @microphonePermissionDeniedExplanation.
  ///
  /// In en, this message translates to:
  /// **'You denied microphone permission. Please grant permission to continue practicing.'**
  String get microphonePermissionDeniedExplanation;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @microphonePermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone Permission Not Available'**
  String get microphonePermissionPermanentlyDenied;

  /// No description provided for @microphonePermissionPermanentlyDeniedExplanation.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission was permanently denied. Please enable it in your device settings.'**
  String get microphonePermissionPermanentlyDeniedExplanation;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @modelNotReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Preparing'**
  String get modelNotReadyTitle;

  /// No description provided for @modelNotReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'The pronunciation assessment service is being prepared. Please try again in a moment.'**
  String get modelNotReadyMessage;

  /// No description provided for @retryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry Upload'**
  String get retryUpload;

  /// No description provided for @errorRecordingFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording failed. Please try again.'**
  String get errorRecordingFailed;

  /// No description provided for @errorPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Playback failed. Please try again.'**
  String get errorPlaybackFailed;

  /// No description provided for @errorNetworkConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network.'**
  String get errorNetworkConnection;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @authRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'The system is taking too long to respond. Please try again later.'**
  String get authRequestTimeout;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Invalid input. Please check your recording.'**
  String get errorValidation;

  /// No description provided for @errorPayloadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Recording is too long. Please record a shorter clip.'**
  String get errorPayloadTooLarge;

  /// No description provided for @errorUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Audio format not supported. Please try again.'**
  String get errorUnsupportedFormat;

  /// No description provided for @errorServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error occurred. Please try again later.'**
  String get errorServerError;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnexpected;

  /// No description provided for @noExercisesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No exercises available'**
  String get noExercisesAvailable;

  /// No description provided for @loadingExercises.
  ///
  /// In en, this message translates to:
  /// **'Loading exercises'**
  String get loadingExercises;

  /// No description provided for @loadingExercise.
  ///
  /// In en, this message translates to:
  /// **'Loading exercise'**
  String get loadingExercise;

  /// No description provided for @assessmentHistory.
  ///
  /// In en, this message translates to:
  /// **'Assessment history'**
  String get assessmentHistory;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get viewHistory;

  /// No description provided for @attemptDetail.
  ///
  /// In en, this message translates to:
  /// **'Attempt detail'**
  String get attemptDetail;

  /// No description provided for @attemptId.
  ///
  /// In en, this message translates to:
  /// **'Attempt ID'**
  String get attemptId;

  /// No description provided for @modelVersion.
  ///
  /// In en, this message translates to:
  /// **'Model version'**
  String get modelVersion;

  /// No description provided for @modelName.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get modelName;

  /// No description provided for @dataFreezeVersion.
  ///
  /// In en, this message translates to:
  /// **'Data freeze'**
  String get dataFreezeVersion;

  /// No description provided for @scoreMappingVersion.
  ///
  /// In en, this message translates to:
  /// **'Score mapping'**
  String get scoreMappingVersion;

  /// No description provided for @probabilityWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong probability'**
  String get probabilityWrong;

  /// No description provided for @probabilityNearlyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Nearly correct probability'**
  String get probabilityNearlyCorrect;

  /// No description provided for @probabilityCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct probability'**
  String get probabilityCorrect;

  /// No description provided for @cancelUpload.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get cancelUpload;

  /// No description provided for @uploadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled'**
  String get uploadCancelled;

  /// No description provided for @servicePreparing.
  ///
  /// In en, this message translates to:
  /// **'Service preparing'**
  String get servicePreparing;

  /// No description provided for @requestInProgress.
  ///
  /// In en, this message translates to:
  /// **'Assessment in progress'**
  String get requestInProgress;

  /// No description provided for @recoverableAssessmentError.
  ///
  /// In en, this message translates to:
  /// **'Your recording was kept.'**
  String get recoverableAssessmentError;

  /// No description provided for @retrySameRecording.
  ///
  /// In en, this message translates to:
  /// **'Retry same recording'**
  String get retrySameRecording;

  /// No description provided for @startNewAssessment.
  ///
  /// In en, this message translates to:
  /// **'Start new assessment'**
  String get startNewAssessment;

  /// No description provided for @assessmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Assessment service unavailable'**
  String get assessmentUnavailable;

  /// No description provided for @attemptNotFound.
  ///
  /// In en, this message translates to:
  /// **'Assessment attempt was not found.'**
  String get attemptNotFound;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No assessment history'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed assessments from this local environment will appear here.'**
  String get historyEmptyMessage;

  /// No description provided for @historyOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review recent pronunciation attempts and open details.'**
  String get historyOverviewSubtitle;

  /// No description provided for @historyTotalAttempts.
  ///
  /// In en, this message translates to:
  /// **'Total attempts'**
  String get historyTotalAttempts;

  /// No description provided for @historyAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get historyAverageScore;

  /// No description provided for @historyLatestAttempt.
  ///
  /// In en, this message translates to:
  /// **'Latest attempt'**
  String get historyLatestAttempt;

  /// No description provided for @historyLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more history'**
  String get historyLoadMore;

  /// No description provided for @historyPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {totalPages}'**
  String historyPageIndicator(int page, int totalPages);

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusProcessing;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get statusUnknown;

  /// No description provided for @failureCode.
  ///
  /// In en, this message translates to:
  /// **'Failure code'**
  String get failureCode;

  /// No description provided for @failureMessage.
  ///
  /// In en, this message translates to:
  /// **'Failure message'**
  String get failureMessage;

  /// No description provided for @retryable.
  ///
  /// In en, this message translates to:
  /// **'Retryable'**
  String get retryable;

  /// No description provided for @completedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed at'**
  String get completedAt;

  /// No description provided for @pronunciationDetailedFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation details'**
  String get pronunciationDetailedFeedbackTitle;

  /// No description provided for @pronunciationCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get pronunciationCorrect;

  /// No description provided for @pronunciationNearlyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Nearly correct'**
  String get pronunciationNearlyCorrect;

  /// No description provided for @pronunciationWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get pronunciationWrong;

  /// No description provided for @pronunciationUnassessed.
  ///
  /// In en, this message translates to:
  /// **'Not assessed'**
  String get pronunciationUnassessed;

  /// No description provided for @pronunciationStatusHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Color guide'**
  String get pronunciationStatusHelpTitle;

  /// No description provided for @pronunciationStatusHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Explain pronunciation colors'**
  String get pronunciationStatusHelpTooltip;

  /// No description provided for @pronunciationStatusHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Colors come from the assessment result returned by the server.'**
  String get pronunciationStatusHelpMessage;

  /// No description provided for @pronunciationHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Learning'**
  String get pronunciationHomeTitle;

  /// No description provided for @pronunciationHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore IPA sounds and choose what to practice.'**
  String get pronunciationHomeSubtitle;

  /// No description provided for @pronunciationHomeIpaLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA Library'**
  String get pronunciationHomeIpaLibraryTitle;

  /// No description provided for @pronunciationHomeIpaLibraryDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore English sounds and examples.'**
  String get pronunciationHomeIpaLibraryDescription;

  /// No description provided for @pronunciationHomeRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Rules'**
  String get pronunciationHomeRulesTitle;

  /// No description provided for @pronunciationHomeRulesDescription.
  ///
  /// In en, this message translates to:
  /// **'Review sound patterns and guidance.'**
  String get pronunciationHomeRulesDescription;

  /// No description provided for @pronunciationRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Rules'**
  String get pronunciationRulesTitle;

  /// No description provided for @pronunciationRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse pronunciation guidance.'**
  String get pronunciationRulesSubtitle;

  /// No description provided for @pronunciationRulesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pronunciation rules yet'**
  String get pronunciationRulesEmptyTitle;

  /// No description provided for @pronunciationRulesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another category or refresh the rules list.'**
  String get pronunciationRulesEmptyMessage;

  /// No description provided for @pronunciationRulesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load pronunciation rules'**
  String get pronunciationRulesErrorTitle;

  /// No description provided for @pronunciationRuleDetailErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load pronunciation rule'**
  String get pronunciationRuleDetailErrorTitle;

  /// No description provided for @pronunciationRuleDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule details'**
  String get pronunciationRuleDetailTitle;

  /// No description provided for @pronunciationRuleInvalidRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation rule unavailable'**
  String get pronunciationRuleInvalidRouteTitle;

  /// No description provided for @pronunciationRuleExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get pronunciationRuleExamplesTitle;

  /// No description provided for @pronunciationRuleCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pronunciationRuleCategoryOther;

  /// No description provided for @pronunciationRuleCategoryWordStress.
  ///
  /// In en, this message translates to:
  /// **'Word stress'**
  String get pronunciationRuleCategoryWordStress;

  /// No description provided for @pronunciationRuleCategoryLinkingSounds.
  ///
  /// In en, this message translates to:
  /// **'Linking sounds'**
  String get pronunciationRuleCategoryLinkingSounds;

  /// No description provided for @pronunciationRuleCategoryEndingSounds.
  ///
  /// In en, this message translates to:
  /// **'Ending sounds'**
  String get pronunciationRuleCategoryEndingSounds;

  /// No description provided for @pronunciationRuleCategoryConsonantClusters.
  ///
  /// In en, this message translates to:
  /// **'Consonant clusters'**
  String get pronunciationRuleCategoryConsonantClusters;

  /// No description provided for @pronunciationRuleCategoryIntonation.
  ///
  /// In en, this message translates to:
  /// **'Intonation'**
  String get pronunciationRuleCategoryIntonation;

  /// No description provided for @pronunciationHomeMinimalPairsTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimal Pairs'**
  String get pronunciationHomeMinimalPairsTitle;

  /// No description provided for @pronunciationHomeMinimalPairsDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare sounds in similar words.'**
  String get pronunciationHomeMinimalPairsDescription;

  /// No description provided for @minimalPairsTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimal Pairs'**
  String get minimalPairsTitle;

  /// No description provided for @minimalPairsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare similar words by their contrasting IPA sounds.'**
  String get minimalPairsSubtitle;

  /// No description provided for @minimalPairsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No minimal pairs yet'**
  String get minimalPairsEmptyTitle;

  /// No description provided for @minimalPairsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Minimal pair comparisons from the pronunciation service will appear here.'**
  String get minimalPairsEmptyMessage;

  /// No description provided for @minimalPairsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load minimal pairs'**
  String get minimalPairsErrorTitle;

  /// No description provided for @minimalPairsListenFirst.
  ///
  /// In en, this message translates to:
  /// **'First word'**
  String get minimalPairsListenFirst;

  /// No description provided for @minimalPairsListenSecond.
  ///
  /// In en, this message translates to:
  /// **'Second word'**
  String get minimalPairsListenSecond;

  /// No description provided for @pronunciationHomeMasteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get pronunciationHomeMasteryTitle;

  /// No description provided for @pronunciationHomeMasteryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review your backend-reported pronunciation status.'**
  String get pronunciationHomeMasteryDescription;

  /// No description provided for @ipaMasteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get ipaMasteryTitle;

  /// No description provided for @ipaMasteryOverview.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation overview'**
  String get ipaMasteryOverview;

  /// No description provided for @ipaMasterySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backend-reported IPA mastery status.'**
  String get ipaMasterySubtitle;

  /// No description provided for @ipaMasteryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load mastery'**
  String get ipaMasteryErrorTitle;

  /// No description provided for @ipaMasteryTotalPhonemes.
  ///
  /// In en, this message translates to:
  /// **'Total phonemes'**
  String get ipaMasteryTotalPhonemes;

  /// No description provided for @ipaMasteryMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get ipaMasteryMastered;

  /// No description provided for @ipaMasteryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get ipaMasteryLearning;

  /// No description provided for @ipaMasteryNeedsPractice.
  ///
  /// In en, this message translates to:
  /// **'Needs practice'**
  String get ipaMasteryNeedsPractice;

  /// No description provided for @ipaMasteryUnlearned.
  ///
  /// In en, this message translates to:
  /// **'Unlearned'**
  String get ipaMasteryUnlearned;

  /// No description provided for @ipaMasteryOverallPercent.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get ipaMasteryOverallPercent;

  /// No description provided for @ipaMasteryPhonemeDetails.
  ///
  /// In en, this message translates to:
  /// **'Phoneme details'**
  String get ipaMasteryPhonemeDetails;

  /// No description provided for @ipaMasteryUnknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get ipaMasteryUnknownStatus;

  /// No description provided for @ipaMasteryOpenDetail.
  ///
  /// In en, this message translates to:
  /// **'Open detail'**
  String get ipaMasteryOpenDetail;

  /// No description provided for @ipaMasteryAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average {value}'**
  String ipaMasteryAverageScore(String value);

  /// No description provided for @ipaMasteryMaxScore.
  ///
  /// In en, this message translates to:
  /// **'Max {value}'**
  String ipaMasteryMaxScore(String value);

  /// No description provided for @ipaMasteryPracticeCount.
  ///
  /// In en, this message translates to:
  /// **'Practice {count}'**
  String ipaMasteryPracticeCount(int count);

  /// No description provided for @pronunciationHomeBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get pronunciationHomeBookmarksTitle;

  /// No description provided for @pronunciationHomeBookmarksDescription.
  ///
  /// In en, this message translates to:
  /// **'Return to saved IPA sounds.'**
  String get pronunciationHomeBookmarksDescription;

  /// No description provided for @ipaBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get ipaBookmarksTitle;

  /// No description provided for @ipaBookmarksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved IPA sounds yet'**
  String get ipaBookmarksEmptyTitle;

  /// No description provided for @ipaBookmarksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark IPA sounds from the library to find them here.'**
  String get ipaBookmarksEmptyMessage;

  /// No description provided for @ipaBookmarksBrowseLibraryAction.
  ///
  /// In en, this message translates to:
  /// **'Browse IPA Library'**
  String get ipaBookmarksBrowseLibraryAction;

  /// No description provided for @ipaBookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Save IPA sound'**
  String get ipaBookmarkAdd;

  /// No description provided for @ipaBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove saved IPA sound'**
  String get ipaBookmarkRemove;

  /// No description provided for @ipaBookmarkActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Bookmark could not be updated. Please try again.'**
  String get ipaBookmarkActionFailed;

  /// No description provided for @pronunciationDialogueBlockedProductNote.
  ///
  /// In en, this message translates to:
  /// **'Dialogue pronunciation is temporarily unavailable.'**
  String get pronunciationDialogueBlockedProductNote;

  /// No description provided for @practicePronunciationLearningTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Learning'**
  String get practicePronunciationLearningTitle;

  /// No description provided for @practicePronunciationLearningDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore IPA sounds, rules, minimal pairs, mastery, and bookmarks.'**
  String get practicePronunciationLearningDescription;

  /// No description provided for @practicePronunciationLearningAction.
  ///
  /// In en, this message translates to:
  /// **'Open Pronunciation Learning'**
  String get practicePronunciationLearningAction;

  /// No description provided for @ipaLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA Library'**
  String get ipaLibraryTitle;

  /// No description provided for @ipaLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse IPA sounds, filter by type, and open details to practice.'**
  String get ipaLibrarySubtitle;

  /// No description provided for @ipaLibraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No IPA sounds yet'**
  String get ipaLibraryEmptyTitle;

  /// No description provided for @ipaLibraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another filter or refresh the library.'**
  String get ipaLibraryEmptyMessage;

  /// No description provided for @ipaLibraryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load IPA library'**
  String get ipaLibraryErrorTitle;

  /// No description provided for @ipaLibraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ipaLibraryFilterAll;

  /// No description provided for @ipaLibraryFilterVowelMono.
  ///
  /// In en, this message translates to:
  /// **'Monophthongs'**
  String get ipaLibraryFilterVowelMono;

  /// No description provided for @ipaLibraryFilterVowelDiph.
  ///
  /// In en, this message translates to:
  /// **'Diphthongs'**
  String get ipaLibraryFilterVowelDiph;

  /// No description provided for @ipaLibraryFilterConsonant.
  ///
  /// In en, this message translates to:
  /// **'Consonants'**
  String get ipaLibraryFilterConsonant;

  /// No description provided for @ipaLibraryFilterSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get ipaLibraryFilterSpecial;

  /// No description provided for @ipaLibraryFilterCommonErrors.
  ///
  /// In en, this message translates to:
  /// **'Common Vietnamese errors'**
  String get ipaLibraryFilterCommonErrors;

  /// No description provided for @ipaLibraryTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other/Future'**
  String get ipaLibraryTypeOther;

  /// No description provided for @ipaPhonemeCommonVietnameseError.
  ///
  /// In en, this message translates to:
  /// **'Common Vietnamese error'**
  String get ipaPhonemeCommonVietnameseError;

  /// No description provided for @ipaPhonemeOpenDetailSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open details for {symbol}'**
  String ipaPhonemeOpenDetailSemantics(String symbol);

  /// No description provided for @ipaDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA Detail'**
  String get ipaDetailTitle;

  /// No description provided for @ipaDetailExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get ipaDetailExamplesTitle;

  /// No description provided for @ipaDetailHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent practice'**
  String get ipaDetailHistoryTitle;

  /// No description provided for @ipaDetailHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get ipaDetailHistoryAction;

  /// No description provided for @ipaDetailPracticeExampleAction.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get ipaDetailPracticeExampleAction;

  /// No description provided for @ipaDetailNoExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'No examples yet'**
  String get ipaDetailNoExamplesTitle;

  /// No description provided for @ipaDetailNoExamplesMessage.
  ///
  /// In en, this message translates to:
  /// **'This sound has no practice examples yet.'**
  String get ipaDetailNoExamplesMessage;

  /// No description provided for @ipaDetailOptionalMediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Optional media is unavailable for this sound.'**
  String get ipaDetailOptionalMediaUnavailable;

  /// No description provided for @ipaDetailHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Recent history could not be loaded.'**
  String get ipaDetailHistoryError;

  /// No description provided for @ipaDetailInvalidRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA sound not found'**
  String get ipaDetailInvalidRouteTitle;

  /// No description provided for @ipaDetailInvalidRouteMessage.
  ///
  /// In en, this message translates to:
  /// **'This IPA sound link is not valid.'**
  String get ipaDetailInvalidRouteMessage;

  /// No description provided for @ipaHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA History'**
  String get ipaHistoryTitle;

  /// No description provided for @ipaHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No practice history yet'**
  String get ipaHistoryEmptyTitle;

  /// No description provided for @ipaHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Practice results for this IPA sound will appear here.'**
  String get ipaHistoryEmptyMessage;

  /// No description provided for @ipaHistoryBackToDetail.
  ///
  /// In en, this message translates to:
  /// **'Back to IPA detail'**
  String get ipaHistoryBackToDetail;

  /// No description provided for @ipaHistoryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load IPA history'**
  String get ipaHistoryErrorTitle;

  /// No description provided for @ipaHistoryStressCorrect.
  ///
  /// In en, this message translates to:
  /// **'Stress correct'**
  String get ipaHistoryStressCorrect;

  /// No description provided for @ipaHistoryStressNeedsPractice.
  ///
  /// In en, this message translates to:
  /// **'Stress needs practice'**
  String get ipaHistoryStressNeedsPractice;

  /// No description provided for @ipaHistoryPracticedAt.
  ///
  /// In en, this message translates to:
  /// **'Practiced {date}'**
  String ipaHistoryPracticedAt(String date);

  /// No description provided for @ipaPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'IPA Practice'**
  String get ipaPracticeTitle;

  /// No description provided for @ipaPracticeLoadingTarget.
  ///
  /// In en, this message translates to:
  /// **'Loading practice target'**
  String get ipaPracticeLoadingTarget;

  /// No description provided for @ipaPracticeTargetUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice target unavailable'**
  String get ipaPracticeTargetUnavailableTitle;

  /// No description provided for @ipaPracticeTargetUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This practice target could not be loaded.'**
  String get ipaPracticeTargetUnavailableMessage;

  /// No description provided for @ipaPracticeInvalidRouteMessage.
  ///
  /// In en, this message translates to:
  /// **'This practice link is not valid.'**
  String get ipaPracticeInvalidRouteMessage;

  /// No description provided for @ipaPracticeTargetMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'This example is not available for this IPA sound.'**
  String get ipaPracticeTargetMismatchMessage;

  /// No description provided for @ipaPracticeReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Say this example'**
  String get ipaPracticeReadyTitle;

  /// No description provided for @ipaPracticeReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Record your version of the example word.'**
  String get ipaPracticeReadyMessage;

  /// No description provided for @ipaPracticePhonemeLabel.
  ///
  /// In en, this message translates to:
  /// **'IPA sound'**
  String get ipaPracticePhonemeLabel;

  /// No description provided for @ipaPracticePhonemeFallback.
  ///
  /// In en, this message translates to:
  /// **'Sound #{phonemeId}'**
  String ipaPracticePhonemeFallback(int phonemeId);

  /// No description provided for @ipaPracticeExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example word'**
  String get ipaPracticeExampleLabel;

  /// No description provided for @ipaPracticeExampleFallback.
  ///
  /// In en, this message translates to:
  /// **'Example #{exampleWordId}'**
  String ipaPracticeExampleFallback(int exampleWordId);

  /// No description provided for @ipaPracticeRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording ready'**
  String get ipaPracticeRecordedTitle;

  /// No description provided for @ipaPracticeRecordedDuration.
  ///
  /// In en, this message translates to:
  /// **'Recorded {duration}'**
  String ipaPracticeRecordedDuration(String duration);

  /// No description provided for @ipaPracticePlayRecording.
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get ipaPracticePlayRecording;

  /// No description provided for @ipaPracticePlayShort.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get ipaPracticePlayShort;

  /// No description provided for @ipaPracticeStopShort.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get ipaPracticeStopShort;

  /// No description provided for @ipaPracticeRedoShort.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get ipaPracticeRedoShort;

  /// No description provided for @ipaPracticeSendShort.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get ipaPracticeSendShort;

  /// No description provided for @ipaPracticeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit recording'**
  String get ipaPracticeSubmit;

  /// No description provided for @ipaPracticeSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting recording'**
  String get ipaPracticeSubmitting;

  /// No description provided for @ipaPracticeResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice result'**
  String get ipaPracticeResultTitle;

  /// No description provided for @ipaPracticeOverallScore.
  ///
  /// In en, this message translates to:
  /// **'Overall score'**
  String get ipaPracticeOverallScore;

  /// No description provided for @ipaPracticeFluencyScore.
  ///
  /// In en, this message translates to:
  /// **'Fluency score'**
  String get ipaPracticeFluencyScore;

  /// No description provided for @ipaPracticeCompletenessScore.
  ///
  /// In en, this message translates to:
  /// **'Completeness score'**
  String get ipaPracticeCompletenessScore;

  /// No description provided for @ipaPracticeStressCorrect.
  ///
  /// In en, this message translates to:
  /// **'Stress correct'**
  String get ipaPracticeStressCorrect;

  /// No description provided for @ipaPracticeStressNeedsWork.
  ///
  /// In en, this message translates to:
  /// **'Stress needs work'**
  String get ipaPracticeStressNeedsWork;

  /// No description provided for @ipaPracticePhonemeScores.
  ///
  /// In en, this message translates to:
  /// **'Phoneme scores'**
  String get ipaPracticePhonemeScores;

  /// No description provided for @ipaPracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get ipaPracticeAgain;

  /// No description provided for @ipaPracticeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get ipaPracticeDone;

  /// No description provided for @ipaPracticeUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Your recording was kept.'**
  String get ipaPracticeUploadFailed;

  /// No description provided for @ipaPracticeInvalidRecording.
  ///
  /// In en, this message translates to:
  /// **'Record again before submitting.'**
  String get ipaPracticeInvalidRecording;

  /// No description provided for @ipaPracticeDiscardDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard recording?'**
  String get ipaPracticeDiscardDialogTitle;

  /// No description provided for @ipaPracticeDiscardDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Leaving now will discard this recording.'**
  String get ipaPracticeDiscardDialogMessage;

  /// No description provided for @ipaPracticeDiscardDialogKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get ipaPracticeDiscardDialogKeep;

  /// No description provided for @ipaPracticeDiscardDialogDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get ipaPracticeDiscardDialogDiscard;

  /// No description provided for @ipaAudioPlayMaleSample.
  ///
  /// In en, this message translates to:
  /// **'American accent (US)'**
  String get ipaAudioPlayMaleSample;

  /// No description provided for @ipaAudioPlayFemaleSample.
  ///
  /// In en, this message translates to:
  /// **'British accent (UK)'**
  String get ipaAudioPlayFemaleSample;

  /// No description provided for @ipaAudioPlayExample.
  ///
  /// In en, this message translates to:
  /// **'Play example'**
  String get ipaAudioPlayExample;

  /// No description provided for @ipaAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable'**
  String get ipaAudioUnavailable;

  /// No description provided for @pronunciationDetailedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Detailed pronunciation feedback is unavailable for this recording.'**
  String get pronunciationDetailedUnavailable;

  /// No description provided for @pronunciationOverallStillAvailable.
  ///
  /// In en, this message translates to:
  /// **'Your overall result is still available.'**
  String get pronunciationOverallStillAvailable;

  /// No description provided for @pronunciationWordScore.
  ///
  /// In en, this message translates to:
  /// **'Word score'**
  String get pronunciationWordScore;

  /// No description provided for @pronunciationWordStatus.
  ///
  /// In en, this message translates to:
  /// **'Word status'**
  String get pronunciationWordStatus;

  /// No description provided for @pronunciationAlignmentConfidence.
  ///
  /// In en, this message translates to:
  /// **'Alignment confidence'**
  String get pronunciationAlignmentConfidence;

  /// No description provided for @pronunciationTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get pronunciationTechnicalDetails;

  /// No description provided for @pronunciationDetailedAvailable.
  ///
  /// In en, this message translates to:
  /// **'Detailed feedback available'**
  String get pronunciationDetailedAvailable;

  /// No description provided for @pronunciationDetailedNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Detailed feedback unavailable'**
  String get pronunciationDetailedNotAvailable;

  /// No description provided for @pronunciationPhonemeDetails.
  ///
  /// In en, this message translates to:
  /// **'Phoneme details'**
  String get pronunciationPhonemeDetails;

  /// No description provided for @pronunciationOverallResult.
  ///
  /// In en, this message translates to:
  /// **'Overall result'**
  String get pronunciationOverallResult;

  /// No description provided for @contentMatched.
  ///
  /// In en, this message translates to:
  /// **'Content matched'**
  String get contentMatched;

  /// No description provided for @contentPartiallyMatched.
  ///
  /// In en, this message translates to:
  /// **'Partially matched'**
  String get contentPartiallyMatched;

  /// No description provided for @contentMismatched.
  ///
  /// In en, this message translates to:
  /// **'Target sentence mismatch'**
  String get contentMismatched;

  /// No description provided for @contentUnverifiable.
  ///
  /// In en, this message translates to:
  /// **'Content could not be verified'**
  String get contentUnverifiable;

  /// No description provided for @contentPartialWarning.
  ///
  /// In en, this message translates to:
  /// **'You did not read the full target sentence. Some parts were assessed, but the score was limited.'**
  String get contentPartialWarning;

  /// No description provided for @contentMismatchWarning.
  ///
  /// In en, this message translates to:
  /// **'You read a different target sentence. Read the displayed sentence and try again.'**
  String get contentMismatchWarning;

  /// No description provided for @contentUnverifiableWarning.
  ///
  /// In en, this message translates to:
  /// **'The recording content could not be recognized clearly. Record again in a quiet environment.'**
  String get contentUnverifiableWarning;

  /// No description provided for @recognizedSentence.
  ///
  /// In en, this message translates to:
  /// **'Recognized sentence'**
  String get recognizedSentence;

  /// No description provided for @scoreStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Score status'**
  String get scoreStatusLabel;

  /// No description provided for @rawPronunciationScore.
  ///
  /// In en, this message translates to:
  /// **'Raw pronunciation score'**
  String get rawPronunciationScore;

  /// No description provided for @finalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get finalScore;

  /// No description provided for @scoreValid.
  ///
  /// In en, this message translates to:
  /// **'Score valid'**
  String get scoreValid;

  /// No description provided for @contentMatchVersion.
  ///
  /// In en, this message translates to:
  /// **'Content match version'**
  String get contentMatchVersion;

  /// No description provided for @asrConfidence.
  ///
  /// In en, this message translates to:
  /// **'ASR confidence'**
  String get asrConfidence;

  /// No description provided for @wordErrorRate.
  ///
  /// In en, this message translates to:
  /// **'Word error rate'**
  String get wordErrorRate;

  /// No description provided for @targetWordCoverage.
  ///
  /// In en, this message translates to:
  /// **'Target coverage'**
  String get targetWordCoverage;

  /// No description provided for @missingWords.
  ///
  /// In en, this message translates to:
  /// **'Missing words'**
  String get missingWords;

  /// No description provided for @substitutedWords.
  ///
  /// In en, this message translates to:
  /// **'Substituted words'**
  String get substitutedWords;

  /// No description provided for @extraWords.
  ///
  /// In en, this message translates to:
  /// **'Extra words'**
  String get extraWords;

  /// No description provided for @detailedFeedbackVersion.
  ///
  /// In en, this message translates to:
  /// **'Detailed feedback version'**
  String get detailedFeedbackVersion;

  /// No description provided for @detailedStatusThresholdVersion.
  ///
  /// In en, this message translates to:
  /// **'Detailed threshold version'**
  String get detailedStatusThresholdVersion;

  /// No description provided for @alignmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Alignment status'**
  String get alignmentStatus;

  /// No description provided for @alignmentModelName.
  ///
  /// In en, this message translates to:
  /// **'Alignment model'**
  String get alignmentModelName;

  /// No description provided for @alignmentModelVersion.
  ///
  /// In en, this message translates to:
  /// **'Alignment model version'**
  String get alignmentModelVersion;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created at'**
  String get createdAt;

  /// No description provided for @audioQualityStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Audio quality'**
  String get audioQualityStatusLabel;

  /// No description provided for @audioQualityVersion.
  ///
  /// In en, this message translates to:
  /// **'Audio quality version'**
  String get audioQualityVersion;

  /// No description provided for @audioQualityValidSpeech.
  ///
  /// In en, this message translates to:
  /// **'Valid speech'**
  String get audioQualityValidSpeech;

  /// No description provided for @audioQualityTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get audioQualityTooShort;

  /// No description provided for @audioQualitySilence.
  ///
  /// In en, this message translates to:
  /// **'Silence'**
  String get audioQualitySilence;

  /// No description provided for @audioQualityLowVolume.
  ///
  /// In en, this message translates to:
  /// **'Low volume'**
  String get audioQualityLowVolume;

  /// No description provided for @audioQualityInsufficientSpeech.
  ///
  /// In en, this message translates to:
  /// **'Insufficient speech'**
  String get audioQualityInsufficientSpeech;

  /// No description provided for @audioQualityInvalidAudio.
  ///
  /// In en, this message translates to:
  /// **'Invalid audio'**
  String get audioQualityInvalidAudio;

  /// No description provided for @audioQualityRetryMessage.
  ///
  /// In en, this message translates to:
  /// **'No clear speech was detected in the recording. Please record again in a quiet environment.'**
  String get audioQualityRetryMessage;

  /// No description provided for @audioQualityTooShortMessage.
  ///
  /// In en, this message translates to:
  /// **'The recording is too short to assess. Please record the full sentence.'**
  String get audioQualityTooShortMessage;

  /// No description provided for @audioQualityLowVolumeMessage.
  ///
  /// In en, this message translates to:
  /// **'The recording volume is too low. Please move closer to the microphone and try again.'**
  String get audioQualityLowVolumeMessage;

  /// No description provided for @audioQualityInvalidAudioMessage.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be read. Please record again.'**
  String get audioQualityInvalidAudioMessage;

  /// No description provided for @audioDuration.
  ///
  /// In en, this message translates to:
  /// **'Audio duration'**
  String get audioDuration;

  /// No description provided for @audioPeakAmplitude.
  ///
  /// In en, this message translates to:
  /// **'Peak amplitude'**
  String get audioPeakAmplitude;

  /// No description provided for @audioRmsEnergy.
  ///
  /// In en, this message translates to:
  /// **'RMS energy'**
  String get audioRmsEnergy;

  /// No description provided for @audioNonSilentFrameRatio.
  ///
  /// In en, this message translates to:
  /// **'Non-silent frames'**
  String get audioNonSilentFrameRatio;

  /// No description provided for @audioDetectedSpeechRatio.
  ///
  /// In en, this message translates to:
  /// **'Detected speech'**
  String get audioDetectedSpeechRatio;

  /// No description provided for @audioSpeechDetected.
  ///
  /// In en, this message translates to:
  /// **'Speech detected'**
  String get audioSpeechDetected;

  /// No description provided for @vocabTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get vocabTitle;

  /// No description provided for @vocabReviewToday.
  ///
  /// In en, this message translates to:
  /// **'Review today'**
  String get vocabReviewToday;

  /// No description provided for @vocabReviewNow.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get vocabReviewNow;

  /// No description provided for @vocabReviewClear.
  ///
  /// In en, this message translates to:
  /// **'No words are due for review'**
  String get vocabReviewClear;

  /// No description provided for @vocabContinueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get vocabContinueLearning;

  /// No description provided for @vocabLearnWords.
  ///
  /// In en, this message translates to:
  /// **'Learn words'**
  String get vocabLearnWords;

  /// No description provided for @vocabLearnByTopic.
  ///
  /// In en, this message translates to:
  /// **'Learn by topic'**
  String get vocabLearnByTopic;

  /// No description provided for @vocabAllTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get vocabAllTopics;

  /// No description provided for @vocabBrowseWords.
  ///
  /// In en, this message translates to:
  /// **'Explore words'**
  String get vocabBrowseWords;

  /// No description provided for @vocabQuickPractice.
  ///
  /// In en, this message translates to:
  /// **'Quick practice'**
  String get vocabQuickPractice;

  /// No description provided for @vocabProgress.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary progress'**
  String get vocabProgress;

  /// No description provided for @vocabHistory.
  ///
  /// In en, this message translates to:
  /// **'Game history'**
  String get vocabHistory;

  /// No description provided for @vocabTotal.
  ///
  /// In en, this message translates to:
  /// **'Words started'**
  String get vocabTotal;

  /// No description provided for @vocabNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get vocabNew;

  /// No description provided for @vocabLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get vocabLearning;

  /// No description provided for @vocabReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get vocabReviewing;

  /// No description provided for @vocabMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get vocabMastered;

  /// No description provided for @vocabUnknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Status unavailable'**
  String get vocabUnknownStatus;

  /// No description provided for @vocabDue.
  ///
  /// In en, this message translates to:
  /// **'Due for review'**
  String get vocabDue;

  /// No description provided for @vocabXp.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get vocabXp;

  /// No description provided for @vocabStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get vocabStreak;

  /// No description provided for @vocabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search vocabulary'**
  String get vocabSearch;

  /// No description provided for @vocabSearchTopics.
  ///
  /// In en, this message translates to:
  /// **'Search topics'**
  String get vocabSearchTopics;

  /// No description provided for @vocabClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get vocabClearSearch;

  /// No description provided for @vocabAllLevels.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vocabAllLevels;

  /// No description provided for @vocabLevelFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by level'**
  String get vocabLevelFilter;

  /// No description provided for @vocabAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vocabAllStatuses;

  /// No description provided for @vocabDueOnly.
  ///
  /// In en, this message translates to:
  /// **'Due only'**
  String get vocabDueOnly;

  /// No description provided for @vocabLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get vocabLoadMore;

  /// No description provided for @vocabRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get vocabRefresh;

  /// No description provided for @vocabRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vocabRetry;

  /// No description provided for @vocabLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load this content. Please try again.'**
  String get vocabLoadError;

  /// No description provided for @vocabSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Your answer has not been confirmed. Retry to continue.'**
  String get vocabSubmitError;

  /// No description provided for @vocabAudioError.
  ///
  /// In en, this message translates to:
  /// **'Unable to play this audio. Please try again.'**
  String get vocabAudioError;

  /// No description provided for @vocabAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable'**
  String get vocabAudioUnavailable;

  /// No description provided for @vocabImageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get vocabImageUnavailable;

  /// No description provided for @vocabEmptyTopics.
  ///
  /// In en, this message translates to:
  /// **'No vocabulary topics are available yet.'**
  String get vocabEmptyTopics;

  /// No description provided for @vocabEmptyWords.
  ///
  /// In en, this message translates to:
  /// **'No matching vocabulary found.'**
  String get vocabEmptyWords;

  /// No description provided for @vocabEmptyProgress.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t started learning any words yet.'**
  String get vocabEmptyProgress;

  /// No description provided for @vocabEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No game results yet.'**
  String get vocabEmptyHistory;

  /// No description provided for @vocabHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Play a game to practice vocabulary and see your results here.'**
  String get vocabHistoryEmptyMessage;

  /// No description provided for @vocabPlayNow.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get vocabPlayNow;

  /// No description provided for @vocabHistoryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load game history'**
  String get vocabHistoryErrorTitle;

  /// No description provided for @vocabHistoryErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your results. Please try again.'**
  String get vocabHistoryErrorMessage;

  /// No description provided for @vocabHistoryRecordedResults.
  ///
  /// In en, this message translates to:
  /// **'Recorded results'**
  String get vocabHistoryRecordedResults;

  /// No description provided for @vocabHistoryLoadedResults.
  ///
  /// In en, this message translates to:
  /// **'Results loaded'**
  String get vocabHistoryLoadedResults;

  /// No description provided for @vocabGameScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String vocabGameScore(int score);

  /// No description provided for @vocabEmptyReview.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up on due words'**
  String get vocabEmptyReview;

  /// No description provided for @vocabLearnNewWords.
  ///
  /// In en, this message translates to:
  /// **'Learn new words'**
  String get vocabLearnNewWords;

  /// No description provided for @vocabStudyAgain.
  ///
  /// In en, this message translates to:
  /// **'Study again'**
  String get vocabStudyAgain;

  /// No description provided for @vocabReviewedCount.
  ///
  /// In en, this message translates to:
  /// **'You reviewed {count} words'**
  String vocabReviewedCount(int count);

  /// No description provided for @vocabReviewDueCount.
  ///
  /// In en, this message translates to:
  /// **'Review {count} due words'**
  String vocabReviewDueCount(int count);

  /// No description provided for @vocabRecallPrompt.
  ///
  /// In en, this message translates to:
  /// **'Can you recall this word\'s meaning?'**
  String get vocabRecallPrompt;

  /// No description provided for @vocabRecallInput.
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get vocabRecallInput;

  /// No description provided for @vocabCheckRecall.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get vocabCheckRecall;

  /// No description provided for @vocabProgressMissing.
  ///
  /// In en, this message translates to:
  /// **'Learning progress for this word was not found (8005). Your rating has not been saved.'**
  String get vocabProgressMissing;

  /// No description provided for @vocabUnconfirmedRating.
  ///
  /// In en, this message translates to:
  /// **'The previous rating is unconfirmed. Tap \"{rating}\" again to avoid saving twice.'**
  String vocabUnconfirmedRating(String rating);

  /// No description provided for @vocabRateRecall.
  ///
  /// In en, this message translates to:
  /// **'How well did you remember?'**
  String get vocabRateRecall;

  /// No description provided for @vocabReviewInterval.
  ///
  /// In en, this message translates to:
  /// **'Review again in {days} days'**
  String vocabReviewInterval(int days);

  /// No description provided for @vocabEmptyGame.
  ///
  /// In en, this message translates to:
  /// **'Not enough suitable vocabulary is available for this game.'**
  String get vocabEmptyGame;

  /// No description provided for @vocabNotFound.
  ///
  /// In en, this message translates to:
  /// **'This word is unavailable.'**
  String get vocabNotFound;

  /// No description provided for @vocabExamples.
  ///
  /// In en, this message translates to:
  /// **'In a sentence'**
  String get vocabExamples;

  /// No description provided for @vocabDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary detail'**
  String get vocabDetailTitle;

  /// No description provided for @vocabCollocations.
  ///
  /// In en, this message translates to:
  /// **'Common combinations'**
  String get vocabCollocations;

  /// No description provided for @vocabNuance.
  ///
  /// In en, this message translates to:
  /// **'Usage notes'**
  String get vocabNuance;

  /// No description provided for @vocabDialogue.
  ///
  /// In en, this message translates to:
  /// **'In context'**
  String get vocabDialogue;

  /// No description provided for @vocabShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get vocabShowMore;

  /// No description provided for @vocabShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get vocabShowLess;

  /// No description provided for @vocabPracticeWord.
  ///
  /// In en, this message translates to:
  /// **'Practice this word'**
  String get vocabPracticeWord;

  /// No description provided for @vocabFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get vocabFlashcards;

  /// No description provided for @vocabReviewFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Review with flashcards'**
  String get vocabReviewFlashcards;

  /// No description provided for @vocabAudioUs.
  ///
  /// In en, this message translates to:
  /// **'US pronunciation'**
  String get vocabAudioUs;

  /// No description provided for @vocabAudioUk.
  ///
  /// In en, this message translates to:
  /// **'UK pronunciation'**
  String get vocabAudioUk;

  /// No description provided for @vocabPlay.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get vocabPlay;

  /// No description provided for @vocabReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get vocabReplay;

  /// No description provided for @vocabStopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get vocabStopAudio;

  /// No description provided for @vocabReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal answer'**
  String get vocabReveal;

  /// No description provided for @vocabFlipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip'**
  String get vocabFlipHint;

  /// No description provided for @vocabFlipBackHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip back'**
  String get vocabFlipBackHint;

  /// No description provided for @vocabFlipFrontSemantics.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary card. Tap to reveal the meaning'**
  String get vocabFlipFrontSemantics;

  /// No description provided for @vocabFlipBackSemantics.
  ///
  /// In en, this message translates to:
  /// **'Word meaning. Tap to return to the front'**
  String get vocabFlipBackSemantics;

  /// No description provided for @vocabNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get vocabNext;

  /// No description provided for @vocabPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get vocabPrevious;

  /// No description provided for @vocabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get vocabDone;

  /// No description provided for @vocabClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get vocabClose;

  /// No description provided for @vocabStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get vocabStart;

  /// No description provided for @vocabAgain.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get vocabAgain;

  /// No description provided for @vocabHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get vocabHard;

  /// No description provided for @vocabFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get vocabFair;

  /// No description provided for @vocabGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get vocabGood;

  /// No description provided for @vocabEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get vocabEasy;

  /// No description provided for @vocabReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary review'**
  String get vocabReviewTitle;

  /// No description provided for @vocabSessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get vocabSessionComplete;

  /// No description provided for @vocabResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Session result'**
  String get vocabResultTitle;

  /// No description provided for @vocabSessionEncouragement.
  ///
  /// In en, this message translates to:
  /// **'A little practice, another step forward.'**
  String get vocabSessionEncouragement;

  /// No description provided for @vocabReviewBatchComplete.
  ///
  /// In en, this message translates to:
  /// **'Review batch complete'**
  String get vocabReviewBatchComplete;

  /// No description provided for @vocabCheckMoreReviews.
  ///
  /// In en, this message translates to:
  /// **'Check for more reviews'**
  String get vocabCheckMoreReviews;

  /// No description provided for @vocabPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get vocabPlayAgain;

  /// No description provided for @vocabBackToVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Back to vocabulary'**
  String get vocabBackToVocabulary;

  /// No description provided for @vocabBackToGames.
  ///
  /// In en, this message translates to:
  /// **'Back to games'**
  String get vocabBackToGames;

  /// No description provided for @vocabCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get vocabCorrect;

  /// No description provided for @miniGameGreat.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get miniGameGreat;

  /// No description provided for @miniGameNextTry.
  ///
  /// In en, this message translates to:
  /// **'Try the next one!'**
  String get miniGameNextTry;

  /// No description provided for @miniGameKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going!'**
  String get miniGameKeepGoing;

  /// No description provided for @miniGameInfo.
  ///
  /// In en, this message translates to:
  /// **'Word information'**
  String get miniGameInfo;

  /// No description provided for @miniGameYourWord.
  ///
  /// In en, this message translates to:
  /// **'Your word'**
  String get miniGameYourWord;

  /// No description provided for @miniGameCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'{count} correct'**
  String miniGameCorrectCount(int count);

  /// No description provided for @miniGameLetters.
  ///
  /// In en, this message translates to:
  /// **'Letter bank'**
  String get miniGameLetters;

  /// No description provided for @miniGameReady.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play!'**
  String get miniGameReady;

  /// No description provided for @miniGameWinStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row!'**
  String miniGameWinStreak(int count);

  /// No description provided for @miniGameTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Take your time and try again.'**
  String get miniGameTryAgain;

  /// No description provided for @miniGameLetterSlot.
  ///
  /// In en, this message translates to:
  /// **'Letter position {position}'**
  String miniGameLetterSlot(int position);

  /// No description provided for @vocabIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get vocabIncorrect;

  /// No description provided for @vocabCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get vocabCorrectAnswer;

  /// No description provided for @vocabCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get vocabCheckAnswer;

  /// No description provided for @vocabReset.
  ///
  /// In en, this message translates to:
  /// **'Reset letters'**
  String get vocabReset;

  /// No description provided for @vocabGames.
  ///
  /// In en, this message translates to:
  /// **'Quick games'**
  String get vocabGames;

  /// No description provided for @vocabListenChoose.
  ///
  /// In en, this message translates to:
  /// **'Listen & choose'**
  String get vocabListenChoose;

  /// No description provided for @vocabListenChooseDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the word you hear.'**
  String get vocabListenChooseDescription;

  /// No description provided for @vocabWordScramble.
  ///
  /// In en, this message translates to:
  /// **'Word scramble'**
  String get vocabWordScramble;

  /// No description provided for @vocabWordScrambleDescription.
  ///
  /// In en, this message translates to:
  /// **'Arrange the letters to form the word.'**
  String get vocabWordScrambleDescription;

  /// No description provided for @vocabFillContext.
  ///
  /// In en, this message translates to:
  /// **'Fill the sentence'**
  String get vocabFillContext;

  /// No description provided for @vocabFillContextDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the word that fits the sentence.'**
  String get vocabFillContextDescription;

  /// No description provided for @vocabMatchingFlash.
  ///
  /// In en, this message translates to:
  /// **'Match the meaning'**
  String get vocabMatchingFlash;

  /// No description provided for @vocabMatchingFlashDescription.
  ///
  /// In en, this message translates to:
  /// **'Match each word with its meaning.'**
  String get vocabMatchingFlashDescription;

  /// No description provided for @vocabWordColumn.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get vocabWordColumn;

  /// No description provided for @vocabMeaningColumn.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get vocabMeaningColumn;

  /// No description provided for @vocabMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get vocabMatched;

  /// No description provided for @vocabSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get vocabSelected;

  /// No description provided for @vocabSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Saving answer'**
  String get vocabSubmitting;

  /// No description provided for @vocabSaved.
  ///
  /// In en, this message translates to:
  /// **'Answer saved'**
  String get vocabSaved;

  /// No description provided for @vocabXpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get vocabXpEarned;

  /// No description provided for @vocabAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Correct answers'**
  String get vocabAccuracy;

  /// No description provided for @vocabDuration.
  ///
  /// In en, this message translates to:
  /// **'Time practiced'**
  String get vocabDuration;

  /// No description provided for @vocabLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get vocabLevelUp;

  /// No description provided for @vocabLevelUpMessage.
  ///
  /// In en, this message translates to:
  /// **'Your learning level has increased.'**
  String get vocabLevelUpMessage;

  /// No description provided for @vocabExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this session?'**
  String get vocabExitTitle;

  /// No description provided for @vocabExitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your saved answers are kept. Remaining questions won\'t be submitted.'**
  String get vocabExitMessage;

  /// No description provided for @vocabStay.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get vocabStay;

  /// No description provided for @vocabLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave session'**
  String get vocabLeave;

  /// No description provided for @vocabPendingExitMessage.
  ///
  /// In en, this message translates to:
  /// **'An answer is awaiting confirmation. Retry before continuing, or leave and check your progress later.'**
  String get vocabPendingExitMessage;

  /// No description provided for @vocabFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get vocabFilters;

  /// No description provided for @vocabNextReview.
  ///
  /// In en, this message translates to:
  /// **'Next review'**
  String get vocabNextReview;

  /// No description provided for @vocabNoDefinition.
  ///
  /// In en, this message translates to:
  /// **'Meaning unavailable'**
  String get vocabNoDefinition;

  /// No description provided for @vocabSessionProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String vocabSessionProgress(int current, int total);

  /// No description provided for @vocabDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words due for review'**
  String vocabDueCount(int count);

  /// No description provided for @vocabWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String vocabWordCount(int count);

  /// No description provided for @vocabAnswerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} answers'**
  String vocabAnswerCount(int count);

  /// No description provided for @vocabMasteryCount.
  ///
  /// In en, this message translates to:
  /// **'{mastered} / {total} mastered'**
  String vocabMasteryCount(int mastered, int total);

  /// No description provided for @vocabPlayWord.
  ///
  /// In en, this message translates to:
  /// **'Play pronunciation for {word}'**
  String vocabPlayWord(String word);

  /// No description provided for @vocabEarnedXp.
  ///
  /// In en, this message translates to:
  /// **'+{count} XP'**
  String vocabEarnedXp(int count);

  /// No description provided for @vocabStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String vocabStreakDays(int count);

  /// No description provided for @vocabSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} seconds'**
  String vocabSeconds(int count);

  /// No description provided for @vocabSelectLetter.
  ///
  /// In en, this message translates to:
  /// **'Select letter {letter}'**
  String vocabSelectLetter(String letter);

  /// No description provided for @vocabRemoveLetter.
  ///
  /// In en, this message translates to:
  /// **'Return letter {letter}'**
  String vocabRemoveLetter(String letter);

  /// No description provided for @miniGameBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete one character'**
  String get miniGameBackspace;

  /// No description provided for @roadmapTab.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get roadmapTab;

  /// No description provided for @profileNavigationTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileNavigationTab;

  /// No description provided for @roadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized roadmap'**
  String get roadmapTitle;

  /// No description provided for @roadmapPathTitle.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get roadmapPathTitle;

  /// No description provided for @roadmapYourGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get roadmapYourGoal;

  /// No description provided for @roadmapSummaryCompletion.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String roadmapSummaryCompletion(String percent);

  /// No description provided for @roadmapSummaryModules.
  ///
  /// In en, this message translates to:
  /// **'{completed} / {total} modules'**
  String roadmapSummaryModules(int completed, int total);

  /// No description provided for @roadmapJourneyLevels.
  ///
  /// In en, this message translates to:
  /// **'Your personalized journey from {current} to {target}'**
  String roadmapJourneyLevels(String current, String target);

  /// No description provided for @roadmapModulesCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} / {total} modules completed'**
  String roadmapModulesCompleted(int completed, int total);

  /// No description provided for @roadmapPreviousStageRequired.
  ///
  /// In en, this message translates to:
  /// **'Complete stage {stage} to unlock.'**
  String roadmapPreviousStageRequired(int stage);

  /// No description provided for @roadmapReturnCurrent.
  ///
  /// In en, this message translates to:
  /// **'Back to current stage'**
  String get roadmapReturnCurrent;

  /// No description provided for @roadmapPathFinalTitle.
  ///
  /// In en, this message translates to:
  /// **'End-of-roadmap assessment'**
  String get roadmapPathFinalTitle;

  /// No description provided for @roadmapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn at your level. Make progress every day.'**
  String get roadmapSubtitle;

  /// No description provided for @roadmapLevelDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep completing lessons to build your skills.'**
  String get roadmapLevelDescription;

  /// No description provided for @roadmapLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String roadmapLesson(int number);

  /// No description provided for @roadmapLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String roadmapLevel(String level);

  /// No description provided for @roadmapOverallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall progress'**
  String get roadmapOverallProgress;

  /// No description provided for @roadmapDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String roadmapDay(int day);

  /// No description provided for @roadmapWeek.
  ///
  /// In en, this message translates to:
  /// **'Stage {week}'**
  String roadmapWeek(int week);

  /// No description provided for @roadmapUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get roadmapUpcoming;

  /// No description provided for @roadmapUpcomingWeek.
  ///
  /// In en, this message translates to:
  /// **'Stage {week} · Upcoming'**
  String roadmapUpcomingWeek(int week);

  /// No description provided for @roadmapCurrentWeek.
  ///
  /// In en, this message translates to:
  /// **'Stage {week} · In progress'**
  String roadmapCurrentWeek(int week);

  /// No description provided for @roadmapMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get roadmapMilestone;

  /// No description provided for @roadmapCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get roadmapCompleted;

  /// No description provided for @roadmapAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get roadmapAvailable;

  /// No description provided for @roadmapLocked.
  ///
  /// In en, this message translates to:
  /// **'Not yet available'**
  String get roadmapLocked;

  /// No description provided for @roadmapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get roadmapUnavailable;

  /// No description provided for @roadmapContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get roadmapContinue;

  /// No description provided for @roadmapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No roadmap yet'**
  String get roadmapEmptyTitle;

  /// No description provided for @roadmapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your learning roadmap is not ready yet.'**
  String get roadmapEmptyBody;

  /// No description provided for @roadmapErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load roadmap'**
  String get roadmapErrorTitle;

  /// No description provided for @roadmapErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your learning roadmap.'**
  String get roadmapErrorBody;

  /// No description provided for @roadmapModule.
  ///
  /// In en, this message translates to:
  /// **'Learning module'**
  String get roadmapModule;

  /// No description provided for @roadmapVocabularyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} vocabulary words'**
  String roadmapVocabularyCount(int count);

  /// No description provided for @roadmapPronunciationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pronunciation activities'**
  String roadmapPronunciationCount(int count);

  /// No description provided for @roadmapSpeakingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} speaking activities'**
  String roadmapSpeakingCount(int count);

  /// No description provided for @roadmapDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} completed'**
  String roadmapDoneCount(int done, int total);

  /// No description provided for @roadmapExpeditionBadge.
  ///
  /// In en, this message translates to:
  /// **'LEARNING EXPEDITION'**
  String get roadmapExpeditionBadge;

  /// No description provided for @roadmapNextObjective.
  ///
  /// In en, this message translates to:
  /// **'Next step: {title}'**
  String roadmapNextObjective(String title);

  /// No description provided for @roadmapModulesProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} lessons'**
  String roadmapModulesProgress(int completed, int total);

  /// No description provided for @roadmapStageLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage}'**
  String roadmapStageLabel(int stage);

  /// No description provided for @roadmapStageRestStop.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage} camp'**
  String roadmapStageRestStop(int stage);

  /// No description provided for @roadmapInProgressBadge.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get roadmapInProgressBadge;

  /// No description provided for @roadmapSkillVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get roadmapSkillVocabulary;

  /// No description provided for @roadmapSkillListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get roadmapSkillListening;

  /// No description provided for @roadmapSkillReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get roadmapSkillReading;

  /// No description provided for @roadmapSkillGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get roadmapSkillGrammar;

  /// No description provided for @roadmapSkillSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get roadmapSkillSpeaking;

  /// No description provided for @roadmapSkillPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get roadmapSkillPronunciation;

  /// No description provided for @roadmapSummitBadge.
  ///
  /// In en, this message translates to:
  /// **'FINAL SUMMIT'**
  String get roadmapSummitBadge;

  /// No description provided for @roadmapSummitTitle.
  ///
  /// In en, this message translates to:
  /// **'Final course assessment'**
  String get roadmapSummitTitle;

  /// No description provided for @roadmapSummitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assess your current ability to build your next personalized roadmap.'**
  String get roadmapSummitSubtitle;

  /// No description provided for @roadmapSummitContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue assessment'**
  String get roadmapSummitContinue;

  /// No description provided for @roadmapSummitCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get roadmapSummitCompleted;

  /// No description provided for @roadmapSummitInProgressBadge.
  ///
  /// In en, this message translates to:
  /// **'Session active'**
  String get roadmapSummitInProgressBadge;

  /// No description provided for @roadmapSummitLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Complete the remaining lessons in your roadmap to unlock the final assessment.'**
  String get roadmapSummitLockedHint;

  /// No description provided for @roadmapSummitLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking assessment status...'**
  String get roadmapSummitLoading;

  /// No description provided for @practiceLearningSection.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get practiceLearningSection;

  /// No description provided for @practiceTrainingSection.
  ///
  /// In en, this message translates to:
  /// **'Build your skills'**
  String get practiceTrainingSection;

  /// No description provided for @practiceVocabularyDescription.
  ///
  /// In en, this message translates to:
  /// **'Build your vocabulary with words and topics.'**
  String get practiceVocabularyDescription;

  /// No description provided for @practiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to practise today?'**
  String get practiceSubtitle;

  /// No description provided for @practiceOtherActivities.
  ///
  /// In en, this message translates to:
  /// **'Learning tools'**
  String get practiceOtherActivities;

  /// No description provided for @practiceCommunicationSection.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get practiceCommunicationSection;

  /// No description provided for @practiceSkillsSection.
  ///
  /// In en, this message translates to:
  /// **'Build your skills'**
  String get practiceSkillsSection;

  /// No description provided for @practiceStartSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get practiceStartSpeaking;

  /// No description provided for @practiceAssignmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practise by topic and skill'**
  String get practiceAssignmentsSubtitle;

  /// No description provided for @practiceDictionarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find meanings, examples and usage'**
  String get practiceDictionarySubtitle;

  /// No description provided for @practiceFlashcardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn and remember with word cards'**
  String get practiceFlashcardsSubtitle;

  /// No description provided for @practiceWordLookup.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary lookup'**
  String get practiceWordLookup;

  /// No description provided for @vocabDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get vocabDictionary;

  /// No description provided for @vocabDictionarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Look up meanings and pronunciation'**
  String get vocabDictionarySubtitle;

  /// No description provided for @practiceVocabularyCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Learn words that stick.'**
  String get practiceVocabularyCardDescription;

  /// No description provided for @practicePronunciationCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Speak clearly with IPA.'**
  String get practicePronunciationCardDescription;

  /// No description provided for @practiceSpeakingCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Speak with AI'**
  String get practiceSpeakingCardTitle;

  /// No description provided for @practiceSpeakingCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Speak English confidently in real-life situations.'**
  String get practiceSpeakingCardDescription;

  /// No description provided for @practiceGamesCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Mini Games'**
  String get practiceGamesCardTitle;

  /// No description provided for @practiceGamesCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Build your vocabulary through playful challenges'**
  String get practiceGamesCardDescription;

  /// No description provided for @todayPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todayPlanTitle;

  /// No description provided for @todayPlanProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get todayPlanProgress;

  /// No description provided for @todayPlanActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities for today'**
  String get todayPlanActivities;

  /// No description provided for @todayPlanCompleted.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan completed'**
  String get todayPlanCompleted;

  /// No description provided for @todayPlanCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve completed today\'s recommended activities.'**
  String get todayPlanCompletedBody;

  /// No description provided for @todayPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'No suitable activities right now'**
  String get todayPlanEmpty;

  /// No description provided for @todayPlanEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Continue with your roadmap or come back later.'**
  String get todayPlanEmptyBody;

  /// No description provided for @todayPlanContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue today\'s plan'**
  String get todayPlanContinue;

  /// No description provided for @todayPlanView.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get todayPlanView;

  /// No description provided for @todayPlanReview.
  ///
  /// In en, this message translates to:
  /// **'Review plan'**
  String get todayPlanReview;

  /// No description provided for @todayPlanError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your plan. Please try again.'**
  String get todayPlanError;

  /// No description provided for @todayPlanRefreshError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your plan. Your previous plan is still shown.'**
  String get todayPlanRefreshError;

  /// No description provided for @todayPlanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This activity can\'t be opened right now. Please try again later.'**
  String get todayPlanUnavailable;

  /// No description provided for @todayPlanUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get todayPlanUnavailableLabel;

  /// No description provided for @todayPlanRemoved.
  ///
  /// In en, this message translates to:
  /// **'No longer available'**
  String get todayPlanRemoved;

  /// No description provided for @todayPlanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todayPlanDone;

  /// No description provided for @todayPlanAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get todayPlanAssignment;

  /// No description provided for @todayPlanActivity.
  ///
  /// In en, this message translates to:
  /// **'Learning activity'**
  String get todayPlanActivity;

  /// No description provided for @todayPlanSkillVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get todayPlanSkillVocabulary;

  /// No description provided for @todayPlanSkillGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get todayPlanSkillGrammar;

  /// No description provided for @todayPlanSkillPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get todayPlanSkillPronunciation;

  /// No description provided for @todayPlanSkillCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get todayPlanSkillCommunication;

  /// No description provided for @todayPlanSkillListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get todayPlanSkillListening;

  /// No description provided for @todayPlanSkillReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get todayPlanSkillReading;

  /// No description provided for @todayPlanSkillWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get todayPlanSkillWriting;

  /// No description provided for @todayPlanSkillUnknown.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get todayPlanSkillUnknown;

  /// No description provided for @todayPlanSkillVocabularyDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and use useful words.'**
  String get todayPlanSkillVocabularyDescription;

  /// No description provided for @todayPlanSkillGrammarDescription.
  ///
  /// In en, this message translates to:
  /// **'Practise clear, correct sentences.'**
  String get todayPlanSkillGrammarDescription;

  /// No description provided for @todayPlanSkillPronunciationDescription.
  ///
  /// In en, this message translates to:
  /// **'Practise clear and accurate sounds.'**
  String get todayPlanSkillPronunciationDescription;

  /// No description provided for @todayPlanSkillCommunicationDescription.
  ///
  /// In en, this message translates to:
  /// **'Practise communication in real-life situations.'**
  String get todayPlanSkillCommunicationDescription;

  /// No description provided for @todayPlanSkillListeningDescription.
  ///
  /// In en, this message translates to:
  /// **'Listen for meaning and key ideas.'**
  String get todayPlanSkillListeningDescription;

  /// No description provided for @todayPlanSkillReadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Read and understand the main ideas.'**
  String get todayPlanSkillReadingDescription;

  /// No description provided for @todayPlanSkillWritingDescription.
  ///
  /// In en, this message translates to:
  /// **'Practise writing clear sentences.'**
  String get todayPlanSkillWritingDescription;

  /// No description provided for @todayPlanSkillUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'Strengthen your English skills.'**
  String get todayPlanSkillUnknownDescription;

  /// No description provided for @todayPlanMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String todayPlanMinutes(int minutes);

  /// No description provided for @todayPlanMinutesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {budget} min'**
  String todayPlanMinutesProgress(int done, int budget);

  /// No description provided for @todayPlanMinutesDone.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min completed'**
  String todayPlanMinutesDone(int minutes);

  /// No description provided for @todayPlanEstimate.
  ///
  /// In en, this message translates to:
  /// **'Plan: about {minutes} min'**
  String todayPlanEstimate(int minutes);

  /// No description provided for @todayPlanBudget.
  ///
  /// In en, this message translates to:
  /// **'Goal: {minutes} min'**
  String todayPlanBudget(int minutes);

  /// No description provided for @todayPlanPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String todayPlanPercent(int percent);

  /// No description provided for @todayPlanUnits.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String todayPlanUnits(int done, int total);

  /// No description provided for @todayPlanReasonSrs.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary is due for review'**
  String get todayPlanReasonSrs;

  /// No description provided for @todayPlanReasonRoadmap.
  ///
  /// In en, this message translates to:
  /// **'The next step in your roadmap'**
  String get todayPlanReasonRoadmap;

  /// No description provided for @todayPlanReasonPhoneme.
  ///
  /// In en, this message translates to:
  /// **'This sound needs more practice'**
  String get todayPlanReasonPhoneme;

  /// No description provided for @todayPlanReasonSkill.
  ///
  /// In en, this message translates to:
  /// **'A skill to strengthen'**
  String get todayPlanReasonSkill;

  /// No description provided for @todayPlanReasonGoal.
  ///
  /// In en, this message translates to:
  /// **'Matches your learning goal'**
  String get todayPlanReasonGoal;

  /// No description provided for @todayPlanReasonOverdue.
  ///
  /// In en, this message translates to:
  /// **'Assignment overdue'**
  String get todayPlanReasonOverdue;

  /// No description provided for @todayPlanReasonDue.
  ///
  /// In en, this message translates to:
  /// **'Assignment due soon'**
  String get todayPlanReasonDue;

  /// No description provided for @todayPlanReasonCourse.
  ///
  /// In en, this message translates to:
  /// **'Based on your course schedule'**
  String get todayPlanReasonCourse;

  /// No description provided for @todayPlanReasonStreak.
  ///
  /// In en, this message translates to:
  /// **'Keep your learning streak going'**
  String get todayPlanReasonStreak;

  /// No description provided for @todayPlanReasonDefault.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get todayPlanReasonDefault;

  /// No description provided for @todayPlanOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get todayPlanOverdue;

  /// No description provided for @todayPlanDue.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get todayPlanDue;

  /// No description provided for @scenarioDiscovery.
  ///
  /// In en, this message translates to:
  /// **'English conversation'**
  String get scenarioDiscovery;

  /// No description provided for @scenarioSearch.
  ///
  /// In en, this message translates to:
  /// **'Search situations'**
  String get scenarioSearch;

  /// No description provided for @scenarioCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize your AI'**
  String get scenarioCreateTitle;

  /// No description provided for @scenarioDetail.
  ///
  /// In en, this message translates to:
  /// **'Situation details'**
  String get scenarioDetail;

  /// No description provided for @scenarioCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your own character and conversation.'**
  String get scenarioCreateSubtitle;

  /// No description provided for @scenarioCreate.
  ///
  /// In en, this message translates to:
  /// **'Create situation'**
  String get scenarioCreate;

  /// No description provided for @scenarioMine.
  ///
  /// In en, this message translates to:
  /// **'My situations'**
  String get scenarioMine;

  /// No description provided for @scenarioEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your first conversation starts here.'**
  String get scenarioEmpty;

  /// No description provided for @scenarioEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit situation'**
  String get scenarioEdit;

  /// No description provided for @scenarioDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete situation'**
  String get scenarioDelete;

  /// No description provided for @scenarioDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this situation? Previous conversation reports remain available.'**
  String get scenarioDeleteConfirm;

  /// No description provided for @scenarioSave.
  ///
  /// In en, this message translates to:
  /// **'Save situation'**
  String get scenarioSave;

  /// No description provided for @scenarioTitle.
  ///
  /// In en, this message translates to:
  /// **'Situation name'**
  String get scenarioTitle;

  /// No description provided for @scenarioSituation.
  ///
  /// In en, this message translates to:
  /// **'Conversation setting'**
  String get scenarioSituation;

  /// No description provided for @scenarioRole.
  ///
  /// In en, this message translates to:
  /// **'AI character'**
  String get scenarioRole;

  /// No description provided for @scenarioBehavior.
  ///
  /// In en, this message translates to:
  /// **'AI communication style'**
  String get scenarioBehavior;

  /// No description provided for @scenarioGoals.
  ///
  /// In en, this message translates to:
  /// **'Practice goals'**
  String get scenarioGoals;

  /// No description provided for @scenarioLevel.
  ///
  /// In en, this message translates to:
  /// **'English level'**
  String get scenarioLevel;

  /// No description provided for @scenarioHints.
  ///
  /// In en, this message translates to:
  /// **'Suggested phrases'**
  String get scenarioHints;

  /// No description provided for @scenarioAdvanced.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get scenarioAdvanced;

  /// No description provided for @scenarioProfileLevel.
  ///
  /// In en, this message translates to:
  /// **'Use profile level'**
  String get scenarioProfileLevel;

  /// No description provided for @scenarioAddGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get scenarioAddGoal;

  /// No description provided for @scenarioAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add phrase'**
  String get scenarioAddHint;

  /// No description provided for @scenarioRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get scenarioRemove;

  /// No description provided for @scenarioIdea.
  ///
  /// In en, this message translates to:
  /// **'Describe your conversation idea'**
  String get scenarioIdea;

  /// No description provided for @scenarioQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage limit reached'**
  String get scenarioQuotaTitle;

  /// No description provided for @scenarioQuotaBody.
  ///
  /// In en, this message translates to:
  /// **'You have reached your current plan\'s limit. Upgrade to keep practicing or come back tomorrow.'**
  String get scenarioQuotaBody;

  /// No description provided for @scenarioUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade now'**
  String get scenarioUpgrade;

  /// No description provided for @scenarioLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get scenarioLater;

  /// No description provided for @scenarioSystemTab.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get scenarioSystemTab;

  /// No description provided for @scenarioOwnedTab.
  ///
  /// In en, this message translates to:
  /// **'My scenarios'**
  String get scenarioOwnedTab;

  /// No description provided for @scenarioAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scenarioAll;

  /// No description provided for @scenarioOngoing.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get scenarioOngoing;

  /// No description provided for @scenarioNoOngoing.
  ///
  /// In en, this message translates to:
  /// **'No conversations in progress.'**
  String get scenarioNoOngoing;

  /// No description provided for @scenarioProfileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your profile has no level yet. You can select a level below.'**
  String get scenarioProfileUnavailable;

  /// No description provided for @scenarioInputLimit.
  ///
  /// In en, this message translates to:
  /// **'{field}: up to {count} characters.'**
  String scenarioInputLimit(String field, int count);

  /// No description provided for @scenarioSuggest.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get scenarioSuggest;

  /// No description provided for @scenarioSuggestCost.
  ///
  /// In en, this message translates to:
  /// **'Each request uses one AI allowance, including rejected suggestions.'**
  String get scenarioSuggestCost;

  /// No description provided for @scenarioSuggesting.
  ///
  /// In en, this message translates to:
  /// **'AI is preparing your situation...'**
  String get scenarioSuggesting;

  /// No description provided for @scenarioPreview.
  ///
  /// In en, this message translates to:
  /// **'Suggested situation'**
  String get scenarioPreview;

  /// No description provided for @scenarioApply.
  ///
  /// In en, this message translates to:
  /// **'Apply and create'**
  String get scenarioApply;

  /// No description provided for @scenarioEditMore.
  ///
  /// In en, this message translates to:
  /// **'Edit further'**
  String get scenarioEditMore;

  /// No description provided for @scenarioRejected.
  ///
  /// In en, this message translates to:
  /// **'This suggestion could not be accepted.'**
  String get scenarioRejected;

  /// No description provided for @scenarioMissing.
  ///
  /// In en, this message translates to:
  /// **'This situation no longer exists or is unavailable.'**
  String get scenarioMissing;

  /// No description provided for @scenarioDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You already have a situation with this name.'**
  String get scenarioDuplicate;

  /// No description provided for @scenarioLimit.
  ///
  /// In en, this message translates to:
  /// **'Your plan\'s situation limit has been reached.'**
  String get scenarioLimit;

  /// No description provided for @scenarioMalformed.
  ///
  /// In en, this message translates to:
  /// **'AI could not prepare a valid situation. Please try again later.'**
  String get scenarioMalformed;

  /// No description provided for @scenarioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI is temporarily unavailable. Please try again later.'**
  String get scenarioUnavailable;

  /// No description provided for @scenarioDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get scenarioDiscardTitle;

  /// No description provided for @scenarioDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost. Keep editing to save them.'**
  String get scenarioDiscardMessage;

  /// No description provided for @scenarioDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get scenarioDiscard;

  /// No description provided for @scenarioKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get scenarioKeepEditing;

  /// No description provided for @scenarioPractice.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get scenarioPractice;

  /// No description provided for @scenarioUsage.
  ///
  /// In en, this message translates to:
  /// **'AI allowance'**
  String get scenarioUsage;

  /// No description provided for @scenarioUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get scenarioUnlimited;

  /// No description provided for @scenarioUsageLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} AI requests left today'**
  String scenarioUsageLeft(int count);

  /// No description provided for @scenarioCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/{limit} situations'**
  String scenarioCount(int count, int limit);

  /// No description provided for @scenarioTurnsPerSession.
  ///
  /// In en, this message translates to:
  /// **'{count} turns per custom session'**
  String scenarioTurnsPerSession(int count);

  /// No description provided for @scenarioLength.
  ///
  /// In en, this message translates to:
  /// **'Enter {min}–{max} characters.'**
  String scenarioLength(int min, int max);

  /// No description provided for @speakingTurnsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} speaking turns left'**
  String speakingTurnsLeft(int count);

  /// No description provided for @speakingTurnLimit.
  ///
  /// In en, this message translates to:
  /// **'You have used all speaking turns. End the conversation to view your report.'**
  String get speakingTurnLimit;

  /// No description provided for @speakingRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring conversation...'**
  String get speakingRestoring;

  /// No description provided for @speakingRestoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting and syncing your messages.'**
  String get speakingRestoringSubtitle;

  /// No description provided for @ipaErrorNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Please speak louder and more clearly.'**
  String get ipaErrorNoSpeech;

  /// No description provided for @ipaErrorUnsupportedAudioFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported audio format. Please record again.'**
  String get ipaErrorUnsupportedAudioFormat;

  /// No description provided for @ipaErrorEmptyOrCorruptedAudio.
  ///
  /// In en, this message translates to:
  /// **'The recording is too short or corrupted. Please record clearly for at least 0.5 seconds.'**
  String get ipaErrorEmptyOrCorruptedAudio;

  /// No description provided for @ipaErrorQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'You have reached your AI pronunciation assessment limit. Upgrade your plan to continue practicing.'**
  String get ipaErrorQuotaExceeded;

  /// No description provided for @ipaErrorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The pronunciation assessment service is temporarily unavailable. Please try again shortly.'**
  String get ipaErrorServiceUnavailable;

  /// No description provided for @ipaErrorPhonemeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This IPA phoneme could not be found.'**
  String get ipaErrorPhonemeNotFound;

  /// No description provided for @ipaErrorPracticeLogNotFound.
  ///
  /// In en, this message translates to:
  /// **'This practice history record could not be found.'**
  String get ipaErrorPracticeLogNotFound;

  /// No description provided for @ipaResultPlayUserAudio.
  ///
  /// In en, this message translates to:
  /// **'Play your recording'**
  String get ipaResultPlayUserAudio;

  /// No description provided for @ipaResultPlayReferenceAudio.
  ///
  /// In en, this message translates to:
  /// **'Play reference audio'**
  String get ipaResultPlayReferenceAudio;

  /// No description provided for @ipaHistoryPracticeThisWord.
  ///
  /// In en, this message translates to:
  /// **'Practice this word'**
  String get ipaHistoryPracticeThisWord;

  /// No description provided for @ipaHistoryDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice detail'**
  String get ipaHistoryDetailTitle;

  /// No description provided for @ipaHistoryDetailBackAndRefresh.
  ///
  /// In en, this message translates to:
  /// **'Back and refresh history'**
  String get ipaHistoryDetailBackAndRefresh;

  /// No description provided for @ipaHistoryLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not load more practice history.'**
  String get ipaHistoryLoadMoreError;

  /// No description provided for @ipaHistoryFilterAllWords.
  ///
  /// In en, this message translates to:
  /// **'All words'**
  String get ipaHistoryFilterAllWords;

  /// No description provided for @speakingHistoryEvaluating.
  ///
  /// In en, this message translates to:
  /// **'Preparing report'**
  String get speakingHistoryEvaluating;

  /// No description provided for @speakingHistoryEvaluationFailed.
  ///
  /// In en, this message translates to:
  /// **'Report unavailable'**
  String get speakingHistoryEvaluationFailed;

  /// No description provided for @speakingHistoryCompleted.
  ///
  /// In en, this message translates to:
  /// **'Report ready'**
  String get speakingHistoryCompleted;

  /// No description provided for @speakingHistoryStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unavailable'**
  String get speakingHistoryStatusUnknown;

  /// No description provided for @assessmentEstimatedProficiency.
  ///
  /// In en, this message translates to:
  /// **'Estimated proficiency'**
  String get assessmentEstimatedProficiency;

  /// No description provided for @assessmentSkillScore.
  ///
  /// In en, this message translates to:
  /// **'Skill score / 100'**
  String get assessmentSkillScore;

  /// No description provided for @assessmentEstimatedProbability.
  ///
  /// In en, this message translates to:
  /// **'Estimated probability: {percent}%'**
  String assessmentEstimatedProbability(int percent);

  /// No description provided for @assessmentEstimateDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This result estimates your proficiency using an adaptive assessment and is not an official CEFR certification.'**
  String get assessmentEstimateDisclaimer;

  /// No description provided for @assessmentSkillNumber.
  ///
  /// In en, this message translates to:
  /// **'Skill {number}'**
  String assessmentSkillNumber(int number);

  /// No description provided for @assessmentComparisonNote.
  ///
  /// In en, this message translates to:
  /// **'Scores from different assessment methods are not directly comparable.'**
  String get assessmentComparisonNote;

  /// No description provided for @tutorTitle.
  ///
  /// In en, this message translates to:
  /// **'NexLingo AI'**
  String get tutorTitle;

  /// No description provided for @tutorMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize chat'**
  String get tutorMinimize;

  /// No description provided for @tutorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI tutor'**
  String get tutorSubtitle;

  /// No description provided for @tutorNew.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get tutorNew;

  /// No description provided for @tutorHistory.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get tutorHistory;

  /// No description provided for @tutorUntitled.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get tutorUntitled;

  /// No description provided for @tutorEmpty.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn?'**
  String get tutorEmpty;

  /// No description provided for @tutorHello.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get tutorHello;

  /// No description provided for @tutorStarterGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get tutorStarterGrammar;

  /// No description provided for @tutorStarterCorrect.
  ///
  /// In en, this message translates to:
  /// **'Fix a sentence'**
  String get tutorStarterCorrect;

  /// No description provided for @tutorStarterVocabulary.
  ///
  /// In en, this message translates to:
  /// **'New words'**
  String get tutorStarterVocabulary;

  /// No description provided for @tutorEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'Your conversations will appear here'**
  String get tutorEmptyHistory;

  /// No description provided for @tutorPromptGrammar.
  ///
  /// In en, this message translates to:
  /// **'Explain the present perfect tense.'**
  String get tutorPromptGrammar;

  /// No description provided for @tutorPromptCorrect.
  ///
  /// In en, this message translates to:
  /// **'Help me correct an English sentence.'**
  String get tutorPromptCorrect;

  /// No description provided for @tutorPromptVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Help me learn vocabulary in context.'**
  String get tutorPromptVocabulary;

  /// No description provided for @tutorPromptMistakes.
  ///
  /// In en, this message translates to:
  /// **'What mistakes do I often make?'**
  String get tutorPromptMistakes;

  /// No description provided for @tutorPromptToday.
  ///
  /// In en, this message translates to:
  /// **'What should I study today?'**
  String get tutorPromptToday;

  /// No description provided for @tutorPromptCompare.
  ///
  /// In en, this message translates to:
  /// **'Explain the difference between say and tell.'**
  String get tutorPromptCompare;

  /// No description provided for @tutorComposer.
  ///
  /// In en, this message translates to:
  /// **'Ask your tutor…'**
  String get tutorComposer;

  /// No description provided for @tutorSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get tutorSend;

  /// No description provided for @tutorStop.
  ///
  /// In en, this message translates to:
  /// **'Stop response'**
  String get tutorStop;

  /// No description provided for @tutorRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tutorRetry;

  /// No description provided for @tutorCheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get tutorCheck;

  /// No description provided for @tutorLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Earlier conversations'**
  String get tutorLoadMore;

  /// No description provided for @tutorOlder.
  ///
  /// In en, this message translates to:
  /// **'Earlier messages'**
  String get tutorOlder;

  /// No description provided for @tutorLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest message'**
  String get tutorLatest;

  /// No description provided for @tutorCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy response'**
  String get tutorCopy;

  /// No description provided for @tutorCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get tutorCopied;

  /// No description provided for @tutorSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get tutorSending;

  /// No description provided for @tutorThinking.
  ///
  /// In en, this message translates to:
  /// **'Preparing a response'**
  String get tutorThinking;

  /// No description provided for @tutorWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get tutorWriting;

  /// No description provided for @tutorDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI-generated content. Please use it for reference only.'**
  String get tutorDisclaimer;

  /// No description provided for @tutorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Response stopped'**
  String get tutorCancelled;

  /// No description provided for @tutorFailed.
  ///
  /// In en, this message translates to:
  /// **'Response interrupted'**
  String get tutorFailed;

  /// No description provided for @tutorWaiting.
  ///
  /// In en, this message translates to:
  /// **'Still processing. You can return later or check again.'**
  String get tutorWaiting;

  /// No description provided for @tutorUncertain.
  ///
  /// In en, this message translates to:
  /// **'Delivery not confirmed'**
  String get tutorUncertain;

  /// No description provided for @tutorDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get tutorDelete;

  /// No description provided for @tutorDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the conversation and its attachments.'**
  String get tutorDeleteBody;

  /// No description provided for @tutorCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get tutorCancel;

  /// No description provided for @tutorSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get tutorSources;

  /// No description provided for @tutorSourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This source cannot be opened in the app yet.'**
  String get tutorSourceUnavailable;

  /// No description provided for @tutorAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attach document'**
  String get tutorAttachment;

  /// No description provided for @tutorDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get tutorDocuments;

  /// No description provided for @tutorSummary.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get tutorSummary;

  /// No description provided for @tutorProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing document'**
  String get tutorProcessing;

  /// No description provided for @tutorReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get tutorReady;

  /// No description provided for @tutorNoText.
  ///
  /// In en, this message translates to:
  /// **'No readable text found'**
  String get tutorNoText;

  /// No description provided for @tutorDocumentFailed.
  ///
  /// In en, this message translates to:
  /// **'Document unavailable'**
  String get tutorDocumentFailed;

  /// No description provided for @tutorTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only part of this document is available to the AI.'**
  String get tutorTruncated;

  /// No description provided for @tutorExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get tutorExpires;

  /// No description provided for @tutorPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get tutorPage;

  /// No description provided for @tutorUploadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Upload status is unconfirmed. Check attachments before uploading again.'**
  String get tutorUploadWaiting;

  /// No description provided for @tutorAskMaterial.
  ///
  /// In en, this message translates to:
  /// **'Ask AI about this document'**
  String get tutorAskMaterial;

  /// No description provided for @tutorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unavailable'**
  String get tutorUnknown;

  /// No description provided for @tutorErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please try again.'**
  String get tutorErrorGeneric;

  /// No description provided for @tutorError9500.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found or access denied.'**
  String get tutorError9500;

  /// No description provided for @tutorError9501.
  ///
  /// In en, this message translates to:
  /// **'Your question exceeds the current character limit.'**
  String get tutorError9501;

  /// No description provided for @tutorError9502.
  ///
  /// In en, this message translates to:
  /// **'The previous response is still being prepared.'**
  String get tutorError9502;

  /// No description provided for @tutorError9503.
  ///
  /// In en, this message translates to:
  /// **'The tutor is busy. Please try again shortly.'**
  String get tutorError9503;

  /// No description provided for @tutorError9504.
  ///
  /// In en, this message translates to:
  /// **'The response was interrupted. You can try again.'**
  String get tutorError9504;

  /// No description provided for @tutorError9505.
  ///
  /// In en, this message translates to:
  /// **'Document not found or access denied.'**
  String get tutorError9505;

  /// No description provided for @tutorError9506.
  ///
  /// In en, this message translates to:
  /// **'This document is still being processed.'**
  String get tutorError9506;

  /// No description provided for @tutorError9507.
  ///
  /// In en, this message translates to:
  /// **'No readable text was found in this document.'**
  String get tutorError9507;

  /// No description provided for @tutorError9508.
  ///
  /// In en, this message translates to:
  /// **'This file type is not supported.'**
  String get tutorError9508;

  /// No description provided for @tutorError9509.
  ///
  /// In en, this message translates to:
  /// **'This file is empty or exceeds the current size limit.'**
  String get tutorError9509;

  /// No description provided for @tutorError9510.
  ///
  /// In en, this message translates to:
  /// **'This conversation has reached its attachment limit.'**
  String get tutorError9510;

  /// No description provided for @tutorError9511.
  ///
  /// In en, this message translates to:
  /// **'This message is no longer available.'**
  String get tutorError9511;

  /// No description provided for @tutorError9512.
  ///
  /// In en, this message translates to:
  /// **'AI Tutor is temporarily unavailable.'**
  String get tutorError9512;

  /// No description provided for @tutorError9513.
  ///
  /// In en, this message translates to:
  /// **'You have reached today\'s question limit.'**
  String get tutorError9513;

  /// No description provided for @tutorError9514.
  ///
  /// In en, this message translates to:
  /// **'You are sending too quickly. Please wait before trying again.'**
  String get tutorError9514;

  /// No description provided for @tutorError9515.
  ///
  /// In en, this message translates to:
  /// **'This exercise result could not be found.'**
  String get tutorError9515;

  /// No description provided for @tutorAskQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask AI about this question'**
  String get tutorAskQuestion;

  /// No description provided for @tutorQuestionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please explain this question and my answer.'**
  String get tutorQuestionPrompt;

  /// No description provided for @tutorQuestionContext.
  ///
  /// In en, this message translates to:
  /// **'Exercise question'**
  String get tutorQuestionContext;

  /// No description provided for @tutorWithoutContext.
  ///
  /// In en, this message translates to:
  /// **'Continue without context'**
  String get tutorWithoutContext;

  /// No description provided for @tutorRemoved.
  ///
  /// In en, this message translates to:
  /// **'This document has been removed. Your conversation is still available.'**
  String get tutorRemoved;

  /// No description provided for @tutorConfigRetry.
  ///
  /// In en, this message translates to:
  /// **'Check availability'**
  String get tutorConfigRetry;

  /// No description provided for @tutorUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Tutor questions'**
  String get tutorUnlimited;

  /// No description provided for @tutorRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left today'**
  String tutorRemaining(int count);

  /// No description provided for @tutorResetAt.
  ///
  /// In en, this message translates to:
  /// **'New allowance at {time}'**
  String tutorResetAt(String time);

  /// No description provided for @tutorRetryAt.
  ///
  /// In en, this message translates to:
  /// **'Send again after {time}'**
  String tutorRetryAt(String time);

  /// No description provided for @tutorUpgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to {plan}'**
  String tutorUpgradeTo(String plan);

  /// No description provided for @tutorLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage limit reached'**
  String get tutorLimitTitle;

  /// No description provided for @tutorLimitBody.
  ///
  /// In en, this message translates to:
  /// **'You have reached the allowance for this feature.'**
  String get tutorLimitBody;

  /// No description provided for @tutorSlide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get tutorSlide;

  /// No description provided for @tutorSheet.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get tutorSheet;

  /// No description provided for @tutorSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get tutorSection;

  /// No description provided for @tutorLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get tutorLocation;

  /// No description provided for @vocabPartOfSpeech.
  ///
  /// In en, this message translates to:
  /// **'{code, select, NOUN{Noun} VERB{Verb} MODAL_VERB{Modal verb} PHRASAL_VERB{Phrasal verb} ADJECTIVE{Adjective} ADVERB{Adverb} PRONOUN{Pronoun} PREPOSITION{Preposition} CONJUNCTION{Conjunction} DETERMINER{Determiner} INTERJECTION{Interjection} NUMERAL{Numeral} PHRASE{Phrase} other{}}'**
  String vocabPartOfSpeech(String code);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
