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
}
