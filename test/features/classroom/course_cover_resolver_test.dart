import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/course_cover_resolver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String resolve(String name, {int id = 1}) => CourseCoverResolver.resolve(
    StudentCourse(id: id, name: name, active: true),
  );

  for (final (category, titles) in [
    (
      'communication',
      [
        'Tiếng Anh GIAO TIẾP Toàn Diện',
        '  giao   tiep  ',
        'Giao tie\u0302\u0301p',
        'English communication / conversation / speaking',
      ],
    ),
    ('travel', ['Tiếng Anh du lịch', 'Travel English', 'Tourism A2']),
    (
      'business',
      [
        'Tiếng Anh công sở',
        'Business English',
        'Professional English',
        'Workplace B1',
      ],
    ),
    ('exam', ['Luyện thi', 'IELTS / TOEIC', 'English exam preparation']),
    (
      'beginner',
      [
        'Tiếng Anh cơ bản',
        'Beginner',
        'Beginners',
        'Foundation English',
        'Basic English',
      ],
    ),
  ]) {
    for (final title in titles) {
      test('resolves $title to $category', () {
        final expected = '${CourseCoverResolver.basePath}$category.webp';
        expect(resolve(title), expected);
        expect(resolve(title, id: 987), expected);
        expect(resolve(title), resolve(title));
      });
    }
  }
  for (final title in [
    '',
    'Unknown course',
    'Examiner',
    'Businessman',
    'Speakingly',
    'Pretravel',
    'TOEIC123',
    'Travel conversation',
    'Giao tiếp cơ bản',
  ]) {
    test('uses default for unknown or ambiguous "$title"', () {
      expect(resolve(title), CourseCoverResolver.fallback);
    });
  }

  test('all six bundled covers decode at 800x600 within size budget', () async {
    expect(CourseCoverResolver.assets.toSet(), hasLength(6));
    for (final path in CourseCoverResolver.assets) {
      final data = await rootBundle.load(path);
      expect(
        data.lengthInBytes,
        inInclusiveRange(40 * 1024, 120 * 1024),
        reason: path,
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 800, reason: path);
      expect(frame.image.height, 600, reason: path);
      frame.image.dispose();
      codec.dispose();
    }
  });
}
