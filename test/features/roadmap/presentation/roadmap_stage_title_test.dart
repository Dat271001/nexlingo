import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_stage_title.dart';
import 'package:nexlingo/l10n/generated/app_localizations_en.dart';
import 'package:nexlingo/l10n/generated/app_localizations_vi.dart';

void main() {
  final vi = AppLocalizationsVi();
  for (final title in [
    'Mua sắm',
    'Tuần 3: Mua sắm',
    'Tuần 3 · Mua sắm',
    'Tuần 3– Mua sắm',
    'Tuần 3- Mua sắm',
    'Chặng 3: Mua sắm',
    'Chặng 3: Tuần 3: Mua sắm',
  ]) {
    test('stage formatting preserves topic: $title', () {
      expect(roadmapStageTitle(vi, 3, title), 'Chặng 3: Mua sắm');
    });
  }
  test('empty, historical English and non-prefix topic text remain safe', () {
    expect(roadmapStageTitle(vi, 2, null), 'Chặng 2');
    expect(roadmapStageTitle(vi, null, 'Âm nhạc'), 'Âm nhạc');
    expect(
      roadmapStageTitle(vi, 1, 'Tuần lễ âm nhạc'),
      'Chặng 1: Tuần lễ âm nhạc',
    );
    expect(
      roadmapStageTitle(AppLocalizationsEn(), 2, 'Week 2: Food'),
      'Stage 2: Food',
    );
    expect(roadmapStageReference(vi, 'Tuần 4: Âm nhạc'), 'Chặng 4: Âm nhạc');
    expect(vi.classroomWeek, 'Tuần');
  });
}
