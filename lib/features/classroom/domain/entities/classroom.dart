final class StudentCourse {
  const StudentCourse({
    required this.id,
    required this.name,
    required this.active,
    this.teacherName,
    this.teacherId,
    this.description,
    this.cefr,
    this.requiredPlan,
    this.startDate,
    this.endDate,
    this.status = 'IN_PROGRESS',
    this.maxStudents,
    this.enrollmentOpenAt,
    this.enrollmentCloseAt,
    this.thumbnailUrl,
  });
  final int id;
  final int? teacherId;
  final String name;
  final bool active;
  final String? teacherName, description, cefr, requiredPlan;
  final DateTime? startDate, endDate;
  final String status;
  final int? maxStudents;
  final DateTime? enrollmentOpenAt, enrollmentCloseAt;
  final String? thumbnailUrl;

  bool get isEnded => status == 'ENDED';
}

final class ClassroomPage<T> {
  ClassroomPage({
    required List<T> items,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  }) : items = List.unmodifiable(items);
  final List<T> items;
  final int page, totalPages, totalElements;
  bool get hasMore => page + 1 < totalPages;
}

final class ClassroomTopic {
  const ClassroomTopic(this.id, this.nameEn, this.nameVi);
  final int id;
  final String nameEn, nameVi;
}

final class SyllabusLesson {
  SyllabusLesson({
    required this.id,
    required this.courseId,
    required this.week,
    required this.title,
    required this.sortOrder,
    this.description,
    this.scheduledDate,
    this.materialId,
    required List<ClassroomTopic> topics,
  }) : topics = List.unmodifiable(topics);
  final int id, courseId, week, sortOrder;
  final String title;
  final String? description;
  final DateTime? scheduledDate;
  final int? materialId;
  final List<ClassroomTopic> topics;
}

final class ClassMaterial {
  const ClassMaterial({
    required this.id,
    required this.courseId,
    required this.title,
    required this.fileType,
    this.sizeKb,
    this.uploadedAt,
    this.aiStatus,
  });
  final int id, courseId;
  final String title, fileType;
  final String? aiStatus;
  final int? sizeKb;
  final DateTime? uploadedAt;
}

final class ClassroomFailure {
  const ClassroomFailure(this.code);
  final int code;
  bool get accessLost => {9001, 9007, 9008, 9013}.contains(code);
}

final class ClassroomOperation {
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;
}

final class AvailableCourse {
  const AvailableCourse({
    required this.id,
    required this.name,
    this.description,
    this.cefrTarget,
    this.requiredPlan,
    this.status,
    this.teacherName,
    this.teacherAvatarUrl,
    this.maxStudents,
    this.activeStudents,
    this.seatsLeft,
    this.full = false,
    this.badgeLabel,
    this.canRequest = false,
    this.enrollmentOpenAt,
    this.enrollmentCloseAt,
    this.startDate,
    this.endDate,
    this.requestStatus = 'NONE',
    this.requestId,
    this.decisionNote,
    this.requestedAt,
  });

  final int id;
  final String name;
  final String? description;
  final String? cefrTarget;
  final String? requiredPlan;
  final String? status;
  final String? teacherName;
  final String? teacherAvatarUrl;
  final int? maxStudents;
  final int? activeStudents;
  final int? seatsLeft;
  final bool full;
  final String? badgeLabel;
  final bool canRequest;
  final DateTime? enrollmentOpenAt;
  final DateTime? enrollmentCloseAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final String requestStatus;
  final int? requestId;
  final String? decisionNote;
  final DateTime? requestedAt;

  bool get isPendingOrWaitlisted =>
      (requestStatus == 'PENDING' || requestStatus == 'WAITLISTED') &&
      requestId != null;

  bool get isApproved => requestStatus == 'APPROVED';
}

/// Promotional catalog entries remain separate from eligibility-filtered courses.
final class CourseCatalogItem {
  const CourseCatalogItem({
    required this.course,
    this.thumbnailUrl,
    this.featured,
    this.planEligible,
    this.cefrMatch,
    this.ctaAction = 'NOT_AVAILABLE',
    this.ctaLabel,
  });
  final AvailableCourse course;
  final String? thumbnailUrl, ctaLabel;
  final bool? featured, planEligible, cefrMatch;
  final String ctaAction;
}

final class EnrollmentRequestItem {
  const EnrollmentRequestItem({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.status,
    this.courseRequiredPlan,
    this.courseCefrTarget,
    this.courseStatus,
    this.teacherName,
    this.message,
    this.decisionNote,
    this.createdAt,
    this.decidedAt,
  });

  final int id;
  final int courseId;
  final String courseName;
  final String? courseRequiredPlan;
  final String? courseCefrTarget;
  final String? courseStatus;
  final String? teacherName;
  final String status;
  final String? message;
  final String? decisionNote;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  bool get canCancel => status == 'PENDING' || status == 'WAITLISTED';
}

final class CourseWeekDetail {
  CourseWeekDetail({
    required this.id,
    required this.courseId,
    required this.weekNumber,
    required this.title,
    this.goal,
    this.startDate,
    this.endDate,
    this.status = 'PUBLISHED',
    this.activityCount,
    List<CourseWeekActivity> activities = const [],
  }) : activities = List.unmodifiable(activities);

