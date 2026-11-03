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
      teacherName: optionalText(teacher?['fullName']),
      description: optionalText(j['description']),
      cefr: optionalText(j['cefrTarget']),
      requiredPlan: optionalText(j['requiredPlan']),
      startDate: date(j['startDate']),
      endDate: date(j['endDate']),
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
    );
  }
}
