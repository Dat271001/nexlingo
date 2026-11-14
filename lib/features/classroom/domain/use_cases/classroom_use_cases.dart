import 'package:nexlingo/core/error/result.dart';

import '../entities/classroom.dart';
import '../repositories/classroom_repository.dart';

final class ClassroomUseCases {
  const ClassroomUseCases(this._repository);
  final ClassroomRepository _repository;

  Future<Result<ClassroomPage<StudentCourse>>> getCourses({int page = 0}) =>
      _repository.courses(page: page);
  Future<Result<StudentCourse>> getCourse(int id) => _repository.course(id);
  Future<Result<ClassroomPage<SyllabusLesson>>> getSyllabus(
    int id, {
    int page = 0,
  }) => _repository.syllabus(id, page: page);
  Future<Result<List<ClassMaterial>>> getMaterials(int id) =>
      _repository.materials(id);
  Future<Result<void>> openMaterial(
    ClassMaterial material, {
    ClassroomOperation? operation,
  }) => _repository.openMaterial(material, operation: operation);

  Future<Result<List<AvailableCourse>>> getAvailableCourses() =>
      _repository.availableCourses();
  Future<Result<ClassroomPage<CourseCatalogItem>>> getCatalog({int page = 0}) =>
      _repository.catalog(page: page);
  Future<Result<ClassroomPage<EnrollmentRequestItem>>> getEnrollmentRequests({
    String? status,
    int page = 0,
  }) => _repository.enrollmentRequests(status: status, page: page);
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  }) => _repository.requestEnrollment(courseId, message: message);
  Future<Result<void>> cancelEnrollmentRequest(int requestId) =>
      _repository.cancelEnrollmentRequest(requestId);
  Future<Result<List<CourseWeekDetail>>> getWeekDetails(int courseId) =>
      _repository.weekDetails(courseId);
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  ) => _repository.joinLiveSession(courseId, activityId);
  Future<Result<CourseLeaderboard>> getLeaderboard(
    int courseId, {
    String period = 'COURSE',
    int? weekId,
  }) => _repository.leaderboard(courseId, period: period, weekId: weekId);
  Future<Result<List<CourseReview>>> getReviews(int courseId) =>
      _repository.reviews(courseId);
  Future<Result<AssignmentExtensionInfo>> requestAssignmentExtension(
    int courseId,
    int assignmentId, {
    required DateTime requestedDeadline,
    String? reason,
  }) => _repository.requestAssignmentExtension(
    courseId,
    assignmentId,
    requestedDeadline: requestedDeadline,
    reason: reason,
  );
}
