import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_error_feedback.dart';

void showScenarioFailure(BuildContext context, AppFailure? failure) {
  if (failure == null || isSpeakingCancellation(failure)) return;
  final l = context.l10n;
  final cause = failure.cause;
  final message = switch (cause is SpeakingError ? cause.code : null) {
    8101 => l.scenarioMissing,
    8102 => l.scenarioDuplicate,
    8117 => l.scenarioLimit,
    6001 => l.speakingQuota,
    8118 => l.scenarioMalformed,
    8105 => l.scenarioUnavailable,
    _ => l.speakingError,
  };
  showScenarioMessage(context, message);
}

void showScenarioMessage(BuildContext context, String message) {
  if (context.mounted) {
    SpeakingBannerController().show(
      context,
      issue: 'scenario',
      message: message,
    );
  }
}

bool isScenarioQuotaFailure(AppFailure? failure) => switch (failure?.cause) {
  SpeakingError(code: 6001 || 8117) => true,
  _ => false,
};

Future<void> showScenarioUpgrade(BuildContext context) async {
  final l = context.l10n;
  final result = await showNexLingoDialog(
    context: context,
    title: l.scenarioQuotaTitle,
    message: l.scenarioQuotaBody,
    icon: Icons.workspace_premium_outlined,
    primaryLabel: l.scenarioUpgrade,
    secondaryLabel: l.scenarioLater,
    dialogKey: const Key('scenarioQuotaDialog'),
    primaryKey: const Key('scenarioUpgrade'),
    secondaryKey: const Key('scenarioLater'),
  );
  if (context.mounted && result == NexLingoDialogResult.primary) {
    await context.push(AppRoutes.premium);
  }
}