  final int id;
  final int courseId;
  final int weekNumber;
  final String title;
  final String? goal;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final List<CourseWeekActivity> activities;
  final int? activityCount;
}

final class CourseWeekActivity {
  CourseWeekActivity({
    required this.id,
    required this.dayOfWeek,
    required this.sortOrder,
    required this.activityType,
    required this.title,
    this.note,
    this.refId,
    this.assignmentId,
    this.hasAssignment = false,
    this.effectiveDeadlineAt,
    List<int> materialIds = const [],
    List<int> vocabularyIds = const [],
    this.grammarPointId,
    this.liveStartsAt,
    this.exactStartsAt,
    this.exactEndsAt,
    this.liveStatus,
    this.userAttended = false,
  }) : materialIds = List.unmodifiable(materialIds),
       vocabularyIds = List.unmodifiable(vocabularyIds);

  final int id;
  final int dayOfWeek;
  final int sortOrder;
  final String activityType;
  final String title;
  final String? note;
  final int? refId;
  final int? assignmentId;
  final bool hasAssignment;
  final DateTime? effectiveDeadlineAt;
  final List<int> materialIds;
  final List<int> vocabularyIds;
  final int? grammarPointId;
  final CourseLocalTime? liveStartsAt;
  final DateTime? exactStartsAt;
  final DateTime? exactEndsAt;
  final String? liveStatus;
  final bool userAttended;

  bool get isLiveSession => activityType == 'LIVE_SESSION';
}

final class CourseLocalTime {
  const CourseLocalTime(this.hour, this.minute, this.second);
  final int hour, minute, second;
}

final class LiveSessionJoinResult {
  const LiveSessionJoinResult({
    required this.activityId,
    required this.meetingUrl,
    this.activityTitle,
    this.startsAt,
    this.endsAt,
    this.attendanceStatus,
    this.joinedAt,
    this.studyMinutes,
  });

  final int activityId;
  final String? activityTitle;
  final String meetingUrl;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? attendanceStatus;
  final DateTime? joinedAt;
  final int? studyMinutes;
}

final class CourseLeaderboard {
  CourseLeaderboard({
    required this.courseId,
    required this.period,
    this.courseName,
    this.weekId,
    this.weekTitle,
    this.periodStart,
    this.periodEnd,
    List<CourseLeaderboardEntry> topThree = const [],
    List<CourseLeaderboardEntry> rankings = const [],
    this.currentViewerRank,
  }) : topThree = List.unmodifiable(topThree),
       rankings = List.unmodifiable(rankings);

  final int courseId;
  final String? courseName;
  final String period;
  final int? weekId;
  final String? weekTitle;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final List<CourseLeaderboardEntry> topThree;
  final List<CourseLeaderboardEntry> rankings;
  final CourseLeaderboardEntry? currentViewerRank;
}

final class CourseLeaderboardEntry {
  const CourseLeaderboardEntry({
    required this.rank,
    required this.studentId,
    required this.displayName,
    this.avatarUrl,
    this.submittedCount = 0,
    this.totalAssignments = 0,
    this.completionRate = 0,
    this.averageScore = 0,
    this.leaderboardScore = 0,
    this.studyMinutes = 0,
    this.isCurrentViewer = false,
    this.badge,
  });

  final int rank;
  final int studentId;
  final String displayName;
  final String? avatarUrl;
  final int submittedCount;
  final int totalAssignments;
  final double completionRate;
  final double averageScore;
  final double leaderboardScore;
  final int studyMinutes;
  final bool isCurrentViewer;
  final String? badge;
}

final class CourseReview {
  CourseReview({
    required this.id,
    required this.courseId,
    required this.periodType,
    this.courseName,
    this.periodIndex,
    this.periodStart,
    this.periodEnd,
    this.status,
    this.overallRating,
    Map<String, int> skillRatings = const {},
    this.commentText,
    this.commentAudioUrl,
    Map<String, Object?> statsSnapshot = const {},
    this.reviewerName,
    this.publishedAt,
  }) : skillRatings = Map.unmodifiable(skillRatings),
       statsSnapshot = Map.unmodifiable(statsSnapshot);

  final int id;
  final int courseId;
  final String? courseName;
  final String periodType;
  final int? periodIndex;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final String? status;
  final int? overallRating;
  final Map<String, int> skillRatings;
  final String? commentText;
  final String? commentAudioUrl;
  final Map<String, Object?> statsSnapshot;
  final String? reviewerName;
  final DateTime? publishedAt;
}

final class AssignmentExtensionInfo {
  const AssignmentExtensionInfo({
    required this.id,
    required this.status,
    this.assignmentId,
    this.assignmentTitle,
    this.requestedDeadline,
    this.reason,
    this.decidedByName,
    this.decidedAt,
  });

  final int id;
  final int? assignmentId;
  final String? assignmentTitle;
  final DateTime? requestedDeadline;
  final String? reason;
  final String status;
  final String? decidedByName;
  final DateTime? decidedAt;

  bool get isPending => status == 'PENDING' || status == 'REQUESTED';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';
}
