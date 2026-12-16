import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

Future<bool?> showAiSharingDialog(BuildContext context) async {
  final l = context.l10n;
  final result = await showNexLingoDialog(
    context: context,
    barrierDismissible: false,
    icon: Icons.privacy_tip_outlined,
    title: l.aiSharingPrompt,
    primaryLabel: l.aiSharingAllow,
    primaryKey: const Key('aiSharingAllow'),
    secondaryLabel: l.aiSharingDecline,
    secondaryKey: const Key('aiSharingDecline'),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.aiSharingDetails),
        const SizedBox(height: AppSpacing.space3),
        Text(l.aiSharingChoice),
        TextButton(
          onPressed: () async {
            try {
              if (await openAppExternalLink(AppExternalLinks.privacy)) return;
            } on Exception {
              // Keep the choice open if the browser is unavailable.
            }
            if (context.mounted) {
              AppNotification.showError(message: l.profileOpenLinkFailed);
            }
          },
          child: Text(l.profilePrivacyPolicy),
        ),
      ],
    ),
  );
  return result == null ? null : result == NexLingoDialogResult.primary;
}
