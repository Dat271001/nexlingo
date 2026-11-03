final class StudentCourse {
  const StudentCourse({
    required this.id,
    required this.name,
    required this.active,
    this.teacherName,
    this.description,
    this.cefr,
    this.requiredPlan,
    this.startDate,
    this.endDate,
  });
  final int id;
  final String name;
  final bool active;
  final String? teacherName, description, cefr, requiredPlan;
  final DateTime? startDate, endDate;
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
  });
  final int id, courseId;
  final String title, fileType;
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
