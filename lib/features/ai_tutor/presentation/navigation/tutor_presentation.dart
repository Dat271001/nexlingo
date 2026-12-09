import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import '../../domain/tutor.dart';

abstract final class TutorLocations {
  static const root = '/ai-tutor';
  static String conversation(int id) => '$root/$id';
  static String create({
    int? materialId,
    TutorQuestionContext? questionContext,
  }) => Uri(
    path: '$root/new',
    queryParameters: {
      if (materialId != null) 'materialId': '$materialId',
      if (questionContext != null) ...{
        'attemptId': '${questionContext.attemptId}',
        'itemId': '${questionContext.itemId}',
      },
    },
  ).toString();
}

String tutorError(BuildContext context, AppFailure? failure) {
  final l = context.l10n;
  return switch (TutorIssue.from(failure)) {
    9500 => l.tutorError9500,
    9501 => l.tutorError9501,
    9502 => l.tutorError9502,
    9503 => l.tutorError9503,
    9504 => l.tutorError9504,
    9505 => l.tutorError9505,
    9506 => l.tutorError9506,
    9507 => l.tutorError9507,
    9508 => l.tutorError9508,
    9509 => l.tutorError9509,
    9510 => l.tutorError9510,
    9511 => l.tutorError9511,
    9512 => l.tutorError9512,
    9513 => l.tutorError9513,
    9514 => l.tutorError9514,
    9515 => l.tutorError9515,
    4029 || 9455 => l.tutorError9514,
    6001 || 8116 || 8117 || 9407 || 9451 => l.tutorError9513,
    _ => l.tutorErrorGeneric,
  };
}

String tutorDocumentLabel(BuildContext context, TutorDocument doc) =>
    switch (doc.status) {
      TutorDocumentStatus.ready =>
        doc.ready ? context.l10n.tutorReady : context.l10n.tutorDocumentFailed,
      TutorDocumentStatus.pending ||
      TutorDocumentStatus.processing => context.l10n.tutorProcessing,
      TutorDocumentStatus.noText => context.l10n.tutorNoText,
      TutorDocumentStatus.failed => context.l10n.tutorDocumentFailed,
      TutorDocumentStatus.unknown => context.l10n.tutorUnknown,
    };

String tutorLocationLabel(
  BuildContext context,
  TutorLocationUnit unit,
  int page,
) {
  final l = context.l10n;
  final label = switch (unit) {
    TutorLocationUnit.slide => l.tutorSlide,
    TutorLocationUnit.sheet => l.tutorSheet,
    TutorLocationUnit.section => l.tutorSection,
    TutorLocationUnit.page => l.tutorPage,
    TutorLocationUnit.unknown => l.tutorLocation,
  };
  return '$label $page';
}

/// V2 EXERCISE_ITEM sourceId is an exercise navigation ID, not a question ID.
String? tutorTarget(
  String type,
  int id, {
  int? courseId,
  bool citation = false,
}) {
  if (id <= 0) return null;
  return switch (type) {
    'VOCABULARY' || 'OPEN_VOCABULARY' => AppRoutes.vocabularyDetail(id),
    'GRAMMAR_POINT' || 'OPEN_GRAMMAR' =>
      '${ExerciseLocations.catalog(ExerciseSkill.grammar)}?grammarPointId=$id',
    'OPEN_EXERCISE' when !citation => ExerciseLocations.attempt(id),
    'EXERCISE_ITEM' => ExerciseLocations.attempt(id),
    'MATERIAL' || 'OPEN_MATERIAL' when courseId != null && courseId > 0 =>
      ClassroomLocations.course(courseId, materialId: id),
    _ => null,
  };
}

Future<void> openTutorSource(
  BuildContext context, {
  required String type,
  required int id,
  required String title,
  int? courseId,
  int? page,
  TutorLocationUnit unit = TutorLocationUnit.unknown,
  bool citation = false,
}) async {
  final target = tutorTarget(type, id, courseId: courseId, citation: citation);
  if (target != null) {
    final currentPath = GoRouterState.of(context).uri.path;
    final fromTutorOverlay =
        currentPath == TutorLocations.root ||
        currentPath.startsWith('${TutorLocations.root}/');
    if (fromTutorOverlay) {
      // The tutor is a root-level overlay. Replace it before entering a
      // shell route so GoRouter does not mount the shell Navigator twice.
      await context.pushReplacement<void>(target);
    } else {
      await context.push<void>(target);
    }
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (page != null) Text(tutorLocationLabel(context, unit, page)),
            const SizedBox(height: AppSpacing.space3),
            Text(context.l10n.tutorSourceUnavailable),
          ],
        ),
      ),
    ),
  );
}

class TutorMaterialAction extends StatelessWidget {
  const TutorMaterialAction({
    required this.materialId,
    required this.aiStatus,
    super.key,
  });
  final int materialId;
  final String? aiStatus;
  @override
  Widget build(BuildContext context) => switch (aiStatus) {
    'READY' => TextButton.icon(
      onPressed: () =>
          context.push(TutorLocations.create(materialId: materialId)),
      icon: const Icon(Icons.auto_awesome_outlined),
      label: Text(context.l10n.tutorAskMaterial),
    ),
    'PENDING' || 'PROCESSING' => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space2),
      child: Text(
        context.l10n.tutorProcessing,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
    'NO_TEXT' => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space2),
      child: Text(
        context.l10n.tutorNoText,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
    _ => const SizedBox.shrink(),
  };
}
