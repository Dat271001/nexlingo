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
}
