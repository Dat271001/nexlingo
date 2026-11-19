import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart';

const courseFixture = StudentCourse(
  id: 10,
  name: 'English Communication B1',
  active: true,
  teacherName: 'Nguyen Minh Anh',
  description: 'Speaking, vocabulary and everyday conversations.',
  cefr: 'B1',
  requiredPlan: 'PREMIUM',
);
const materialFixture = ClassMaterial(
  id: 7,
  courseId: 10,
  title: 'Week 1 - Everyday conversations',
  fileType: 'PDF',
  sizeKb: 2048,
);
final lessonFixture = SyllabusLesson(
  id: 1,
  courseId: 10,
  week: 1,
  title: 'Getting to know each other',
  sortOrder: 0,
  description: 'Introduce yourself and ask questions.',
  materialId: 7,
  topics: [const ClassroomTopic(4, 'Introductions', 'Gioi thieu')],
);

const availableCourseFixture = AvailableCourse(
  id: 10,
  name: 'English Communication B1',
  description: 'Speaking, vocabulary and everyday conversations.',
  cefrTarget: 'B1',
  requiredPlan: 'PREMIUM',
  status: 'ENROLLING',
  teacherName: 'Nguyen Minh Anh',
  maxStudents: 30,
  activeStudents: 22,
  seatsLeft: 8,
  full: false,
  canRequest: true,
  requestStatus: 'NONE',
);

ClassroomPage<T> classroomPage<T>(
  List<T> items, {
  int page = 0,
  int? totalPages,
}) => ClassroomPage(
  items: items,
  page: page,
  totalPages: totalPages ?? (items.isEmpty ? 0 : 1),
  totalElements: items.length,
);

class ClassroomFake implements ClassroomRepository {
  List<StudentCourse> classes = [courseFixture];
  List<AvailableCourse> available = [availableCourseFixture];
  List<CourseCatalogItem>? catalogItems;
  List<EnrollmentRequestItem> requests = [];
  List<CourseWeekDetail> weeks = [];
  List<CourseReview> courseReviews = [];
  CourseLeaderboard? courseLeaderboard;
  Result<StudentCourse> courseResult = const Result.success(courseFixture);
  int opened = 0;

  @override
  Future<Result<ClassroomPage<StudentCourse>>> courses({int page = 0}) async =>
      Result.success(classroomPage(classes));
  @override
  Future<Result<StudentCourse>> course(int id) async => courseResult;
  @override
  Future<Result<ClassroomPage<SyllabusLesson>>> syllabus(
    int courseId, {
    int page = 0,
  }) async => Result.success(classroomPage([lessonFixture]));
  @override
  Future<Result<List<ClassMaterial>>> materials(int courseId) async =>
      const Result.success([materialFixture]);
  @override
  Future<Result<void>> openMaterial(
    ClassMaterial material, {
    ClassroomOperation? operation,
  }) async {
    opened++;
    return const Result.success(null);
  }

  @override
  Future<Result<List<AvailableCourse>>> availableCourses() async =>
      Result.success(List.unmodifiable(available));

  @override
  Future<Result<ClassroomPage<CourseCatalogItem>>> catalog({
    int page = 0,
  }) async => Result.success(
    classroomPage(
      catalogItems ??
          available
              .map(
                (course) => CourseCatalogItem(
                  course: course,
                  ctaAction: 'REQUEST_ENROLLMENT',
                ),
              )
              .toList(),
      page: page,
    ),
  );

  @override
  Future<Result<ClassroomPage<EnrollmentRequestItem>>> enrollmentRequests({
    String? status,
    int page = 0,
  }) async => Result.success(classroomPage(requests, page: page));

  @override
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  }) async => Result.success(
    EnrollmentRequestItem(
      id: 501,
      courseId: courseId,
      courseName: 'English Communication B1',
      status: 'PENDING',
      message: message,
    ),
  );

  @override
  Future<Result<void>> cancelEnrollmentRequest(int requestId) async =>
      const Result.success(null);

  @override
  Future<Result<List<CourseWeekDetail>>> weekDetails(int courseId) async =>
      Result.success(List.unmodifiable(weeks));

  @override
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  ) async => Result.success(
    LiveSessionJoinResult(
      activityId: activityId,
      meetingUrl: 'https://meet.google.com/abc-defg-hij',
      attendanceStatus: 'ON_TIME',
      studyMinutes: 60,
    ),
  );

  @override
  Future<Result<CourseLeaderboard>> leaderboard(
    int courseId, {
    String period = 'COURSE',
    int? weekId,
  }) async => Result.success(
    courseLeaderboard ??
        CourseLeaderboard(courseId: courseId, period: period, weekId: weekId),
  );

  @override
  Future<Result<List<CourseReview>>> reviews(int courseId) async =>
      Result.success(List.unmodifiable(courseReviews));

  @override
  Future<Result<AssignmentExtensionInfo>> requestAssignmentExtension(
    int courseId,
    int assignmentId, {
    required DateTime requestedDeadline,
    String? reason,
  }) async => Result.success(
    AssignmentExtensionInfo(
      id: 1,
      assignmentId: assignmentId,
      requestedDeadline: requestedDeadline,
      reason: reason,
      status: 'REQUESTED',
    ),
  );
}
