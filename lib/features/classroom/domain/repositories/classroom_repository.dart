import 'package:nexlingo/core/error/result.dart';

import '../entities/classroom.dart';

abstract interface class ClassroomRepository {
  Future<Result<ClassroomPage<StudentCourse>>> courses({int page = 0});
  Future<Result<StudentCourse>> course(int id);
  Future<Result<ClassroomPage<SyllabusLesson>>> syllabus(
    int courseId, {
    int page = 0,
  });
  Future<Result<List<ClassMaterial>>> materials(int courseId);
  Future<Result<void>> openMaterial(
    ClassMaterial material, {
    ClassroomOperation? operation,
  });

  Future<Result<List<AvailableCourse>>> availableCourses();
  Future<Result<ClassroomPage<CourseCatalogItem>>> catalog({int page = 0});
  Future<Result<ClassroomPage<EnrollmentRequestItem>>> enrollmentRequests({
    String? status,
    int page = 0,
  });
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  });
  Future<Result<void>> cancelEnrollmentRequest(int requestId);
  Future<Result<List<CourseWeekDetail>>> weekDetails(int courseId);
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  );
  Future<Result<CourseLeaderboard>> leaderboard(
    int courseId, {
    String period = 'COURSE',
    int? weekId,
  });
  Future<Result<List<CourseReview>>> reviews(int courseId);
  Future<Result<AssignmentExtensionInfo>> requestAssignmentExtension(
    int courseId,
    int assignmentId, {
    required DateTime requestedDeadline,
    String? reason,
  });
}
