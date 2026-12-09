import '../domain/entities/classroom.dart';

/// Local presentation artwork only; never changes a course's backend category.
abstract final class CourseCoverResolver {
  static const basePath = 'assets/images/courses/';
  static const fallback = '${basePath}default.webp';
  static const assets = [
    '${basePath}communication.webp',
    '${basePath}travel.webp',
    '${basePath}business.webp',
    '${basePath}exam.webp',
    '${basePath}beginner.webp',
    fallback,
  ];

  static const _keywords = {
    'communication': ['giao tiep', 'communication', 'conversation', 'speaking'],
    'travel': ['du lich', 'travel', 'tourism'],
    'business': ['cong so', 'business', 'workplace', 'professional english'],
    'exam': ['ielts', 'toeic', 'exam', 'luyen thi'],
    'beginner': [
      'co ban',
      'beginner',
      'beginners',
      'foundation',
      'basic english',
    ],
  };

  static final _accentGroups = {
    RegExp('[àáạảãâầấậẩẫăằắặẳẵ]'): 'a',
    RegExp('[èéẹẻẽêềếệểễ]'): 'e',
    RegExp('[ìíịỉĩ]'): 'i',
    RegExp('[òóọỏõôồốộổỗơờớợởỡ]'): 'o',
    RegExp('[ùúụủũưừứựửữ]'): 'u',
    RegExp('[ỳýỵỷỹ]'): 'y',
    RegExp('đ'): 'd',
  };
  static final _combining = RegExp(r'[\u0300-\u036f]');
  static final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static String resolve(StudentCourse course) {
    var title = course.name.toLowerCase();
    for (final group in _accentGroups.entries) {
      title = title.replaceAll(group.key, group.value);
    }
    title = title
        .replaceAll(_combining, '')
        .replaceAll(_separators, ' ')
        .trim();
    final padded = ' $title ';
    final matches = _keywords.entries.where(
      (entry) => entry.value.any((phrase) => padded.contains(' $phrase ')),
    );
    if (matches.length != 1) return fallback;
    return '$basePath${matches.single.key}.webp';
  }
}
