import '../../domain/entities/classroom.dart';

abstract final class ClassroomMapper {
  static Map<String, dynamic> object(Object? v) => v is Map<String, dynamic>
      ? v
      : throw const FormatException('Invalid classroom object');
  static int integer(Object? v, {int min = 0}) => v is int && v >= min
      ? v
      : throw const FormatException('Invalid classroom integer');
  static String text(Object? v) => v is String && v.trim().isNotEmpty
      ? v.trim()
      : throw const FormatException('Invalid classroom text');
  static String? optionalText(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;
  static DateTime? date(Object? v) =>
      v == null ? null : DateTime.parse(text(v));
  static List<dynamic> list(Object? v) =>
      v is List ? v : throw const FormatException('Invalid classroom list');

  static ClassroomPage<T> page<T>(Object? value, T Function(Object?) map) {
    final j = object(value);
    final page = integer(j['currentPage']), pages = integer(j['totalPages']);
    final total = integer(j['totalElements']);
    integer(j['pageSize'], min: 1);
    final items = list(j['content']).map(map).toList();
    if ((pages == 0 && (page != 0 || total != 0 || items.isNotEmpty)) ||
        (pages > 0 && page >= pages) ||
        items.length > total) {
      throw const FormatException('Invalid classroom pagination');
    }
    return ClassroomPage(
      items: items,
      page: page,
      totalPages: pages,
      totalElements: total,
    );
  }

  static StudentCourse course(Object? value) {
    final j = object(value);
    final teacher = j['teacher'] == null ? null : object(j['teacher']);
    if (j['isActive'] is! bool) {
      throw const FormatException('Missing class status');
    }
    return StudentCourse(
      id: integer(j['id'], min: 1),
      name: text(j['name']),
      active: j['isActive'] as bool,
      teacherName:
          optionalText(teacher?['fullName']) ?? optionalText(j['teacherName']),
      teacherId: teacher?['id'] == null
          ? null
          : integer(teacher!['id'], min: 1),
      description: optionalText(j['description']),
      thumbnailUrl: optionalText(j['thumbnailUrl']),
      cefr: optionalText(j['cefrTarget']),
      requiredPlan: optionalText(j['requiredPlan']),
      startDate: date(j['startDate']),
      endDate: date(j['endDate']),
      status: optionalText(j['status']) ?? 'IN_PROGRESS',
      maxStudents: _n(j['maxStudents']),
      enrollmentOpenAt: _dt(j['enrollmentOpenAt']),
      enrollmentCloseAt: _dt(j['enrollmentCloseAt']),
    );
  }

  static SyllabusLesson lesson(Object? value) {
    final j = object(value);
    return SyllabusLesson(
      id: integer(j['id'], min: 1),
      courseId: integer(j['courseId'], min: 1),
      week: integer(j['weekNumber'], min: 1),
      title: text(j['title']),
      sortOrder: integer(j['sortOrder']),
      description: optionalText(j['description']),
      scheduledDate: date(j['scheduledDate']),
      materialId: j['materialId'] == null
          ? null
          : integer(j['materialId'], min: 1),
      topics: list(j['topics'] ?? []).map((v) {
        final t = object(v);
        return ClassroomTopic(
          integer(t['id'], min: 1),
          text(t['nameEn']),
          text(t['nameVi']),
        );
      }).toList(),
    );
  }

  static ClassMaterial material(Object? value) {
    final j = object(value);
    // fileUrl deliberately never leaves the data layer: content requires auth.
    return ClassMaterial(
      id: integer(j['id'], min: 1),
      courseId: integer(j['courseId'], min: 1),
      title: text(j['title']),
      fileType: text(j['fileType']),
      sizeKb: j['fileSizeKb'] == null ? null : integer(j['fileSizeKb']),
      uploadedAt: date(j['uploadedAt']),
      aiStatus: optionalText(j['aiStatus']),
    );
  }

  static AvailableCourse availableCourse(Object? j) {
    if (j is! Map) throw const FormatException('Invalid available course');
    return AvailableCourse(
      id: _id(j['id']),
      name: _str(j['name']),
      description: optionalText(j['description']),
      cefrTarget: optionalText(j['cefrTarget']),
      requiredPlan: optionalText(j['requiredPlan']),
      status: optionalText(j['status']),
      teacherName: optionalText(j['teacherName']),
      teacherAvatarUrl: optionalText(j['teacherAvatarUrl']),
      maxStudents: _n(j['maxStudents']),
      activeStudents: _n(j['activeStudents']),
      seatsLeft: _n(j['seatsLeft']),
      full: j['full'] == true || j['isFull'] == true,
      badgeLabel: optionalText(j['badgeLabel']),
      canRequest: j['canRequest'] == true,
      enrollmentOpenAt: _dt(j['enrollmentOpenAt']),
      enrollmentCloseAt: _dt(j['enrollmentCloseAt']),
      startDate: _dt(j['startDate']),
      endDate: _dt(j['endDate']),
      requestStatus: optionalText(j['requestStatus']) ?? 'NONE',
      requestId: _n(j['requestId']),
      decisionNote: optionalText(j['decisionNote']),
      requestedAt: _dt(j['requestedAt']),
    );
  }

  static EnrollmentRequestItem enrollmentRequest(Object? j) {
    if (j is! Map) throw const FormatException('Invalid enrollment request');
    return EnrollmentRequestItem(
      id: _id(j['id']),
      courseId: _id(j['courseId']),
      courseName:
          optionalText(j['courseName']) ?? 'Khóa học #${_id(j['courseId'])}',
      courseRequiredPlan: optionalText(j['courseRequiredPlan']),
      courseCefrTarget: optionalText(j['courseCefrTarget']),
      courseStatus: optionalText(j['courseStatus']),
      teacherName: optionalText(j['teacherName']),
      status: optionalText(j['status']) ?? 'PENDING',
      message: optionalText(j['message']),
      decisionNote: optionalText(j['decisionNote']),
      createdAt: _dt(j['createdAt']),
      decidedAt: _dt(j['decidedAt']),
    );
  }

  static CourseCatalogItem catalogItem(Object? value) {
    final j = object(value);
    final teacher = j['teacher'] is Map ? object(j['teacher']) : null;
    final cta = j['cta'] is Map ? object(j['cta']) : null;
    return CourseCatalogItem(
      course: AvailableCourse(
        id: _id(j['id']),
        name: _str(j['name']),
        description: optionalText(j['shortDescription']),
        cefrTarget: optionalText(j['cefrTarget']),
        requiredPlan: optionalText(j['requiredPlan']),
        status: optionalText(j['status']),
        teacherName: optionalText(teacher?['fullName']),
        teacherAvatarUrl: optionalText(teacher?['avatarUrl']),
        maxStudents: _n(j['maxStudents']),
        seatsLeft: _n(j['seatsLeft']),
        full: j['full'] == true,
        enrollmentOpenAt: _dt(j['enrollmentOpenAt']),
        enrollmentCloseAt: _dt(j['enrollmentCloseAt']),
        startDate: _dt(j['startDate']),
        endDate: _dt(j['endDate']),
        requestStatus: optionalText(j['requestStatus']) ?? 'NONE',
        requestId: _n(j['requestId']),
      ),
      thumbnailUrl: optionalText(j['thumbnailUrl']),
      featured: j['featured'] is bool ? j['featured'] as bool : null,
      planEligible: j['planEligible'] is bool
          ? j['planEligible'] as bool
          : null,
      cefrMatch: j['cefrMatch'] is bool ? j['cefrMatch'] as bool : null,
      ctaAction: optionalText(cta?['action']) ?? 'NOT_AVAILABLE',
      ctaLabel: optionalText(cta?['label']),
    );
  }

  static CourseWeekDetail weekDetail(Object? j) {
    if (j is! Map) throw const FormatException('Invalid course week');
    final week = object(j['week']);
    final rawActivities = j['activities'];
    return CourseWeekDetail(
      id: _id(week['id']),
      courseId: _id(week['courseId'] ?? week['classId']),
      weekNumber: _n(week['weekNumber']) ?? 1,
      title: optionalText(week['title']) ?? '',
      goal: optionalText(week['goal']),
      startDate: _dt(week['startDate']),
      status: optionalText(week['status']) ?? '',
      activityCount: _n(week['activityCount']),
      activities: rawActivities is List
          ? rawActivities.map(weekActivity).toList(growable: false)
          : const [],
    );
  }

  static CourseWeekActivity weekActivity(Object? j) {
    if (j is! Map) throw const FormatException('Invalid course week activity');
    final assignmentId = _n(j['assignmentId']);
    return CourseWeekActivity(
      id: _id(j['id']),
      dayOfWeek: _n(j['dayOfWeek']) ?? 1,
      sortOrder: _n(j['sortOrder']) ?? 0,
      activityType: optionalText(j['activityType']) ?? 'MATERIAL',
      title: _str(j['title']),
      note: optionalText(j['note'] ?? j['description']),
      refId: _n(j['refId']),
      assignmentId: assignmentId,
      hasAssignment: j['hasAssignment'] == true,
      effectiveDeadlineAt: vietnamDateTime(j['effectiveDeadlineAt']),
      materialIds: _ids(j['materialIds']),
      vocabularyIds: _ids(j['vocabularyIds']),
      grammarPointId: _n(j['grammarPointId']),
      liveStartsAt: localTime(j['liveStartsAt']),
      exactStartsAt: vietnamDateTime(j['exactStartsAt']),
      exactEndsAt: vietnamDateTime(j['exactEndsAt']),
      liveStatus: optionalText(j['liveStatus']),
      userAttended: j['userAttended'] == true,
    );
  }

  static LiveSessionJoinResult liveSessionJoin(Object? j) {
    if (j is! Map) throw const FormatException('Invalid live session join');
    return LiveSessionJoinResult(
      activityId: _id(j['activityId']),
      activityTitle: optionalText(j['activityTitle']),
      meetingUrl: _str(j['meetingUrl']),
      startsAt: vietnamDateTime(j['startsAt']),
      endsAt: vietnamDateTime(j['endsAt']),
      attendanceStatus: optionalText(j['attendanceStatus']),
      joinedAt: vietnamDateTime(j['joinedAt']),
      studyMinutes: _n(j['studyMinutes']),
    );
  }

  /// Offset-free course timestamps are wall-clock Vietnam time, not device time.
  static DateTime? vietnamDateTime(Object? value) {
    if (value == null) return null;
    final raw = text(value);
    final parsed = DateTime.parse(raw);
    if (parsed.isUtc) return parsed;
    return DateTime.utc(
      parsed.year,
      parsed.month,
      parsed.day,
      parsed.hour,
      parsed.minute,
      parsed.second,
      parsed.millisecond,
      parsed.microsecond,
    ).subtract(const Duration(hours: 7));
  }

  static CourseLocalTime? localTime(Object? value) {
    if (value == null) return null;
    final parts = value is Map
        ? [value['hour'], value['minute'], value['second'] ?? 0]
        : value is String
        ? value.split(':').map(int.tryParse).toList()
        : null;
    if (parts == null || parts.length < 2) {
      throw const FormatException('Invalid course local time');
    }
    final hour = integer(parts[0]), minute = integer(parts[1]);
    final second = parts.length > 2 ? integer(parts[2]) : 0;
    if (hour > 23 || minute > 59 || second > 59) {
      throw const FormatException('Invalid course local time');
    }
    return CourseLocalTime(hour, minute, second);
  }

  static CourseLeaderboard leaderboard(Object? j) {
    if (j is! Map) throw const FormatException('Invalid leaderboard');
    final topThree = j['topThree'];
    final rankings = j['rankings'];
    final viewer = j['currentViewerRank'];
    return CourseLeaderboard(
      courseId: _id(j['courseId']),
      courseName: optionalText(j['courseName']),
      period: optionalText(j['period']) ?? 'COURSE',
      weekId: _n(j['weekId']),
      weekTitle: optionalText(j['weekTitle']),
      periodStart: _dt(j['periodStart']),
      periodEnd: _dt(j['periodEnd']),
      topThree: topThree is List
          ? topThree.map(leaderboardEntry).toList(growable: false)
          : const [],
      rankings: rankings is List
          ? rankings.map(leaderboardEntry).toList(growable: false)
          : const [],
      currentViewerRank: viewer is Map ? leaderboardEntry(viewer) : null,
    );
  }

  static CourseLeaderboardEntry leaderboardEntry(Object? j) {
    if (j is! Map) throw const FormatException('Invalid leaderboard entry');
    return CourseLeaderboardEntry(
      rank: _n(j['rank']) ?? 0,
      studentId: _n(j['studentId']) ?? 0,
      displayName: optionalText(j['displayName']) ?? 'Learner',
      avatarUrl: optionalText(j['avatarUrl']),
      submittedCount: _n(j['submittedCount']) ?? 0,
      totalAssignments: _n(j['totalAssignments']) ?? 0,
      completionRate: _dbl(j['completionRate']) ?? 0,
      averageScore: _dbl(j['averageScore']) ?? 0,
      leaderboardScore: _dbl(j['leaderboardScore']) ?? 0,
      studyMinutes: _n(j['studyMinutes']) ?? 0,
      isCurrentViewer:
          j['isCurrentViewer'] == true || j['currentViewer'] == true,
      badge: optionalText(j['badge']),
    );
  }

  static CourseReview review(Object? j) {
    if (j is! Map) throw const FormatException('Invalid course review');
    final rawSkills = j['skillRatings'];
    final skillRatings = <String, int>{};
    if (rawSkills is Map) {
      for (final entry in rawSkills.entries) {
        final v = _n(entry.value);
        if (entry.key is String && v != null) {
          skillRatings[entry.key as String] = v;
        }
      }
    }
    final rawStats = j['statsSnapshot'];
    final statsSnapshot = <String, Object?>{};
    if (rawStats is Map) {
      for (final entry in rawStats.entries) {
        if (entry.key is String) {
          statsSnapshot[entry.key as String] = entry.value;
        }
      }
    }
    return CourseReview(
      id: _id(j['id']),
      courseId: _id(j['courseId']),
      courseName: optionalText(j['courseName']),
      // BLOCKED_BY_BACKEND (BE-03): OpenAPI uses `WEEK`, MD uses `WEEKLY`.
      periodType: optionalText(j['periodType']) ?? 'WEEK',
      periodIndex: _n(j['periodIndex']),
      periodStart: _dt(j['periodStart']),
      periodEnd: _dt(j['periodEnd']),
      status: optionalText(j['status']),
      overallRating: _n(j['overallRating']),
      skillRatings: skillRatings,
      commentText: optionalText(j['commentText']),
      commentAudioUrl: optionalText(j['commentAudioUrl']),
      statsSnapshot: statsSnapshot,
      reviewerName: optionalText(j['reviewerName']),
      publishedAt: _dt(j['publishedAt']),
    );
  }

  static AssignmentExtensionInfo extensionInfo(Object? j) {
    if (j is! Map) throw const FormatException('Invalid assignment extension');
    return AssignmentExtensionInfo(
      id: _id(j['id']),
      assignmentId: _n(j['assignmentId']),
      assignmentTitle: optionalText(j['assignmentTitle']),
      requestedDeadline: _dt(j['requestedDeadline']),
      reason: optionalText(j['reason']),
      // BLOCKED_BY_BACKEND (BE-03): OpenAPI uses `REQUESTED`, MD uses `PENDING`.
      status: optionalText(j['status']) ?? 'PENDING',
      decidedByName: optionalText(j['decidedByName']),
      decidedAt: _dt(j['decidedAt']),
    );
  }
}

int _id(Object? v) {
  final id = _n(v);
  if (id == null || id <= 0) {
    throw const FormatException('Invalid classroom id');
  }
  return id;
}

int? _n(Object? v) => v is int
    ? v
    : v is num && v == v.toInt()
    ? v.toInt()
    : v is String
    ? int.tryParse(v)
    : null;

double? _dbl(Object? v) => v is num
    ? v.toDouble()
    : v is String
    ? double.tryParse(v)
    : null;

String _str(Object? v) =>
    ClassroomMapper.optionalText(v) ??
    (throw const FormatException('Missing classroom text'));

DateTime? _dt(Object? v) {
  if (v == null) return null;
  final parsed = v is String ? DateTime.tryParse(v) : null;
  if (parsed == null) throw const FormatException('Invalid classroom date');
  return parsed;
}

List<int> _ids(Object? v) {
  if (v == null) return const [];
  if (v is! List) throw const FormatException('Invalid classroom id list');
  return v.map(_id).toList(growable: false);
}
