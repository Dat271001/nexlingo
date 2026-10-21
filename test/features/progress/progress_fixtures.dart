import 'dart:async';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/progress/data/learning_progress_mapper.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';

const progressProfileJson = <String, dynamic>{
  'cefr': 'A2',
  'cefrSource': 'PLACEMENT',
  'cefrAssessedAt': '2026-10-13T08:37:52.486805',
  'overallMastery': 54.51,
  'profileVersion': 16,
  'totalActivities': 15,
  'skills': [
    {
      'skill': 'GRAMMAR',
      'cefrLevel': 'B1',
      'source': 'PLACEMENT',
      'mastery': 75,
      'recentScore': 75,
      'confidence': 0.3,
      'trend': 'STABLE',
      'evidenceCount': 0,
      'lastPracticedAt': null,
    },
    {
      'skill': 'LISTENING',
      'cefrLevel': 'A2',
      'source': 'PLACEMENT',
      'mastery': 50,
      'recentScore': 50,
      'confidence': 0.3,
      'trend': 'STABLE',
      'evidenceCount': 0,
      'lastPracticedAt': null,
    },
    {
      'skill': 'PRONUNCIATION',
      'cefrLevel': 'A1',
      'source': 'PRACTICE',
      'mastery': 45.32,
      'recentScore': 40,
      'confidence': 0.379,
      'trend': 'DOWN',
      'evidenceCount': 1,
      'lastPracticedAt': '2026-10-18T22:21:47.319369',
    },
    {
      'skill': 'READING',
      'cefrLevel': 'A2',
      'source': 'PLACEMENT',
      'mastery': 50,
      'recentScore': 50,
      'confidence': 0.3,
      'trend': 'STABLE',
      'evidenceCount': 0,
      'lastPracticedAt': null,
    },
    {
      'skill': 'VOCABULARY',
      'cefrLevel': 'A2',
      'source': 'PRACTICE',
      'mastery': 54.56,
      'recentScore': 71.48,
      'confidence': 0.727,
      'trend': 'UP',
      'evidenceCount': 14,
      'lastPracticedAt': '2026-10-18T22:22:42.061269',
    },
  ],
};
const progressSummaryJson = <String, dynamic>{
  'cefr': 'A2',
  'overallMastery': 54.51,
  'currentRoadmap': {
    'roadmapVersion': 1,
    'week': 1,
    'moduleKey': 'IPA:IPA_VOWELS_BASIC',
  },
  'today': {
    'date': '2026-10-19',
    'measuredMinutes': 0,
    'estimatedMinutes': 0,
    'totalMinutes': 0,
    'activityCount': 0,
  },
  'streak': {'current': 2, 'studiedToday': false},
  'focusSkills': ['PRONUNCIATION', 'VOCABULARY'],
  'changes': {
    'comparedWith': '2026-10-13',
    'skills': [
      {'skill': 'VOCABULARY', 'from': 50, 'to': 54.56, 'delta': 4.56},
      {'skill': 'PRONUNCIATION', 'from': 47, 'to': 45.32, 'delta': -1.68},
    ],
  },
  'nextMilestone': {
    'type': 'SKILL_MASTERY',
    'key': 'VOCABULARY:60',
    'current': 54.56,
    'target': 60,
    'progressPercent': 90.93,
  },
};

Map<String, dynamic> progressHistoryJson(ProgressRange range) => {
  'range': range.apiValue,
  'timezone': 'Asia/Ho_Chi_Minh',
  'days': [
    for (var i = 0; i < range.days; i++)
      {
        'date': DateTime(2026, 10, 19)
            .subtract(Duration(days: range.days - i - 1))
            .toIso8601String()
            .substring(0, 10),
        'studied':
            i == range.days - 3 || i == range.days - 2 || i == range.days - 7,
        'totalMinutes': i == range.days - 3
            ? 22
            : i == range.days - 2
            ? 2
            : 0,
        'activityCount': i == range.days - 3
            ? 7
            : i == range.days - 2
            ? 8
            : 0,
        'overallMastery': i < range.days - 7
            ? null
            : i < range.days - 3
            ? 54.4
            : i == range.days - 3
            ? 54.06
            : 54.51,
        'skills': <String, dynamic>{},
      },
  ],
};

final class ProgressFake implements LearningProgressRepository {
  int profileCalls = 0, summaryCalls = 0, milestoneCalls = 0;
  final historyCalls = <ProgressRange>[];
  LearnerProfile learner = mapLearnerProfile(
    LearnerProfileDto.fromJson(progressProfileJson),
  );
  LearningProgressSummary overview = LearningProgressMapper.summary(
    progressSummaryJson,
  );
  LearningMilestones awards = LearningMilestones(
    achieved: [
      LearningMilestone(
        type: 'STREAK',
        key: '7',
        achievedAt: DateTime(2026, 10, 10),
      ),
    ],
  );
  AppFailure? summaryFailure, historyFailure;
  Completer<Result<LearningProgressSummary>>? pendingSummary;
  Completer<Result<LearnerProfile>>? pendingProfile;
  Completer<Result<LearningMilestones>>? pendingMilestones;
  final pendingHistory =
      <ProgressRange, Completer<Result<LearningProgressHistory>>>{};
  @override
  Future<Result<LearnerProfile>> profile() async {
    profileCalls++;
    if (pendingProfile != null) return pendingProfile!.future;
    return Result.success(learner);
  }

  @override
  Future<Result<LearningProgressSummary>> summary() async {
    summaryCalls++;
    if (pendingSummary != null) return pendingSummary!.future;
    return summaryFailure == null
        ? Result.success(overview)
        : Result.failure(summaryFailure!);
  }

  @override
  Future<Result<LearningProgressHistory>> history(ProgressRange range) async {
    historyCalls.add(range);
    if (pendingHistory[range] case final pending?) return pending.future;
    return historyFailure == null
        ? Result.success(
            LearningProgressMapper.history(progressHistoryJson(range), range),
          )
        : Result.failure(historyFailure!);
  }

  @override
  Future<Result<LearningMilestones>> milestones() async {
    milestoneCalls++;
    if (pendingMilestones != null) return pendingMilestones!.future;
    return Result.success(awards);
  }
}

const progressNetworkFailure = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'private backend error',
);
