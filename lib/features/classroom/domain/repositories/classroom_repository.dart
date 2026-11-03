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
}
